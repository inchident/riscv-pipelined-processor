module EX(
	input [31:0] rd1, rd2, immi, wd_ex_mem, wd_mem_wb,
	input [3:0] ALUcontrol,

	input [1:0] ctrl1, ctrl2,
	output zero,
	
	output [31:0] alu_out
);

	wire [31:0] b, a;
	alu ALU(.a(a), .b(b), .alu_control(ALUcontrol), .zero(zero), .alu_out(alu_out));
	mux4 #(32) alu_mux2(.a(rd2), .d(immi), .b(wd_ex_mem), .c(wd_mem_wb), .sel(ctrl2), .out(b));
	mux4 #(32) alu_mux1(.a(rd1), .b(wd_ex_mem), .c(wd_mem_wb), .sel(ctrl1), .out(a), .d(32'b0));
endmodule
