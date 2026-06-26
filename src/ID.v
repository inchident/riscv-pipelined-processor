module ID(
	input clk,
	input [31:0] instr,wd_reg, pc, br_a, br_b,
	input we_regin,
	input [4:0] rd_in,
	output [31:0] rd1, rd2, immi, pc_branch, jalr_target, 
	output we_regout, mem_write, alu_src, taken,
	output [1:0] reg_writesrc, pc_src,
	output [3:0] ALUcontrol,
	output [4:0] rd_out, rs1, rs2

);
	wire zero;
	wire [1:0] ALUop;
	assign rd_out = instr[11:7];
	assign rs1 = instr[19:15];
	assign rs2 = instr[24:20];
	assign taken = (pc_src == 2'b00) ? 0:1;
	
	register_file REG_INST(.clk(clk), .we(we_regin), .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(rd_in), .wd(wd_reg), .rd1(rd1), .rd2(rd2));
	immidiate_generator IG(.instr(instr), .immi(immi));
	main_control MC(.opcode(instr[6:0]), .funct3(instr[14:12]), .zero_alu(zero), .we_reg(we_regout), .alu_src(alu_src),
	.reg_writesrc(reg_writesrc), .PC_src(pc_src), .mem_write(mem_write), .alu_op(ALUop));
	branch_comp BC(.a(br_a), .b(br_b), .zero(zero), .func3(instr[14:12]));
	alu_control AC(.alu_op(ALUop), .funct7_5(instr[30]), .funct3(instr[14:12]), .ALUcontrol(ALUcontrol));
	adder branch_adder(.a(pc), .b(immi), .sum(pc_branch));
	adder jalr(.a(br_a), .b(immi), .sum(jalr_target));

endmodule

	