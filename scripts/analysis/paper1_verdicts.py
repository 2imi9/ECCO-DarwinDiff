#!/usr/bin/env python
"""Paper-1 rerun verdicts (#257): exactly the statistics the pre-registration specifies.

`docs/findings/2026-12-16_prereg_paper1_time_reading_rerun.md` names, for every grading rule, the
function in this file that decides it. Nothing here re-uses the legacy graders' P values:
`pooler_audit.py` and `verify_run.py` test an arm's count against the null's POINT RATE with a
rule-of-three floor (a one-sample binomial), which treats the null rate as known. The prereg
specifies a one-sided Fisher exact test on the two counts, which does not. The two disagree in
both directions (7/50 vs 0/50: Fisher P = 0.006, binomial-with-floor P = 0.03; 19/50 vs 10/50:
Fisher P = 0.04, binomial P = 0.003), so the verdict is computed here and only here. The legacy
graders still run in grade.sbatch, unchanged, as the verify_run gate and for continuity.

Standard library only (plus darwindiff.grading for the >=2-of-3 rule and identity keys).

Modes
-----
``grade``   grade every fitted arm of one job against the null arms.tsv names for it:
    python scripts/analysis/paper1_verdicts.py grade --root JOB_DIR --arms-tsv arms.tsv \
        --seeds 0-49 --expect-chunks 5 --tree-sha SHA [--verify-status FILE] --json OUT.json
``compare-jobs``  Job A vs Job B (§11): python ... compare-jobs A.json B.json [--json OUT]

Exit 0 when every arm (fitted and null) passed every gate; 2 when any arm was refused or is
not graded (its rows are still printed, labelled); 3 on a usage error.
"""
from __future__ import annotations

import argparse
import glob
import json
import math
import os
import sys
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(_ROOT / "src"))
from darwindiff.grading import (  # noqa: E402
    ARM_IDENTITY_KEYS,
    NULL_IDENTITY_KEYS,
    identity,
    identity_mismatches,
    required_legs,
)

PARAMS = ("alpfe", "scav_rat", "Smallgrow", "Biggrow", "diatomgraz", "R_PICPOC")
COLLAPSES = (
    ("arithmetic", "per_aoi_recovered"),
    ("geometric", "per_aoi_recovered_geom"),
    ("median", "per_aoi_recovered_median"),
)
LEGS = ("eqpac", "natlsubpolar", "southernoceanpac")
MAIN_BANDS = (0.35, 0.40, 0.45)        # rule 2: centre 0.40 and both neighbours
DIATOM_BANDS = (0.05, 0.10, 0.15)      # rule 4: diatomgraz per leg, centre 0.10
ALPFE_LOW_BAND = 0.30                  # rule 5
ALPHA = 0.01                           # rules 1-2, below-null, A3 McNemar, A10
DT_AGREE_P = 0.05                      # §7: McNemar P > 0.05
REPLICATION_P = 0.05                   # §11: two-sided Fisher P > 0.05
CLEAN_MIN_FRACTION = 0.95              # §6: >= 48 of 50
PRIMARY_FAMILY = 8                     # §12: A1's five aggregates + three diatomgraz legs
A10_MIN = 45                           # §7
#: Rule 3 applies to scav_rat; every other parameter's verdict is read on the arithmetic
#: collapse (the canonical per_aoi_recovered key), with the other two collapses printed.
VERDICT_COLLAPSE = "arithmetic"
#: The one labelled exception to null identity: A3 (global scalar) has no matched null in Job A
#: and is read only as a McNemar contrast with A1 (prereg §5, O4). It never gets a verdict word.
IDENTITY_EXCEPTIONS = {("A3_gs", "A2_null"): ("global_scalar", "dinn_n_input_channels")}

RECOVERED, NOT_RECOVERED, THRESHOLD_DEP = "recovered", "not recovered", "threshold-dependent"
#: Rail rule (corrected rerun, 2026-12-17): a value in the top 3% of its parameter's bounds, or within 3% of
#: the lower bound, is "at the bound". It is where the optimiser was stopped, not an estimate.
RAIL_FRACTION = 0.03


# =============================================================================== statistics
def _hyper_pmf(x: int, K: int, n: int, N: int) -> float:
    """P(X = x), X = successes in a sample of n from N items of which K are successes."""
    return math.comb(K, x) * math.comb(N - K, n - x) / math.comb(N, n)


def fisher_one_sided(k: int, n: int, k0: int, n0: int, alternative: str = "greater") -> float:
    """One-sided Fisher exact P for an arm count k/n against a null count k0/n0.

    ``greater``: P(arm count >= k | both margins), the test of rule 1. ``less``: P(arm count
    <= k), the "below null" description. Exact (hypergeometric tail), no continuity correction.
    """
    N, K = n + n0, k + k0
    lo, hi = max(0, K - n0), min(K, n)
    xs = range(k, hi + 1) if alternative == "greater" else range(lo, k + 1)
    if alternative not in ("greater", "less"):
        raise ValueError(alternative)
    return min(1.0, sum(_hyper_pmf(x, K, n, N) for x in xs))


def fisher_two_sided(k: int, n: int, k0: int, n0: int) -> float:
    """Two-sided Fisher exact P (sum of tables no more probable than the observed one)."""
    N, K = n + n0, k + k0
    lo, hi = max(0, K - n0), min(K, n)
    p_obs = _hyper_pmf(k, K, n, N)
    return min(1.0, sum(p for p in (_hyper_pmf(x, K, n, N) for x in range(lo, hi + 1))
                        if p <= p_obs * (1 + 1e-7)))


