module register_file(input clk,
							input we,  //write enable
							input [4:0] rs1, rs2,rd, //source reg addr and destination reg addr
							input [31:0] wd,
							output [31:0] rd1, rd2);   //read data
	
	reg [31:0] x[0:31];
integer i;

initial begin
    for(i=0;i<32;i=i+1)
        x[i] = 32'b0;
end
	
	
	assign rd1 = (rs1 == 5'b0)              ? 32'b0 :
	             (we && rd == rs1 && rd != 0) ? wd    :
	                                            x[rs1];

	assign rd2 = (rs2 == 5'b0)              ? 32'b0 :
	             (we && rd == rs2 && rd != 0) ? wd    :
	                                            x[rs2];
	always @(posedge clk) begin
		if(we && rd != 5'd0) x[rd] <= wd;
	end
endmodule
			