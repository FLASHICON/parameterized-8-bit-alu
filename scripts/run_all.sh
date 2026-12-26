#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
bash verification/run_sim.sh
[ -f synthesis/run_synth.sh ] && bash synthesis/run_synth.sh
python3 scripts/check_readme.py
