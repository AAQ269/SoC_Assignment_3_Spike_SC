#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SPIKE=/opt/spike
SYSTEMC=/usr/local/systemc

cd "$ROOT/workload/ptr_chase"

g++ -O3 \
    -DARRAY_ELEMS=16384 \
    -DCACHE_LINE=64 \
    arraygen.c \
    -o arraygen

./arraygen

awk 'NF {for(i=0; i<100; i++)print}' \
    loop_template.h > loop.h

riscv64-unknown-elf-gcc \
    -std=gnu11 \
    -march=rv64gc \
    -mabi=lp64d \
    -O0 \
    -DARRAY_ELEMS=16384 \
    -DCACHE_LINE=64 \
    -DITERS=200 \
    ptr_chase.c \
    -o ptr_chase.elf

cd "$ROOT/simulator"

g++ -std=c++11 -O2 -fPIC \
    -I"$SPIKE/build" \
    -I"$SPIKE" \
    -I"$SPIKE/fesvr" \
    -I"$SPIKE/riscv" \
    -I"$SPIKE/disasm" \
    -I"$SPIKE/customext" \
    -I"$SPIKE/fdt" \
    -I"$SPIKE/softfloat" \
    -I"$SPIKE/spike_main" \
    -I"$SPIKE/spike_dasm" \
    -c spike_entry.cpp \
    -o spike_entry.o

g++ -std=c++17 -O2 \
    systemc_spike.cpp spike_entry.o \
    -I"$SYSTEMC/include" \
    -L"$SYSTEMC/lib" \
    -L"$SPIKE/build" \
    -Wl,-rpath,"$SYSTEMC/lib" \
    -Wl,--export-dynamic \
    -lspike_main \
    -lriscv \
    -ldisasm \
    -l:libsoftfloat.a \
    -lfesvr \
    -lfdt \
    -lsystemc \
    -pthread \
    -lboost_regex \
    -lboost_system \
    -ldl \
    -o systemc_spike
