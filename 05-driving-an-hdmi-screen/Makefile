# Chapter 5: test the encoder that turns a byte into ten bits, find a whole
# picture back from its codes, then send that picture to a monitor, with
# Quartus II on the Cyclone II EP2C5T144C8.
#   make test            run the two test benches
#   make test-tmds       run one of them: tmds, screen
#   make test-screen     also writes the picture it found: build/decoded.bmp
#   make screen          build the circuit that drives the HDMI breakout board
#   make flash-screen    send it to the board (USB-Blaster)
#   make keep-screen     write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
#   make screen_vga      the same for a VGA monitor through a resistor DAC
#   make flash-screen_vga    send it to the board (USB-Blaster)
#   make keep-screen_vga write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
#   make screen_vga9     the same with 3 bits per color, 512 colors (flash-screen_vga9)
#   make flash-screen_vga9    send it to the board (USB-Blaster)
#   make keep-screen_vga9write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
# The HDMI pins are in ../quartus/pins/hdmi.tcl: edit them for your breakout board.
# The VGA pins are in ../quartus/pins/vga.tcl.
BUILD  ?= build
DESIGNS = screen screen_vga screen_vga9

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard raster.v pattern.v tmds.v serializer.v pll.v)

SRC_screen  = screen.v $(BLOCKS)
PINS_screen = clock hdmi

# The same circuit for a VGA monitor, behind a resistor DAC: make screen_vga
# (the DAC is described in 05-driving-an-hdmi-screen/VGA-DAC.md).
SRC_screen_vga    = $(SRC_screen) vga.v
PINS_screen_vga   = clock vga
MACROS_screen_vga = VGA

# The 9-bit version (512 colors): three bits for each color, three more pins (vga9.tcl).
SRC_screen_vga9    = $(SRC_screen_vga)
PINS_screen_vga9   = clock vga vga9
MACROS_screen_vga9 = VGA,VGA9

all: $(DESIGNS)
include ../quartus.mk
$(quartus_designs)

test: test-tmds test-screen

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

.PHONY: all test
