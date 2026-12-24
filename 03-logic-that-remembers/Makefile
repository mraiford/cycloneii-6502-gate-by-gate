# Chapter 3: test the flip-flop and what we build from it, then build a
# counter with Quartus II for the Cyclone II EP2C5T144C8.
#   make test            run the six test benches
#   make test-counter    run one of them: flipflop, swap, register, counter, timer, scanner
#   make count           build the counter on the six LEDs
#   make scan            build the light that runs back and forth
#   make flash-count / flash-scan    send it to the board (USB-Blaster)
#   make keep-count / keep-scan    write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
BUILD  ?= build
DESIGNS = count scan

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard flipflop.v swap.v register.v counter.v timer.v scanner.v)

SRC_count   = count.v $(BLOCKS)
PINS_count  = clock buttons leds6
SRC_scan    = scan.v $(BLOCKS)
PINS_scan   = clock leds6

all: $(DESIGNS)
include ../quartus.mk
$(quartus_designs)

test: test-flipflop test-swap test-register test-counter test-timer test-scanner

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

.PHONY: all test
