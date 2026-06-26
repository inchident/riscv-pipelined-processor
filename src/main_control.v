module main_control(
    input  [6:0] opcode,
    input  [2:0] funct3,
    input        zero_alu,

    output reg       we_reg,
    output reg       alu_src,
    output reg [1:0] reg_writesrc,
    output reg [1:0] PC_src,
    output reg       mem_write,
    output reg [1:0] alu_op
);

always @(*) begin
    we_reg       = 1'b0;
    alu_src      = 1'b0;
    reg_writesrc = 2'b00;
    PC_src       = 2'b00;
    mem_write    = 1'b0;
    alu_op       = 2'b00;

    
    case(opcode)
        7'b0110011: begin // R-Type
            we_reg = 1'b1; 
            alu_op = 2'b10;
        end
        7'b0010011: begin // I-Type
            we_reg  = 1'b1; 
            alu_src = 1'b1; 
            alu_op  = 2'b11; 
        end
        7'b0000011: begin // Load (lw)
            we_reg       = 1'b1; 
            alu_src      = 1'b1; 
            reg_writesrc = 2'b01; 
            alu_op       = 2'b00; 
        end
        7'b0100011: begin // Store (sw)
            alu_src   = 1'b1; 
            mem_write = 1'b1; 
            alu_op    = 2'b00; 
        end
        7'b1100011: begin // Branch
            alu_op = 2'b01;
            // DIRECT CONNECTION: If Zero is 1, instantly set PC_src
            if (zero_alu == 1'b1) PC_src = 2'b01; 
        end
        7'b1101111: begin // JAL
            we_reg       = 1'b1; 
            reg_writesrc = 2'b10; 
            PC_src       = 2'b01;
        end
        7'b1100111: begin // JALR
            we_reg       = 1'b1; 
            alu_src      = 1'b1; 
            reg_writesrc = 2'b10; 
            alu_op       = 2'b00; 
            PC_src       = 2'b10;
        end
    endcase
end
endmodule