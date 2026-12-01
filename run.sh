#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

cd "$ROOT/workload/ptr_chase"

"$ROOT/simulator/systemc_spike" \
    --dc=64:8:64 \
    /usr/local/riscv64-unknown-elf/bin/pk \
    ./ptr_chase.elf

cd "$ROOT/analysis"

python3 analyze_misses.py

python3 plot_histogram.py
