import csv
import numpy as np
import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt

with open("inter_miss_times.csv") as f:
    intervals = np.array([
        int(row["delta_t_ns"])
        for row in csv.DictReader(f)
    ])

mean = np.mean(intervals)
median = np.median(intervals)
coverage = 100 * np.mean(intervals <= 1000)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 11,
    "axes.spines.top": False,
    "axes.spines.right": False
})

fig, ax = plt.subplots(figsize=(10, 6))

ax.hist(
    intervals,
    bins=np.arange(0, 1010, 10),
    color="#2A9D8F",
    edgecolor="white",
    linewidth=0.4
)

ax.set_xlim(0, 1000)

ax.set_xlabel("Inter-cache-miss time (ns)")
ax.set_ylabel("Frequency")

ax.axvline(
    mean,
    color="#E76F51",
    linestyle="--",
    linewidth=1.5,
    label=f"Mean: {mean:.2f} ns"
)

ax.axvline(
    median,
    color="#457B9D",
    linestyle=":",
    linewidth=1.8,
    label=f"Median: {median:.0f} ns"
)

ax.text(
    0.98, 0.95,
    f"Coverage: {coverage:.2f}%",
    transform=ax.transAxes,
    ha="right",
    va="top",
    fontsize=10
)

ax.grid(axis="y", alpha=0.15)
ax.set_axisbelow(True)

ax.legend(
    loc="upper right",
    bbox_to_anchor=(1, 0.88),
    frameon=False
)

fig.suptitle(
    "Inter-cache-miss Time Distribution",
    fontsize=17,
    fontweight="bold"
)

fig.text(
    0.5, 0.045,
    f"Spike-SystemC | 1 GHz | 32 KiB D-cache | "
    f"{len(intervals):,} intervals",
    ha="center",
    fontsize=10,
    color="#666666"
)

fig.text(
    0.5, 0.015,
    f"Displayed range: 0-1000 ns | "
    f"Maximum observed interval: {intervals.max():,} ns",
    ha="center",
    fontsize=9,
    color="#666666"
)

plt.tight_layout(rect=[0, 0.08, 1, 0.94])

plt.savefig(
    "inter_cache_miss_histogram_final.png",
    dpi=300,
    bbox_inches="tight"
)

plt.savefig(
    "inter_cache_miss_histogram_final.pdf",
    bbox_inches="tight"
)

plt.close()

print("Final histogram generated successfully.")
