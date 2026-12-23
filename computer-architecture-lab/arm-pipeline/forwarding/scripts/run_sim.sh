#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode="${1:-1}"
case "$mode" in 0|1) ;; *) echo 'Usage: bash scripts/run_sim.sh 0|1' >&2; exit 1 ;; esac
mkdir -p results
iverilog -g2005 -Wall -s TB_ARM -P "TB_ARM.FORWARDING_DEFAULT=$mode" -o "results/TB_ARM_$mode.vvp" rtl/*.v tb/TB_ARM.v
vvp "results/TB_ARM_$mode.vvp" | tee "results/simulation_$mode.log"
