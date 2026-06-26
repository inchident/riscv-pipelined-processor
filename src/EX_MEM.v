module EX_MEM(
    input clk,
    input reset,

    input [31:0] pc_plus4in,
    input [31:0] alu_outin,
    input [31:0] rd2in,

    input [1:0] reg_srcin,

    input we_memin,
    input we_regin,

    input [4:0] rdin,

    output reg [31:0] pc_plus4out,
    output reg [31:0] alu_outout,
    output reg [31:0] rd2out,

    output reg [1:0] reg_srcout,

    output reg we_memout,
    output reg we_regout,

    output reg [4:0] rdout
);

always @(posedge clk or posedge reset) begin
    if(reset) begin
        pc_plus4out <= 32'b0;
        alu_outout  <= 32'b0;
        rd2out      <= 32'b0;

        reg_srcout  <= 2'b0;

        we_memout   <= 1'b0;
        we_regout   <= 1'b0;

        rdout       <= 5'b0;
    end
    else begin
        pc_plus4out <= pc_plus4in;
        alu_outout  <= alu_outin;
        rd2out      <= rd2in;

        reg_srcout  <= reg_srcin;

        we_memout   <= we_memin;
        we_regout   <= we_regin;

        rdout       <= rdin;
    end
end

endmodule