def mcnemar_exact(pass_a: set, pass_b: set, seeds) -> tuple[int, int, float]:
    """Exact two-sided McNemar on paired per-seed pass indicators -> (a only, b only, P)."""
    b = sum(1 for s in seeds if s in pass_a and s not in pass_b)
    c = sum(1 for s in seeds if s not in pass_a and s in pass_b)
    nd = b + c
    if nd == 0:
        return b, c, 1.0
    tail = sum(math.comb(nd, i) for i in range(min(b, c) + 1)) / 2 ** nd
    return b, c, min(1.0, 2 * tail)


def wilson(k: int, n: int, z: float = 1.959963984540054) -> tuple[float, float]:
    """Wilson score 95% interval for k/n."""
    if n == 0:
        return (float("nan"), float("nan"))
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    # k = 0 and k = n have exact endpoints 0 and 1 (c - h cancels only to rounding there)
    return (0.0 if k == 0 else max(0.0, c - h), 1.0 if k == n else min(1.0, c + h))


def _median(xs):
    xs = sorted(xs)
    if not xs:
        return None
    m = len(xs) // 2
    return xs[m] if len(xs) % 2 else 0.5 * (xs[m - 1] + xs[m])


def _quantile(xs, q):
    xs = sorted(xs)
    if not xs:
        return None
    pos = q * (len(xs) - 1)
    lo = math.floor(pos)
    hi = min(lo + 1, len(xs) - 1)
    return xs[lo] + (xs[hi] - xs[lo]) * (pos - lo)


# =============================================================================== artifacts
def parse_seeds(spec: str) -> list[int]:
    out: list[int] = []
    for part in spec.split(","):
        part = part.strip()
        if "-" in part:
            a, b = part.split("-", 1)
            out.extend(range(int(a), int(b) + 1))
        elif part:
            out.append(int(part))
    return out


def _finite(v) -> bool:
    return isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v)


def at_bound(values: dict, bounds) -> set:
    """Legs whose value sits at a bound (RAIL_FRACTION). Empty when the artifact carries no bounds."""
    if not bounds:
        return set()
    lo, hi = bounds
    return {a for a, v in values.items() if _finite(v)
            and (v >= hi - RAIL_FRACTION * (hi - lo) or v <= lo * (1 + RAIL_FRACTION))}


class Arm:
    """One arm directory, reduced to what the rules read. Missing seeds stay missing."""

    def __init__(self, run_dir: str, seeds: list[int]):
        self.dir, self.seeds = run_dir, list(seeds)
        self.problems: list[str] = []      # anything here refuses the arm
        self.rel: dict[int, dict] = {}     # seed -> {(param, collapse): {aoi: rel or None}}
        self.log_sd: dict[int, dict] = {}
        self.rail: dict[int, dict] = {}    # seed -> {(param, collapse): legs sitting at a bound}
        self.records: dict[int, dict] = {}
        self.nonfinite: set[int] = set()   # valid JSON, but a value the rules read is not finite
        self.absent_keys: set[str] = set()
        self.identities: set[str] = set()
        self.null_identities: set[str] = set()
        for f in sorted(glob.glob(os.path.join(run_dir, "*.json"))):
            try:
                with open(f, encoding="utf-8") as fh:
                    d = json.load(fh)
            except (OSError, json.JSONDecodeError) as e:
                self.problems.append(f"unreadable artifact {os.path.basename(f)}: {e}")
                continue
            if "params" not in d:
                continue
            s = d.get("seed")
            if s in self.records:
                self.problems.append(f"seed {s} has more than one artifact")
                continue
            if s not in self.seeds:
                self.problems.append(f"unexpected seed {s} in {run_dir}")
                continue
            self.records[s] = d
            self.identities.add(json.dumps(identity(d, ARM_IDENTITY_KEYS), sort_keys=True))
            self.null_identities.add(json.dumps(identity(d, NULL_IDENTITY_KEYS), sort_keys=True))
            self._reduce(s, d)
        if len(self.identities) > 1:
            self.problems.append(f"directory mixes arms: {sorted(self.identities)}")
        if self.absent_keys:
            self.problems.append(f"collapse keys absent (unknown, not 0): {sorted(self.absent_keys)}")

    def _reduce(self, s: int, d: dict) -> None:
        rel, lsd, rail, bad = {}, {}, {}, False
        if not _finite(d.get("loss_final")):
            bad = True
        for p in PARAMS:
            pv = d["params"].get(p)
            if pv is None:
                self.problems.append(f"seed {s}: parameter {p} absent")
                continue
            pub = pv.get("joint_carroll_published")
            if not _finite(pub) or pub == 0:
                self.problems.append(f"seed {s}: {p} has no Carroll value")
                continue
            for cname, key in COLLAPSES:
                pa = pv.get(key)
                if not pa:
                    self.absent_keys.add(key)
                    continue
                r = {}
                for a, v in pa.items():
                    if _finite(v):
                        r[a] = abs(v - pub) / abs(pub)
                    else:
                        r[a] = None
                        bad = True
                rel[(p, cname)] = r
                rail[(p, cname)] = at_bound(pa, (d.get("param_bounds") or {}).get(p))
            lsd[p] = {a: v for a, v in (pv.get("per_aoi_log_sd") or {}).items() if _finite(v)}
        self.rel[s], self.log_sd[s], self.rail[s] = rel, lsd, rail
        if bad:
            self.nonfinite.add(s)

    # ------------------------------------------------------------------ derived views
    @property
    def present(self) -> list[int]:
        return [s for s in self.seeds if s in self.records]

    @property
    def valid(self) -> list[int]:
        """Seeds with an artifact and finite values: the n of §5's denominator rule."""
        return [s for s in self.present if s not in self.nonfinite]

    @property
    def aois(self) -> list[str]:
        for s in self.present:
            a = self.records[s].get("aois")
            if a:
                return list(a)
        return []

    def passes(self, param: str, collapse: str, band: float, leg: str | None = None,
               drop_railed: bool = False) -> set[int]:
        """Seeds passing one parameter: per-AOI >=2-of-3 (1-of-1 single-AOI), or one leg.

        A missing or non-finite seed never passes (§5: counted as not recovered).
        """
        out = set()
        for s in self.valid:
            r = self.rel[s].get((param, collapse))
            if r is None:
                continue
            if drop_railed:    # a leg at its bound counts as not passed
                r = {a: (None if a in self.rail[s][(param, collapse)] else v) for a, v in r.items()}
            if leg is not None:
                v = r.get(leg)
                if v is not None and v <= band:
                    out.add(s)
                continue
            ok = [v is not None and v <= band for v in r.values()]
            if ok and sum(ok) >= required_legs(len(ok)):
                out.add(s)
        return out


