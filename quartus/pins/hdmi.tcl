# The HDMI breakout board. PLACEHOLDER PINS: the real ones depend on how the
# breakout board is wired to your board's headers. Edit this file, and nothing else.
# The signals are 3.3-V LVTTL; each pair carries a signal and its opposite.
# Pick ordinary I/O pins: the pins marked GND+ or used for configuration (for
# example 82-85, 88-91 on the EP2C5T144) cannot be used.
set_location_assignment PIN_112 -to tmds_clk_p
set_location_assignment PIN_113 -to tmds_clk_n
set_location_assignment PIN_114 -to tmds_d_p[0]
set_location_assignment PIN_115 -to tmds_d_n[0]
set_location_assignment PIN_118 -to tmds_d_p[1]
set_location_assignment PIN_119 -to tmds_d_n[1]
set_location_assignment PIN_120 -to tmds_d_p[2]
set_location_assignment PIN_121 -to tmds_d_n[2]
