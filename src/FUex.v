module FUex(
    input [4:0] rs1,
    input [4:0] rs2,

    input [4:0] rd_ex_mem,
    input [4:0] rd_mem_wb,

    input we_reg_ex_mem,
    input we_reg_mem_wb,

    input alu_src,

    output reg [1:0] ctrl1,
    output reg [1:0] ctrl2,
	 output reg [1:0] ctrl3
);

always @(*) begin
	 ctrl1 = 0;
	 ctrl2 = 0;
	 ctrl3 = 0;
	 
	 if(we_reg_ex_mem &&
		 rd_ex_mem != 0 &&
		 rs2 == rd_ex_mem)
			ctrl3 = 2'b01;
	 else if(we_reg_mem_wb &&
				rd_mem_wb != 0 &&
				rs2 == rd_mem_wb)
					ctrl3 = 2'b10;
	 else ctrl3 = 2'b00;
	 
    // Forward A
    if(we_reg_ex_mem &&
       rd_ex_mem != 0 &&
       rs1 == rd_ex_mem)
        ctrl1 = 2'b01;

    else if(we_reg_mem_wb &&
            rd_mem_wb != 0 &&
            rs1 == rd_mem_wb)
        ctrl1 = 2'b10;

    else
        ctrl1 = 2'b00;

    // Forward B
    if(alu_src)
        ctrl2 = 2'b11;   // immediate

    else if(we_reg_ex_mem &&
            rd_ex_mem != 0 &&
            rs2 == rd_ex_mem)
        ctrl2 = 2'b01;

    else if(we_reg_mem_wb &&
            rd_mem_wb != 0 &&
            rs2 == rd_mem_wb)
        ctrl2 = 2'b10;

    else
        ctrl2 = 2'b00;

end

endmodule