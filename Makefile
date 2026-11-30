# Makefile for compiling project and running Verilog simulations

# Common source files (no testbenches)
SRC = ALU.v INSTRUCTION_DECODER.v MEMORY.v MUX.v REGISTER.v PROCESSOR.v SystemOnChip.v

# Default target: compile and run all tests
all: test test_ram test_register

# Main test (7x7 = 49)
test: test.out
	vvp test.out

test.out: $(SRC) test.v
	iverilog -o $@ $^

# RAM read/write test
test_ram: test_ram.out
	vvp test_ram.out

test_ram.out: $(SRC) test_ram.v
	iverilog -o $@ $^

# Register unit test
test_register: test_register.out
	vvp test_register.out

test_register.out: $(SRC) REGISTER_tb.v
	iverilog -o $@ $^

# Opens GTKWave to visualize the testbench signals
signal:
	gtkwave test.vcd

# Removes all '.out' and '.vcd' files to clean the directory
clean:
	rm -f *.out *.vcd
