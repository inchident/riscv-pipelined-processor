module MEM_WB(
	input clk, reset,
	
	input [31:0] read_datain, alu_outin, pc_plus4in,
	input [1:0] reg_srcin,
	input we_regin,
	input [4:0] rdin,
	output reg [31:0] read_dataout, alu_outout, pc_plus4out,
	output reg [1:0] reg_srcout,
	output reg we_regout,
	output reg [4:0] rdout
);

	always @(posedge clk or posedge reset) begin
		if(reset) begin
			read_dataout <= 0;
			alu_outout <= 0;
			pc_plus4out <= 0;
			reg_srcout <= 0;
			we_regout <= 0;
			rdout <= 0;
		end
		else begin
			read_dataout <= read_datain;
			alu_outout <= alu_outin;
			pc_plus4out <= pc_plus4in;
			reg_srcout <= reg_srcin;
			we_regout <= we_regin;
			rdout <= rdin;
		end
	end
endmodule
