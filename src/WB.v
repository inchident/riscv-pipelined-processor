module WB(
	input [31:0] read_data, alu_out, pc_plus4, 
	input [1:0] reg_src,
	output [31:0] out
);

	mux4 #(32) REG_MUX(.b(read_data), .a(alu_out), .c(pc_plus4), .d(32'b0), .sel(reg_src), .out(out));
endmodule
