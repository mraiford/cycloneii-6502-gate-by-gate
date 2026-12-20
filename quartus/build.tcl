# Builds one circuit with Quartus II for the Cyclone II EP2C5T144C8.
# Usage: quartus_sh -t build.tcl NAME BUILD_DIR PIN_FILES SOURCES [MACROS]
# The last three are comma-separated lists. Called by quartus.mk.
set name    [lindex $quartus(args) 0]
set outdir  [lindex $quartus(args) 1]
set pinfiles [split [lindex $quartus(args) 2] ,]
set sources [split [lindex $quartus(args) 3] ,]
set macros  [split [lindex $quartus(args) 4] ,]

load_package flow
file mkdir [file join $outdir $name]
cd [file join $outdir $name]

project_new $name -overwrite
set_global_assignment -name FAMILY "Cyclone II"
set_global_assignment -name DEVICE EP2C5T144C8
set_global_assignment -name TOP_LEVEL_ENTITY top
set_global_assignment -name STRATIX_DEVICE_IO_STANDARD "3.3-V LVTTL"
set_global_assignment -name RESERVE_ALL_UNUSED_PINS "AS INPUT TRI-STATED"
set_global_assignment -name VERILOG_MACRO "ALTERA"
foreach m $macros { if {$m ne ""} { set_global_assignment -name VERILOG_MACRO $m } }
foreach f $sources {
    if {[file tail $f] eq "rom.hex"} {
        # The ROM of chapters 8 to 15 keeps only 4,096 bytes on the Cyclone II: the first
        # 2,048 (the program) and the last 2,048 (the vectors). See rom.v.
        set in [open $f]
        set lines [split [string trim [read $in]] "\n"]
        close $in
        set half 2048
        set n [llength $lines]
        if {$n > 2 * $half} {
            foreach l [lrange $lines $half [expr {$n - $half - 1}]] {
                if {[string trim $l] ne "" && [string trim $l] ne "00"} {
                    error "$f: the program does not fit the 4,096 bytes of ROM of the Cyclone II board"
                }
            }
            set lines [concat [lrange $lines 0 [expr {$half - 1}]] [lrange $lines [expr {$n - $half}] end]]
        }
        set out [open rom.hex w]
        puts $out [join $lines "\n"]
        close $out
    } elseif {[file extension $f] eq ".hex"} {
        # $readmemh looks for its file in the project folder.
        file copy -force $f .
    } else {
        set_global_assignment -name VERILOG_FILE $f
    }
}
foreach p $pinfiles { if {$p ne ""} { source $p } }

# Timing: the board's 50 MHz crystal, and whatever clocks the PLL makes from it.
set sdc [open $name.sdc w]
puts $sdc "create_clock -name clk -period 20.000 \[get_ports -nowarn clk\]"
puts $sdc "derive_pll_clocks -use_tan_name"
puts $sdc "derive_clock_uncertainty"
close $sdc
set_global_assignment -name SDC_FILE $name.sdc

execute_flow -compile
project_close
