#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
bash verification/run_sim.sh
bash verification/run_exhaustive.sh
[ -f synthesis/run_synth.sh ] && bash synthesis/run_synth.sh
if [ -n "${SKY130_LIB:-}" ]; then bash synthesis/run_sky130.sh; fi
python3 scripts/check_readme.py
