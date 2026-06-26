module branch_comp(
	input [31:0] a, b,
	input [2:0] func3,
	output reg zero
);
	
	
 
// FIXED branch_comp.v:
always @(*) begin
    case(func3)
        3'b000: zero = (a == b);                    // BEQ: equal
        3'b001: zero = (a != b);                    // BNE: not equal
        3'b100: zero = ($signed(a) < $signed(b));   // BLT: less than
        3'b101: zero = ($signed(a) >= $signed(b));  // BGE: greater or equal
        default: zero = 0;
    endcase
end



endmodule