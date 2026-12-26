#!/usr/bin/env python3
"""Re-checks every row of validation-results.csv against an independent Python model."""
import csv
import pathlib
import sys


def model(a, b, op):
    signed = lambda v: v - 256 if v > 127 else v
    carry = overflow = 0
    if op == 0:
        result = (a + b) & 0xFF
        carry = int(a + b > 0xFF)
        overflow = int(not -128 <= signed(a) + signed(b) <= 127)
    elif op == 1:
        result = (a - b) & 0xFF
        carry = int(a < b)
        overflow = int(not -128 <= signed(a) - signed(b) <= 127)
    else:
        result = {2: a & b, 3: a | b, 4: a ^ b,
                  5: (a << (b & 7)) & 0xFF, 6: a >> (b & 7),
                  7: int(a == b), 8: int(a > b), 9: int(a < b)}.get(op, 0)
    return result, int(result == 0), carry, overflow


path = pathlib.Path(__file__).with_name("validation-results.csv")
rows = mismatches = 0
with path.open() as handle:
    for row in csv.DictReader(handle):
        rows += 1
        expected = model(int(row["a"], 16), int(row["b"], 16), int(row["op"]))
        actual = (int(row["result"], 16), int(row["zero"]), int(row["carry"]), int(row["overflow"]))
        if actual != expected:
            mismatches += 1
            print("MISMATCH", row, "expected", expected)
print(f"PYTHON MODEL: {rows} rows checked, {mismatches} mismatches")
sys.exit(1 if mismatches or not rows else 0)
