module mux2 #(parameter width = 8) (input [width - 1 : 0] a, b,
												input sel,
												output reg [width - 1:0] out);
	
	always @(*) begin
		case(sel)
			1'b0 :
				out = a;
			1'b1 :
				out = b;
		endcase
	end
endmodule
