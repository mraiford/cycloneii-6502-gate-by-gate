# Shared by the chapters: build a circuit with Quartus II for the Cyclone II
# EP2C5T144C8, and send it to the board over a USB-Blaster.
#
# A chapter Makefile sets, for each circuit NAME:
#   SRC_NAME   the Verilog files
#   PINS_NAME  the pin files of quartus/pins (without .tcl)
#   MACROS_NAME  optional extra Verilog macros
# lists the circuits in DESIGNS, and ends with: $(quartus_designs)
# That gives `make NAME` (-> build/NAME/NAME.sof), `make flash-NAME` (JTAG, lost at power-off),
# `make keep-NAME` (writes the EPCS4 serial flash through the AS header: kept at power-off; the programmer must be on the AS connector first) and `make clean`.
QUARTUS_BIN ?= C:/altera/13.0sp1/quartus/bin64
# Commands are not echoed, only their output. To see them: make VERBOSE=1 ...
ifndef VERBOSE
MAKEFLAGS += -s
endif
CABLE       ?= USB-Blaster
BUILD       ?= build
QROOT       := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))

comma := ,
empty :=
space := $(empty) $(empty)
csv    = $(subst $(space),$(comma),$(strip $(1)))

define quartus_design
$(1): $$(BUILD)/$(1)/$(1).sof
$$(BUILD)/$(1)/$(1).sof: $$(SRC_$(1)) $$(foreach p,$$(PINS_$(1)),$$(QROOT)/quartus/pins/$$(p).tcl) $$(NAMES) $$(QROOT)/quartus/build.tcl $$(QROOT)/clock.vh
	"$$(QUARTUS_BIN)/quartus_sh" -t "$$(QROOT)/quartus/build.tcl" $(1) "$$(BUILD)" "$$(call csv,$$(foreach p,$$(PINS_$(1)),$$(QROOT)/quartus/pins/$$(p).tcl))" "$$(call csv,$$(abspath $$(SRC_$(1))))" "$$(call csv,$$(MACROS_$(1)))"
flash-$(1): $(1)
	"$$(QUARTUS_BIN)/quartus_pgm" -c "$$(CABLE)" -m jtag -o "p;$$(BUILD)/$(1)/$(1).sof"
$$(BUILD)/$(1)/$(1).pof: $$(BUILD)/$(1)/$(1).sof
	"$$(QUARTUS_BIN)/quartus_cpf" -c -d EPCS4 "$$(BUILD)/$(1)/$(1).sof" "$$@"
keep-$(1): $$(BUILD)/$(1)/$(1).pof
	"$$(QUARTUS_BIN)/quartus_pgm" -c "$$(CABLE)" -m as -o "pv;$$(BUILD)/$(1)/$(1).pof"
endef

define quartus_designs
$(foreach d,$(DESIGNS),$(eval $(call quartus_design,$(d))))
.PHONY: $(DESIGNS) $(addprefix flash-,$(DESIGNS)) $(addprefix keep-,$(DESIGNS))
endef

# make clean: works with cmd on Windows and with sh elsewhere.
ifeq ($(OS),Windows_NT)
CLEAN = if exist $(subst /,\,$(BUILD)) rmdir /s /q $(subst /,\,$(BUILD))
PYTHON = python
MKDIR = -if not exist $(subst /,\,$(BUILD)) mkdir $(subst /,\,$(BUILD))
else
CLEAN = rm -rf $(BUILD)
PYTHON = python3
MKDIR = mkdir -p $(BUILD)
endif
clean:
	$(CLEAN)
.PHONY: clean

# Test benches, simulated with ModelSim-Altera (it comes with Quartus II).
# A chapter lists its building blocks in BLOCKS and, if the test benches read
# files, those files in SIMDATA. Then:  make test-NAME  runs NAME_tb.v.
# The waveform (.vcd) and the pictures (.bmp) land in $(BUILD).
# A test bench that fails ends with $fatal, and make stops with an error.
MODELSIM ?= C:/altera/13.0sp1/modelsim_ase/win32aloem
ifeq ($(OS),Windows_NT)
# findstr lives in System32: call it by its full path, in case that folder is not on PATH.
FINDSTR = "$(or $(SystemRoot),C:\Windows)\System32\findstr.exe"
CHECKLOG = $(FINDSTR) /c:"** Fatal" /c:"** Error" $(BUILD)\$*_tb.log >nul && (echo FAILED: see $(BUILD)\$*_tb.log & exit 1) || rem
COPYDATA = $(foreach f,$(SIMDATA),copy /y $(subst /,\,$(f)) $(subst /,\,$(BUILD)) >nul &) rem
else
CHECKLOG = ! grep -E "\*\* (Fatal|Error)" $(BUILD)/$*_tb.log
COPYDATA = $(if $(SIMDATA),cp $(SIMDATA) $(BUILD))
endif
test-%: %_tb.v $(BLOCKS) $(NAMES) $(SIMDATA)
	$(MKDIR)
	-"$(MODELSIM)/vlib" $(BUILD)/simlib
	"$(MODELSIM)/vlog" -quiet -work $(BUILD)/simlib $(filter %.v,$^)
	$(COPYDATA)
	cd $(BUILD) && "$(MODELSIM)/vsim" -c -quiet -lib simlib -l $*_tb.log $*_tb -do "run -all; quit -f" | $(PYTHON) $(QROOT)/quartus/color.py
	$(CHECKLOG)

# make test-hw-NAME: the same test bench, with the memory the way the chip has
# it: ALTERA defined, a 4 KB RAM, a ROM that is the first and the last 2 KB of
# the program (see rom.v, ram.v, quartus/hwdata.py). It runs in $(BUILD)/hw.
# The tests that need the full memory, ram, rom and ports, have no such version.
HW = $(BUILD)/hw
ifeq ($(OS),Windows_NT)
MKDIRHW = -if not exist $(subst /,\,$(HW)) mkdir $(subst /,\,$(HW))
CHECKLOGHW = $(FINDSTR) /c:"** Fatal" /c:"** Error" $(HW)\$*_tb.log >nul && (echo FAILED: see $(HW)\$*_tb.log & exit 1) || rem
else
MKDIRHW = mkdir -p $(HW)
CHECKLOGHW = ! grep -E "\*\* (Fatal|Error)" $(HW)/$*_tb.log
endif
test-hw-%: %_tb.v $(BLOCKS) $(NAMES) $(SIMDATA)
	$(MKDIRHW)
	-"$(MODELSIM)/vlib" $(HW)/simlib
	"$(MODELSIM)/vlog" -quiet +define+ALTERA -work $(HW)/simlib $(filter %.v,$^)
	$(PYTHON) $(QROOT)/quartus/hwdata.py $(HW) $(SIMDATA) $(filter $(BUILD)/%.hex,$^)
	cd $(HW) && "$(MODELSIM)/vsim" -c -quiet -lib simlib -l $*_tb.log $*_tb -do "run -all; quit -f" | $(PYTHON) $(QROOT)/quartus/color.py
	$(CHECKLOGHW)