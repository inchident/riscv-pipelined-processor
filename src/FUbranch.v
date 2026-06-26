module FUbranch(
    input [4:0] rs1_id,
    input [4:0] rs2_id,

    input [4:0] rd_ex,
    input [4:0] rd_mem,

    input we_reg_ex,
    input we_reg_mem,

    output reg [1:0] ctrl1_branch,
    output reg [1:0] ctrl2_branch
);

always @(*) begin

    ctrl1_branch = 2'b00;
    ctrl2_branch = 2'b00;

    // rs1
    if(we_reg_ex && (rd_ex != 0) && (rs1_id == rd_ex))
        ctrl1_branch = 2'b01;
    else if(we_reg_mem && (rd_mem != 0) && (rs1_id == rd_mem))
        ctrl1_branch = 2'b10;

    // rs2
    if(we_reg_ex && (rd_ex != 0) && (rs2_id == rd_ex))
        ctrl2_branch = 2'b01;
    else if(we_reg_mem && (rd_mem != 0) && (rs2_id == rd_mem))
        ctrl2_branch = 2'b10;

end

endmodule
