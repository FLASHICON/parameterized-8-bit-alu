# Specification

Combinational ALU with a parameterized data width (default 8 bits). It has no clock and no reset.

## Interface

| Port | Direction | Width | Purpose |
|---|---|---|---|
| `a` | input | WIDTH | First operand |
| `b` | input | WIDTH | Second operand; low bits give the shift amount |
| `op` | input | 4 | Operation select |
| `result` | output | WIDTH | Operation result |
| `zero` | output | 1 | High when `result` is zero |
| `carry` | output | 1 | Carry out for ADD, borrow for SUB, otherwise 0 |
| `overflow` | output | 1 | Signed overflow for ADD and SUB, otherwise 0 |

## Operations

| op | Name | Result |
|---|---|---|
| 0 | ADD | a + b |
| 1 | SUB | a - b |
| 2 | AND | a & b |
| 3 | OR | a \| b |
| 4 | XOR | a ^ b |
| 5 | SHL | a shifted left by the low clog2(WIDTH) bits of b |
| 6 | SHR | a shifted right by the low clog2(WIDTH) bits of b, zero filled |
| 7 | EQUAL | 1 if a equals b |
| 8 | GREATER | 1 if a > b, unsigned |
| 9 | LESS | 1 if a < b, unsigned |
| 10-15 | unused | 0 |

## Limits

- The testbench and Python model cover WIDTH = 8 only.
- WIDTH must be at least 2.
