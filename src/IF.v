module IF(
	input clk, reset, stall,
	input [31:0] pc_branch, jalr_target,
	input [1:0] pc_src,
	output [31:0] pc, pc_plus4, instr 
);
	wire [31:0] nxt_pc;
	
	PC pc_reg(.clk(clk), .reset(reset), .pc(pc), .nxt_pc(nxt_pc), .stall(stall));
	instruct_mem IM(.pc(pc), .instr(instr));
	adder pc_adder(.a(32'd4), .b(pc), .sum(pc_plus4));
	mux4 #(32) pc_mux(.a(pc_plus4), .b(pc_branch), .c(jalr_target), .d(32'b0), .sel(pc_src), .out(nxt_pc));

endmodule

	