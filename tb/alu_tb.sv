// Self-checking testbench for alu. Every result is compared with an independent reference model.
// Prints one "RESULT <group> PASS|FAIL checks=N errors=M" line per test group.
`timescale 1ns/1ps
module alu_tb;
    localparam int W = 8;
    logic [W-1:0] A, B, R;
    logic [3:0]   OP;
    logic [15:0]  A16, B16, R16;
    logic [3:0]   OP16;

    alu #(.WIDTH(8))  dut   (.A(A),     .B(B),     .OP(OP),   .R(R));
    alu #(.WIDTH(16)) dut16 (.A(A16),   .B(B16),   .OP(OP16), .R(R16));

    int checks, errors;
    bit quick;
    int g_checks, g_errors;

    // Reference model, written independently of the RTL (integer arithmetic, no shared code)
    function automatic int unsigned ref_alu(input int unsigned a, input int unsigned b, input int op, input int width);
        int unsigned mask, r, sh;
        mask = (width == 32) ? 32'hFFFF_FFFF : ((32'd1 << width) - 1);
        sh   = b % width;
        case (op)
            0: r = (a + b) & mask;
            1: r = (a - b) & mask;
            2: r = a & b;
            3: r = a | b;
            4: r = a ^ b;
            5: r = (a << sh) & mask;
            6: r = (a >> sh);
            7: r = (a == b) ? 1 : 0;
            8: r = (a >  b) ? 1 : 0;
            9: r = (a <  b) ? 1 : 0;
            default: r = 0;
        endcase
        return r;
    endfunction

    task automatic check8(input string what);
        int unsigned exp;
        #1;
        exp = ref_alu(A, B, OP, 8);
        checks++; g_checks++;
        if (R !== exp[7:0]) begin
            errors++; g_errors++;
            $display("MISMATCH %s A=%0d B=%0d OP=%0d R=%0d expected=%0d", what, A, B, OP, R, exp[7:0]);
        end
    endtask

    task automatic check16(input string what);
        int unsigned exp;
        #1;
        exp = ref_alu(A16, B16, OP16, 16);
        checks++; g_checks++;
        if (R16 !== exp[15:0]) begin
            errors++; g_errors++;
            $display("MISMATCH %s A=%0d B=%0d OP=%0d R=%0d expected=%0d", what, A16, B16, OP16, R16, exp[15:0]);
        end
    endtask

    task automatic apply(input logic [7:0] a, input logic [7:0] b, input logic [3:0] op, input string what);
        A = a; B = b; OP = op; check8(what);
    endtask

    task automatic begin_group(); g_checks = 0; g_errors = 0; endtask
    task automatic end_group(input string name);
        $display("RESULT %s %s checks=%0d errors=%0d", name, (g_errors == 0) ? "PASS" : "FAIL", g_checks, g_errors);
    endtask

    // Expect a literal value (taken from the README worked example, not from the model)
    task automatic expect8(input logic [7:0] a, input logic [7:0] b, input logic [3:0] op, input logic [7:0] want, input string what);
        A = a; B = b; OP = op; #1;
        checks++; g_checks++;
        if (R !== want) begin errors++; g_errors++; $display("MISMATCH %s: R=%0d expected %0d", what, R, want); end
    endtask

    initial begin
        quick = $test$plusargs("quick");
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/waves.vcd");
            $dumpvars(0, alu_tb.A, alu_tb.B, alu_tb.OP, alu_tb.R);
        end
        checks = 0; errors = 0;
        A = 0; B = 0; OP = 0; A16 = 0; B16 = 0; OP16 = 0;
        #5;

        // 1. Worked example from the README: A = 25, B = 10
        begin_group();
        expect8(25, 10, 4'd0, 35, "ADD");  expect8(25, 10, 4'd1, 15, "SUB");
        expect8(25, 10, 4'd2, 8,  "AND");  expect8(25, 10, 4'd3, 27, "OR");
        expect8(25, 10, 4'd4, 19, "XOR");  expect8(25, 10, 4'd7, 0,  "EQUAL");
        expect8(25, 10, 4'd8, 1,  "GREATER"); expect8(25, 10, 4'd9, 0, "LESS");
        end_group("worked_example");

        // 2. Arithmetic unit
        begin_group();
        expect8(25, 10, 4'd0, 35, "add normal");   expect8(255, 1, 4'd0, 0, "add wrap");
        expect8(25, 10, 4'd1, 15, "sub normal");   expect8(10, 25, 4'd1, 241, "sub wrap");
        expect8(0, 0, 4'd0, 0, "add zero");        expect8(255, 255, 4'd0, 254, "add max");
        end_group("arithmetic");

        // 3. Logic unit: mixed patterns, all zeros, all ones
        begin_group();
        expect8(25, 10, 4'd2, 8, "and"); expect8(25, 10, 4'd3, 27, "or"); expect8(25, 10, 4'd4, 19, "xor");
        expect8(0, 255, 4'd2, 0, "and 0/ff"); expect8(0, 255, 4'd3, 255, "or 0/ff"); expect8(0, 255, 4'd4, 255, "xor 0/ff");
        expect8(255, 255, 4'd2, 255, "and ff/ff"); expect8(255, 255, 4'd4, 0, "xor ff/ff");
        end_group("logic");

        // 4. Shift unit: zero fill, shift amount B[2:0]
        begin_group();
        expect8(8'b1000_0001, 1, 4'd5, 8'b0000_0010, "lshift 1"); expect8(8'b1000_0001, 1, 4'd6, 8'b0100_0000, "rshift 1");
        expect8(8'hFF, 0, 4'd5, 8'hFF, "lshift 0");  expect8(8'hFF, 0, 4'd6, 8'hFF, "rshift 0");
        expect8(8'hFF, 7, 4'd5, 8'h80, "lshift 7");  expect8(8'hFF, 7, 4'd6, 8'h01, "rshift 7");
        expect8(8'h01, 3, 4'd5, 8'h08, "lshift 3");  expect8(8'h80, 3, 4'd6, 8'h10, "rshift 3");
        end_group("shift");

        // 5. Comparison unit
        begin_group();
        expect8(7, 7, 4'd7, 1, "eq true");  expect8(7, 8, 4'd7, 0, "eq false");
        expect8(25, 10, 4'd8, 1, "gt true"); expect8(10, 25, 4'd8, 0, "gt false");
        expect8(10, 25, 4'd9, 1, "lt true"); expect8(25, 10, 4'd9, 0, "lt false");
        expect8(0, 255, 4'd9, 1, "lt boundary"); expect8(255, 0, 4'd8, 1, "gt boundary"); expect8(0, 0, 4'd7, 1, "eq zero");
        end_group("comparison");

        // 6. Undefined opcodes drive zero
        begin_group();
        for (int op = 10; op < 16; op++) begin apply(8'hA5, 8'h5A, op[3:0], "undefined op"); expect8(8'hA5, 8'h5A, op[3:0], 0, "undefined op value"); end
        end_group("undefined_opcodes");

        // 7. Exhaustive sweep of the 8-bit ALU: all A, all B, all 10 operations (a short version runs for the waveform capture: +quick)
        begin_group();
        for (int op = 0; op < (quick ? 1 : 10); op++)
            for (int a = 0; a < (quick ? 16 : 256); a++)
                for (int b = 0; b < (quick ? 16 : 256); b++)
                    apply(a[7:0], b[7:0], op[3:0], "exhaustive");
        end_group("exhaustive_8bit");

        // 8. WIDTH = 16 instance with random operands (parameterization check)
        begin_group();
        for (int i = 0; i < (quick ? 20 : 20000); i++) begin
            A16 = $urandom; B16 = $urandom; OP16 = $urandom_range(0, 9); check16("w16 random");
        end
        A16 = 16'hFFFF; B16 = 16'h0001; OP16 = 0; check16("w16 wrap");
        A16 = 16'h0000; B16 = 16'h0001; OP16 = 1; check16("w16 underflow");
        A16 = 16'h8001; B16 = 16'd15;   OP16 = 5; check16("w16 lshift 15");
        A16 = 16'h8001; B16 = 16'd15;   OP16 = 6; check16("w16 rshift 15");
        end_group("width16_random");

        $display("RESULT total %s checks=%0d errors=%0d", (errors == 0) ? "PASS" : "FAIL", checks, errors);
        $finish;
    end
endmodule