# =============================================================================== rules
def clean_rule(arm: Arm) -> dict:
    """§6 / rule 6. A seed is clean when its clamp counter is on and EVERY AOI has zero clamped
    and zero non-finite cell-steps, and its parameters are finite. The arm is numerically clean
    when clean seeds >= 95% of the expected seeds (48 of 50)."""
    clean, clamp, nonfin, zero, missing_counter = [], [], [], [], []
    phyto = ("P_diatom", "P_lge", "P_syn", "P_proLL", "P_proHL")
    for s in arm.present:
        cc = arm.records[s].get("clamp_counter") or {}
        if not cc.get("enabled") or not cc.get("per_aoi"):
            missing_counter.append(s)
            continue
        per = cc["per_aoi"].values()
        c = any(v.get("clamped_total") for v in per)
        nf = any(v.get("nonfinite_total") for v in per) or s in arm.nonfinite
        z = any((v.get("zero_final_cells") or {}).get(p, 0) for v in per for p in phyto)
        clamp += [s] if c else []
        nonfin += [s] if nf else []
        zero += [s] if z else []
        if not c and not nf:
            clean.append(s)
    n = len(arm.seeds)
    need = math.ceil(CLEAN_MIN_FRACTION * n)
    return {"n_expected": n, "clean_seeds": len(clean), "need": need,
            "clean": len(clean) >= need and not missing_counter,
            "seeds_clamped": len(clamp), "seeds_nonfinite": len(nonfin),
            "seeds_phyto_zero_day50": len(zero), "seeds_counter_missing": len(missing_counter),
            "clean_fraction": len(clean) / n if n else float("nan")}


def null_identity_check(arm_tag: str, null_tag: str, arm: Arm, null: Arm) -> dict:
    """Null identity (prereg §5 "Denominators"): the null must match the arm on
    grading.NULL_IDENTITY_KEYS. A3 against A2 is the one labelled exception, and only on the
    architecture keys; it is then a contrast, never a recovery verdict."""
    out = {"ok": True, "mismatches": [], "exception": None}
    allowed = IDENTITY_EXCEPTIONS.get((arm_tag, null_tag), ())
    if len(null.null_identities) > 1:
        out["ok"] = False
        out["mismatches"].append(f"null mixes identities: {sorted(null.null_identities)}")
    for ri in arm.null_identities:
        for ni in null.null_identities:
            for m in identity_mismatches(json.loads(ri), json.loads(ni)):
                key = m.split(":", 1)[0]
                if key in allowed:
                    out["exception"] = (f"{arm_tag} vs {null_tag}: architecture differs "
                                        f"({', '.join(allowed)}); contrast with A1 only, no "
                                        "recovery claim (prereg §5, O4)")
                    out.setdefault("excepted", []).append(m)
                else:
                    out["ok"] = False
                    out["mismatches"].append(m)
    return out


def band_rows(arm: Arm, null: Arm, param: str, collapse: str, bands, leg=None,
              drop_railed: bool = False) -> list[dict]:
    """Rule 1 at each band: one-sided Fisher of the arm's count against the null's count,
    plus the "below null" tail and Wilson intervals on both counts."""
    n, n0 = len(arm.seeds), len(null.seeds)
    rows = []
    for b in bands:
        k = len(arm.passes(param, collapse, b, leg, drop_railed))
        k0 = len(null.passes(param, collapse, b, leg, drop_railed))
        rows.append({"band": b, "k": k, "n": n, "k0": k0, "n0": n0,
                     "P": fisher_one_sided(k, n, k0, n0, "greater"),
                     "P_below": fisher_one_sided(k, n, k0, n0, "less"),
                     "wilson": wilson(k, n), "wilson_null": wilson(k0, n0)})
    return rows


def verdict_word(rows: list[dict], alpha: float = ALPHA) -> dict:
    """Rules 1-2 and §5's verdict words from the three-band rows (centre = rows[1]).

    *recovered*: P < alpha at the centre AND both neighbours. *threshold-dependent*: centre
    only. *not recovered*: centre fails. *below null* is a separate description: the centre
    count is lower than the null's at one-sided P < alpha in the other direction."""
    centre, nb = rows[1], (rows[0], rows[2])
    if centre["P"] >= alpha:
        word = NOT_RECOVERED
    elif all(r["P"] < alpha for r in nb):
        word = RECOVERED
    else:
        word = THRESHOLD_DEP
    return {"word": word, "below_null": centre["P_below"] < alpha}


def collapse_rule(words: dict[str, str]) -> str:
    """Rule 3 (scav_rat): recovered only when rules 1-2 hold under all three collapses; when
    the collapses disagree the verdict is collapse-dependent, with each collapse named."""
    vals = set(words.values())
    if len(vals) == 1:
        return vals.pop()
    return "collapse-dependent (" + ", ".join(f"{c}: {w}" for c, w in words.items()) + ")"


