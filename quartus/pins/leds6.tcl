# The eight external LEDs (they light up when the pin is low). The circuits use led[5:0].
set_location_assignment PIN_48 -to led[0]
set_location_assignment PIN_47 -to led[1]
set_location_assignment PIN_45 -to led[2]
set_location_assignment PIN_44 -to led[3]
set_location_assignment PIN_43 -to led[4]
set_location_assignment PIN_42 -to led[5]
set_location_assignment PIN_41 -to led[6]
set_location_assignment PIN_40 -to led[7]
# No circuit uses led[6] and led[7]: they are reserved as outputs driving high, so the LEDs
# stay off. To use them in your own copy: widen the `led` port of the circuit to [7:0], and
# delete these two RESERVE_PIN lines (a pin cannot be both reserved and used by the design).
set_instance_assignment -name RESERVE_PIN "AS OUTPUT DRIVING VCC" -to led[6]
set_instance_assignment -name RESERVE_PIN "AS OUTPUT DRIVING VCC" -to led[7]
