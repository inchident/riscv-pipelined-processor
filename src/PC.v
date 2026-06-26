module PC(
    input clk,
    input reset, 
	 input stall,
    input [31:0] nxt_pc,
    output reg [31:0] pc
);
    
    always @(posedge clk or posedge reset) begin
        if (reset) pc <= 32'b0;
        else if(!stall)       pc <= nxt_pc;
		  else pc <= pc;
    end

endmodule