#!/usr/bin/env python3
"""Fails if README still has unfilled slots, missing images, or does not match project.json."""
import json, re, sys, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
pj = json.load(open(root/'project.json')); bad = 0
for md in root.rglob('*.md'):
    if '_FOR_CLAUDE' in md.parts: continue
    t = md.read_text(encoding='utf-8')
    for m in re.finditer(r'\{\{FILL[^}]*\}\}', t):
        print(f'UNFILLED  {md.relative_to(root)}: {m.group(0)[:70]}'); bad += 1
    for m in re.finditer(r'(?:src="|\]\()([^)"#:]+\.(?:png|jpg|jpeg|svg|gif))', t):
        if not (md.parent/m.group(1)).exists(): print(f'MISSING   {md.relative_to(root)}: {m.group(1)}'); bad += 1
rd = (root/'README.md').read_text(encoding='utf-8')
for key in ('website','repo','github','linkedin'):
    if pj[key] not in rd: print(f'MISMATCH  README lacks {key}: {pj[key]}'); bad += 1
if 'dhruvalmistry2007' in rd or 'dhruvalmistry18' in rd: print('OLD USERNAME in README'); bad += 1
print('README CHECK OK' if not bad else f'{bad} problem(s)'); sys.exit(1 if bad else 0)
