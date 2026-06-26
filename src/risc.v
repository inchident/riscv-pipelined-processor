module risc(
    input clk,
    input reset
);

//======================
// IF wires
//======================

wire [31:0] pc_if;
wire [31:0] pc_plus4_if;
wire [31:0] instr_if;

wire [31:0] pc_branch_id;
wire [31:0] jalr_target_id;
wire [1:0]  pc_src_id;

//======================
// IF/ID wires
//======================

wire [31:0] pc_id;
wire [31:0] pc_plus4_id;
wire [31:0] instr_id;

//======================
// Hazard wires
//======================

wire stall_pc;
wire stall_ifid;
wire flush_idex;

//======================
// ID wires
//======================

wire [31:0] rd1_id;
wire [31:0] rd2_id;
wire [31:0] immi_id;

wire we_reg_id;
wire we_mem_id;
wire alu_src_id;

wire [1:0] reg_src_id;
wire [3:0] ALUcontrol_id;

wire [4:0] rd_id;

//======================
// ID/EX wires
//======================

wire [31:0] pc_plus4_ex;
wire [31:0] rd1_ex;
wire [31:0] rd2_ex;
wire [31:0] immi_ex;

wire alu_src_ex;

wire [1:0] reg_src_ex;
wire [3:0] ALUcontrol_ex;

wire we_mem_ex;
wire we_reg_ex;

wire [4:0] rd_ex;

//======================
// EX wires
//======================

wire [31:0] alu_out_ex;
wire zero_ex;

//======================
// EX/MEM wires
//======================

wire [31:0] pc_plus4_mem;
wire [31:0] alu_out_mem;
wire [31:0] rd2_mem;

wire [1:0] reg_src_mem;

wire we_mem_mem;
wire we_reg_mem;

wire [4:0] rd_mem;

//======================
// MEM wires
//======================

wire [31:0] read_data_mem;

//======================
// MEM/WB wires
//======================

wire [31:0] read_data_wb;
wire [31:0] alu_out_wb;
wire [31:0] pc_plus4_wb;

wire [1:0] reg_src_wb;

wire we_reg_wb;

wire [4:0] rd_wb;

//======================
// WB wires
//======================

wire [31:0] wd_reg;

//======================
// IF
//======================

wire [4:0] rs1_ex, rs2_ex, rs1_id, rs2_id;
wire [1:0] ctrl1, ctrl2, ctrl3;
wire [31:0] wd_wmem;
wire taken;

wire [31:0] br_a;
wire [31:0] br_b;
wire flush_branch;


IF IF_STAGE(
    .clk(clk),
    .reset(reset),
    .stall(stall_pc),
    .pc_branch(pc_branch_id),
    .jalr_target(jalr_target_id),
    .pc_src(pc_src_id),

    .pc(pc_if),
    .pc_plus4(pc_plus4_if),
    .instr(instr_if)
);

//======================
// IF/ID
//======================

IF_ID IFID(
    .clk(clk),
    .reset(reset),
    .stall(stall_ifid),
	 .flush(flush_branch),

    .pcin(pc_if),
    .pc_plus4in(pc_plus4_if),
    .instrin(instr_if),
	 .taken(taken),

    .pcout(pc_id),
    .pc_plus4out(pc_plus4_id),
    .instrout(instr_id)
);

//======================
// ID
//======================

ID ID_STAGE(
    .clk(clk),

    .instr(instr_id),
    .wd_reg(wd_reg),
    .pc(pc_id),

    .we_regin(we_reg_wb),
    .rd_in(rd_wb),

    .rd1(rd1_id),
    .rd2(rd2_id),
    .immi(immi_id),
	 
	 .rs1(rs1_id),
	 .rs2(rs2_id),
	 .br_a(br_a),
	 .br_b(br_b),

    .pc_branch(pc_branch_id),
    .jalr_target(jalr_target_id),
	
	 .taken(taken),

    .we_regout(we_reg_id),
    .mem_write(we_mem_id),
    .alu_src(alu_src_id),

    .reg_writesrc(reg_src_id),
    .pc_src(pc_src_id),

    .ALUcontrol(ALUcontrol_id),

    .rd_out(rd_id)
);

wire [1:0] ctrl1_branch, ctrl2_branch;

FUbranch FUB(
    .rs1_id(rs1_id),
    .rs2_id(rs2_id),
    .rd_ex(rd_ex),
    .rd_mem(rd_mem),
    .we_reg_ex(we_reg_ex),
    .we_reg_mem(we_reg_mem),
    .ctrl1_branch(ctrl1_branch),
    .ctrl2_branch(ctrl2_branch)
);