def grade_param(arm: Arm, null: Arm, param: str, alpha: float = ALPHA) -> dict:
    """All rows and the verdict for one parameter of one arm (rules 1-5)."""
    out: dict = {"collapses": {}}
    multi = len(arm.aois) > 1
    for cname, _ in COLLAPSES:
        agg = band_rows(arm, null, param, cname, MAIN_BANDS)
        legs = {leg: band_rows(arm, null, param, cname, MAIN_BANDS, leg)
                for leg in arm.aois} if multi else {}
        out["collapses"][cname] = {
            "aggregate": agg, **verdict_word(agg, alpha),
            "legs": {leg: {"rows": r, **verdict_word(r, alpha)} for leg, r in legs.items()},
        }
    if param == "scav_rat":
        out["verdict"] = collapse_rule({c: out["collapses"][c]["word"] for c, _ in COLLAPSES})
    elif param == "diatomgraz":
        out["aggregate_descriptive"] = "printed only; the prior sits inside the 0.40 band (rule 4)"
        out["verdict"] = None  # rule 4: decided per leg, see diatomgraz_legs
    else:
        out["verdict"] = out["collapses"][VERDICT_COLLAPSE]["word"]
    if param == "alpfe":
        out["alpfe_le_0.30"] = band_rows(arm, null, "alpfe", VERDICT_COLLAPSE,
                                         (ALPFE_LOW_BAND,))[0]
    return out


def diatomgraz_legs(arm: Arm, null: Arm, alpha: float = ALPHA) -> dict:
    """Rule 4: diatomgraz per leg at <=0.10 (neighbours 0.05, 0.15) against the null's SAME leg.
    The verdict word for a leg of a 3-AOI arm is "leg-level signal" when rules 1-2 hold."""
    out = {}
    for leg in arm.aois:
        rows = band_rows(arm, null, "diatomgraz", VERDICT_COLLAPSE, DIATOM_BANDS, leg)
        v = verdict_word(rows, alpha)
        out[leg] = {"rows": rows, **v,
                    "label": ("leg-level signal" if v["word"] == RECOVERED and len(arm.aois) > 1
                              else v["word"])}
    return out


def rail_rule(arm: Arm, null: Arm, alpha: float = ALPHA) -> dict:
    """The same three-band verdict with every leg that sits at a bound counted as not passed, in the
    arm and in the null. ``word`` must still be *recovered* for the verdict to be called a recovery."""
    keys = [(p, p, VERDICT_COLLAPSE, MAIN_BANDS, None) for p in PARAMS
            if p not in ("scav_rat", "diatomgraz")]
    keys += [(f"scav_rat.{c}", "scav_rat", c, MAIN_BANDS, None) for c, _ in COLLAPSES]
    keys += [(f"diatomgraz.{leg}", "diatomgraz", VERDICT_COLLAPSE, DIATOM_BANDS, leg)
             for leg in arm.aois]
    out = {}
    for key, p, c, bands, leg in keys:
        railed = [arm.rail[s].get((p, c), set()) & ({leg} if leg else set(arm.aois)) for s in arm.valid]
        rows = band_rows(arm, null, p, c, bands, leg, drop_railed=True)
        out[key] = {"legs_at_bound": sum(len(x) for x in railed),
                    "legs": len(railed) * (1 if leg else len(arm.aois)),
                    "k_not_at_bound": rows[1]["k"], "k0_not_at_bound": rows[1]["k0"],
                    "word": verdict_word(rows, alpha)["word"]}
    return out


def _rail_ok(res: dict, key: str) -> bool:
    """False when the verdict stops being *recovered* once legs at the bound are not counted."""
    rails = res.get("rails") or {}
    keys = [k for k in rails if k.startswith("scav_rat.")] if key == "scav_rat" else [key]
    return all(rails[k]["word"] == RECOVERED for k in keys if k in rails)


def rail_word(res: dict, key: str, word: str) -> str:
    if word in (RECOVERED, "leg-level signal") and not _rail_ok(res, key):
        return f"AT THE BOUND, not a recovery ({word} only when values at the bound are counted)"
    return word


def seed_variance(arm: Arm) -> dict:
    """Per-AOI median and IQR of relative error (arithmetic collapse) and median log_sd."""
    out = {}
    for p in PARAMS:
        out[p] = {}
        for a in arm.aois:
            ratio = [arm.records[s]["params"][p][dict(COLLAPSES)[VERDICT_COLLAPSE]][a]
                     / arm.records[s]["params"][p]["joint_carroll_published"] for s in arm.valid
                     if (p, VERDICT_COLLAPSE) in arm.rel[s] and a in arm.rel[s][(p, VERDICT_COLLAPSE)]]
            rel = [arm.rel[s][(p, VERDICT_COLLAPSE)].get(a) for s in arm.valid
                   if (p, VERDICT_COLLAPSE) in arm.rel[s]]
            rel = [x for x in rel if x is not None]
            lsd = [arm.log_sd[s][p][a] for s in arm.valid if a in arm.log_sd[s].get(p, {})]
            out[p][a] = {"median_rel": _median(rel), "q25": _quantile(rel, 0.25),
                         "q75": _quantile(rel, 0.75), "median_log_sd": _median(lsd),
                         "median_ratio": _median(ratio), "ratio_q25": _quantile(ratio, 0.25),
                         "ratio_q75": _quantile(ratio, 0.75)}
    return out


def trio(arm: Arm) -> dict:
    """Joint alpfe + scav_rat + R_PICPOC at 0.40, per collapse: printed, never graded (§5)."""
    out = {}
    for cname, _ in COLLAPSES:
        s = arm.passes("alpfe", cname, 0.40) & arm.passes("scav_rat", cname, 0.40) \
            & arm.passes("R_PICPOC", cname, 0.40)
        out[cname] = {"k": len(s), "n": len(arm.seeds)}
    return out


