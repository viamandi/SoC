/**
* Simulation of RAM read/write through the SoC.
* It stores 0x42 into RAM[10], clears R2, then loads RAM[10] back into R2.
* Expected result: RAM[10] = 0x42 and R2 = 0x42.
*/

`include "MACROS.v" // Include macro definitions for constants and signals used in the testbench.

module test_ram;

    // Define registers for FLASH memory and control signals
    reg[`DATA_BUS_LEN-1:0] FLASH_IN;   // Data input for FLASH memory programming.
    reg[`DATA_BUS_LEN-1:0] FLASH_ADDR; // Address for accessing FLASH memory locations.
    reg FLASH_WR, RST, CLK;            // Control signals for FLASH write, system reset, and clock.

    // Instantiate the SystemOnChip module
    SystemOnChip SoC(
        .FLASH_IN(FLASH_IN),
        .FLASH_ADDR(FLASH_ADDR),
        .FLASH_WR(FLASH_WR),
        .RST(RST),
        .CLK(CLK)
    );

    // Simulate FLASH programming and system reset
    initial begin
        RST = 0; // Ensure system is not in reset mode.

        // Load instructions into FLASH memory
        #20 FLASH_WRITE_INSTRUCTION({`SYS_LD_R1_FROM_FLASH, `FLASH_DATA_LEN'h42}, 32'h0); // Load 0x42 into Register 1.
        #20 FLASH_WRITE_INSTRUCTION({`SYS_ST_R1_TO_RAM,      `FLASH_DATA_LEN'h0A}, 32'h1); // Store R1 into RAM[10].
        #20 FLASH_WRITE_INSTRUCTION({`SYS_LD_R2_FROM_FLASH, `FLASH_DATA_LEN'h00}, 32'h2); // Clear Register 2.
        #20 FLASH_WRITE_INSTRUCTION({`SYS_LD_R2_FROM_RAM,   `FLASH_DATA_LEN'h0A}, 32'h3); // Load RAM[10] into Register 2.
        #20 FLASH_WRITE_INSTRUCTION({`SYS_NOP, `FLASH_DATA_LEN'h0}, 32'h4);               // No operation.

        #1000 // Pause before resetting the system.

        FLASH_WR = 0; // Disable FLASH write operation.
        RST = 1;      // Reset the system.

        #35 RST = 0;  // Release the reset signal.
        #1000 $finish; // End the simulation.
    end

    // Generate a clock signal
    initial begin
        $dumpfile("test_ram.vcd");     // Creates a waveform dump file for signal analysis.
        $dumpvars(20, test_ram);       // Dumps signal variables for debugging.
        CLK = 1;                       // Initialize the clock signal.
        RST = 0;                       // Ensure reset signal is inactive.
        forever #10 CLK = ~CLK;        // Toggle clock signal every 10 units.
    end

    // Task to write instructions into FLASH memory
    task FLASH_WRITE_INSTRUCTION;
        input [`DATA_BUS_LEN-1 : 0] flash_in;   // Instruction data for FLASH.
        input [`DATA_BUS_LEN-1 : 0] flash_addr; // Address in FLASH memory.
        begin
            FLASH_WR = 1'b1;          // Enable FLASH write operation.
            FLASH_IN = flash_in;      // Assign instruction data to FLASH input.
            FLASH_ADDR = flash_addr;  // Assign address to FLASH memory input.
        end
    endtask

    // Monitor RAM and registers during simulation
    initial begin
        #1850
        if (test_ram.SoC.ram.memory[10] != 32'h42) begin
            $display("ERROR: RAM[10] is not 42, it is %h", test_ram.SoC.ram.memory[10]);
        end else if (test_ram.SoC.processor.REG2_OUT != 32'h42) begin
            $display("ERROR: R2 is not 42 after loading from RAM, it is %h", test_ram.SoC.processor.REG2_OUT);
        end else begin
            $display("SUCCESS: RAM[10] = %h, R2 = %h", test_ram.SoC.ram.memory[10], test_ram.SoC.processor.REG2_OUT);
        end
    end

endmodule
