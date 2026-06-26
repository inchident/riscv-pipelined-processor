module IF_ID(
    input clk,
    input reset,
	 input stall,
	 input taken,

    input [31:0] pcin,
    input [31:0] pc_plus4in,
    input [31:0] instrin,
	 input flush,

    output reg [31:0] pcout,
    output reg [31:0] pc_plus4out,
    output reg [31:0] instrout
);

always @(posedge clk or posedge reset) begin
    if(reset) begin
        pcout       <= 32'b0;
        pc_plus4out <= 32'b0;
        instrout    <= 32'b0;
    end
	 else if(flush) begin
        pcout       <= 32'b0;
        pc_plus4out <= 32'b0;
        instrout    <= 32'b0;
    end
// FIXED IF_ID.v:
	else if(taken) begin
    pcout       <= pcin;           // pass through the new PC (already correct from IF)
    pc_plus4out <= pc_plus4in;
    instrout    <= 32'h00000013;   // NOP bubble — flush the wrong fetch
	end
    else if(!stall) begin
        pcout       <= pcin;
        pc_plus4out <= pc_plus4in;
        instrout    <= instrin;
    end
end

endmodule