// 1. Update BRMUX1
mux4 #(32) BRMUX1(
    .a(rd1_id),
    .b(alu_out_ex),
    // THE FIX: Choose between Memory Data and ALU Data
    .c((reg_src_mem == 2'b01) ? read_data_mem : alu_out_mem), 
    .d(32'b0),
    .sel(ctrl1_branch),
    .out(br_a)
);

// 2. Update BRMUX2
mux4 #(32) BRMUX2(
    .a(rd2_id),
    .b(alu_out_ex),
    .c((reg_src_mem == 2'b01) ? read_data_mem : alu_out_mem), 
    .d(32'b0),
    .sel(ctrl2_branch),
    .out(br_b)
);
//======================
// ID/EX
//======================

ID_EX IDEX(
    .clk(clk),
    .reset(reset),
    .flush(flush_idex),

    .alu_src(alu_src_id),

    .pc_plus4in(pc_plus4_id),

    .rd1in(rd1_id),
    .rd2in(rd2_id),
    .immiin(immi_id),
	 
	 .rs1in(rs1_id),
	 .rs2in(rs2_id),

    .reg_srcin(reg_src_id),

    .we_memin(we_mem_id),
    .we_regin(we_reg_id),

    .ALUcontrolin(ALUcontrol_id),

    .rdin(rd_id),

    .alu_srcout(alu_src_ex),

    .pc_plus4out(pc_plus4_ex),

    .rd1out(rd1_ex),
    .rd2out(rd2_ex),
    .immiout(immi_ex),
	 
	 .rs1out(rs1_ex), 
	 .rs2out(rs2_ex),

    .reg_srcout(reg_src_ex),

    .we_memout(we_mem_ex),
    .we_regout(we_reg_ex),

    .ALUcontrolout(ALUcontrol_ex),

    .rdout(rd_ex)
);

//======================
// EX
//======================

EX EX_STAGE(
    .rd1(rd1_ex),
    .rd2(rd2_ex),
    .immi(immi_ex),

    .wd_ex_mem(alu_out_mem),
    .wd_mem_wb(wd_reg),

    .ctrl1(ctrl1),
    .ctrl2(ctrl2),

    .ALUcontrol(ALUcontrol_ex),
    

    .zero(zero_ex),
    .alu_out(alu_out_ex)
);
FUex instant(
	 .rs1(rs1_ex),
	 .rs2(rs2_ex),
	 .rd_ex_mem(rd_mem),
	 .rd_mem_wb(rd_wb),
	 .we_reg_ex_mem(we_reg_mem),
	 .we_reg_mem_wb(we_reg_wb),
	 .alu_src(alu_src_ex),
	 .ctrl1(ctrl1),
	 .ctrl2(ctrl2),
	 .ctrl3(ctrl3)
);
	 
// FIXED
mux4 #(32) memwmux(
    .a(rd2_ex),      // 00: no hazard, use regfile rs2 value
    .b(alu_out_mem), // 01: forward from EX/MEM (e.g. ADD result now in MEM stage)
    .c(wd_reg),      // 10: forward from MEM/WB (WB mux output)
    .d(32'b0),
    .sel(ctrl3),
    .out(wd_wmem)
);
	 
//======================
// EX/MEM
//======================

EX_MEM EXMEM(
    .clk(clk),
    .reset(reset),

    .pc_plus4in(pc_plus4_ex),
    .alu_outin(alu_out_ex),
    .rd2in(wd_wmem),

    .reg_srcin(reg_src_ex),

    .we_memin(we_mem_ex),
    .we_regin(we_reg_ex),

    .rdin(rd_ex),

    .pc_plus4out(pc_plus4_mem),
    .alu_outout(alu_out_mem),
    .rd2out(rd2_mem),

    .reg_srcout(reg_src_mem),

    .we_memout(we_mem_mem),
    .we_regout(we_reg_mem),

    .rdout(rd_mem)
);

//======================
// MEM
//======================

MEM MEM_STAGE(
    .addr(alu_out_mem),
    .wd_mem(rd2_mem),

    .clk(clk),
    .we_mem(we_mem_mem),

    .read_data(read_data_mem)
);

//======================
// MEM/WB
//======================

MEM_WB MEMWB(
    .clk(clk),
    .reset(reset),

    .read_datain(read_data_mem),
    .alu_outin(alu_out_mem),
    .pc_plus4in(pc_plus4_mem),

    .reg_srcin(reg_src_mem),

    .we_regin(we_reg_mem),
    .rdin(rd_mem),

    .read_dataout(read_data_wb),
    .alu_outout(alu_out_wb),
    .pc_plus4out(pc_plus4_wb),

    .reg_srcout(reg_src_wb),

    .we_regout(we_reg_wb),
    .rdout(rd_wb)
);

//======================
// WB
//======================

WB WB_STAGE(
    .read_data(read_data_wb),
    .alu_out(alu_out_wb),
    .pc_plus4(pc_plus4_wb),

    .reg_src(reg_src_wb),

    .out(wd_reg)
);

//======================
// Hazard Detection Unit
//======================

hazard_unit HZ(
    // rs1/rs2 of the instruction currently in IF
    // (the one that would next enter ID and read the regfile)
    .rs1_id(instr_id[19:15]),
    .rs2_id(instr_id[24:20]),
	 .opcode(instr_id[6:0]),
	 .flush_if_id(flush_branch),

    // load currently sitting in ID (about to enter ID/EX)
    .rd_ex(rd_ex),
	 .rd_mem(rd_mem),
    .reg_writesrc_ex(reg_src_ex),
	 .reg_writesrc_mem(reg_src_mem),
    .we_reg_ex(we_reg_ex),
	 .we_reg_mem(we_reg_mem),

    .stall_pc(stall_pc),
    .stall_ifid(stall_ifid),
    .flush_idex(flush_idex)
);

endmodule