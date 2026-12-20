#!/usr/bin/env python
"""Job D against Job C, INFORMATION ONLY: (i) the two runs' verdicts side by side, (ii) the reproduction check.

Design: docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md. Run by
scripts/slurm/paper1_jobD/grade.sbatch after everything that decides the grader's exit code. Every line it prints
ends with "[information, not a verdict]" or "[reported, not a gate]". It exits 0 whatever it finds, and
grade.sbatch ignores its exit code anyway. A Job C file that is missing is printed as
"Job C record missing: <path>" and the script goes on.

(i)  JOB C vs JOB D, same first seed. For every arm of arms.tsv and every parameter: Job C's verdict word and its
     three-band counts (arm, and the in-job null beside it) next to Job D's, read from the two runs'
     graded/verdicts.json (where paper1_jobC/grade.sbatch and paper1_jobD/grade.sbatch write the verdict tool's
     record); then the median ratio to the published value per region in each run, read from the per-seed
     artifacts (scav_rat under all three averages, every other parameter under the arithmetic one, the verdict
     average). Null arms have no verdict word; their medians are printed. Its header states the condition of the
     addendum (section 4): the table is withheld unless (ii) is PASS for every arm it checks.
(ii) REPRODUCTION CHECK. A10_leg_fs, A11_leg_null and every untrained null arm of arms.tsv (NULL among its
     overrides) should give Job C's values: A10/A11 run with the switch off exactly as in Job C, and the values of
     an untrained arm do not depend on the loss. Every per-seed regional ratio to the published value
     (6 parameters x 3 averages x every region) must agree with Job C's same arm and seed within 0.005. Printed per
     arm: the number of values, how many are bitwise equal, the largest absolute difference and PASS / FAIL;
     NOT EVALUATED when a record of either run is missing or a Job C chunk marker is not OK from --jobc-sha.
     When any checked arm is not PASS it adds the addendum's consequence (section 4): table (i) is withheld until
     the cause is found; the JSON records it as ii.table_i_withheld. Job D's verdicts against its own nulls do not
     depend on this check.

Adapted from scripts/slurm/paper1_pco2test/pco2_test.py. Changes against it:
  1. its P1-P4 report, CHECK 1, CHECK 2 and verdict words are replaced by (i) and (ii) above;
  2. kept readers: paper1_verdicts.Arm, load_by_seed, median_ratio (a parameter missing from a record is skipped,
     not raised) and compare_with_jobc, renamed compare_runs (a seed missing on either side is left out of the
     comparison and reported by the caller);
  3. Job C's markers are read for every chunk of every compared arm (pco2_test.py read the one marker of A1_fs
     chunk 0); a marker that is not OK makes that arm NOT EVALUATED instead of stopping the script;
  4. nothing it finds changes its exit code (always 0), and no exception escapes: one arm that cannot be read is
     reported and skipped.
"""
from __future__ import annotations

import argparse
import glob
import json
import os
import sys
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(_ROOT / "scripts" / "analysis"))
sys.path.insert(0, str(_ROOT / "src"))
try:
    import paper1_verdicts as V  # noqa: E402
    _IMPORT_ERROR = ""
except Exception as _e:  # noqa: BLE001 -- information only: reported, never raised
    V = None
    _IMPORT_ERROR = f"{type(_e).__name__}: {_e}"

INFO = "[information, not a verdict]"
GATE = "[reported, not a gate]"
REPRO_TOL = 0.005            # as pco2_test.py: half of the last printed decimal of a ratio (two decimals)
REPRO_ALWAYS = ("A10_leg_fs", "A11_leg_null")
LIST_MAX = 3                 # missing-record and problem lines printed per arm before a count
CKEY = dict(V.COLLAPSES) if V is not None else {}            # average name -> artifact key
CNAMES = [c for c, _ in V.COLLAPSES] if V is not None else []


def say(text: str, tag: str = INFO) -> None:
    for line in str(text).splitlines() or ["-"]:
        print(f"{line}  {tag}", flush=True)


