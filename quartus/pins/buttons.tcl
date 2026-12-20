# The two external push buttons (low when pressed).
set_location_assignment PIN_51 -to btn1
set_location_assignment PIN_52 -to btn2
# Internal weak pull-ups: the pins read high when the buttons are released.
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to btn1
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to btn2
