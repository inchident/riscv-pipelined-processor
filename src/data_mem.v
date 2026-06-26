module data_mem(input clk,
					 
					 input we,
					 input [31:0] write_data,
					 input [31:0] addr,
					 output [31:0] read_data);

	reg [31:0] ram [0:255];
	// In data_mem:
	integer i;
	initial begin
		for (i = 0; i < 256; i = i + 1)
        ram[i] = 32'b0;
	end
	assign read_data = ram[addr[31:2]];
	
	always @(posedge clk) begin
		if(we == 1) ram[addr[31:2]] <= write_data;
	end
endmodule
	
	