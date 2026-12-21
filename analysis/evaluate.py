#!/usr/bin/env python3
"""
evaluate.py — Compare writing performance with a standard pen vs HOLD-ON.

    python analysis/evaluate.py analysis/data/example_trials.csv
    python analysis/evaluate.py my_trials.csv --out analysis/output

Input: one row per trial, columns as in analysis/data/template_trials.csv.
For each metric, trials are averaged per participant and condition, then a
paired Wilcoxon signed-rank test compares conditions (small samples,
ordinal/non-normal data are typical in assistive-device studies).

Outputs (in --out):
    report.md         summary table with medians, change, p-value, effect size
    paired_plots.png  per-participant paired plots for every metric
"""
from __future__ import annotations

import argparse
import pathlib
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

# metric: (label, higher_is_better)
METRICS = {
    "letters_per_min": ("Writing speed (letters/min)", True),
    "legibility_pct": ("Legibility (% letters readable)", True),
    "grip_force_N": ("Grip force on pen (N)", False),
    "comfort_1to5": ("Comfort (1-5 Likert)", True),
    "fatigue_borg_0to10": ("Fatigue (Borg CR10)", False),
    "pen_drops": ("Pen drops per trial", False),
}
CONDS = ("standard", "holdon")


def paired_table(df: pd.DataFrame, metric: str) -> pd.DataFrame:
    t = df.groupby(["participant_id", "condition"])[metric].mean().unstack("condition")
    missing = [c for c in CONDS if c not in t.columns]
    if missing:
        raise ValueError(f"condition(s) {missing} not found in data")
    return t[list(CONDS)].dropna()


def wilcoxon_with_effect(a: np.ndarray, b: np.ndarray) -> tuple[float, float]:
    """Returns (p, rank-biserial r). r>0 means b > a."""
    d = b - a
    d = d[d != 0]
    if len(d) < 2:
        return float("nan"), 0.0
    p = stats.wilcoxon(d).pvalue
    ranks = stats.rankdata(np.abs(d))
    r = (ranks[d > 0].sum() - ranks[d < 0].sum()) / ranks.sum()
    return float(p), float(r)


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("csv")
    ap.add_argument("--out", default="analysis/output")
    a = ap.parse_args()

    df = pd.read_csv(a.csv)
    if df.empty:
        sys.exit("no rows in input — fill in template_trials.csv first")
    df["condition"] = df["condition"].str.strip().str.lower()
    out = pathlib.Path(a.out)
    out.mkdir(parents=True, exist_ok=True)

    n_part = df["participant_id"].nunique()
    lines = [
        "# HOLD-ON evaluation report",
        "",
        f"Source: `{a.csv}` | participants: **{n_part}** | trials: **{len(df)}**",
        "",
        "| Metric | Standard (median) | HOLD-ON (median) | Change | Better with HOLD-ON | p (Wilcoxon) | r |",
        "|---|---|---|---|---|---|---|",
    ]

    metrics = [m for m in METRICS if m in df.columns]
    cols = 3
    rows = int(np.ceil(len(metrics) / cols))
    fig, axes = plt.subplots(rows, cols, figsize=(4.2 * cols, 3.6 * rows))
    axes = np.atleast_1d(axes).ravel()

    for ax, m in zip(axes, metrics):
        label, higher_better = METRICS[m]
        t = paired_table(df, m)
        s, h = t["standard"].to_numpy(), t["holdon"].to_numpy()
        p, r = wilcoxon_with_effect(s, h)
        ms, mh = np.median(s), np.median(h)
        change = (mh - ms) / ms * 100 if ms else float("nan")
        improved = (mh > ms) if higher_better else (mh < ms)
        n_better = int(np.sum(h > s) if higher_better else np.sum(h < s))
        lines.append(
            f"| {label} | {ms:.2f} | {mh:.2f} | {change:+.1f} % | "
            f"{'yes' if improved else 'no'} ({n_better}/{len(t)}) | {p:.3f} | {r:+.2f} |"
        )

        for i in range(len(t)):
            ax.plot([0, 1], [s[i], h[i]], "-o", color="0.6", lw=1, ms=4)
        ax.plot([0, 1], [ms, mh], "-o", color="C0", lw=3, ms=8, label="median")
        ax.set_xticks([0, 1], ["Standard", "HOLD-ON"])
        ax.set_xlim(-0.3, 1.3)
        ax.set_title(f"{label}\np = {p:.3f}", fontsize=10)
        ax.grid(alpha=0.3)
    for ax in axes[len(metrics):]:
        ax.axis("off")
    fig.tight_layout()
    fig.savefig(out / "paired_plots.png", dpi=140)

    if "macs_level" in df.columns:
        lines += ["", "## Writing speed by MACS level (median letters/min)", "",
                  "| MACS | n | Standard | HOLD-ON |", "|---|---|---|---|"]
        g = df.groupby(["macs_level", "condition"])["letters_per_min"].median().unstack()
        cnt = df.groupby("macs_level")["participant_id"].nunique()
        for lvl, row in g.iterrows():
            lines.append(f"| {lvl} | {cnt[lvl]} | {row.get('standard', float('nan')):.1f} | "
                         f"{row.get('holdon', float('nan')):.1f} |")

    lines += [
        "",
        "Notes: r is the rank-biserial correlation (|r| ≈ 0.1 small, 0.3 medium, 0.5 large).",
        "With fewer than ~8 participants, treat p-values as exploratory.",
        "",
        "![paired plots](paired_plots.png)",
    ]
    (out / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines[:6 + len(metrics)]))
    print(f"\nReport written to {out / 'report.md'}")


if __name__ == "__main__":
    main()
