`timescale 1ns/1ps
module tb_hazard;

    reg clk, reset;
    always #5 clk = ~clk;

    risc DUT (
        .clk  (clk),
        .reset(reset)
    );


    wire [31:0] pc   = DUT.pc_if;
    wire [31:0] x14  = DUT.ID_STAGE.REG_INST.x[14];
    wire [31:0] x15  = DUT.ID_STAGE.REG_INST.x[15];
    wire [31:0] x16  = DUT.ID_STAGE.REG_INST.x[16];
    wire [31:0] x30  = DUT.ID_STAGE.REG_INST.x[30];
    wire [31:0] x31  = DUT.ID_STAGE.REG_INST.x[31];

    function [200:0] tname;
        input [31:0] addr;
        case (addr)
            32'h0020: tname = "T1  EX forwarding 1-cycle (ADD->ADD)         ";
            32'h0034: tname = "T2  EX forwarding (ADDI->SUB)                ";
            32'h004c: tname = "T3  MEM forwarding 2-cycle                   ";
            32'h0064: tname = "T4  Double MEM forwarding (rs1 AND rs2)      ";
            32'h007c: tname = "T5  Load-use stall (lw->add immediately)     ";
            32'h00a0: tname = "T6  Load-use then store (lw->sw)             ";
            32'h00bc: tname = "T7  Branch NOT taken (next instr must run)   ";
            32'h00dc: tname = "T8  Branch TAKEN flush (next instr killed)   ";
            32'h00ec: tname = "T9  EX forward into branch comparator        ";
            32'h0100: tname = "T10 MEM forward into branch comparator       ";
            32'h0118: tname = "T11 Load-to-branch WB forwarding             ";
            32'h0138: tname = "T12 JAL flush (instr after JAL killed)       ";
            32'h015c: tname = "T13 JALR flush (instr after JALR killed)     ";
            32'h0178: tname = "T14 4-deep EX forwarding chain               ";
            32'h0198: tname = "T15 BNE taken flush                          ";
            32'h01b8: tname = "T16 BLT taken flush                          ";
            default:  tname = "???  unknown                                 ";
        endcase
    endfunction

    reg [31:0] last_fail_pc;
    reg        fail_valid;

    initial begin
        fail_valid   = 0;
        last_fail_pc = 0;
    end

    always @(posedge clk) begin
        if (!reset) begin
            case (pc)
                32'h0020, 32'h0034, 32'h004c, 32'h0064,
                32'h007c, 32'h00a0, 32'h00bc, 32'h00dc,
                32'h00ec, 32'h0100, 32'h0118, 32'h0138,
                32'h015c, 32'h0178, 32'h0198, 32'h01b8: begin
                    last_fail_pc <= pc;
                    fail_valid   <= 1;
                end
            endcase
        end
    end

    initial begin
        clk   = 0;
        reset = 1;
        #20;
        reset = 0;

        #150000;
        $display("");
        $display("========================================");
        $display("  TIMEOUT — processor stalled");
        $display("  Last PC: 0x%08h", pc);
        $display("========================================");
        $finish;
    end

    always @(posedge clk) begin
        if (!reset) begin

            if (x31 == 32'd1) begin
                $display("");
                $display("========================================");
                $display("  ALL HAZARD TESTS PASSED");
                $display("  EX/MEM forwarding, load-use stall,");
                $display("  load-to-branch, branch/JAL/JALR flush");
                $display("  all verified correctly.");
                $display("========================================");
                $finish;
            end

            if (x31 == 32'd2) begin
                $display("");
                $display("========================================");
                $display("  HAZARD TEST FAILED");
                if (fail_valid)
                    $display("  Failed test : %s", tname(last_fail_pc));
                $display("  Fail-jal PC : 0x%08h", last_fail_pc);
                $display("  x14 (res A) : %0d (0x%08h)", x14, x14);
                $display("  x15 (res B) : %0d (0x%08h)", x15, x15);
                $display("  x30 (expect): %0d (0x%08h)", x30, x30);
                $display("========================================");
                $display("");
                $display("  What each failure means:");
                $display("  T1/T2  -> EX forwarding unit broken");
                $display("  T3/T4  -> MEM forwarding unit broken");
                $display("  T5     -> Load-use stall not inserted");
                $display("  T6     -> Load-use stall + store fwd broken");
                $display("  T7     -> Branch not-taken wrongly flushes");
                $display("  T8     -> Branch taken does not flush fetch");
                $display("  T9     -> FUbranch missing EX forward");
                $display("  T10    -> FUbranch missing MEM forward");
                $display("  T11    -> FUbranch missing WB forward (load)");
                $display("  T12    -> JAL does not flush next fetch");
                $display("  T13    -> JALR does not flush next fetch");
                $display("  T14    -> Back-to-back EX fwd chain broken");
                $display("  T15    -> BNE taken does not flush fetch");
                $display("  T16    -> BLT taken does not flush fetch");
                $finish;
            end

        end
    end

    initial begin
        $dumpfile("hazard_wave.vcd");
        $dumpvars(0, tb_hazard);
    end

    initial $display("  Time        PC          x14       x15       x30       x31");
    always @(posedge clk) begin
        if (!reset && ($time % 2000 == 0))
            $display("  %t  0x%08h  %8d  %8d  %8d  %0d",
                     $time, pc, x14, x15, x30, x31);
    end

endmodule