def fmt(x, nd: int = 3) -> str:
    return "n/a" if x is None else f"{x:.{nd}f}"


def averages(p: str) -> list:
    return CNAMES if p == "scav_rat" else [V.VERDICT_COLLAPSE]


def read_arms(path: str) -> list:
    """(TAG, NULL_TAG, override tokens) of every row, read as lib.sh reads arms.tsv (comment lines skipped)."""
    rows = []
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            if line.startswith("#") or not line.strip():
                continue
            f = line.rstrip("\n").split("\t")
            rows.append((f[0], f[1] if len(f) > 1 else "-", f[2].split() if len(f) > 2 else []))
    return rows


def load_json(path: str, who: str):
    try:
        with open(path, encoding="utf-8") as fh:
            return json.load(fh)
    except (OSError, ValueError) as e:
        say(f"  {who} record missing: {path} ({type(e).__name__})")
        return None


def load_by_seed(run_dir: str, seeds: list) -> tuple:
    """As pco2_test.py: the one artifact of each seed, and the paths that are missing or unreadable."""
    out, bad = {}, []
    for s in seeds:
        pat = os.path.join(run_dir, f"*_seed{s}_*.json")
        fs = glob.glob(pat)
        if len(fs) != 1:
            bad.append(f"{pat} ({len(fs)} artifacts)")
            continue
        try:
            with open(fs[0], encoding="utf-8") as fh:
                out[s] = json.load(fh)
        except (OSError, ValueError) as e:
            bad.append(f"{fs[0]} ({type(e).__name__})")
    return out, bad


def median_ratio(arm, p: str, cname: str, leg: str):
    """As pco2_test.py: median over the valid seeds of the regional value / the published value."""
    xs = []
    for s in arm.valid:
        pv = (arm.records[s].get("params") or {}).get(p) or {}
        v, pub = (pv.get(CKEY[cname]) or {}).get(leg), pv.get("joint_carroll_published")
        if V._finite(v) and V._finite(pub) and pub != 0:
            xs.append(v / pub)
    return V._median(xs)


def compare_runs(jd: dict, jc: dict, seeds: list, legs: list) -> dict:
    """As pco2_test.py's compare_with_jobc: every per-seed regional value of Job D against Job C's same seed, as
    a ratio to the published value. Seeds missing on either side are left out (the caller reports them)."""
    max_ratio, max_native, worst, n, n_round, n_bitwise, problems = 0.0, {}, None, 0, 0, 0, []
    for s in seeds:
        if s not in jd or s not in jc:
            continue
        a, b = jd[s], jc[s]
        for p in V.PARAMS:
            pa, pb = (a.get("params") or {}).get(p) or {}, (b.get("params") or {}).get(p) or {}
            pub = pa.get("joint_carroll_published")
            if pub != pb.get("joint_carroll_published") or not V._finite(pub) or pub == 0:
                problems.append(f"seed {s} {p}: published value differs or missing ({pub} vs "
                                f"{pb.get('joint_carroll_published')})")
                continue
            for c in CNAMES:
                for leg in legs:
                    va, vb = (pa.get(CKEY[c]) or {}).get(leg), (pb.get(CKEY[c]) or {}).get(leg)
                    if not (V._finite(va) and V._finite(vb)):
                        problems.append(f"seed {s} {p} {c} {leg}: not finite ({va}, {vb})")
                        continue
                    n += 1
                    n_bitwise += int(va == vb)
                    d = abs(va / pub - vb / pub)
                    n_round += int(round(va / pub, 2) != round(vb / pub, 2))
                    max_native[p] = max(max_native.get(p, 0.0), abs(va - vb))
                    if worst is None or d > max_ratio:
                        max_ratio = d
                        worst = f"seed {s} {p} {c} {leg}: Job D {va / pub:.6f} vs Job C {vb / pub:.6f}"
    ok = not problems and n > 0 and max_ratio < REPRO_TOL
    return {"n_values": n, "n_bitwise_equal": n_bitwise, "n_differ_at_2_decimals": n_round,
            "max_abs_diff_ratio": max_ratio, "max_abs_diff_native": max_native, "worst": worst,
            "problems": problems, "reproduced": ok}


