module ID_EX(
    input clk,
    input reset,
	 input flush,

    input alu_src,

    input [31:0] pc_plus4in,
    input [31:0] rd1in,
    input [31:0] rd2in,
    input [31:0] immiin,
	 
	 input [4:0] rs1in, rs2in,

    input [1:0] reg_srcin,

    input we_memin,
    input we_regin,

    input [3:0] ALUcontrolin,

    input [4:0] rdin,

    output reg alu_srcout,

    output reg [31:0] pc_plus4out,
    output reg [31:0] rd1out,
    output reg [31:0] rd2out,
    output reg [31:0] immiout,
	 
	 output reg [4:0] rs1out, rs2out,

    output reg [1:0] reg_srcout,

    output reg we_memout,
    output reg we_regout,

    output reg [3:0] ALUcontrolout,

    output reg [4:0] rdout
);

always @(posedge clk or posedge reset) begin
    if(reset) begin
        alu_srcout    <= 1'b0;

        pc_plus4out   <= 32'b0;
        rd1out        <= 32'b0;
        rd2out        <= 32'b0;
        immiout       <= 32'b0;
		  
		  rs1out <= 5'b0;
		  rs2out <= 5'b0;

        reg_srcout    <= 2'b0;

        we_memout     <= 1'b0;
        we_regout     <= 1'b0;

        ALUcontrolout <= 4'b0;

        rdout         <= 5'b0;
    end
	 else if(flush) begin
        alu_srcout    <= 1'b0;

        pc_plus4out   <= 32'b0;
        rd1out        <= 32'b0;
        rd2out        <= 32'b0;
        immiout       <= 32'b0;
		  
		  rs1out <= 5'b0;
		  rs2out <= 5'b0;

        reg_srcout    <= 2'b0;

        we_memout     <= 1'b0;
        we_regout     <= 1'b0;

        ALUcontrolout <= 4'b0;

        rdout         <= 5'b0;
    end
    else begin
        alu_srcout    <= alu_src;

        pc_plus4out   <= pc_plus4in;
        rd1out        <= rd1in;
        rd2out        <= rd2in;
        immiout       <= immiin;
		  
		  rs1out <= rs1in;
		  rs2out <= rs2in;

        reg_srcout    <= reg_srcin;

        we_memout     <= we_memin;
        we_regout     <= we_regin;

        ALUcontrolout <= ALUcontrolin;

        rdout         <= rdin;
    end
end

endmodule