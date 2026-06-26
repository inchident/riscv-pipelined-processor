module alu(
    input  [31:0] a, b,
    input  [3:0]  alu_control,
    output reg [31:0] alu_out,
    output zero
);

    always @(*) begin
        case(alu_control)
            4'b0000 : alu_out = a + b;                              // ADD
            4'b0001 : alu_out = a - b;                              // SUB (let synth handle it)
            4'b0010 : alu_out = a & b;                              // AND
            4'b0011 : alu_out = a | b;                              // OR
            4'b0100 : alu_out = a ^ b;                              // XOR
            4'b0101 : alu_out = ($signed(a) < $signed(b)) ? 1 : 0; // SLT
            4'b0110 : alu_out = a << b[4:0];                        // SLL
            4'b0111 : alu_out = a >> b[4:0];                        // SRL
            4'b1000 : alu_out = (a < b) ? 1 : 0;                   // SLTU
            4'b1001 : alu_out = $signed(a) >>> b[4:0];              // SRA
            default : alu_out = 32'b0;
        endcase
    end

    assign zero = (alu_out == 32'b0);

endmodule