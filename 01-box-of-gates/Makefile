# Chapter 1: build a circuit with Quartus II for the Cyclone II EP2C5T144C8.
#   make gate     build the one-gate circuit
#   make gates    build the six gates, one per LED
#   make blink    build the blinking LED
#   make flash-gate / flash-gates / flash-blink    send it to the board (USB-Blaster)
#   make keep-gate / keep-gates / keep-blink    write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
# The result is build/NAME/NAME.sof. The common part is in ../quartus.mk,
# the pins are in ../quartus/pins.
DESIGNS = gate gates blink

SRC_gate   = gate.v
PINS_gate  = buttons led-ext
SRC_gates  = gates.v
PINS_gates = buttons leds6
SRC_blink  = blink.v
PINS_blink = clock led-onboard

all: $(DESIGNS)
include ../quartus.mk
$(quartus_designs)
