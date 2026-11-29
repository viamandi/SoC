/**
* Configurable Multiplexers for Data Routing and Signal Selection in the System
*
* SEL: A 3-bit selector signal that determines which input (IN0 to IN4) is routed to the output.
    000: Selects IN0.
    001: Selects IN1.
    010: Selects IN2.
    011: Selects IN3.
    100: Selects IN4.
IN0..IN4: These are the possible data inputs to the multiplexer. Depending on the value of
           SEL, one of these signals will be assigned to OUT.
OUT: The data output of the multiplexer. Its value is determined by the selected input.
*/
module MUX (IN0, IN1, IN2, IN3, IN4, SEL, OUT);
    input  wire [`DATA_BUS_LEN-1:0] IN0;
    input  wire [`DATA_BUS_LEN-1:0] IN1;
    input  wire [`DATA_BUS_LEN-1:0] IN2;
    input  wire [`DATA_BUS_LEN-1:0] IN3;
    input  wire [`DATA_BUS_LEN-1:0] IN4;
    input  wire [2:0]  SEL;
    output reg  [`DATA_BUS_LEN-1:0] OUT;

always @(*) begin
    case (SEL)
        3'b000: OUT = IN0;
        3'b001: OUT = IN1;
        3'b010: OUT = IN2;
        3'b011: OUT = IN3;
        3'b100: OUT = IN4;
        default: OUT = `DATA_BUS_LEN'b0; // fallback de siguranță
    endcase
end

endmodule