def jobc_markers(root: str, tag: str, n_chunks: int, sha: str) -> list:
    """Job C's chunk markers of one arm: the first line of each must read "OK <sha> ..." (lib.sh p1_mark)."""
    bad = []
    for c in range(n_chunks):
        f = os.path.join(root, "markers", f"{tag}_c{c}.status")
        try:
            with open(f, encoding="utf-8") as fh:
                first = fh.readline().split()
        except OSError:
            bad.append(f"Job C record missing: {f}")
            continue
        if len(first) < 2 or first[0] != "OK" or not first[1].startswith(sha):
            bad.append(f"Job C marker {f}: '{' '.join(first)}' (expected OK from {sha})")
    return bad


# ---------------------------------------------------------------- (i) the two runs side by side
def count_rows(arm_res, key: str, cname: str):
    """The three-band rows (k, n, k0, n0 per band) behind one verdict key of a verdicts.json arm entry."""
    if not arm_res:
        return None
    try:
        if key.startswith("diatomgraz."):
            return arm_res["diatomgraz_legs"][key.split(".", 1)[1]]["rows"]
        return arm_res["params"][key]["collapses"][cname]["aggregate"]
    except (KeyError, TypeError):
        return None


def fmt_rows(rows) -> str:
    try:
        bands = "/".join(f"{r['band']:.2f}" for r in rows)
        k = "/".join(str(r["k"]) for r in rows)
        k0 = "/".join(str(r["k0"]) for r in rows)
        return f"{bands}: {k} of {rows[0]['n']} (null {k0} of {rows[0]['n0']})"
    except (KeyError, TypeError, IndexError, ValueError):
        return "n/a"


def arm_medians(run_dir: str, seeds: list, who: str):
    """{parameter: {average: {region: median ratio}}} of one arm directory; None when it has no record."""
    if not os.path.isdir(run_dir):
        say(f"  {who} record missing: {run_dir}")
        return None
    # paper1_verdicts.Arm reads every *.json of the directory before it drops other seeds: skip a directory that
    # holds none of these seeds (the CPU check's seeds 100-101 against Job C's 200-249) instead of reading it.
    if not any(glob.glob(os.path.join(run_dir, f"*_seed{s}_*.json")) for s in seeds):
        say(f"  {who} record missing: {run_dir} (none of the {len(seeds)} seeds)")
        return None
    arm = V.Arm(run_dir, seeds)
    if len(arm.present) != len(seeds):
        say(f"  {who} record missing: {run_dir} ({len(arm.present)} of {len(seeds)} seeds present)")
    if not arm.present:
        return None
    return {p: {c: {leg: median_ratio(arm, p, c, leg) for leg in arm.aois} for c in averages(p)}
            for p in V.PARAMS}


def fmt_medians(m, p: str, c: str) -> str:
    reg = ((m or {}).get(p) or {}).get(c) or {}
    return " ".join(f"{leg[:5]} {fmt(x)}" for leg, x in reg.items()) or "n/a"


