# Makefile for compiling project and running Verilog simulations

# Default target to compile the Verilog code and generate the executable
all: a.out

#Compiles all Verilog files into an executable named 'a.out'
a.out: *.v
	iverilog -o a.out $^

#Runs the compiled simulation executable
run: a.out
	vvp a.out

#Compiles the RAM read/write testbench (excludes other testbenches)
test_ram.out: ALU.v INSTRUCTION_DECODER.v MACROS.v MEMORY.v MUX.v PROCESSOR.v REGISTER.v SystemOnChip.v test_ram.v
	iverilog -o test_ram.out $^

#Runs the RAM read/write simulation
test_ram: test_ram.out
	vvp test_ram.out

#Opens GTKWave to visualize the testbench signals
signal:
	gtkwave test.vcd

#Opens GTKWave to visualize the RAM testbench signals
signal_ram:
	gtkwave test_ram.vcd

#Removes all '.out' and '.vcd' files to clean the directory
clean:
	rm -f *.out *.vcd