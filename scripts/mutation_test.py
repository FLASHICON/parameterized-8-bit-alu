#!/usr/bin/env python3
"""Mutation test: inject one RTL bug at a time into alu8.sv and check that the
exhaustive regression (WIDTH=4) fails. A surviving mutant would mean a hole in the tests.
Run from the repo root:  python3 scripts/mutation_test.py
"""
import json, os, shutil, subprocess, sys, tempfile
SRC = open("rtl/alu8.sv").read()
MUTANTS = [
    ("sum_carry output tied to 0",           "carry = sum_carry;",           "carry = 1'b0;"),
    ("SUB borrow inverted",                  "carry = diff_borrow;",         "carry = ~diff_borrow;"),
    ("ADD overflow ignores sign of sum",     "(sum_sign != a_sign)",         "(sum_sign == a_sign)"),
    ("SUB overflow uses wrong sign test",    "(a_sign != b_sign) && (diff_sign != a_sign)", "(a_sign == b_sign) && (diff_sign != a_sign)"),
    ("SUB operands swapped",                 "{1'b0, a} - {1'b0, b}",        "{1'b0, b} - {1'b0, a}"),
    ("XOR replaced by OR",                   "OP_XOR: result = a ^ b;",      "OP_XOR: result = a | b;"),
    ("AND replaced by NAND",                 "OP_AND: result = a & b;",      "OP_AND: result = ~(a & b);"),
    ("shift left amount uses wrong bits",    "OP_SHL: result = a << shamt;", "OP_SHL: result = a << b[0];"),
    ("shift right becomes arithmetic",       "OP_SHR: result = a >> shamt;", "OP_SHR: result = $signed(a) >>> shamt;"),
    ("GREATER true for equal operands",      "a > b};",                      "a >= b};"),
    ("LESS true for equal operands",         "a < b};",                      "a <= b};"),
    ("EQUAL compares only low bits",         "a == b};",                     "a[WIDTH-2:0] == b[WIDTH-2:0]};"),
    ("GREATER compares signed",              "a > b};",                      "$signed(a) > $signed(b)};"),
    ("zero flag inverted",                   "assign zero = (result == {WIDTH{1'b0}});", "assign zero = (result != {WIDTH{1'b0}});"),
    ("undefined opcodes return a",           "default: result = {WIDTH{1'b0}};", "default: result = a;"),
    ("OP_OR opcode moved",                   "OP_OR = 4'd3",                 "OP_OR = 4'd11"),
]
def run(rtl_text, work):
    os.makedirs(work, exist_ok=True)
    open(f"{work}/alu8.sv", "w").write(rtl_text)
    obj = f"{work}/obj"
    b = subprocess.run(["verilator", "--binary", "--timing", "-Wno-fatal", "-GWIDTH=4", "-sv", "--top-module", "tb_exhaustive",
                        f"{work}/alu8.sv", "verification/tb_exhaustive.sv", "-Mdir", obj], capture_output=True, text=True)
    if b.returncode: return "build-error"
    r = subprocess.run([f"{obj}/Vtb_exhaustive"], capture_output=True, text=True).stdout
    return "killed" if "FAILED" in r else ("survived" if "PASSED" in r else "no-result")
tmp = tempfile.mkdtemp()
base = run(SRC, f"{tmp}/base")
assert base == "survived", f"unmutated design must pass, got {base}"
res, killed = [], 0
for i, (why, old, new) in enumerate(MUTANTS):
    assert SRC.count(old) >= 1, f"pattern not found: {old}"
    out = run(SRC.replace(old, new, 1), f"{tmp}/m{i}")
    killed += out == "killed"
    res.append({"mutant": why, "result": out}); print(f"{out:9s} {why}")
print(f"MUTATION SCORE {killed}/{len(MUTANTS)}")
json.dump({"killed": killed, "total": len(MUTANTS), "mutants": res}, open("verification/mutation_results.json", "w"), indent=1)
shutil.rmtree(tmp)
sys.exit(0 if killed == len(MUTANTS) else 1)
