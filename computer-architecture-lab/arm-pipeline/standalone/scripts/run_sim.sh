#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results
iverilog -g2005 -Wall -s TB_ARM -o results/TB_ARM.vvp rtl/*.v tb/TB_ARM.v
vvp results/TB_ARM.vvp | tee results/simulation.log
