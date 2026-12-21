# The third bit of each color for the 9-bit VGA option (make screen_vga9), added to vga.tcl:
# 3 bits for each color and the two sync pulses are 11 pins in all. 3.3-V LVTTL.
# See 05-driving-an-hdmi-screen/VGA-DAC.md for the resistors.
set_location_assignment PIN_139 -to vga_r[2]
set_location_assignment PIN_137 -to vga_g[2]
set_location_assignment PIN_141 -to vga_b[2]