def grade_arm(arm_tag: str, null_tag: str, arm: Arm, null: Arm, gates: list[str],
              alpha: float = ALPHA) -> dict:
    """One fitted arm against its in-job null: gates, rules 1-6, the n=49 descriptive case."""
    res: dict = {"arm": arm_tag, "null": null_tag, "gates_failed": list(gates)}
    res["identity"] = null_identity_check(arm_tag, null_tag, arm, null)
    if not res["identity"]["ok"]:
        res["gates_failed"].append("null identity: " + "; ".join(res["identity"]["mismatches"]))
    for who, a in (("arm", arm), ("null", null)):
        res["gates_failed"] += [f"{who}: {p}" for p in a.problems]
    n_ok = {"arm": len(arm.valid), "null": len(null.valid)}
    res["n_valid"] = n_ok
    res["n_expected"] = len(arm.seeds)
    short = [w for w, k in n_ok.items() if k < len(arm.seeds)]
    # §5 denominator rule: a missing or non-finite seed is NOT GRADED; counts are still printed
    # with denominator n_expected and the bad seed counted as not recovered (descriptive only).
    res["descriptive_only"] = bool(short)
    if short:
        res["gates_failed"].append(
            "NOT GRADED (n = " + ", ".join(f"{w} {n_ok[w]}/{len(arm.seeds)}" for w in short)
            + "): descriptive only")
    res["clean"] = clean_rule(arm)
    res["null_clean"] = clean_rule(null)
    res["contrast_only"] = res["identity"]["exception"] is not None
    res["params"] = {p: grade_param(arm, null, p, alpha) for p in PARAMS}
    res["diatomgraz_legs"] = diatomgraz_legs(arm, null, alpha)
    res["rails"] = rail_rule(arm, null, alpha)
    res["trio"] = trio(arm)
    res["seed_variance"] = seed_variance(arm)
    res["graded"] = not res["gates_failed"]
    res["verdicts"] = final_verdicts(res)
    return res


def final_verdicts(res: dict) -> dict:
    """The quotable verdict per parameter (and diatomgraz leg), after the gates and rule 6."""
    out = {}
    items = [(p, res["params"][p]["verdict"]) for p in PARAMS if p != "diatomgraz"]
    items += [(f"diatomgraz.{leg}", v["label"]) for leg, v in res["diatomgraz_legs"].items()]
    for key, word in items:
        if res["contrast_only"]:
            out[key] = "contrast only (no matched null)"
        elif res["descriptive_only"]:
            out[key] = f"NOT GRADED, descriptive only ({rail_word(res, key, word)})"
        elif not res["graded"]:
            out[key] = "NOT GRADED"
        elif not res["clean"]["clean"]:
            out[key] = f"NOT QUOTED: arm not numerically clean ({rail_word(res, key, word)})"
        else:
            out[key] = rail_word(res, key, word)
    return out


def _pass_sets_for_compare(arm: Arm) -> dict:
    """Per-seed pass sets compared between paired arms: each parameter at 0.40 (scav_rat per
    collapse; others arithmetic), each diatomgraz leg at <=0.10."""
    out = {}
    for p in PARAMS:
        if p == "diatomgraz":
            continue
        if p == "scav_rat":
            for c, _ in COLLAPSES:
                out[f"scav_rat.{c}"] = arm.passes(p, c, 0.40)
        else:
            out[p] = arm.passes(p, VERDICT_COLLAPSE, 0.40)
    for leg in arm.aois:
        out[f"diatomgraz.{leg}"] = arm.passes("diatomgraz", VERDICT_COLLAPSE, 0.10, leg)
    return out


def _word_for(res: dict, key: str) -> str:
    if key.startswith("scav_rat."):
        return res["params"]["scav_rat"]["collapses"][key.split(".", 1)[1]]["word"]
    if key.startswith("diatomgraz."):
        return res["diatomgraz_legs"][key.split(".", 1)[1]]["word"]
    return res["params"][key]["verdict"]


def dt_agreement(a1: Arm, a9: Arm, r1: dict, r9: dict) -> dict:
    """§7 DT agreement: A1 and A9 agree on X when (a) the same verdict word against A2 and
    (b) exact two-sided McNemar on the paired per-seed pass indicators gives P > 0.05."""
    s1, s9 = _pass_sets_for_compare(a1), _pass_sets_for_compare(a9)
    seeds = a1.seeds
    out = {}
    for key in s1:
        b, c, p = mcnemar_exact(s1[key], s9.get(key, set()), seeds)
        w1, w9 = _word_for(r1, key), _word_for(r9, key)
        ok9 = r9["graded"] and not r9["descriptive_only"]
        agree = ok9 and (w1 == w9) and p > DT_AGREE_P
        out[key] = {"A1": w1, "A9": w9, "A1_only": b, "A9_only": c, "P_mcnemar": p,
                    "agree": agree, "label": ("A9 not graded" if not ok9 else
                                                "agree" if agree else "DT-sensitive")}
    return out


def a1_via_a9(r1: dict, r9: dict, dt: dict) -> dict:
    """§6, Job A only (A9 at the SMALLER step): when A1 is NOT clean, its verdict is quoted only where A9 is
    graded, clean and agrees with it (§7). Empty when A1 is clean (its own verdicts stand)."""
    if r1["clean"]["clean"]:
        return {}
    ok9 = r9["graded"] and r9["clean"]["clean"] and r1["graded"]
    return {k: ("quotable via A9 (A9 clean and agrees)" if ok9 and v["agree"] and _rail_ok(r1, k)
                else "not quoted (A1 not clean; A9 not clean, not graded or not agreeing)")
            for k, v in dt.items()}


