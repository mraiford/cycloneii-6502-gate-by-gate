# Chapter 16: is it really a 6502? The functional test of Klaus Dormann runs
# on our processor, in the simulator. It does not run on the Cyclone II board, which has too little memory for it.
#   make program         assemble functional.s: build/functional.bin, build/functional.lst, rom.hex
#   make listing         show the listing of the assembler
#   make disassembly     turn the bytes of our program, at the top of the ROM, back into instructions
#   make test            run the eleven test benches (test-computer takes about a quarter of an hour)
#   make test-interrupts run one of them: alu, rom, ram, computer, modes, arithmetic,
#                        branches, stack, interrupts, ports, board
BUILD  ?= build

# The building blocks of this chapter. Test benches and circuits pick what they need.
# wildcard keeps only the files that are already there, so you can build as you follow along.
BLOCKS  = $(wildcard timer.v rom.v ram.v alu.v cpu.v computer.v)
# The names of the ALU's operations. alu.v, cpu.v and the test bench of the
# ALU include this file: it is not given to the tools as a file of its own.
NAMES   = alu_operations.vh

test: test-alu test-rom test-ram test-computer test-modes test-arithmetic test-branches test-stack test-interrupts \
      test-ports test-board

program: rom.hex

# The assembler turns the text of the program into an object file, and writes
# a listing: the text again, with its addresses and its bytes.
$(BUILD)/%.o: %.s
	$(MKDIR)
	ca65 -l $(BUILD)/$*.lst -o $@ $<

# The linker puts the program at its place in the memory described by
# memory.cfg, and writes the 16,384 bytes of the ROM. It takes every object
# file the program needs: most need only their own.
$(BUILD)/%.bin: $(BUILD)/%.o memory.cfg
	ld65 -C memory.cfg -o $@ $(filter %.o,$^)

# Verilog reads its memories from text files: one byte on each line.
rom.hex: $(BUILD)/functional.bin
	$(PYTHON) tools/hex.py $< $@

# The test of Klaus Dormann is not ours: it comes from his repository, as he
# assembled it. If the file is not here, make fetches it.
6502_functional_test.bin:
	curl -L -o $@ https://raw.githubusercontent.com/Klaus2m5/6502_65C02_functional_tests/7954e2dbb49c469ea286070bf46cdd71aeb29e4b/bin_files/6502_functional_test.bin

# functional.s takes pages of that file into the ROM (.incbin).
$(BUILD)/functional.o: 6502_functional_test.bin

listing: $(BUILD)/functional.o
	$(PYTHON) ../quartus/fs.py cat $(BUILD)/functional.lst

# The disassembler goes the other way: it reads bytes, and writes them as
# instructions. The first $3900 bytes of our ROM are Klaus Dormann's test, so
# we give it only the last 1,792, from $F900: our program, then the vectors.
disassembly: $(BUILD)/functional.bin
	$(PYTHON) ../quartus/fs.py tail-bytes 1792 $< $(BUILD)/top.bin
	da65 --comments 3 --start-addr 0xF900 -o $(BUILD)/top.dis $(BUILD)/top.bin
	$(PYTHON) ../quartus/fs.py head 45 $(BUILD)/top.dis

# Simulation: the test benches run in ModelSim-Altera, see ../quartus.mk.

# The test bench of the board needs one more file: the board itself.
test-board: board.v

# The test benches that read the file that fills the ROM run in $(BUILD),
# so ModelSim gets a copy of it there, made again when the program changes.
SIMDATA = rom.hex

# Six more run programs of their own, modes.s, arithmetic.s, branches.s,
# stack.s, interrupts.s and ports.s. Nothing else needs those programs, so
# their bytes are written straight into $(BUILD).
test-modes: $(BUILD)/modes.hex
test-arithmetic: $(BUILD)/arithmetic.hex
test-branches: $(BUILD)/branches.hex
test-stack: $(BUILD)/stack.hex
test-interrupts: $(BUILD)/interrupts.hex
test-ports: $(BUILD)/ports.hex

# The programs from chapters 10 to 14 have no vectors: vectors.s gives them
# theirs, which point at $C000, where they have always begun.
$(BUILD)/modes.bin $(BUILD)/arithmetic.bin $(BUILD)/branches.bin $(BUILD)/stack.bin $(BUILD)/ports.bin: $(BUILD)/vectors.o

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

$(BUILD)/interrupts.hex: $(BUILD)/interrupts.bin
	$(PYTHON) tools/hex.py $< $@

$(BUILD)/ports.hex: $(BUILD)/ports.bin
	$(PYTHON) tools/hex.py $< $@

# No board here: Klaus Dormann's test needs more than 14,000 bytes of ROM and
# RAM, and the Cyclone II EP2C5T144 has 119,808 bits of memory in all. The
# test runs in the simulator only.
include ../quartus.mk

.PHONY: test program listing disassembly
.PRECIOUS: $(BUILD)/%.o $(BUILD)/%.bin
