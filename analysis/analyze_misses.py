import csv
import statistics
from collections import Counter
from pathlib import Path

path = Path("/assignment/workload/ptr_chase/cache_misses.csv")

with path.open() as f:
    rows = list(csv.DictReader(f))

timestamps = [int(r["time_ns"]) for r in rows]
steps = [int(r["step"]) for r in rows]
ids = [int(r["miss_id"]) for r in rows]

# Validate the simulation log
assert ids == list(range(1, len(rows) + 1))
assert all(t == s - 1 for t, s in zip(timestamps, steps))

# Calculate inter-cache-miss intervals
intervals = [
    timestamps[i] - timestamps[i - 1]
    for i in range(1, len(timestamps))
]

assert all(dt >= 0 for dt in intervals)

counts = Counter(r["type"] for r in rows)

print("=== Cache Miss Analysis ===")
print("Total misses:", len(rows))
print("Read misses:", counts["Read"])
print("Write misses:", counts["Write"])
print("Total intervals:", len(intervals))
print("First miss (ns):", timestamps[0])
print("Last miss (ns):", timestamps[-1])
print("Minimum interval (ns):", min(intervals))
print("Maximum interval (ns):", max(intervals))
print("Mean interval (ns):", statistics.mean(intervals))
print("Median interval (ns):", statistics.median(intervals))
print("Std deviation (ns):", statistics.pstdev(intervals))
print("Zero intervals:", intervals.count(0))

with open("inter_miss_times.csv", "w") as f:
    writer = csv.writer(f)
    writer.writerow(["interval_id", "delta_t_ns"])
    writer.writerows(enumerate(intervals, start=1))

print("Inter-miss intervals saved successfully.")
