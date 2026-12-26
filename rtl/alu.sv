// Parameterized combinational ALU: 10 operations, one WIDTH parameter.
// Opcode map (OP[3:0]):
//   0000 ADD   0001 SUB   0010 AND   0011 OR    0100 XOR
//   0101 LSHIFT 0110 RSHIFT 0111 EQUAL 1000 GREATER 1001 LESS
// Shift amount n is B[$clog2(WIDTH)-1:0]. Comparison results are a single bit in R[0].
module alu #(
    parameter int WIDTH = 8
) (
    input  logic [WIDTH-1:0] A,
    input  logic [WIDTH-1:0] B,
    input  logic [3:0]       OP,
    output logic [WIDTH-1:0] R
);
    localparam int SHW = (WIDTH > 1) ? $clog2(WIDTH) : 1;

    localparam logic [3:0] OP_ADD = 4'b0000, OP_SUB = 4'b0001, OP_AND = 4'b0010, OP_OR = 4'b0011, OP_XOR = 4'b0100,
                           OP_LSHIFT = 4'b0101, OP_RSHIFT = 4'b0110, OP_EQUAL = 4'b0111, OP_GREATER = 4'b1000, OP_LESS = 4'b1001;

    // Functional units (all evaluated in parallel)
    logic [WIDTH-1:0] arith_add, arith_sub;
    logic [WIDTH-1:0] logic_and, logic_or, logic_xor;
    logic [WIDTH-1:0] shift_l, shift_r;
    logic             cmp_eq, cmp_gt, cmp_lt;
    logic [SHW-1:0]   n;

    assign n         = B[SHW-1:0];
    assign arith_add = A + B;
    assign arith_sub = A - B;
    assign logic_and = A & B;
    assign logic_or  = A | B;
    assign logic_xor = A ^ B;
    assign shift_l   = A << n;
    assign shift_r   = A >> n;
    assign cmp_eq    = (A == B);
    assign cmp_gt    = (A > B);
    assign cmp_lt    = (A < B);

    // Result selection
    always_comb begin
        case (OP)
            OP_ADD:     R = arith_add;
            OP_SUB:     R = arith_sub;
            OP_AND:     R = logic_and;
            OP_OR:      R = logic_or;
            OP_XOR:     R = logic_xor;
            OP_LSHIFT:  R = shift_l;
            OP_RSHIFT:  R = shift_r;
            OP_EQUAL:   R = {{(WIDTH-1){1'b0}}, cmp_eq};
            OP_GREATER: R = {{(WIDTH-1){1'b0}}, cmp_gt};
            OP_LESS:    R = {{(WIDTH-1){1'b0}}, cmp_lt};
            default:    R = '0;
        endcase
    end
endmodule
