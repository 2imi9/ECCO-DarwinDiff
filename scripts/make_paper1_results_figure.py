"""Main results figure of paper 1, drawn from the two grader logs of the corrected set.

Panel a: seeds passing (of 50) for the exact twin and for real targets, main run and repetition.
Panel b: fitted value divided by the published value on real targets, regional median and quartiles.

Every number is parsed from the grader logs; nothing is typed in by hand and nothing is pooled.

    python scripts/make_paper1_results_figure.py MAIN.log REPETITION.log --out-dir docs/figures

Style: Arial/Helvetica, black axes, vector output (SVG and PDF), round ticks.
"""
from __future__ import annotations

import argparse
import re
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.lines import Line2D  # noqa: E402
from matplotlib.patches import Patch  # noqa: E402

BLUE, BLUE2 = "#1b76d2", "#8fbdea"
ORANGE, ORANGE2 = "#dc8969", "#efc4b3"
REGION_COL = {"eqpac": "#483e8c", "natls": "#1b76d2", "south": "#dc8969"}
REGION_NAME = {"eqpac": "Equatorial Pacific", "natls": "North Atlantic", "south": "Southern Ocean"}
REGION_MARK = {"eqpac": "o", "natls": "s", "south": "^"}


def section(text: str, arm: str) -> str:
    """The verdict-tool block of one arm."""
    start = text.index(f"\n== {arm} vs ")
    end = text.find("\n== ", start + 4)
    return text[start:end]


def counts(block: str) -> tuple[dict, dict]:
    """Seeds passing at the 40 % band (diatomgraz legs at 10 %), arm and control."""
    arm, null = {}, {}
    for name in ("alpfe", "scav_rat", "R_PICPOC"):
        m = re.search(rf"^\s+{name}\s+arith .*?0\.40:\s*(\d+)/50 \[[^\]]*\] vs\s*(\d+)/50", block, re.M)
        arm[name], null[name] = int(m.group(1)), int(m.group(2))
    for leg in ("eqpac", "natls", "south"):
        m = re.search(rf"diatomgraz leg {leg} .*?0\.10:\s*(\d+)/50 \[[^\]]*\] vs\s*(\d+)/50", block)
        arm[f"dg_{leg}"], null[f"dg_{leg}"] = int(m.group(1)), int(m.group(2))
    return arm, null


