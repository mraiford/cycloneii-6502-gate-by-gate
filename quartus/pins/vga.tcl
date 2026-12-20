# The VGA connector, through a resistor DAC (see 05-driving-an-hdmi-screen/VGA-DAC.md).
# Two bits for each color, and the two sync pulses: eight pins in all. 3.3-V LVTTL.
# These pins are free on the EP2C5T144 board, and apart from the HDMI pins.
# If your header wiring differs, edit this file and nothing else.
set_location_assignment PIN_125 -to vga_r[0]
set_location_assignment PIN_126 -to vga_r[1]
set_location_assignment PIN_135 -to vga_g[0]
set_location_assignment PIN_136 -to vga_g[1]
set_location_assignment PIN_129 -to vga_b[0]
set_location_assignment PIN_132 -to vga_b[1]
set_location_assignment PIN_133 -to vga_hs
set_location_assignment PIN_134 -to vga_vs
