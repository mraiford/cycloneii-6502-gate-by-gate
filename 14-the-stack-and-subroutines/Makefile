# Chapter 14: the processor gets a stack, and subroutines. Test it in the
# simulator, then send the computer to the Cyclone II board and watch the calls
# go six deep and come back, on the LEDs.
#   make program         assemble deeper.s: build/deeper.bin, build/deeper.lst, rom.hex
#   make listing         show the listing of the assembler
#   make disassembly     turn the bytes of the ROM back into instructions
#   make test            run the ten test benches
#   make test-stack      run one of them: alu, rom, ram, computer, modes, arithmetic,
#                        branches, stack, ports, board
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

test: test-alu test-rom test-ram test-computer test-modes test-arithmetic test-branches test-stack test-ports test-board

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
rom.hex: $(BUILD)/deeper.bin
	$(PYTHON) tools/hex.py $< $@

listing: $(BUILD)/deeper.o
	$(PYTHON) ../quartus/fs.py cat $(BUILD)/deeper.lst

# The disassembler goes the other way: it reads the bytes of the ROM, which
# starts at $C000, and writes them as instructions. It does this for all
# 16,384 bytes, so we only show the top of its file.
disassembly: $(BUILD)/deeper.bin
	da65 --comments 3 --start-addr 0xC000 -o $(BUILD)/deeper.dis $<
	$(PYTHON) ../quartus/fs.py head 25 $(BUILD)/deeper.dis

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

# The test bench of the board needs one more file: the board itself.
test-board: board.v
test-hw-board: board.v

# The test benches that read the file that fills the ROM run in $(BUILD),
# so ModelSim gets a copy of it there, made again when the program changes.
SIMDATA = rom.hex

# Five more run programs of their own, modes.s, arithmetic.s, branches.s,
# stack.s and ports.s. Nothing else needs those programs, so their bytes are
# written straight into $(BUILD).
test-modes: $(BUILD)/modes.hex
test-hw-modes: $(BUILD)/modes.hex
test-arithmetic: $(BUILD)/arithmetic.hex
test-hw-arithmetic: $(BUILD)/arithmetic.hex
test-branches: $(BUILD)/branches.hex
test-hw-branches: $(BUILD)/branches.hex
test-stack: $(BUILD)/stack.hex
test-hw-stack: $(BUILD)/stack.hex
test-ports: $(BUILD)/ports.hex
test-hw-ports: $(BUILD)/ports.hex

# modes.s tests a flaw of the 6502 on purpose, with JMP ($03FF). Recent
# versions of ca65 refuse that jump unless we relax their checks.
$(BUILD)/modes.o: modes.s
	$(MKDIR)
	ca65 --relax-checks -l $(BUILD)/modes.lst -o $@ $<

$(BUILD)/modes.hex: $(BUILD)/modes.bin
	$(PYTHON) tools/hex.py $< $@

$(BUILD)/arithmetic.hex: $(BUILD)/arithmetic.bin
	$(PYTHON) tools/hex.py $< $@

$(BUILD)/branches.hex: $(BUILD)/branches.bin
	$(PYTHON) tools/hex.py $< $@

$(BUILD)/stack.hex: $(BUILD)/stack.bin
	$(PYTHON) tools/hex.py $< $@

$(BUILD)/ports.hex: $(BUILD)/ports.bin
	$(PYTHON) tools/hex.py $< $@

# The board: Quartus II builds it. rom.hex is read while the ROM is built, so a
# new program means a new circuit. The ROM and the RAM are smaller on the
# Cyclone II (see rom.v and ram.v).
DESIGNS     = board
SRC_board   = board.v $(BLOCKS) rom.hex
PINS_board  = clock buttons leds6

all: $(DESIGNS)
# The same tests with the memory of the chip.
test-hw: test-hw-rom test-hw-ram test-hw-alu test-hw-computer test-hw-modes test-hw-arithmetic test-hw-branches test-hw-stack test-hw-board test-hw-ports

include ../quartus.mk
$(quartus_designs)

.PHONY: test-hw test program listing disassembly
.PRECIOUS: $(BUILD)/%.o $(BUILD)/%.bin
