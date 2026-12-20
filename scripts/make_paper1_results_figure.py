"""Main results figure of paper 1, drawn from the two grader logs of Job D (the corrected set rerun with the
atmospheric CO2 in micro-atm) and the per-seed records of its real-target arm (A1).

Panel a: seeds passing (of 50) for the exact twin and for real targets, main run and repetition.
`scav_rat` is shown under all three averages over the cells of a region (arithmetic, geometric, median),
because its verdict is read under all three (pre-registration section 5, rule 3).
Panel b: fitted value divided by the published value on real targets, regional median and quartiles.
`scav_rat` is shown under the geometric average; the arithmetic average of a skewed field lies above it.

Counts are parsed from the grader logs. Panel b is computed from the per-seed records with the grader's own
loader (scripts/analysis/paper1_verdicts.py), and its arithmetic medians are checked against the ones the
logs print. Nothing is typed in by hand and nothing is pooled across runs.

    python scripts/make_paper1_results_figure.py MAIN.log REPETITION.log \
        --main-records ROOT_A/A1_fs --main-seeds 200-249 \
        --rep-records ROOT_B/A1_fs --rep-seeds 250-299 --out-dir docs/figures

Style: Arial/Helvetica, black axes, vector output (SVG and PDF), round ticks.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.lines import Line2D  # noqa: E402
from matplotlib.patches import Patch  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent / "analysis"))
import paper1_verdicts as pv  # noqa: E402

BLUE, BLUE2 = "#1b76d2", "#8fbdea"
ORANGE, ORANGE2 = "#dc8969", "#efc4b3"
REGION_COL = {"eqpac": "#483e8c", "natls": "#1b76d2", "south": "#dc8969"}
REGION_NAME = {"eqpac": "Equatorial Pacific", "natls": "North Atlantic", "south": "Southern Ocean"}
REGION_MARK = {"eqpac": "o", "natls": "s", "south": "^"}
LEG_SHORT = {"eqpac": "eqpac", "natlsubpolar": "natls", "southernoceanpac": "south"}
SCAV = ("arith", "geome", "media")   # the three averages as the grader log names them
PANEL_B = {"alpfe": "arithmetic", "scav_rat": "geometric", "diatomgraz": "arithmetic", "R_PICPOC": "arithmetic"}


def section(text: str, arm: str) -> str:
    """The verdict-tool block of one arm."""
    start = text.index(f"\n== {arm} vs ")
    end = text.find("\n== ", start + 4)
    return text[start:end]


def count_row(block: str, head: str, band: str) -> tuple[int, int]:
    """(arm, control) seeds passing at `band` on the row that starts with `head`."""
    m = re.search(head + r" .*?" + re.escape(band) + r":\s*(\d+)/50 \[[^\]]*\] vs\s*(\d+)/50", block, re.M)
    if m is None:
        raise SystemExit(f"no {band} row for {head!r}")
    return int(m.group(1)), int(m.group(2))


def counts(block: str) -> tuple[dict, dict]:
    """Seeds passing at the 40 % band (diatomgraz legs at 10 %), arm and control."""
    arm, null = {}, {}
    for name in ("alpfe", "R_PICPOC"):
        arm[name], null[name] = count_row(block, rf"^\s+{name}\s+arith", "0.40")
    for avg in SCAV:
        arm[f"sr_{avg}"], null[f"sr_{avg}"] = count_row(block, rf"^\s+scav_rat\s+{avg}", "0.40")
    for leg in ("eqpac", "natls", "south"):
        arm[f"dg_{leg}"], null[f"dg_{leg}"] = count_row(block, rf"^\s+diatomgraz leg {leg}", "0.10")
    return arm, null


def logged_medians(block: str) -> dict:
    """{parameter: {region: (median, q1, q3)}} from the log's 'median ratio to Carroll' line (arithmetic)."""
    line = re.search(r"median ratio to Carroll \[IQR\]: (.*)", block).group(1)
    out = {}
    for part in line.split(";"):
        toks = part.split()
        out[toks[0]] = {
            m.group(1): (float(m.group(2)), float(m.group(3)), float(m.group(4)))
            for m in re.finditer(r"(\w+) ([\d.]+) \[([\d.]+),([\d.]+)\]", " ".join(toks[1:]))
        }
    return out


def logged_geometric(text: str) -> dict | None:
    """Job D's geometric regional medians of scav_rat on A1, from the log's Job C vs Job D block, if present."""
    i = text.find("\n-- A1_fs (null")
    if i < 0:
        return None
    m = re.search(r"scav_rat\s+median ratio to published, geome: .*?\|\s+Job D eqpac ([\d.]+) natls ([\d.]+) "
                  r"south ([\d.]+)", text[i:])
    return None if m is None else dict(zip(("eqpac", "natls", "south"), map(float, m.groups())))


