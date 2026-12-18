"""Map of a time-mean ECCO-Darwin surface field with the three study regions.

Plain matplotlib on an equirectangular grid, so the regions are drawn as the rectangles they are
and the script needs no map library. Land is taken from the ocean fraction of the grid.

    python scripts/make_region_map.py CUBE.npz --out-dir docs/figures

CUBE.npz is the 1-degree monthly surface cube (``f_<var>`` [time, lat, lon], ``s_lat``, ``s_lon``,
``s_ocean_frac``, ``year``).
"""

from __future__ import annotations

import argparse
import warnings
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
from matplotlib.colors import LogNorm, Normalize  # noqa: E402
from matplotlib.patches import Rectangle  # noqa: E402

WEST = 70.0  # western edge of the map in degrees east; centres the map on 110 W

# name, lon_min, lon_max, lat_min, lat_max, side of the box that carries the label.
# The bounds are the edges of the selected cells: the nominal box plus one degree to the
# north and east, because the selection includes both end labels.
REGIONS = [
    ("Equatorial Pacific", -160.0, -109.0, -5.0, 16.0, "above"),
    ("North Atlantic", -40.0, -9.0, 50.0, 66.0, "below"),
    ("Southern Ocean", -180.0, -99.0, -65.0, -49.0, "above"),
]

plt.rcParams.update(
    {
        "font.family": "sans-serif",
        "font.sans-serif": ["Arial", "Helvetica", "Nimbus Sans", "Liberation Sans", "DejaVu Sans"],
        "font.size": 8,
        "mathtext.default": "regular",
        "axes.linewidth": 0.6,
        "axes.edgecolor": "black",
        "xtick.color": "black",
        "ytick.color": "black",
        "text.color": "black",
        "svg.fonttype": "path",
        "pdf.fonttype": 42,
    }
)


def lon_label(x: float) -> str:
    v = ((x + 180.0) % 360.0) - 180.0
    if v == 0:
        return "0°"
    if abs(v) == 180:
        return "180°"
    return f"{abs(v):g}°{'E' if v > 0 else 'W'}"


def lat_label(y: float) -> str:
    return "0°" if y == 0 else f"{abs(y):g}°{'N' if y > 0 else 'S'}"


def load(path: Path, var: str, y0: int, y1: int, log: bool):
    z = np.load(path, allow_pickle=False)
    lat, lon, year = z["s_lat"], z["s_lon"], z["year"]
    if not (np.allclose(lat, np.arange(-89.5, 90.0)) and np.allclose(lon, np.arange(0.5, 360.0))):
        raise SystemExit("expected a 1-degree grid with centres -89.5..89.5 and 0.5..359.5")
    sel = (year >= y0) & (year <= y1)
    if not sel.any():
        raise SystemExit(f"no months in {y0}..{y1}")
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", category=RuntimeWarning)
        mean = np.nanmean(z[f"f_{var}"][sel].astype("f8"), axis=0)
    ocean = (z["s_ocean_frac"] >= 0.5) & np.isfinite(mean)
    field = np.where(ocean, np.clip(mean, 1e-6, None) if log else mean, np.nan)
    pct = np.nanpercentile(field, [1, 50, 99])
    print(f"{var}: {int(sel.sum())} months, {int(year[sel].min())}..{int(year[sel].max())}; "
          f"ocean cells {int(ocean.sum())}; p1/p50/p99 = {pct.round(3)}")
    for name, w, e, s, n, _ in REGIONS:
        jj = (lat > s) & (lat < n)
        ii = ((lon - w) % 360.0) < (e - w)
        print(f"  {name}: mean {np.nanmean(field[np.ix_(jj, ii)]):.3f}")
    return np.roll(field, -int(WEST), axis=1)


def render(field, out_dir: Path, stem: str, *, log, vmin, vmax, ticks, label) -> None:
    fig, ax = plt.subplots(figsize=(7.0, 3.3))
    cmap = plt.get_cmap("viridis").copy()
    cmap.set_bad("0.82")
    im = ax.pcolormesh(
        WEST + np.arange(361.0), -90.0 + np.arange(181.0), np.ma.masked_invalid(field),
        norm=(LogNorm if log else Normalize)(vmin, vmax), cmap=cmap, rasterized=True, linewidth=0,
    )
    ax.set_aspect("equal")
    ax.set_xlim(WEST, WEST + 360.0)
    ax.set_ylim(-80.0, 80.0)

    for name, w, e, s, n, side in REGIONS:
        x0 = (w - WEST) % 360.0 + WEST
        for colour, width, order in (("white", 2.2, 4), ("black", 1.0, 5)):
            ax.add_patch(Rectangle((x0, s), e - w, n - s, fill=False, ec=colour, lw=width,
                                   zorder=order))
        above = side == "above"
        ax.annotate(
            name, (x0 + (e - w) / 2.0, n if above else s),
            xytext=(0, 5 if above else -5), textcoords="offset points",
            ha="center", va="bottom" if above else "top", zorder=6,
            bbox=dict(boxstyle="round,pad=0.25", fc="white", ec="none", alpha=0.9),
        )

    xt = np.arange(120.0, WEST + 360.0, 60.0)
    yt = np.arange(-60.0, 61.0, 30.0)
    ax.set_xticks(xt, [lon_label(x) for x in xt])
    ax.set_yticks(yt, [lat_label(y) for y in yt])
    ax.tick_params(length=3, width=0.6)

    cax = ax.inset_axes([1.02, 0.0, 0.022, 1.0])  # exactly as tall as the map
    cb = fig.colorbar(im, cax=cax, extend="both" if log else "neither")
    cb.set_ticks(ticks, labels=[f"{t:g}" for t in ticks])
    cb.ax.minorticks_off()
    cb.ax.tick_params(length=3, width=0.6)
    cb.outline.set_linewidth(0.6)
    cb.set_label(label)

    out_dir.mkdir(parents=True, exist_ok=True)
    for ext in ("svg", "pdf", "png"):
        fig.savefig(out_dir / f"{stem}.{ext}", dpi=300, bbox_inches="tight", pad_inches=0.03,
                    facecolor="white")
        print(out_dir / f"{stem}.{ext}")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("cube", type=Path)
    ap.add_argument("--var", default="SST")
    ap.add_argument("--label", default="Sea-surface temperature (°C)")
    ap.add_argument("--range", type=float, nargs=2, default=(-2.0, 30.0))
    ap.add_argument("--ticks", type=float, nargs="+", default=(0.0, 10.0, 20.0, 30.0))
    ap.add_argument("--log", action="store_true", help="logarithmic colour scale")
    ap.add_argument("--years", type=int, nargs=2, default=(1995, 2017))
    ap.add_argument("--out-dir", type=Path, default=Path("docs/figures"))
    ap.add_argument("--stem", default="fig_regions")
    a = ap.parse_args()
    render(load(a.cube, a.var, *a.years, a.log), a.out_dir, a.stem, log=a.log,
           vmin=a.range[0], vmax=a.range[1], ticks=list(a.ticks), label=a.label)


if __name__ == "__main__":
    main()
