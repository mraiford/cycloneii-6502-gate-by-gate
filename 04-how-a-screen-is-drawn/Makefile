# Chapter 4: test the two counters that draw a picture, look at that picture
# in a file, then build a second clock with Quartus II for the Cyclone II EP2C5T144C8.
#   make test            	run the three test benches
#   make test-raster     	run one of them: raster, pattern, frame
#   make test-frame      	also writes the picture: build/frame.bmp
#   make two_clocks      	build the circuit with the two clocks
#   make flash-two_clocks   send it to the board (USB-Blaster)
#   make keep-two_clocks 	write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
BUILD  ?= build
DESIGNS = two_clocks

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard raster.v pattern.v timer.v pll.v)

SRC_two_clocks  = two_clocks.v $(BLOCKS)
PINS_two_clocks = clock leds6

all: $(DESIGNS)
include ../quartus.mk
$(quartus_designs)

test: test-raster test-pattern test-frame

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

.PHONY: all test