def seed_range(spec: str) -> list[int]:
    lo, hi = (int(x) for x in spec.split("-"))
    return list(range(lo, hi + 1))


def load_arm(records: Path, seeds: list[int]) -> pv.Arm:
    arm = pv.Arm(str(records), seeds)
    if arm.problems:
        raise SystemExit(f"{records}: " + "; ".join(arm.problems))
    if len(arm.valid) != len(seeds):
        raise SystemExit(f"{records}: {len(arm.valid)} valid seeds of {len(seeds)}")
    return arm


def regional(arm: pv.Arm, param: str, collapse: str) -> dict:
    """{region: (median, q1, q3, n)} of fitted / published over the valid seeds; the grader's seed_variance,
    for any of the three averages."""
    key = dict(pv.COLLAPSES)[collapse]
    out = {}
    for a in arm.aois:
        ratio = [arm.records[s]["params"][param][key][a] / arm.records[s]["params"][param]["joint_carroll_published"]
                 for s in arm.valid if (param, collapse) in arm.rel[s] and a in arm.rel[s][(param, collapse)]]
        out[LEG_SHORT[a]] = (pv._median(ratio), pv._quantile(ratio, 0.25), pv._quantile(ratio, 0.75), len(ratio))
    return out


def check_against_log(arm: pv.Arm, block: str, text: str, name: str) -> None:
    """The arithmetic medians and quartiles must equal the log's to its two decimals; the geometric scav_rat
    medians must equal the Job C vs Job D block's to its three decimals, when the log has that block."""
    logged = logged_medians(block)
    for p in PANEL_B:
        mine = regional(arm, p, "arithmetic")
        for reg, vals in logged[p].items():
            got = mine[reg][:3]
            if any(abs(g - v) > 0.005 + 1e-9 for g, v in zip(got, vals)):
                raise SystemExit(f"{name}: {p} {reg} arithmetic {got} differs from the log's {vals}")
    geo = logged_geometric(text)
    if geo is None:
        print(f"{name}: no Job C vs Job D block; geometric medians not cross-checked")
        return
    mine = regional(arm, "scav_rat", "geometric")
    for reg, v in geo.items():
        if abs(mine[reg][0] - v) > 0.0005 + 1e-9:
            raise SystemExit(f"{name}: scav_rat {reg} geometric median {mine[reg][0]} differs from the log's {v}")
    print(f"{name}: arithmetic medians match the grader log; geometric scav_rat medians match its Job D block")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("main_log", type=Path)
    ap.add_argument("rep_log", type=Path)
    ap.add_argument("--main-records", type=Path, required=True, help="A1 directory of the main run")
    ap.add_argument("--main-seeds", default="200-249")
    ap.add_argument("--rep-records", type=Path, required=True, help="A1 directory of the repetition")
    ap.add_argument("--rep-seeds", default="250-299")
    ap.add_argument("--out-dir", type=Path, default=Path("docs/figures"))
    ap.add_argument("--stem", default="fig_paper1_results")
    args = ap.parse_args()

    logs = [args.main_log.read_text(), args.rep_log.read_text()]
    twin = [counts(section(t, "A18_twin")) for t in logs]
    real = [counts(section(t, "A1_fs")) for t in logs]
    arms = [load_arm(args.main_records, seed_range(args.main_seeds)),
            load_arm(args.rep_records, seed_range(args.rep_seeds))]
    for arm, t, name in zip(arms, logs, ("main run", "repetition")):
        check_against_log(arm, section(t, "A1_fs"), t, name)
    med = [{p: regional(arm, p, c) for p, c in PANEL_B.items()} for arm in arms]

    plt.rcParams.update({
        "font.family": "sans-serif",
        "font.sans-serif": ["Arial", "Helvetica", "Nimbus Sans", "Liberation Sans", "DejaVu Sans"],
        "font.size": 9, "axes.labelsize": 9, "xtick.labelsize": 9, "ytick.labelsize": 9,
        "legend.fontsize": 8.5, "axes.linewidth": 0.8, "axes.edgecolor": "black",
        "text.color": "black", "axes.labelcolor": "black", "xtick.color": "black", "ytick.color": "black",
        "svg.fonttype": "path", "pdf.fonttype": 42,
    })
    fig, (ax, bx) = plt.subplots(1, 2, figsize=(10.5, 3.0), gridspec_kw={"width_ratios": [1.7, 1.1]})

    # ---- a: seeds passing ---------------------------------------------------------------
    keys = ["alpfe", "sr_arith", "sr_geome", "sr_media", "dg_eqpac", "dg_natls", "dg_south", "R_PICPOC"]
    labels = ["alpfe", "Arith.", "Geom.", "Median", "Eq. Pac.", "N. Atl.", "S. Oc.", "R_PICPOC"]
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
    ax.set_xlim(-0.55, len(keys) - 0.45)
    ax.set_ylim(0, 54)
    ax.set_yticks(range(0, 51, 10))
    ax.set_ylabel("Seeds passing (of 50)")
    ax.grid(axis="y", color="0.8", linestyle=(0, (3, 3)), linewidth=0.6, zorder=0)
    ax.set_axisbelow(True)
    ax.spines[["top", "right"]].set_visible(False)
    ax.tick_params(axis="x", length=0)
    # the three averages of scav_rat and the three regional tests of diatomgraz each share one bracket
    tr = ax.get_xaxis_transform()
    for lo, hi, text in ((0.6, 3.4, "scav_rat, three averages"), (3.6, 6.4, "diatomgraz, by region")):
        ax.plot([lo, hi], [-0.135, -0.135], color="black", lw=0.8, transform=tr, clip_on=False)
        ax.text((lo + hi) / 2, -0.155, text, ha="center", va="top", transform=tr)
    ax.legend(
        handles=[Patch(fc=BLUE, ec="black", lw=0.5, label="Model-made targets, run 1"),
                 Patch(fc=BLUE2, ec="black", lw=0.5, label="Model-made targets, run 2"),
                 Patch(fc=ORANGE, ec="black", lw=0.5, label="Real targets, run 1"),
                 Patch(fc=ORANGE2, ec="black", lw=0.5, label="Real targets, run 2"),
                 Line2D([0], [0], color="black", lw=1.6, label="Untrained control")],
        loc="upper center", bbox_to_anchor=(0.5, -0.30), ncol=3, frameon=False,
        handlelength=1.2, columnspacing=1.2, handletextpad=0.5)
    ax.text(-0.08, 1.03, "a", transform=ax.transAxes, fontsize=11, va="bottom")

    # ---- b: fitted / published on real targets ------------------------------------------
    params = list(PANEL_B)
    bx.axhspan(0.6, 1.4, color="0.9", zorder=0)
    bx.axhline(1.0, color="black", lw=0.8, zorder=1)
    for i, p in enumerate(params):
        for r, reg in enumerate(("eqpac", "natls", "south")):
            for run in (0, 1):
                m, q1, q3, _ = med[run][p][reg]
                x = i + (r - 1) * 0.24 + (run - 0.5) * 0.09
                bx.errorbar(x, m, yerr=[[m - q1], [q3 - m]], fmt=REGION_MARK[reg], ms=4.2,
                            mfc=REGION_COL[reg] if run == 0 else "white", mec=REGION_COL[reg],
                            ecolor=REGION_COL[reg], elinewidth=0.9, mew=0.9, capsize=0, zorder=3)
    bx.set_yscale("log")
    bx.set_ylim(0.1, 3)
    bx.set_yticks([0.1, 0.2, 0.5, 1, 2], ["0.1", "0.2", "0.5", "1", "2"])
    bx.minorticks_off()
    bx.set_xticks(range(len(params)), ["alpfe", "scav_rat\n(geometric)", "diatomgraz", "R_PICPOC"], fontsize=8.5)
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
        loc="upper center", bbox_to_anchor=(0.5, -0.30), ncol=2, frameon=False,
        handletextpad=0.3, columnspacing=1.0)
    bx.text(-0.2, 1.03, "b", transform=bx.transAxes, fontsize=11, va="bottom")

    fig.subplots_adjust(wspace=0.22)
    args.out_dir.mkdir(parents=True, exist_ok=True)
    for ext in ("svg", "pdf", "png"):
        fig.savefig(args.out_dir / f"{args.stem}.{ext}", bbox_inches="tight", pad_inches=0.03, dpi=200)

    for run, name in ((0, "main run"), (1, "repetition")):
        print(f"{name}: twin {twin[run][0]}")
        print(f"{name}: real {real[run][0]} control {real[run][1]}")
        for p, c in PANEL_B.items():
            print(f"{name}: {p} ({c}) " + "  ".join(
                f"{reg} {v[0]:.3f} [{v[1]:.3f},{v[2]:.3f}] n={v[3]}" for reg, v in med[run][p].items()))
        sr, al = med[run]["scav_rat"], med[run]["alpfe"]
        print(f"{name}: scav_rat geometric, Southern Ocean / equatorial Pacific = {sr['south'][0] / sr['eqpac'][0]:.2f}")
        print(f"{name}: alpfe, published / fitted = "
              + "  ".join(f"{reg} {1 / v[0]:.2f}" for reg, v in al.items()))


if __name__ == "__main__":
    main()
