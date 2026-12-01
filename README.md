# COE661 _Assignment 3_Abrar

## Spike and SystemC Integration
We integrates the Spike RISC-V instruction set simulator (ISS) with SystemC to measure the time intervals between consecutive data cache misses using an adapted MESS pointer-chasing benchmark.

## Environment
- Ubuntu 24.04
- Spike v1.1.0
- SystemC 2.3.3
- RISC-V Proxy Kernel v1.0.0
- RISC-V GNU Cross-Compiler
- Newlib
- Python 3, NumPy, and Matplotlib

## Implementation
-The Spike entry point is modified to allow the simulator to be called from a SystemC module.
-SystemC generates a 1 GHz clock. Spike is synchronized with the positive clock edges using a callback that schedules one instruction step per clock event.
-A second callback is added to the Spike cache simulator to record the simulation timestamp, memory address, and access type whenever a cache miss occurs.
-The MESS pointer-chasing workload is adapted for execution using the RISC-V Proxy Kernel.

## Simulation Configuration
Clock frequency = 1 GHz
Clock period = 1 ns
Cache type = Data cache
Cache capacity = 32 KiB
Cache sets = 64
Associativity = 8
Cache line size = 64 bytes
Workload array size = 1 MiB
Array elements = 16384
Loads per iteration = 100
Iterations = 200

## Build and Execution
Build the Docker image: "docker build -t soc-assignment3:final"

Start the container: "docker run -it -v "$PWD:/assignment" soc-assignment3:final bash"

Build the workload and simulator (inside the container): "bash build.sh"

Run the simulation and generate the histogram: "bash run.sh"

## Code Modifications
- spike_entry.cpp: Converted Spike's main function into a callable function.
- sim.cc: Added SystemC clock synchronization and single-instruction stepping.
- cachesim.cc: Added a callback to record cache misses.
- ptr_chase.c: Adapted the MESS workload for the RISC-V bare-metal toolchain, replaced dynamic memory allocation with static aligned memory allocation, removed hardware performance counter dependencies, and corrected inline assembly constraints.
- arraygen.c: Resolved the C++ namespace conflict.
- loop_template.h: Updated assembly operand references.
The modifications to sim.cc and cachesim.cc are provided in spike-systemc.patch.

## Added Files
- systemc_spike.cpp: Integrates Spike with SystemC and records cache miss timestamps.
- analyze_misses.py: Calculates inter-cache-miss intervals and statistical results.
- plot_histogram.py: Generates the inter-cache-miss time histogram.
- build.sh: Compiles the workload and integrated simulator.
- run.sh: Executes the simulation and generates the results.

## Output Files
- workload/ptr_chase/cache_misses.csv
- analysis/inter_miss_times.csv
- analysis/inter_cache_miss_histogram_final.png
- analysis/inter_cache_miss_histogram_final.pdf

## Results
Scheduled instruction steps = 9973960 
Simulation time (ns) = 9973959 
Read misses = 22142 
Write misses = 34832
Total cache misses = 56974 
Cache miss rate = 1.902% 
Inter-miss intervals = 56973
Minimum interval (ns) = 1 
Maximum interval (ns) = 23136
Mean interval (ns) = 175.06
Median interval (ns) = 24
Standard deviation (ns) = 363.21

The inter-cache-miss time is calculated as the difference between the timestamps of consecutive cache misses.
The histogram displays intervals between 0 and 1000 ns, covering 99.55% of the recorded intervals.

## Modeling Scope
The simulation uses instruction-step timing rather than a cycle-accurate processor and memory timing model. Cache misses are recorded throughout the simulation, including initialization and benchmark execution. The workload uses the pointer-chasing component of MESS, rather than the complete MESS benchmark suite.

## Source References
Spike:
https://github.com/riscv-software-src/riscv-isa-sim

SystemC:
https://github.com/accellera-official/systemc

RISC-V Proxy Kernel:
https://github.com/riscv-software-src/riscv-pk

MESS Benchmark:
https://github.com/bsc-mem/Mess-benchmark

MESS source commit:
bdf1beb8f7619e7bdff5b5a58f2dc78a6bd1830a 



