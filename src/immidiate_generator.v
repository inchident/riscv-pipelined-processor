module immidiate_generator(input [31:0] instr,
									output reg [31:0] immi);
									

	
	always @(*) begin
		case(instr[6:0]) 
		
			7'b0000011, 7'b0010011, 7'b1100111 :      // I-typee
				immi = {{20{instr[31]}}, instr[31:20]};
			
			7'b0100011 :                              // S-tupe
				immi = {{20{instr[31]}}, instr[31:25], instr[11:7]}; 
		
			7'b1100011 :                              // B-type
				immi = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
			
			7'b0010111, 7'b0110111 :                  // U-type
				immi = {instr[31:12], 12'b0};
			
			7'b1101111 :                              // J-type
				immi = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
				
			default :
				immi = 32'b0;
		endcase
	end
endmodule
	
		