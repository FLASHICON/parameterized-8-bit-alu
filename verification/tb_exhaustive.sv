`timescale 1ns/1ps
// Exhaustive check of alu8 against an independent reference model.
// WIDTH <= 8: every (a, b, op) combination, ops 0..15 (undefined opcodes included).
// WIDTH > 8: RANDOM random vectors per opcode, plus corner values.
// Checks result, zero, carry and overflow on every vector.
module tb_exhaustive #(parameter int WIDTH = 8, parameter int RANDOM = 200000);
    logic [WIDTH-1:0] a, b; logic [3:0] op;
    logic [WIDTH-1:0] result; logic zero, carry, overflow;
    alu8 #(.WIDTH(WIDTH)) dut (.a, .b, .op, .result, .zero, .carry, .overflow);

    longint unsigned checks = 0, errors = 0;
    logic [WIDTH-1:0] er; logic ec, eo;
    logic [WIDTH:0] sm, df; logic signed [WIDTH+1:0] sa, sb, ss;

    task automatic check(input logic [WIDTH-1:0] av, bv, input logic [3:0] o);
        int sh;
        a = av; b = bv; op = o; #1;
        sm = {1'b0, av} + {1'b0, bv}; df = {1'b0, av} - {1'b0, bv};
        sa = $signed({av[WIDTH-1], av}); sb = $signed({bv[WIDTH-1], bv});
        sh = bv % WIDTH; er = '0; ec = 0; eo = 0;
        case (o)
            0: begin er = sm[WIDTH-1:0]; ec = sm[WIDTH]; ss = sa + sb; eo = (ss > (2**(WIDTH-1)-1)) || (ss < -(2**(WIDTH-1))); end
            1: begin er = df[WIDTH-1:0]; ec = df[WIDTH]; ss = sa - sb; eo = (ss > (2**(WIDTH-1)-1)) || (ss < -(2**(WIDTH-1))); end
            2: er = av & bv;
            3: er = av | bv;
            4: er = av ^ bv;
            5: er = av << sh;
            6: er = av >> sh;
            7: er = WIDTH'(av == bv);
            8: er = WIDTH'(av > bv);
            9: er = WIDTH'(av < bv);
            default: er = '0;
        endcase
        checks++;
        if (result !== er || carry !== ec || overflow !== eo || zero !== (er == '0)) begin
            errors++;
            if (errors <= 5) $display("MISMATCH op=%0d a=%0d b=%0d result=%0d exp=%0d carry=%b/%b ovf=%b/%b", o, av, bv, result, er, carry, ec, overflow, eo);
        end
    endtask

    initial begin
        if (WIDTH <= 8) begin
            for (int o = 0; o < 16; o++)
                for (int x = 0; x < 2**WIDTH; x++)
                    for (int y = 0; y < 2**WIDTH; y++) check(WIDTH'(x), WIDTH'(y), 4'(o));
        end else begin
            for (int o = 0; o < 16; o++) begin
                check('0, '0, 4'(o)); check('1, '1, 4'(o)); check('0, '1, 4'(o)); check('1, '0, 4'(o));
                check({1'b1, {(WIDTH-1){1'b0}}}, {1'b1, {(WIDTH-1){1'b0}}}, 4'(o));
                check({1'b0, {(WIDTH-1){1'b1}}}, WIDTH'(1), 4'(o));
                for (int i = 0; i < RANDOM; i++) check(WIDTH'($urandom), WIDTH'($urandom), 4'(o));
            end
        end
        $display("EXHAUSTIVE WIDTH=%0d CHECKS=%0d ERRORS=%0d", WIDTH, checks, errors);
        if (errors == 0) $display("EXHAUSTIVE TEST PASSED"); else $display("EXHAUSTIVE TEST FAILED");
        $finish;
    end
endmodule