def part_i(a, rows: list, seeds: list) -> dict:
    say(f"== (i) JOB C vs JOB D, first seed {seeds[0]}: verdict words and counts from graded/verdicts.json; "
        "median ratio to the published value per region from the artifacts; withheld (addendum section 4) unless "
        "the REPRODUCTION CHECK (ii) below is PASS for every arm it checks")
    vd = load_json(os.path.join(a.root, "graded", "verdicts.json"), "Job D")
    vc = load_json(os.path.join(a.jobc_root, "graded", "verdicts.json"), "Job C")
    for who, v in (("Job C", vc), ("Job D", vd)):
        if v:
            a10 = v.get("a10_rule") or {}
            say(f"  {who}: root {v.get('root')}, tree {v.get('tree')}, seeds {v.get('seeds')}, all gates passed "
                f"{v.get('all_gates_passed')}, A10 passes {a10.get('A10_passes')} (graded {a10.get('graded')})")
    out = {}
    for tag, nul, _ in rows:
        try:
            ad = ((vd or {}).get("arms") or {}).get(tag)
            ac = ((vc or {}).get("arms") or {}).get(tag)
            say(f"-- {tag}" + (f" (null {nul})" if nul != "-" else " (untrained null: no verdict word)"))
            mc = arm_medians(os.path.join(a.jobc_root, tag), seeds, "Job C")
            md = arm_medians(os.path.join(a.root, tag), seeds, "Job D")
            rec = {"null": nul, "words": {}, "counts": {}, "median_ratio": {"jobC": mc, "jobD": md}}
            if nul != "-":
                have = set(((ad or {}).get("diatomgraz_legs") or {})) | set(((ac or {}).get("diatomgraz_legs") or {}))
                keys = [(p, p) for p in V.PARAMS if p != "diatomgraz"]
                keys += [(f"diatomgraz.{leg}", "diatomgraz") for leg in V.LEGS if leg in have]
                for key, p in keys:
                    wc = ((ac or {}).get("verdicts") or {}).get(key, "n/a")
                    wd = ((ad or {}).get("verdicts") or {}).get(key, "n/a")
                    rec["words"][key] = {"jobC": wc, "jobD": wd}
                    say(f"  {key:<27} word   Job C: {wc}  |  Job D: {wd}")
                    for c in averages(p):
                        rc, rd = count_rows(ac, key, c), count_rows(ad, key, c)
                        rec["counts"][f"{key}.{c}"] = {"jobC": rc, "jobD": rd}
                        say(f"  {'':27} {c[:5]:<5}  Job C {fmt_rows(rc)}  |  Job D {fmt_rows(rd)}")
            for p in V.PARAMS:
                for c in averages(p):
                    say(f"  {p:<10} median ratio to published, {c[:5]:<5}: Job C {fmt_medians(mc, p, c)}  |  "
                        f"Job D {fmt_medians(md, p, c)}")
            out[tag] = rec
        except Exception as e:  # noqa: BLE001 -- one unreadable arm is reported, the others still print
            say(f"  {tag}: not compared ({type(e).__name__}: {e})")
    return out


