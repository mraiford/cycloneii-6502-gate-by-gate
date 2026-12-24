# Chapter 6: turn a picture into two files, test the display that reads them,
# look at the result in a file, then build it with Quartus II for the Cyclone II
# EP2C5T144C8 and a monitor.
#   make picture         turn picture.bmp into bitmap.hex and colors.hex
#   make title           draw picture.bmp, the title picture
#   make photo           the same as picture, with a photograph: photo.bmp
#   make palette NAME=spectrum    change the sixteen colors: c64, spectrum, modern,
#                                 and for a VGA monitor: c64vga, ibm16 (see ../05-driving-an-hdmi-screen/VGA-DAC.md)
#   make test            run the three test benches
#   make test-frame      run one of them: palette, memory, frame
#                        (frame also writes the picture: build/frame.bmp)
#   make screen          build the circuit for the board
#   make flash-screen    send it to the board (USB-Blaster)
#   make keep-screen     write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
#   make screen_vga      the same for a VGA monitor through a resistor DAC (flash-screen_vga)
#   make screen_vga9     the same with 3 bits per color, 512 colors (flash-screen_vga9)
# The HDMI pins are in ../quartus/pins/hdmi.tcl: edit them for your breakout board.
# The VGA pins are in ../quartus/pins/vga.tcl.
BUILD  ?= build
DESIGNS = screen screen_vga screen_vga9

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard raster.v memory.v palette.v display.v tmds.v serializer.v pll.v)
# The three files that fill the memories: the picture, its colors, the palette.
MEMORY  = bitmap.hex colors.hex palette.hex
SIMDATA = $(MEMORY)

# Quartus reads the three memory files while it builds the memories, so a
# new picture means a new circuit.
SRC_screen  = screen.v $(BLOCKS) $(MEMORY)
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

test: test-palette test-memory test-frame

# The picture: a small program in Python turns it into the two files.
# --strip adds the sixteen colors of the palette along the bottom.
picture:
	$(PYTHON) tools/picture.py picture.bmp

# Another palette: c64, spectrum, modern, c64vga or ibm16. The picture files depend on the
# palette, so they are made again.
NAME ?= c64
palette:
	cp palette-$(NAME).hex palette.hex
	$(PYTHON) tools/title.py
	$(PYTHON) tools/picture.py picture.bmp

# The title picture is drawn by a second small program...
title:
	$(PYTHON) tools/title.py

# ...and a photograph shows what two colors for each cell cost.
photo:
	$(PYTHON) tools/picture.py photo.bmp --strip

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

.PHONY: all test picture title photo palette
