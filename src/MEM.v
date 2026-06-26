module MEM(
	input [31:0] addr, wd_mem,
	input clk,we_mem,
	output [31:0] read_data
);

	data_mem DM(.clk(clk), .we(we_mem), .write_data(wd_mem), .addr(addr), .read_data(read_data));
endmodule