def a3_contrast(a1: Arm, a3: Arm, r1: dict, via_a9: dict | None = None) -> dict:
    """§5 A3: "the per-cell field is load-bearing for X" when A1 recovers X and A3's count is
    lower than A1's at exact two-sided McNemar P < 0.01 on the paired seeds."""
    s1, s3 = _pass_sets_for_compare(a1), _pass_sets_for_compare(a3)
    out = {}
    for key in s1:
        b, c, p = mcnemar_exact(s1[key], s3.get(key, set()), a1.seeds)
        w1 = _word_for(r1, key)
        quotable = r1["graded"] and (r1["clean"]["clean"]
                                     or str((via_a9 or {}).get(key, "")).startswith("quotable"))
        lb = (quotable and w1 == RECOVERED and _rail_ok(r1, key) and len(s3.get(key, set())) < len(s1[key])
              and p < ALPHA)
        out[key] = {"A1_word": w1, "A1_k": len(s1[key]), "A3_k": len(s3.get(key, set())),
                    "A1_only": b, "A3_only": c, "P_mcnemar": p,
                    "label": "per-cell field load-bearing" if lb else "no contrast established"}
    return out


def a10_rule(a10: Arm, a11: Arm) -> dict:
    """§7 setup falsifier: at 0.40, alpfe >= 45/50 and R_PICPOC >= 45/50 (arithmetic), and the
    SO leg of scav_rat under the geometric collapse >= 45/50, each beating A11 at one-sided
    Fisher P < 0.01 (the SO leg against A11's SO geometric leg)."""
    items = {
        "alpfe": ("alpfe", "arithmetic", None),
        "R_PICPOC": ("R_PICPOC", "arithmetic", None),
        "scav_rat.SO.geometric": ("scav_rat", "geometric", "southernoceanpac"),
    }
    out, ok = {}, True
    for name, (p, c, leg) in items.items():
        k = len(a10.passes(p, c, 0.40, leg))
        k0 = len(a11.passes(p, c, 0.40, leg))
        P = fisher_one_sided(k, len(a10.seeds), k0, len(a11.seeds))
        need = math.ceil(A10_MIN * len(a10.seeds) / 50)
        passed = k >= need and P < ALPHA
        ok &= passed
        out[name] = {"k": k, "k0": k0, "n": len(a10.seeds), "need": need, "P": P, "pass": passed}
    out["A10_passes"] = ok
    return out


def bonferroni(res: dict) -> dict:
    """§12 sensitivity (O5): A1's primary family (alpfe, scav_rat, Smallgrow, Biggrow, R_PICPOC
    aggregates and the three diatomgraz legs = 8 tests) re-judged at P < 0.01/8."""
    a = ALPHA / PRIMARY_FAMILY
    out = {"alpha": a}
    for p in PARAMS:
        if p == "diatomgraz":
            continue
        if p == "scav_rat":
            words = {c: verdict_word(res["params"][p]["collapses"][c]["aggregate"], a)["word"]
                     for c, _ in COLLAPSES}
            out[p] = rail_word(res, p, collapse_rule(words))
        else:
            out[p] = rail_word(res, p, verdict_word(
                res["params"][p]["collapses"][VERDICT_COLLAPSE]["aggregate"], a)["word"])
    for leg, v in res["diatomgraz_legs"].items():
        out[f"diatomgraz.{leg}"] = rail_word(res, f"diatomgraz.{leg}", verdict_word(v["rows"], a)["word"])
    return out


def markers_ok(root: str, tag: str, n_chunks: int, tree_sha: str | None) -> list[str]:
    """Artifact-check markers written by run.sbatch (lib.sh p1_run_chunk): one per chunk,
    first line "OK <tree_sha> ..." or "FAIL ...". An arm is refused unless every chunk is OK
    from the same tree."""
    bad = []
    for c in range(n_chunks):
        f = os.path.join(root, "markers", f"{tag}_c{c}.status")
        try:
            with open(f, encoding="utf-8") as fh:
                first = fh.readline().split()
        except OSError:
            bad.append(f"chunk {c}: no marker")
            continue
        if not first or first[0] != "OK":
            bad.append(f"chunk {c}: marker {' '.join(first) or '<empty>'}")
        elif tree_sha and (len(first) < 2 or first[1] != tree_sha):
            bad.append(f"chunk {c}: marker from tree {first[1] if len(first) > 1 else '?'}")
    return bad


def read_arms_tsv(path: str) -> list[tuple[str, str]]:
    rows = []
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            if line.startswith("#") or not line.strip():
                continue
            f = line.rstrip("\n").split("\t")
            rows.append((f[0], f[1]))
    return rows


def read_verify_status(path: str | None) -> dict[str, int]:
    out = {}
    if path and os.path.exists(path):
        with open(path, encoding="utf-8") as fh:
            for line in fh:
                f = line.split()
                if len(f) >= 2:
                    out[f[0]] = int(f[1])
    return out