def medians(block: str) -> dict:
    """{parameter: {region: (median, q1, q3)}} from the 'median ratio to Carroll' line."""
    line = re.search(r"median ratio to Carroll \[IQR\]: (.*)", block).group(1)
    out = {}
    for part in line.split(";"):
        toks = part.split()
        out[toks[0]] = {
            m.group(1): (float(m.group(2)), float(m.group(3)), float(m.group(4)))
            for m in re.finditer(r"(\w+) ([\d.]+) \[([\d.]+),([\d.]+)\]", " ".join(toks[1:]))
        }
    return out


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("main_log", type=Path)
    ap.add_argument("rep_log", type=Path)
    ap.add_argument("--out-dir", type=Path, default=Path("docs/figures"))
    ap.add_argument("--stem", default="fig_paper1_results")
    args = ap.parse_args()

    logs = [args.main_log.read_text(), args.rep_log.read_text()]
    twin = [counts(section(t, "A18_twin")) for t in logs]
    real = [counts(section(t, "A1_fs")) for t in logs]
    med = [medians(section(t, "A1_fs")) for t in logs]

    plt.rcParams.update({
        "font.family": "sans-serif",
        "font.sans-serif": ["Arial", "Helvetica", "Liberation Sans", "Nimbus Sans", "DejaVu Sans"],
        "font.size": 9, "axes.labelsize": 9, "xtick.labelsize": 9, "ytick.labelsize": 9,
        "legend.fontsize": 8.5, "axes.linewidth": 0.8, "axes.edgecolor": "black",
        "text.color": "black", "axes.labelcolor": "black", "xtick.color": "black", "ytick.color": "black",
        "svg.fonttype": "none", "pdf.fonttype": 42,
    })
    fig, (ax, bx) = plt.subplots(1, 2, figsize=(8.8, 3.2), gridspec_kw={"width_ratios": [1.3, 1.0]})

    # ---- a: seeds passing ---------------------------------------------------------------
    keys = ["alpfe", "scav_rat", "dg_eqpac", "dg_natls", "dg_south", "R_PICPOC"]
    labels = ["alpfe", "scav_rat", "Eq. Pac.", "N. Atl.",
              "S. Oc.", "R_PICPOC"]
    w = 0.19
    series = [(twin[0][0], BLUE), (twin[1][0], BLUE2), (real[0][0], ORANGE), (real[1][0], ORANGE2)]
    for i, k in enumerate(keys):
        for j, (vals, col) in enumerate(series):
            x = i + (j - 1.5) * w
            ax.bar(x, vals[k], w, color=col, edgecolor="black", linewidth=0.5, zorder=3)
            if vals[k] == 0:
                ax.text(x, 0.8, "0", ha="center", va="bottom", fontsize=7.5)
        for j, run in zip((2, 3), (0, 1)):  # untrained control of the same run, over the real bars
            x = i + (j - 1.5) * w
            ax.plot([x - w / 2, x + w / 2], [real[run][1][k]] * 2, color="black", lw=1.6, zorder=4)
    ax.set_xticks(range(len(keys)), labels)
    ax.set_ylim(0, 54)
    ax.set_yticks(range(0, 51, 10))
    ax.set_ylabel("Seeds passing (of 50)")
    ax.grid(axis="y", color="0.8", linestyle=(0, (3, 3)), linewidth=0.6, zorder=0)
    ax.set_axisbelow(True)
    ax.spines[["top", "right"]].set_visible(False)
    ax.tick_params(axis="x", length=0)
    # the three regional tests of diatomgraz share one bracket
    tr = ax.get_xaxis_transform()
    ax.plot([1.6, 4.4], [-0.135, -0.135], color="black", lw=0.8, transform=tr, clip_on=False)
    ax.text(3.0, -0.155, "diatomgraz, by region", ha="center", va="top", transform=tr)
    ax.legend(
        handles=[Patch(fc=BLUE, ec="black", lw=0.5, label="Model-made targets, run 1"),
                 Patch(fc=BLUE2, ec="black", lw=0.5, label="Model-made targets, run 2"),
                 Patch(fc=ORANGE, ec="black", lw=0.5, label="Real targets, run 1"),
                 Patch(fc=ORANGE2, ec="black", lw=0.5, label="Real targets, run 2"),
                 Line2D([0], [0], color="black", lw=1.6, label="Untrained control")],
        loc="upper center", bbox_to_anchor=(0.5, -0.31), ncol=3, frameon=False,
        handlelength=1.2, columnspacing=1.2, handletextpad=0.5)
    ax.text(-0.11, 1.03, "a", transform=ax.transAxes, fontsize=11, va="bottom")

    # ---- b: fitted / published on real targets ------------------------------------------
    params = ["alpfe", "scav_rat", "diatomgraz", "R_PICPOC"]
    bx.axhspan(0.6, 1.4, color="0.9", zorder=0)
    bx.axhline(1.0, color="black", lw=0.8, zorder=1)
    for i, p in enumerate(params):
        for r, reg in enumerate(("eqpac", "natls", "south")):
            for run in (0, 1):
                m, q1, q3 = med[run][p][reg]
                x = i + (r - 1) * 0.24 + (run - 0.5) * 0.09
                bx.errorbar(x, m, yerr=[[m - q1], [q3 - m]], fmt=REGION_MARK[reg], ms=4.2,
                            mfc=REGION_COL[reg] if run == 0 else "white", mec=REGION_COL[reg],
                            ecolor=REGION_COL[reg], elinewidth=0.9, mew=0.9, capsize=0, zorder=3)
    bx.set_yscale("log")
    bx.set_ylim(0.1, 3)
    bx.set_yticks([0.1, 0.2, 0.5, 1, 2], ["0.1", "0.2", "0.5", "1", "2"])
    bx.minorticks_off()
    bx.set_xticks(range(len(params)), params, fontsize=8.5)
    bx.set_xlim(-0.55, len(params) - 0.45)
    bx.set_ylabel("Fitted / published value")
    bx.spines[["top", "right"]].set_visible(False)
    bx.tick_params(axis="x", length=0)
    bx.legend(
        handles=[Line2D([0], [0], marker=REGION_MARK[g], color=REGION_COL[g], lw=0, ms=4.5,
                        label=REGION_NAME[g]) for g in ("eqpac", "natls", "south")]
        + [Line2D([0], [0], marker="o", color="black", mfc="black", lw=0, ms=4.5, label="Run 1"),
           Line2D([0], [0], marker="o", color="black", mfc="white", lw=0, ms=4.5, label="Run 2"),
           Patch(fc="0.9", ec="none", label="Within 40 %")],
        loc="upper center", bbox_to_anchor=(0.5, -0.27), ncol=2, frameon=False,
        handletextpad=0.3, columnspacing=1.0)
    bx.text(-0.2, 1.03, "b", transform=bx.transAxes, fontsize=11, va="bottom")

    fig.subplots_adjust(wspace=0.28)
    args.out_dir.mkdir(parents=True, exist_ok=True)
    for ext in ("svg", "pdf", "png"):
        fig.savefig(args.out_dir / f"{args.stem}.{ext}", bbox_inches="tight", pad_inches=0.03, dpi=200)
    print("twin", [t[0] for t in twin])
    print("real", [t[0] for t in real], "control", [t[1] for t in real])
    print("medians", med)


if __name__ == "__main__":
    main()
