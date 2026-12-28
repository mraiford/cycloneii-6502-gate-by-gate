# Chapter 9: the ALU and its test bench, next to what chapter 8 built.
#   make program         assemble count.s: build/count.bin, build/count.lst, rom.hex
#   make check           compare count-by-hand.hex with what the assembler wrote
#   make listing         show the listing of the assembler
#   make disassembly     turn the bytes of the ROM back into instructions
#   make test            run the four test benches
#   make test-alu        run one of them: alu, rom, ram, computer
BUILD ?= build

# The building blocks of this chapter. Test benches pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS = $(wildcard timer.v rom.v ram.v alu.v cpu.v computer.v)
# The names of the ALU's operations. alu.v and its test bench include this
# file: it is not given to the compiler as a file of its own.
NAMES  = alu_operations.vh

test: test-alu test-rom test-ram test-computer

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

# The test benches that read the file that fills the ROM run in $(BUILD),
# so ModelSim gets a copy of it there, made again when the program changes.
SIMDATA = rom.hex

.PHONY: test-hw test program check listing disassembly
.PRECIOUS: $(BUILD)/%.o $(BUILD)/%.bin

# The same tests with the memory of the chip.
test-hw: test-hw-rom test-hw-ram test-hw-alu test-hw-computer

include ../quartus.mk
