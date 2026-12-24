# Chapter 2: test the adders in simulation, then build one with Quartus II
# for the Cyclone II EP2C5T144C8.
#   make test               run the four test benches
#   make test-half_adder    run one of them: gates, half_adder, full_adder, adder8
#   make add_bits           build the addition of the two buttons
#   make add_numbers        build the eight-bit addition
#   make flash-add_bits / flash-add_numbers    send it to the board (USB-Blaster)
#   make keep-add_bits / keep-add_numbers    write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
BUILD  ?= build
DESIGNS = add_bits add_numbers

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard gates.v half_adder.v full_adder.v adder8.v)

SRC_add_bits     = add_bits.v $(BLOCKS)
PINS_add_bits    = buttons leds6
SRC_add_numbers  = add_numbers.v $(BLOCKS)
PINS_add_numbers = buttons leds6

all: $(DESIGNS)
include ../quartus.mk
$(quartus_designs)

test: test-gates test-half_adder test-full_adder test-adder8

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

.PHONY: all test
