/**
* Central Processing Module Coordinating Data Flow and Operations Across the System
*/
`include "MACROS.v" // Include macro definitions for constants and signals used in the processor module.

module PROCESSOR(CLK, RST, FLASH_INSTR_IN, FLASH_ADDR_OUT, RAM_DATA_IN, RAM_DATA_OUT, RAM_ADDR, RAM_WR_OUT);

    // Clock and Reset signals
    input wire CLK;                 // Clock signal for synchronizing operations.
    input wire RST;                 // Reset signal to initialize or reset the processor state.

    // FLASH memory interface
    input wire[`DATA_BUS_LEN-1:0] FLASH_INSTR_IN;  // Instruction fetched from FLASH memory.
    output wire[`DATA_BUS_LEN-1:0] FLASH_ADDR_OUT; // Address to fetch the next instruction from FLASH memory.

    // RAM memory interface
    output wire[`DATA_BUS_LEN-1:0] RAM_DATA_IN;  // Data to write into the RAM module.
    input  wire[`DATA_BUS_LEN-1:0] RAM_DATA_OUT; // Data read from the RAM module.
    output wire[`DATA_BUS_LEN-1:0] RAM_ADDR;     // Address bus for accessing RAM locations.
    output wire RAM_WR_OUT;                       // Write enable signal for RAM.

    // Internal connections and registers
    wire [`DATA_BUS_LEN-1:0] ALU_OUT;           // Combinational ALU output; REG1/REG2 capture it on posedge.
    wire [`DATA_BUS_LEN-1:0] REG1_OUT;          // Register 1 output data.
    wire [`DATA_BUS_LEN-1:0] REG2_OUT;          // Register 2 output data.
    wire [`DATA_BUS_LEN-1:0] ALU_VAR1_IN;       // First operand for ALU operations.
    wire [`DATA_BUS_LEN-1:0] ALU_VAR2_IN;       // Second operand for ALU operations.

    // Control signals and decoded outputs
    wire [2:0] OPCODE;                          // Operation code for the ALU.
    wire REG1_WR;                               // Write enable signal for Register 1.
    wire REG2_WR;                               // Write enable signal for Register 2.
    wire RAM_WR;                                // Write enable signal for RAM.
    wire [2:0] MUX_ALU_IN_LEFT;                 // Selector signal for ALU left input multiplexer.
    wire [2:0] MUX_ALU_IN_RIGHT;                // Selector signal for ALU right input multiplexer.
    wire [15:0] DATA;                           // Data extracted from instructions.

    // Instruction decoder module
    INSTRUCTION_DECODER INSTRUCTION_DECODER_INSTANCE(
        .INSTRUCTION(FLASH_INSTR_IN),          // Pass instruction from FLASH memory to decoder.
        .ALU_OPERATION(OPCODE),                // Extract ALU operation code.
        .REG1_WR(REG1_WR),                     // Extract write enable signal for Register 1.
        .REG2_WR(REG2_WR),                     // Extract write enable signal for Register 2.
        .RAM_WR(RAM_WR),                       // Extract write enable signal for RAM.
        .MUX_ALU_IN_LEFT(MUX_ALU_IN_LEFT),     // Extract selector for ALU left input multiplexer.
        .MUX_ALU_IN_RIGHT(MUX_ALU_IN_RIGHT),   // Extract selector for ALU right input multiplexer.
        .DATA(DATA)                            // Extract immediate data from instruction.
    );

    // Register Modules: capture the combinational ALU output in the same cycle.
    // REG1/REG2 act as accumulators: ALU_OUT loops back into them, and their
    // outputs feed the MUXes, so the registers themselves break any loop.
    REGISTER REG1(.INPUT(ALU_OUT), .OUTPUT(REG1_OUT), .WR(REG1_WR), .CLK(CLK), .RST(RST)); // Register 1 (accumulator).
    REGISTER REG2(.INPUT(ALU_OUT), .OUTPUT(REG2_OUT), .WR(REG2_WR), .CLK(CLK), .RST(RST)); // Register 2 (accumulator).

    // Multiplexers for ALU input selection
    MUX MUX_REG1_IN(.IN0(REG1_OUT), .IN1(REG2_OUT), .IN2(REG1_OUT), .IN3({16'b0, DATA}), .IN4(RAM_DATA_OUT), .SEL(MUX_ALU_IN_LEFT), .OUT(ALU_VAR1_IN)); // ALU left input multiplexer.
    MUX MUX_REG2_IN(.IN0(REG1_OUT), .IN1(REG2_OUT), .IN2(REG1_OUT), .IN3({16'b0, DATA}), .IN4(RAM_DATA_OUT), .SEL(MUX_ALU_IN_RIGHT), .OUT(ALU_VAR2_IN)); // ALU right input multiplexer.

    // ALU non-zero flag for conditional branching (1 when ALU result != 0)
    wire ALU_NZ = |ALU_OUT;

    // Program Counter (PC) for instruction flow
    reg [`DATA_BUS_LEN-1:0] PC; // Holds the address of the current instruction.

    // Program Counter update logic
    always @(negedge CLK or posedge RST) begin
        if (RST == 1) begin
            PC <= 0; // Reset PC to 0 on system reset.
        end else begin
            if ({FLASH_INSTR_IN[31:16]} == `SYS_R1_EQ_CONSTANT && ALU_NZ == 1'b0) // Conditional branch if ALU result is zero.
                PC <= PC + 2;
            else if (FLASH_INSTR_IN[31:16] == `SYS_LD_PC_FROM_INSTR) // Load PC directly from instruction.
                PC <= DATA;
            else
                PC <= PC + 1; // Increment PC to fetch the next instruction.
        end
    end

    assign FLASH_ADDR_OUT = PC; // Connect PC to FLASH address output.

    // RAM interface: use the immediate DATA field as the RAM address,
    // write the current ALU output, and forward the decoded write enable.
    assign RAM_ADDR    = DATA;
    assign RAM_DATA_IN = ALU_OUT;
    assign RAM_WR_OUT  = RAM_WR;

    // ALU module for performing arithmetic and logical operations
    ALU ALU_INSTANCE(.ALU_OPERATION(OPCODE), .VAR1(ALU_VAR1_IN), .VAR2(ALU_VAR2_IN), .ALU_OUT(ALU_OUT));

endmodule
