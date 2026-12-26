// Self-checking testbench for alu8 (WIDTH = 8). Expected values use integer arithmetic.
`timescale 1ns/1ps
module tb_alu8;
    logic [7:0] a, b;
    logic [3:0] op;
    logic [7:0] result;
    logic       zero, carry, overflow;

    // No parameter override, so the same testbench also runs on the synthesized netlist.
    alu8 dut (.a(a), .b(b), .op(op), .result(result),
              .zero(zero), .carry(carry), .overflow(overflow));

    /* verilator lint_off UNUSEDSIGNAL */
    integer total = 0, failed = 0, fd;
    integer i, j, k;
    integer unsigned rnd, rnd_op;
    logic [7:0] corner [0:7];

    task check(input logic [7:0] in_a, input logic [7:0] in_b, input logic [3:0] in_op);
        integer ua, ub, sa, sb, er;
        logic ec, eo, ez;
        begin
            a = in_a; b = in_b; op = in_op;
            #10;
            ua = {24'd0, in_a};
            ub = {24'd0, in_b};
            sa = (ua > 127) ? ua - 256 : ua;
            sb = (ub > 127) ? ub - 256 : ub;
            er = 0; ec = 1'b0; eo = 1'b0;
            case (in_op)
                4'd0: begin er = (ua + ub) % 256; ec = (ua + ub) > 255;
                            eo = (sa + sb > 127) || (sa + sb < -128); end
                4'd1: begin er = (ua - ub + 256) % 256; ec = ua < ub;
                            eo = (sa - sb > 127) || (sa - sb < -128); end
                4'd2: er = ua & ub;
                4'd3: er = ua | ub;
                4'd4: er = ua ^ ub;
                4'd5: er = (ua << (ub % 8)) % 256;
                4'd6: er = ua >> (ub % 8);
                4'd7: er = (ua == ub) ? 1 : 0;
                4'd8: er = (ua >  ub) ? 1 : 0;
                4'd9: er = (ua <  ub) ? 1 : 0;
                default: er = 0;
            endcase
            ez = (er == 0);
            total = total + 1;
            if ({24'd0, result} !== er || zero !== ez || carry !== ec || overflow !== eo) begin
                failed = failed + 1;
                $display("FAIL op=%0d a=%02h b=%02h got=%02h z=%b c=%b v=%b exp=%02h z=%b c=%b v=%b",
                         in_op, in_a, in_b, result, zero, carry, overflow, er[7:0], ez, ec, eo);
            end
            $fwrite(fd, "%02h,%02h,%0d,%02h,%b,%b,%b\n",
                    in_a, in_b, in_op, result, zero, carry, overflow);
        end
    endtask

    initial begin
        $dumpfile("verification/waveform.vcd");
        $dumpvars(0, tb_alu8);
        fd = $fopen("verification/validation-results.csv", "w");
        $fwrite(fd, "a,b,op,result,zero,carry,overflow\n");

        corner[0] = 8'h00; corner[1] = 8'hFF; corner[2] = 8'h01; corner[3] = 8'h7F;
        corner[4] = 8'h80; corner[5] = 8'h55; corner[6] = 8'hAA; corner[7] = 8'h0F;

        // Directed: every operation on every corner pair.
        for (k = 0; k < 10; k = k + 1)
            for (i = 0; i < 8; i = i + 1)
                for (j = 0; j < 8; j = j + 1)
                    check(corner[i[2:0]], corner[j[2:0]], k[3:0]);

        // Every shift amount in both directions.
        for (i = 0; i < 8; i = i + 1) begin
            check(8'hB5, i[7:0], 4'd5);
            check(8'hB5, i[7:0], 4'd6);
        end

        // Unused opcodes must give zero.
        for (k = 10; k < 16; k = k + 1)
            check(8'hA5, 8'h3C, k[3:0]);

        // Random vectors.
        for (i = 0; i < 1000; i = i + 1) begin
            rnd    = $urandom;
            rnd_op = $urandom % 10;
            check(rnd[7:0], rnd[15:8], rnd_op[3:0]);
        end

        $fclose(fd);
        $display("TOTAL=%0d PASSED=%0d FAILED=%0d", total, total - failed, failed);
        if (failed != 0) $fatal(1, "ALU TEST FAILED");
        $display("ALU TEST PASSED");
        $finish;
    end
endmodule
