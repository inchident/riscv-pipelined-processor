module alu_control(
    input      [1:0] alu_op,
    input      [2:0] funct3,
    input            funct7_5, // instr[30]
    output reg [3:0] ALUcontrol
);

    always @(*) begin
        case(alu_op)
            2'b00: ALUcontrol = 4'b0000; // Force Add (for lw, sw, jalr)
            2'b01: begin  // branches
					case(funct3)
						3'b000: ALUcontrol = 4'b0001; // beq  → subtract, check zero
						3'b001: ALUcontrol = 4'b0001; // bne  → subtract, check zero
						3'b100: ALUcontrol = 4'b0101; // blt  → slt,      check zero
						3'b101: ALUcontrol = 4'b0101; // bge  → slt,      check zero
						default: ALUcontrol = 4'b0001;
					endcase
				end
            default: begin               // R-Type (10) or I-Type (11)
                case(funct3)
                    3'b000: begin
                        if (alu_op == 2'b10 && funct7_5) ALUcontrol = 4'b0001; // Sub
                        else ALUcontrol = 4'b0000;                             // Add
                    end
                    3'b001: ALUcontrol = 4'b0110; // sll
                    3'b010: ALUcontrol = 4'b0101; // slt
                    3'b011: ALUcontrol = 4'b1000; // sltu
                    3'b100: ALUcontrol = 4'b0100; // xor
                    3'b101: begin
                        if (funct7_5) ALUcontrol = 4'b1001; // sra
                        else ALUcontrol = 4'b0111;          // srl
                    end
                    3'b110: ALUcontrol = 4'b0011; // or
                    3'b111: ALUcontrol = 4'b0010; // and
                endcase
            end
        endcase
    end
endmodule