# ---------------------------------------------------------------- (ii) the reproduction check
def part_ii(a, rows: list, seeds: list) -> dict:
    tags = [t for t, _, _ in rows]
    todo = [t for t in REPRO_ALWAYS if t in tags]
    todo += [t for t, _, ov in rows if "NULL" in ov and t not in todo]
    say(f"== (ii) REPRODUCTION CHECK: {', '.join(todo)}: every per-seed regional ratio to the published value "
        f"within {REPRO_TOL} of Job C's same arm and seed", GATE)
    out, outcomes = {}, []
    for tag in todo:
        try:
            jd, bad_d = load_by_seed(os.path.join(a.root, tag), seeds)
            jc, bad_c = load_by_seed(os.path.join(a.jobc_root, tag), seeds)
            missing = ([f"Job C record missing: {b}" for b in bad_c] + [f"Job D record missing: {b}" for b in bad_d]
                       + jobc_markers(a.jobc_root, tag, a.expect_chunks, a.jobc_sha))
            for m in missing[:LIST_MAX]:
                say(f"  {tag}: {m}", GATE)
            if len(missing) > LIST_MAX:
                say(f"  {tag}: and {len(missing) - LIST_MAX} more missing records or markers", GATE)
            legs = []
            for recs in (jd, jc):
                for s in sorted(recs):
                    legs = list(recs[s].get("aois") or [])
                    if legs:
                        break
                if legs:
                    break
            c = compare_runs(jd, jc, seeds, legs)
            if c["problems"] or (c["n_values"] > 0 and c["max_abs_diff_ratio"] >= REPRO_TOL):
                outcome = "FAIL"
            elif missing or c["n_values"] == 0:
                outcome = "NOT EVALUATED"
            else:
                outcome = "PASS"
            worst = f" ({c['worst']})" if c["worst"] else ""
            say(f"  {tag:<16} {c['n_values']} values, bitwise equal {c['n_bitwise_equal']}, differing at two "
                f"decimals {c['n_differ_at_2_decimals']}; largest absolute difference "
                f"{c['max_abs_diff_ratio']:.3g}{worst} -> {outcome}", GATE)
            if c["max_abs_diff_native"]:
                say(f"  {'':16} largest absolute difference, native units: "
                    + "; ".join(f"{p} {v:.3g}" for p, v in c["max_abs_diff_native"].items()), GATE)
            for pr in c["problems"][:LIST_MAX]:
                say(f"  {tag}: PROBLEM {pr}", GATE)
            if len(c["problems"]) > LIST_MAX:
                say(f"  {tag}: and {len(c['problems']) - LIST_MAX} more problems", GATE)
        except Exception as e:  # noqa: BLE001 -- one unreadable arm is reported, the others still run
            say(f"  {tag}: not compared ({type(e).__name__}: {e})", GATE)
            c, missing, outcome = {}, [], "NOT EVALUATED"
        out[tag] = dict(c, outcome=outcome, missing=missing)
        outcomes.append(outcome)
    overall = "FAIL" if "FAIL" in outcomes else "NOT EVALUATED" if "NOT EVALUATED" in outcomes else "PASS"
    say(f"  -> REPRODUCTION CHECK {overall}: " + ", ".join(f"{t} {o}" for t, o in zip(todo, outcomes)), GATE)
    notpass = [f"{t} {o}" for t, o in zip(todo, outcomes) if o != "PASS"]
    if notpass:
        say(f"  {', '.join(notpass)}: the Job D addendum (section 4) withholds the JOB C vs JOB D table (i) above "
            "until the cause is found", GATE)
    return {"arms": out, "overall": overall, "tolerance": REPRO_TOL, "table_i_withheld": bool(notpass)}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--root", required=True, help="the Job D root, jobD_<sha>_s<first seed>")
    ap.add_argument("--jobc-root", required=True, help="Job C's root with the same first seed, jobC_fcb42eb_s<seed>")
    ap.add_argument("--jobc-sha", required=True, help="Job C's tree, which its chunk markers must name")
    ap.add_argument("--arms-tsv", required=True)
    ap.add_argument("--seeds", required=True, help="e.g. 200-249")
    ap.add_argument("--expect-chunks", type=int, default=5)
    ap.add_argument("--json", help="machine-readable copy of everything printed")
    a = ap.parse_args(argv)
    if V is None:
        say(f"### compare_jobC.py stopped early: cannot import paper1_verdicts ({_IMPORT_ERROR})")
        return 0
    seeds = V.parse_seeds(a.seeds)
    rows = read_arms(a.arms_tsv)
    say(f"### compare_jobC.py: Job D {a.root} against Job C {a.jobc_root} (tree {a.jobc_sha}), seeds "
        f"{seeds[0]}-{seeds[-1]} (n={len(seeds)}), {len(rows)} arms")
    res = {"root": a.root, "jobc_root": a.jobc_root, "jobc_sha": a.jobc_sha,
           "seeds": [seeds[0], seeds[-1], len(seeds)]}
    res["i"] = part_i(a, rows, seeds)
    res["ii"] = part_ii(a, rows, seeds)
    if a.json:
        try:
            txt = json.dumps(res, indent=1, sort_keys=True, default=list)   # whole text first: no partial file
            with open(a.json, "w", encoding="utf-8") as fh:
                fh.write(txt + "\n")
            say(f"  written {a.json}")
        except (OSError, TypeError, ValueError) as e:
            say(f"  could not write {a.json} ({type(e).__name__}: {e})")
    say(f"### compare_jobC.py done: reproduction check {res['ii']['overall']}")
    return 0


if __name__ == "__main__":
    try:
        main()
    except BaseException as e:  # noqa: BLE001 -- information only: nothing may escape or set an exit code
        say(f"### compare_jobC.py stopped early: {type(e).__name__}: {e}")
    sys.exit(0)
