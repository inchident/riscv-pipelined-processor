

module hazard_unit(
    input  [4:0] rs1_id,        // instr[19:15] of instruction in ID
    input  [4:0] rs2_id,        // instr[24:20] of instruction in ID
	 input [6:0] opcode,

    input  [4:0] rd_ex,         // rdout from ID_EX  (instr currently in EX)
	 input  [4:0] rd_mem,
    input  [1:0] reg_writesrc_ex, // reg_srcout from ID_EX (2'b01 = LW)
	 input  [1:0] reg_writesrc_mem,
    input        we_reg_ex,    // we_regout from ID_EX
	 input        we_reg_mem,

    output       stall_pc,
    output       stall_ifid,
    output       flush_idex,
	 output       flush_if_id
);

    wire is_load_ex = we_reg_ex && (reg_writesrc_ex == 2'b01);
	 wire is_load_mem = we_reg_mem && (reg_writesrc_mem == 2'b01);
    wire load_use_hazard =
        is_load_ex &&
        (rd_ex != 5'd0) &&
        ((rd_ex == rs1_id) || (rd_ex == rs2_id));
	 wire load_branch_hazard = 
			is_load_mem && (rd_mem != 5'd0) && (opcode == 7'd99) &&
			((rd_mem == rs1_id) || (rd_mem == rs2_id));



	assign stall_pc    = load_use_hazard;
	assign stall_ifid  = load_use_hazard;
	assign flush_idex  = load_use_hazard | load_branch_hazard;
	assign flush_ifid  = load_branch_hazard;   // flush the fetched-after-branch instr

endmodule