def grade_job(root: str, arms_tsv: str, seeds: list[int], n_chunks: int,
              tree_sha: str | None, verify_status: dict[str, int]) -> dict:
    rows = read_arms_tsv(arms_tsv)
    arms = {t: Arm(os.path.join(root, t), seeds) for t, _ in rows}
    gates = {}
    for t, _ in rows:
        g = [f"artifact marker {m}" for m in markers_ok(root, t, n_chunks, tree_sha)]
        if t not in verify_status:
            g.append("verify_run not run")
        elif verify_status[t] != 0:
            g.append(f"verify_run exit {verify_status[t]}")
        gates[t] = g
    out: dict = {"root": root, "seeds": [seeds[0], seeds[-1], len(seeds)], "tree": tree_sha,
                 "nulls": {}, "arms": {}}
    for t, nul in rows:
        if nul == "-":
            a = arms[t]
            out["nulls"][t] = {"gates_failed": gates[t] + a.problems
                               + ([f"n valid {len(a.valid)}/{len(seeds)}"]
                                  if len(a.valid) < len(seeds) else []),
                               "clean": clean_rule(a)}
    for t, nul in rows:
        if nul == "-":
            continue
        g = gates[t] + [f"null {nul}: {x}" for x in out["nulls"][nul]["gates_failed"]]
        out["arms"][t] = grade_arm(t, nul, arms[t], arms[nul], g)
    r = out["arms"]
    a9 = next((t for t in r if t.startswith("A9_")), None)   # the smaller- or larger-DT partner of A1
    if "A1_fs" in r and a9:
        out["dt_agreement"] = dt_agreement(arms["A1_fs"], arms[a9], r["A1_fs"],
                                           r[a9])
        if a9 != "A9_dtcheck":    # Job C: A9 is the coarser step and cannot vouch for A1
            out["a1_via_a9"] = a1_via_a9(r["A1_fs"], r[a9], out["dt_agreement"])
    if "A1_fs" in r and "A3_gs" in r:
        out["a3_contrast"] = a3_contrast(arms["A1_fs"], arms["A3_gs"], r["A1_fs"],
                                         out.get("a1_via_a9"))
    if "A10_leg_fs" in arms and "A11_leg_null" in arms:
        out["a10_rule"] = a10_rule(arms["A10_leg_fs"], arms["A11_leg_null"])
        out["a10_rule"]["graded"] = bool(r.get("A10_leg_fs", {}).get("graded"))
        if not out["a10_rule"]["graded"] or not out["a10_rule"]["A10_passes"]:
            out["a10_rule"]["consequence"] = ("A10 FAILS or is not graded: no number from this "
                                              "job is quoted anywhere (prereg §7)")
            for a in r.values():
                a["verdicts"] = {k: f"NOT QUOTED, A10 failed ({v})" for k, v in a["verdicts"].items()}
    if "A1_fs" in r:
        out["bonferroni_A1"] = bonferroni(r["A1_fs"])
    out["all_gates_passed"] = (all(a["graded"] for a in r.values())
                               and all(not v["gates_failed"] for v in out["nulls"].values()))
    return out


def compare_jobs(a: dict, b: dict) -> dict:
    """§11: Job B replicates a Job A verdict when Job B meets the same criteria against its
    own null AND the two jobs' counts do not differ (two-sided Fisher P > 0.05). Counts are
    compared at the centre band (scav_rat per collapse; diatomgraz per leg at <=0.10). Which
    verdicts are TESTED is fixed by the dated addendum, not by this function."""
    out = {}
    for t in sorted(set(a["arms"]) & set(b["arms"])):
        ra, rb = a["arms"][t], b["arms"][t]
        a10_ok = all("consequence" not in j.get("a10_rule", {}) for j in (a, b))
        rows = {}
        keys = [p for p in PARAMS if p not in ("scav_rat", "diatomgraz")]
        keys += [f"scav_rat.{c}" for c, _ in COLLAPSES]
        keys += [f"diatomgraz.{leg}" for leg in ra["diatomgraz_legs"]]
        for key in keys:
            if key.startswith("scav_rat."):
                c = key.split(".", 1)[1]
                ca, cb = (r["params"]["scav_rat"]["collapses"][c]["aggregate"][1] for r in (ra, rb))
            elif key.startswith("diatomgraz."):
                leg = key.split(".", 1)[1]
                if leg not in rb["diatomgraz_legs"]:
                    continue
                ca, cb = ra["diatomgraz_legs"][leg]["rows"][1], rb["diatomgraz_legs"][leg]["rows"][1]
            else:
                ca, cb = (r["params"][key]["collapses"][VERDICT_COLLAPSE]["aggregate"][1]
                          for r in (ra, rb))
            p = fisher_two_sided(ca["k"], ca["n"], cb["k"], cb["n"])
            wa, wb = _word_for(ra, key), _word_for(rb, key)
            ok_b = rb["graded"] and rb["clean"]["clean"] and not rb["contrast_only"]
            via = a.get("a1_via_a9", {}).get(key, "") if t == "A1_fs" else ""
            ok_a = (ra["graded"] and not ra["contrast_only"] and a10_ok
                    and (ra["clean"]["clean"] or via.startswith("quotable")))
            rep = (wa == RECOVERED and wb == RECOVERED and ok_a and ok_b
                   and _rail_ok(ra, key) and _rail_ok(rb, key) and p > REPLICATION_P)
            rows[key] = {"A": f"{ca['k']}/{ca['n']}", "B": f"{cb['k']}/{cb['n']}",
                         "A_word": wa, "B_word": wb, "P_fisher_two_sided": p,
                         "replicated": rep}
        scav = [rows[f"scav_rat.{c}"]["replicated"] for c, _ in COLLAPSES]
        rows["scav_rat"] = {"replicated": all(scav), "rule": "all three collapses (prereg §5 rule 3)"}
        out[t] = rows
    return out


# =============================================================================== printing
def _fmt_row(r: dict) -> str:
    lo, hi = r["wilson"]
    return (f"{r['k']:>2}/{r['n']} [{lo:.2f},{hi:.2f}] vs {r['k0']:>2}/{r['n0']} "
            f"P={r['P']:.2g}")


