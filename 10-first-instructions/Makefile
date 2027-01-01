# Chapter 10: the processor runs its first program. Test it in the simulator,
# then send the computer to the Cyclone II board and watch the LEDs count.
#   make program         assemble count.s: build/count.bin, build/count.lst, rom.hex
#   make check           compare count-by-hand.hex with what the assembler wrote
#   make listing         show the listing of the assembler
#   make disassembly     turn the bytes of the ROM back into instructions
#   make test            run the six test benches
#   make test-computer   run one of them: alu, rom, ram, computer, ports, board
#   make board           build the circuit for the board
#   make flash-board     send it to the board (USB-Blaster)
#   make keep-board      write it to the board's EPCS4 flash instead (kept at power-off; first move the USB-Blaster to the AS connector)
BUILD  ?= build

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard timer.v rom.v ram.v alu.v cpu.v computer.v)
# The names of the ALU's operations. alu.v, cpu.v and the test bench of the
# ALU include this file: it is not given to the tools as a file of its own.
NAMES   = alu_operations.vh

test: test-alu test-rom test-ram test-computer test-ports test-board

program: rom.hex

# The assembler turns the text of the program into an object file, and writes
# a listing: the text again, with its addresses and its bytes.
$(BUILD)/%.o: %.s
	$(MKDIR)
	ca65 -l $(BUILD)/$*.lst -o $@ $<

# The linker puts the program at its place in the memory described by
# memory.cfg, and writes the 16,384 bytes of the ROM.
$(BUILD)/%.bin: $(BUILD)/%.o memory.cfg
	ld65 -C memory.cfg -o $@ $<

# Verilog reads its memories from text files: one byte on each line.
rom.hex: $(BUILD)/count.bin
	$(PYTHON) tools/hex.py $< $@

check: $(BUILD)/count.bin
	$(PYTHON) tools/compare.py count-by-hand.hex $<

listing: $(BUILD)/count.o
	$(PYTHON) ../quartus/fs.py cat $(BUILD)/count.lst

# The disassembler goes the other way: it reads the bytes of the ROM, which
# starts at $C000, and writes them as instructions. It does this for all
# 16,384 bytes, so we only show the top of its file.
disassembly: $(BUILD)/count.bin
	da65 --comments 3 --start-addr 0xC000 -o $(BUILD)/count.dis $<
	$(PYTHON) ../quartus/fs.py head 20 $(BUILD)/count.dis

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

# The test bench of the board needs one more file: the board itself.
test-board: board.v
test-hw-board: board.v

# The test benches that read the file that fills the ROM run in $(BUILD),
# so ModelSim gets a copy of it there, made again when the program changes.
SIMDATA = rom.hex

# A fourth one runs a program of its own, ports.s. Nothing else needs that
# program, so its bytes are written straight into $(BUILD).
test-ports: $(BUILD)/ports.hex
test-hw-ports: $(BUILD)/ports.hex

$(BUILD)/ports.hex: $(BUILD)/ports.bin
	$(PYTHON) tools/hex.py $< $@

# The board: Quartus II builds it. rom.hex is read while the ROM is built, so a
# new program means a new circuit. The ROM and the RAM are smaller on the
# Cyclone II (see rom.v and ram.v).
DESIGNS     = board
SRC_board   = board.v $(BLOCKS) rom.hex
PINS_board  = clock buttons leds8

all: $(DESIGNS)
# The same tests with the memory of the chip.
test-hw: test-hw-rom test-hw-ram test-hw-alu test-hw-computer test-hw-board test-hw-ports

include ../quartus.mk
$(quartus_designs)

.PHONY: test-hw test board program check listing disassembly
.PRECIOUS: $(BUILD)/%.o $(BUILD)/%.bin
