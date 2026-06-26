`timescale 1ns/1ps
module tb_instr;

    // ── Clock & reset ──────────────────────────────────────────
    reg clk;
    reg reset;

    always #5 clk = ~clk;   // 10 ns period = 100 MHz

    risc DUT (
        .clk   (clk),
        .reset (reset)
    );


    wire [31:0] pc    = DUT.pc_if;
    wire [31:0] x31   = DUT.ID_STAGE.REG_INST.x[31];
    wire [31:0] x14   = DUT.ID_STAGE.REG_INST.x[14];
    wire [31:0] x30   = DUT.ID_STAGE.REG_INST.x[30];

    localparam PC_PASS = 32'h0000_01dc;
    localparam PC_FAIL = 32'h0000_01e4;
    localparam PC_HALT = 32'h0000_01e0;  // jal x0,0 after PASS

    function [127:0] fail_name;
        input [31:0] addr;
        case (addr)
            32'h001c: fail_name = "ADD         ";
            32'h002c: fail_name = "SUB         ";
            32'h003c: fail_name = "AND         ";
            32'h004c: fail_name = "OR          ";
            32'h005c: fail_name = "XOR         ";
            32'h0070: fail_name = "SLL         ";
            32'h0080: fail_name = "SRL         ";
            32'h0094: fail_name = "SRA         ";
            32'h00a4: fail_name = "SLT         ";
            32'h00b4: fail_name = "SLTU        ";
            32'h00c4: fail_name = "ADDI        ";
            32'h00d4: fail_name = "ANDI        ";
            32'h00e4: fail_name = "ORI         ";
            32'h00f4: fail_name = "XORI        ";
            32'h0104: fail_name = "SLLI        ";
            32'h0114: fail_name = "SRLI        ";
            32'h0124: fail_name = "SRAI        ";
            32'h0134: fail_name = "SLTI        ";
            32'h0144: fail_name = "SLTIU       ";
            32'h0158: fail_name = "LW/SW       ";
            32'h0164: fail_name = "BEQ taken   ";
            32'h0180: fail_name = "BEQ no-take ";
            32'h018c: fail_name = "BNE         ";
            32'h0198: fail_name = "BLT         ";
            32'h01a4: fail_name = "BGE         ";
            32'h01b8: fail_name = "JAL link    ";
            32'h01d8: fail_name = "JALR link   ";
            default:  fail_name = "???         ";
        endcase
    endfunction

    reg [31:0] last_fail_pc;
    reg        fail_pc_valid;

    initial begin
        clk   = 0;
        reset = 1;
        #20;
        reset = 0;

        #200000;
        $display("");
        $display("========================================");
        $display(" TIMEOUT: processor stalled/looped");
        $display(" Last PC seen: 0x%08h", pc);
        $display("========================================");
        $finish;
    end

    always @(posedge clk) begin
        if (!reset) begin
            case (pc)
                32'h001c, 32'h002c, 32'h003c, 32'h004c, 32'h005c,
                32'h0070, 32'h0080, 32'h0094, 32'h00a4, 32'h00b4,
                32'h00c4, 32'h00d4, 32'h00e4, 32'h00f4, 32'h0104,
                32'h0114, 32'h0124, 32'h0134, 32'h0144, 32'h0158,
                32'h0164, 32'h0180, 32'h018c, 32'h0198, 32'h01a4,
                32'h01b8, 32'h01d8: begin
                    last_fail_pc  <= pc;
                    fail_pc_valid <= 1;
                end
            endcase

            // PASS: x31 written to 1
            if (x31 == 32'h0000_0001) begin
                $display("");
                $display("========================================");
                $display("  ALL TESTS PASSED");
                $display("  add sub and or xor sll srl sra slt sltu");
                $display("  addi andi ori xori slli srli srai slti sltiu");
                $display("  lw sw  beq bne blt bge  jal jalr");
                $display("========================================");
                $finish;
            end

            // FAIL: x31 written to 2
            if (x31 == 32'h0000_0002) begin
                $display("");
                $display("========================================");
                $display("  FAILED");
                if (fail_pc_valid)
                    $display("  Failing test : %s", fail_name(last_fail_pc));
                $display("  PC at failure: 0x%08h", pc);
                $display("  x14 (result) : %0d (0x%08h)", x14, x14);
                $display("  x30 (expect) : %0d (0x%08h)", x30, x30);
                $display("========================================");
                $finish;
            end
        end
    end

    initial begin
        $display("-----------------------------------------------------------");
        $display(" Time        PC          x14(res)  x30(exp)  x31(flag)");
        $display("-----------------------------------------------------------");
    end
    always @(posedge clk) begin
        if (!reset && ($time % 10000 == 0))
            $display(" %t  0x%08h  %10d  %10d  %d",
                     $time, pc, x14, x30, x31);
    end

endmodule