def print_report(res: dict, stream=sys.stdout) -> None:
    w = stream.write
    w(f"### paper1_verdicts: {res['root']}  seeds {res['seeds'][0]}-{res['seeds'][1]} "
      f"(n={res['seeds'][2]})  tree {res['tree']}\n")
    w("\n== nulls\n")
    for t, v in res["nulls"].items():
        g = "; ".join(v["gates_failed"]) or "ok"
        c = v["clean"]
        w(f"  {t:18} gates: {g}\n  {'':18} clamp: clean {c['clean_seeds']}/{c['n_expected']}, "
          f"clamped {c['seeds_clamped']}, nonfinite {c['seeds_nonfinite']}, phyto0 "
          f"{c['seeds_phyto_zero_day50']}\n")
    for t, a in res["arms"].items():
        w(f"\n== {t} vs {a['null']}  graded={a['graded']}\n")
        for g in a["gates_failed"]:
            w(f"  GATE: {g}\n")
        if a["identity"]["exception"]:
            w(f"  IDENTITY EXCEPTION: {a['identity']['exception']}\n")
        c = a["clean"]
        w(f"  clamp rule: clean seeds {c['clean_seeds']}/{c['n_expected']} (need {c['need']}) -> "
          f"{'CLEAN' if c['clean'] else 'NOT CLEAN'}; clamped {c['seeds_clamped']}, nonfinite "
          f"{c['seeds_nonfinite']}, phyto0 {c['seeds_phyto_zero_day50']}\n")
        for p in PARAMS:
            pr = a["params"][p]
            for cname, _ in COLLAPSES:
                cr = pr["collapses"][cname]
                if p not in ("scav_rat",) and cname != VERDICT_COLLAPSE:
                    tag = "(printed)"
                else:
                    tag = cr["word"] + (" | BELOW NULL" if cr["below_null"] else "")
                cells = "  ".join(f"{r['band']:.2f}: {_fmt_row(r)}" for r in cr["aggregate"])
                w(f"  {p:<10} {cname[:5]:<5} {cells}  -> {tag}\n")
                if p == "scav_rat" and cr["legs"]:
                    for leg, lr in cr["legs"].items():
                        cells = "  ".join(f"{r['band']:.2f}: {_fmt_row(r)}" for r in lr["rows"])
                        w(f"    leg {leg[:5]:<5}      {cells}  -> {lr['word']} (description)\n")
            if p == "alpfe":
                r = pr["alpfe_le_0.30"]
                w(f"  alpfe <=0.30 arm vs null: {_fmt_row(r)}\n")
        for leg, v in a["diatomgraz_legs"].items():
            cells = "  ".join(f"{r['band']:.2f}: {_fmt_row(r)}" for r in v["rows"])
            w(f"  diatomgraz leg {leg[:5]:<5} {cells}  -> {v['label']}"
              f"{' | BELOW NULL' if v['below_null'] else ''}\n")
        w("  trio @0.40: " + ", ".join(f"{c} {v['k']}/{v['n']}" for c, v in a["trio"].items())
          + " (printed, not graded)\n")
        w("  VERDICTS: " + "; ".join(f"{k}={v}" for k, v in a["verdicts"].items()) + "\n")
        w("  median ratio to Carroll [IQR]: " + "; ".join(
            f"{p} " + " ".join(f"{leg[:5]} {v['median_ratio']:.2f} [{v['ratio_q25']:.2f},{v['ratio_q75']:.2f}]"
                               for leg, v in a["seed_variance"][p].items() if v["median_ratio"] is not None)
            for p in PARAMS) + "\n")
        w("  at the bound: " + "; ".join(f"{k} {v['legs_at_bound']}/{v['legs']}" for k, v in a["rails"].items())
          + "\n")
    for name in ("dt_agreement", "a1_via_a9", "a3_contrast"):
        if name in res:
            w(f"\n== {name}\n")
            for k, v in res[name].items():
                w(f"  {k:<24} {json.dumps(v)}\n")
    if "a10_rule" in res:
        w(f"\n== A10 setup falsifier: {json.dumps(res['a10_rule'])}\n")
    if "bonferroni_A1" in res:
        w(f"\n== Bonferroni sensitivity (A1, P < {res['bonferroni_A1']['alpha']:.5f}): "
          + json.dumps({k: v for k, v in res["bonferroni_A1"].items() if k != "alpha"}) + "\n")
    w(f"\n### all gates passed: {res['all_gates_passed']}\n")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    sub = ap.add_subparsers(dest="mode", required=True)
    g = sub.add_parser("grade")
    g.add_argument("--root", required=True)
    g.add_argument("--arms-tsv", required=True)
    g.add_argument("--seeds", default="0-49")
    g.add_argument("--expect-chunks", type=int, default=5)
    g.add_argument("--tree-sha")
    g.add_argument("--verify-status", help="TAG<space>verify_run exit code, one per line")
    g.add_argument("--json")
    c = sub.add_parser("compare-jobs")
    c.add_argument("job_a")
    c.add_argument("job_b")
    c.add_argument("--json")
    a = ap.parse_args(argv)
    if a.mode == "grade":
        res = grade_job(a.root, a.arms_tsv, parse_seeds(a.seeds), a.expect_chunks, a.tree_sha,
                        read_verify_status(a.verify_status))
        print_report(res)
        if a.json:
            with open(a.json, "w", encoding="utf-8") as fh:
                json.dump(res, fh, indent=1, sort_keys=True, default=list)
        if "consequence" in res.get("a10_rule", {}):
            return 3   # setup falsifier failed: nothing from this job may be quoted
        return 0 if res["all_gates_passed"] else 2
    with open(a.job_a, encoding="utf-8") as fa, open(a.job_b, encoding="utf-8") as fb:
        res = compare_jobs(json.load(fa), json.load(fb))
    for t, rows in res.items():
        for k, v in rows.items():
            print(f"{t:18} {k:<24} {json.dumps(v)}")
    if a.json:
        with open(a.json, "w", encoding="utf-8") as fh:
            json.dump(res, fh, indent=1, sort_keys=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
