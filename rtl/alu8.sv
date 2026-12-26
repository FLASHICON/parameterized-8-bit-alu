`timescale 1ns/1ps
// Parameterized combinational ALU: ten operations with zero, carry and overflow flags.
module alu8 #(
    parameter WIDTH = 8
) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic [3:0]       op,
    output logic [WIDTH-1:0] result,
    output logic             zero,
    output logic             carry,     // ADD: carry out, SUB: borrow
    output logic             overflow   // signed overflow, ADD and SUB only
);
    localparam SHW = $clog2(WIDTH);

    localparam [3:0] OP_ADD = 4'd0, OP_SUB = 4'd1, OP_AND = 4'd2, OP_OR = 4'd3,
                     OP_XOR = 4'd4, OP_SHL = 4'd5, OP_SHR = 4'd6, OP_EQ = 4'd7,
                     OP_GT  = 4'd8, OP_LT  = 4'd9;

    // One extra bit holds the carry or borrow.
    wire [WIDTH:0]   sum   = {1'b0, a} + {1'b0, b};
    wire [WIDTH:0]   diff  = {1'b0, a} - {1'b0, b};

    wire [WIDTH-1:0] sum_value  = sum[WIDTH-1:0];
    wire [WIDTH-1:0] diff_value = diff[WIDTH-1:0];
    wire             sum_carry  = sum[WIDTH];
    wire             diff_borrow = diff[WIDTH];
    wire [SHW-1:0]   shamt = b[SHW-1:0];

    wire a_sign    = a[WIDTH-1];
    wire b_sign    = b[WIDTH-1];
    wire sum_sign  = sum[WIDTH-1];
    wire diff_sign = diff[WIDTH-1];

    wire add_overflow = (a_sign == b_sign) && (sum_sign != a_sign);
    wire sub_overflow = (a_sign != b_sign) && (diff_sign != a_sign);

    always_comb begin
        // Defaults cover unused opcodes and prevent latches.
        result   = {WIDTH{1'b0}};
        carry    = 1'b0;
        overflow = 1'b0;
        case (op)
            OP_ADD: begin result = sum_value;  carry = sum_carry;   overflow = add_overflow; end
            OP_SUB: begin result = diff_value; carry = diff_borrow; overflow = sub_overflow; end
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_SHL: result = a << shamt;
            OP_SHR: result = a >> shamt;
            OP_EQ:  result = {{(WIDTH-1){1'b0}}, a == b};
            OP_GT:  result = {{(WIDTH-1){1'b0}}, a > b};   // unsigned
            OP_LT:  result = {{(WIDTH-1){1'b0}}, a < b};   // unsigned
            default: result = {WIDTH{1'b0}};
        endcase
    end

    assign zero = (result == {WIDTH{1'b0}});
endmodule
