"""scripts/analysis/paper1_verdicts.py: the statistics the paper-1 pre-registration specifies.

Synthetic counts and synthetic artifact directories only; no runner, no torch. The two worked
examples are the reviewer's: one-sided Fisher on the two counts passes 7/50 vs 0/50 and fails
19/50 vs 10/50, which is the opposite of what the legacy binomial-with-floor test says for each.
"""
from __future__ import annotations

import importlib.util
import json
import math
from pathlib import Path

import pytest

_ROOT = Path(__file__).resolve().parents[1]
_spec = importlib.util.spec_from_file_location(
    "paper1_verdicts", _ROOT / "scripts" / "analysis" / "paper1_verdicts.py")
V = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(V)

CARROLL = {"alpfe": 0.92831, "scav_rat": 6.0e-7, "Smallgrow": 0.66098, "Biggrow": 0.43148,
           "diatomgraz": 0.83003, "R_PICPOC": 0.04245}
LEGS = ("eqpac", "natlsubpolar", "southernoceanpac")


# ----------------------------------------------------------------------------- statistics
def test_fisher_7_of_50_vs_0_of_50_passes() -> None:
    p = V.fisher_one_sided(7, 50, 0, 50)
    assert p < 0.01
    assert p == pytest.approx(math.prod((50 - i) / (100 - i) for i in range(7)), rel=1e-12)


def test_fisher_6_of_50_vs_0_of_50_fails() -> None:
    assert 0.01 < V.fisher_one_sided(6, 50, 0, 50) < 0.02


def test_fisher_19_of_50_vs_10_of_50_fails() -> None:
    p = V.fisher_one_sided(19, 50, 10, 50)
    assert 0.01 < p < 0.05


def test_the_legacy_binomial_disagrees_on_both_examples() -> None:
    """Why the verdict is not taken from pooler_audit / verify_run (documentation test)."""
    def binom_ge(k, n, p):
        return sum(math.comb(n, i) * p ** i * (1 - p) ** (n - i) for i in range(k, n + 1))
    assert binom_ge(7, 50, 3 / 50) > 0.01            # floor 3/n: legacy fails 7 vs 0
    assert binom_ge(19, 50, 10 / 50) < 0.01           # point rate: legacy passes 19 vs 10


def test_fisher_tails_and_two_sided() -> None:
    assert V.fisher_one_sided(0, 50, 7, 50, "less") == pytest.approx(
        V.fisher_one_sided(7, 50, 0, 50, "greater"))
    assert V.fisher_two_sided(25, 50, 25, 50) == pytest.approx(1.0)
    assert V.fisher_two_sided(7, 50, 0, 50) == pytest.approx(2 * V.fisher_one_sided(7, 50, 0, 50))
    with pytest.raises(ValueError):
        V.fisher_one_sided(1, 50, 1, 50, "two")


def test_wilson() -> None:
    lo, hi = V.wilson(0, 50)
    assert lo == 0.0 and hi == pytest.approx(0.0713, abs=1e-3)
    lo, hi = V.wilson(25, 50)
    assert lo == pytest.approx(0.366, abs=1e-3) and hi == pytest.approx(0.634, abs=1e-3)


def test_mcnemar_exact() -> None:
    a, b = set(range(7)), set()
    assert V.mcnemar_exact(a, b, range(50)) == (7, 0, pytest.approx(2 / 128))
    assert V.mcnemar_exact(a, a, range(50))[2] == 1.0


def _rows(ps):
    return [{"P": p, "P_below": 1.0} for p in ps]


def test_verdict_words() -> None:
    assert V.verdict_word(_rows([0.001, 0.001, 0.001]))["word"] == V.RECOVERED
    assert V.verdict_word(_rows([0.5, 0.001, 0.001]))["word"] == V.THRESHOLD_DEP
    assert V.verdict_word(_rows([0.001, 0.02, 0.001]))["word"] == V.NOT_RECOVERED
    assert V.collapse_rule({"arithmetic": "recovered", "geometric": "recovered",
                            "median": "recovered"}) == "recovered"
    assert V.collapse_rule({"arithmetic": "recovered", "geometric": "not recovered",
                            "median": "recovered"}).startswith("collapse-dependent")


# ----------------------------------------------------------------------------- artifacts
def _artifact(seed, passing, *, aois=LEGS, gs=False, mld=False, clamp=0, nonfinite=False):
    """passing: {param: set of legs within 2% of Carroll}; others at 3x Carroll."""
    params = {}
    for p, pub in CARROLL.items():
        legs = passing.get(p, set())
        vals = {a: pub * (1.02 if a in legs else 3.0) for a in aois}
        if nonfinite and p == "alpfe":
            vals[aois[0]] = float("nan")
        params[p] = {"joint_carroll_published": pub, "per_aoi_recovered": vals,
                     "per_aoi_recovered_geom": dict(vals), "per_aoi_recovered_median": dict(vals),
                     "per_aoi_log_sd": {a: 0.1 for a in aois}}
    per = {a: {"clamped_total": clamp, "nonfinite_total": 0, "zero_final_cells": {}}
           for a in aois}
    return {"seed": seed, "aois": list(aois), "params": params, "loss_final": 1.0,
            "param_bounds": {"Smallgrow": [0.2, 10.0]}, "param_log_scale": "",
            "growth_as_times": True, "dt_days": 0.125, "n_steps": 400,
            "global_scalar": gs, "use_mld_channel": mld, "use_darwin_ic": True,
            "dinn_n_input_channels": 7, "clamp_counter": {"enabled": True, "per_aoi": per}}


def _write_arm(root, tag, n_pass, *, param="alpfe", legs=("eqpac", "natlsubpolar"), seeds=50,
               drop=(), chunks=5, **kw):
    d = root / tag
    d.mkdir(parents=True)
    for s in range(seeds):
        if s in drop:
            continue
        passing = {param: set(legs)} if s < n_pass else {}
        a = _artifact(s, passing, **{k: v for k, v in kw.items() if k != "clamped_seeds"})
        if s in kw.get("clamped_seeds", ()):
            for v in a["clamp_counter"]["per_aoi"].values():
                v["clamped_total"] = 3
        (d / f"run_seed{s}_x.json").write_text(json.dumps(a))
    (root / "markers").mkdir(exist_ok=True)
    for c in range(chunks):
        (root / "markers" / f"{tag}_c{c}.status").write_text("OK abc123 job 1\n")


def _grade(root, rows, seeds=50, chunks=5):
    tsv = root / "arms.tsv"
    tsv.write_text("".join(f"{a}\t{b}\t-\n" for a, b in rows))
    status = root / "verify.txt"
    status.write_text("".join(f"{a} 0\n" for a, _ in rows))
    return V.grade_job(str(root), str(tsv), list(range(seeds)), chunks, "abc123",
                       V.read_verify_status(str(status)))


def _fs_null(tmp_path, k, k0, **kw):
    _write_arm(tmp_path, "A1_fs", k, **kw.get("arm", {}))
    _write_arm(tmp_path, "A2_null", k0, **kw.get("null", {}))
    return _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-")])


def test_end_to_end_7_vs_0_recovered(tmp_path) -> None:
    res = _fs_null(tmp_path, 7, 0)
    a = res["arms"]["A1_fs"]
    assert a["graded"] and res["all_gates_passed"]
    assert a["params"]["alpfe"]["collapses"]["arithmetic"]["aggregate"][1]["k"] == 7
    assert a["verdicts"]["alpfe"] == "recovered"
    assert a["verdicts"]["R_PICPOC"] == "not recovered"
    low = a["params"]["alpfe"]["alpfe_le_0.30"]
    assert (low["k"], low["k0"]) == (7, 0)


def test_end_to_end_19_vs_10_not_recovered(tmp_path) -> None:
    res = _fs_null(tmp_path, 19, 10)
    assert res["arms"]["A1_fs"]["verdicts"]["alpfe"] == "not recovered"


def test_below_null(tmp_path) -> None:
    res = _fs_null(tmp_path, 0, 12)
    assert res["arms"]["A1_fs"]["params"]["alpfe"]["collapses"]["arithmetic"]["below_null"]


def test_one_leg_is_not_a_pass_on_three_aois(tmp_path) -> None:
    res = _fs_null(tmp_path, 30, 0, arm={"legs": ("eqpac",)})
    assert res["arms"]["A1_fs"]["params"]["alpfe"]["collapses"]["arithmetic"]["aggregate"][1]["k"] == 0


def test_diatomgraz_per_leg_against_the_same_null_leg(tmp_path) -> None:
    res = _fs_null(tmp_path, 20, 0, arm={"param": "diatomgraz", "legs": ("eqpac",)})
    a = res["arms"]["A1_fs"]
    assert a["diatomgraz_legs"]["eqpac"]["label"] == "leg-level signal"
    assert a["diatomgraz_legs"]["natlsubpolar"]["label"] == "not recovered"
    assert a["params"]["diatomgraz"]["verdict"] is None          # aggregate never a verdict
    assert a["verdicts"]["diatomgraz.eqpac"] == "leg-level signal"


def test_n49_is_descriptive_with_denominator_50(tmp_path) -> None:
    res = _fs_null(tmp_path, 20, 0, arm={"drop": (49,)})
    a = res["arms"]["A1_fs"]
    assert not a["graded"] and a["descriptive_only"]
    row = a["params"]["alpfe"]["collapses"]["arithmetic"]["aggregate"][1]
    assert (row["k"], row["n"]) == (20, 50)
    assert a["verdicts"]["alpfe"].startswith("NOT GRADED, descriptive only")
    assert not res["all_gates_passed"]


def test_nonfinite_seed_is_not_counted_and_not_graded(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    p = tmp_path / "A1_fs" / "run_seed0_x.json"
    p.write_text(json.dumps(_artifact(0, {"alpfe": {"eqpac", "natlsubpolar"}}, nonfinite=True)))
    _write_arm(tmp_path, "A2_null", 0)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-")])
    a = res["arms"]["A1_fs"]
    assert a["n_valid"]["arm"] == 49 and a["descriptive_only"]
    assert a["params"]["alpfe"]["collapses"]["arithmetic"]["aggregate"][1]["k"] == 19
    assert a["clean"]["seeds_nonfinite"] == 1


def test_clean_rule_needs_48_of_50_without_clamp(tmp_path) -> None:
    res = _fs_null(tmp_path, 20, 0, arm={"clamped_seeds": (1, 2)})
    assert res["arms"]["A1_fs"]["clean"]["clean"]
    for d in ("A1_fs", "A2_null", "markers"):
        for f in (tmp_path / d).iterdir():
            f.unlink()
        (tmp_path / d).rmdir()
    res = _fs_null(tmp_path, 20, 0, arm={"clamped_seeds": (1, 2, 3)})
    a = res["arms"]["A1_fs"]
    assert not a["clean"]["clean"] and a["clean"]["clean_seeds"] == 47
    assert a["verdicts"]["alpfe"].startswith("NOT QUOTED")


def test_missing_or_failed_marker_refuses(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    (tmp_path / "markers" / "A1_fs_c3.status").write_text("FAIL abc123 artifact check\n")
    (tmp_path / "markers" / "A1_fs_c4.status").unlink()
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-")])
    g = " ".join(res["arms"]["A1_fs"]["gates_failed"])
    assert "chunk 3: marker FAIL" in g and "chunk 4: no marker" in g
    assert res["arms"]["A1_fs"]["verdicts"]["alpfe"] == "NOT GRADED"


def test_marker_from_another_tree_refuses(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    (tmp_path / "markers" / "A1_fs_c0.status").write_text("OK deadbee job 1\n")
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-")])
    assert not res["arms"]["A1_fs"]["graded"]


def test_null_identity_refuses_architecture_mismatch(tmp_path) -> None:
    res = _fs_null(tmp_path, 20, 0, null={"mld": True})
    a = res["arms"]["A1_fs"]
    assert not a["identity"]["ok"] and not a["graded"]
    assert any("use_mld_channel" in m for m in a["identity"]["mismatches"])


def test_a3_against_a2_is_a_labelled_exception(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A3_gs", 5, gs=True)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A3_gs", "A2_null")])
    a3 = res["arms"]["A3_gs"]
    assert a3["identity"]["ok"] and a3["identity"]["exception"]
    assert a3["verdicts"]["alpfe"] == "contrast only (no matched null)"
    c = res["a3_contrast"]["alpfe"]
    assert (c["A1_k"], c["A3_k"]) == (20, 5)
    assert c["label"] == "per-cell field load-bearing"


def test_global_scalar_null_for_a_per_cell_arm_is_refused(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0, gs=True)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-")])
    assert not res["arms"]["A1_fs"]["identity"]["ok"]


def test_dt_agreement(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A9_dt0625", 19)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A9_dt0625", "A2_null")])
    assert res["dt_agreement"]["alpfe"]["label"] == "agree"
    for d in tmp_path.iterdir():
        if d.is_dir():
            for f in d.iterdir():
                f.unlink()
            d.rmdir()
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A9_dt0625", 3)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A9_dt0625", "A2_null")])
    assert res["dt_agreement"]["alpfe"]["label"] == "DT-sensitive"


def test_a10_rule(tmp_path) -> None:
    d10, d11 = tmp_path / "A10_leg_fs", tmp_path / "A11_leg_null"
    d10.mkdir()
    d11.mkdir()
    (tmp_path / "markers").mkdir()
    for s in range(50):
        good = {"alpfe": set(LEGS), "R_PICPOC": set(LEGS), "scav_rat": {"southernoceanpac"}}
        (d10 / f"r_seed{s}_x.json").write_text(json.dumps(_artifact(s, good if s < 46 else {})))
        (d11 / f"r_seed{s}_x.json").write_text(json.dumps(_artifact(s, {})))
    for t in ("A10_leg_fs", "A11_leg_null"):
        for c in range(5):
            (tmp_path / "markers" / f"{t}_c{c}.status").write_text("OK abc123\n")
    res = _grade(tmp_path, [("A10_leg_fs", "A11_leg_null"), ("A11_leg_null", "-")])
    r = res["a10_rule"]
    assert r["A10_passes"] and r["scav_rat.SO.geometric"]["k"] == 46
    assert "consequence" not in r


def test_bonferroni_is_stricter(tmp_path) -> None:
    res = _fs_null(tmp_path, 9, 0)          # P(9 vs 0) ~ 1.5e-3: passes 0.01, fails 0.00125
    assert res["arms"]["A1_fs"]["verdicts"]["alpfe"] == "recovered"
    assert res["bonferroni_A1"]["alpfe"] != "recovered"


def test_compare_jobs(tmp_path) -> None:
    ra = _fs_null(tmp_path / "a", 20, 0)
    rb = _fs_null(tmp_path / "b", 18, 0)
    rc = _fs_null(tmp_path / "c", 45, 0)
    assert V.compare_jobs(ra, rb)["A1_fs"]["alpfe"]["replicated"]
    assert not V.compare_jobs(ra, rc)["A1_fs"]["alpfe"]["replicated"]


def test_cli_writes_json_and_exit_code(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 7)
    _write_arm(tmp_path, "A2_null", 0)
    (tmp_path / "arms.tsv").write_text("A1_fs\tA2_null\t-\nA2_null\t-\tNULL\n")
    (tmp_path / "v.txt").write_text("A1_fs 0\nA2_null 0\n")
    out = tmp_path / "v.json"
    rc = V.main(["grade", "--root", str(tmp_path), "--arms-tsv", str(tmp_path / "arms.tsv"),
                 "--seeds", "0-49", "--tree-sha", "abc123", "--verify-status",
                 str(tmp_path / "v.txt"), "--json", str(out)])
    assert rc == 0 and json.loads(out.read_text())["arms"]["A1_fs"]["verdicts"]["alpfe"] == "recovered"
    (tmp_path / "v.txt").write_text("A1_fs 8\nA2_null 0\n")
    assert V.main(["grade", "--root", str(tmp_path), "--arms-tsv", str(tmp_path / "arms.tsv"),
                   "--seeds", "0-49", "--tree-sha", "abc123", "--verify-status",
                   str(tmp_path / "v.txt")]) == 2


def test_a1_not_clean_is_quoted_only_via_a_clean_agreeing_a9(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20, clamped_seeds=(1, 2, 3))
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A9_dt0625", 19)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A9_dt0625", "A2_null")])
    assert res["arms"]["A1_fs"]["verdicts"]["alpfe"].startswith("NOT QUOTED")
    assert res["a1_via_a9"]["alpfe"].startswith("quotable via A9")


def _a10_rows(tmp_path, n_good) -> dict:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A11_leg_null", 0)
    _write_arm(tmp_path, "A10_leg_fs", 0)
    good = {"alpfe": set(LEGS), "R_PICPOC": set(LEGS), "scav_rat": {"southernoceanpac"}}
    for s in range(n_good):
        (tmp_path / "A10_leg_fs" / f"run_seed{s}_x.json").write_text(json.dumps(_artifact(s, good)))
    return _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"),
                             ("A10_leg_fs", "A11_leg_null"), ("A11_leg_null", "-")])


def test_failed_a10_blocks_every_verdict_and_the_exit_code(tmp_path) -> None:
    res = _a10_rows(tmp_path / "ok", 46)
    assert res["arms"]["A1_fs"]["verdicts"]["alpfe"] == "recovered"
    bad = _a10_rows(tmp_path / "bad", 44)
    assert "consequence" in bad["a10_rule"]
    assert all(v.startswith("NOT QUOTED, A10 failed")
               for a in bad["arms"].values() for v in a["verdicts"].values())
    root = tmp_path / "bad"
    assert V.main(["grade", "--root", str(root), "--arms-tsv", str(root / "arms.tsv"), "--seeds",
                   "0-49", "--tree-sha", "abc123", "--verify-status", str(root / "verify.txt")]) == 3
    assert not V.compare_jobs(bad, res)["A1_fs"]["alpfe"]["replicated"]


def test_dt_agreement_needs_a_graded_a9(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A9_dt0625", 20, drop=(49,))
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A9_dt0625", "A2_null")])
    assert res["dt_agreement"]["alpfe"]["label"] == "A9 not graded"
    assert not res["dt_agreement"]["alpfe"]["agree"]


def test_a3_contrast_needs_a_quotable_a1(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20, clamped_seeds=(1, 2, 3))
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A3_gs", 5, gs=True)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A3_gs", "A2_null")])
    assert res["a3_contrast"]["alpfe"]["label"] == "no contrast established"


def test_compare_jobs_needs_a_clean_job_a_and_all_scav_collapses(tmp_path) -> None:
    ra = _fs_null(tmp_path / "a", 20, 0, arm={"clamped_seeds": (1, 2, 3)})
    rb = _fs_null(tmp_path / "b", 18, 0)
    out = V.compare_jobs(ra, rb)["A1_fs"]
    assert not out["alpfe"]["replicated"]
    sa = _fs_null(tmp_path / "c", 20, 0, arm={"param": "scav_rat"})
    sb = _fs_null(tmp_path / "d", 18, 0, arm={"param": "scav_rat"})
    assert V.compare_jobs(sa, sb)["A1_fs"]["scav_rat"]["replicated"]


# ----------------------------------------------------------------------------- rail rule (2026-12-17)
def _railed_arm(root, tag, n_railed, n_inside=0):
    """alpfe at its upper bound of 1.0 (1.077x Carroll) on n_railed seeds, 2% off Carroll on n_inside."""
    _write_arm(root, tag, 0)
    for f in (root / tag).iterdir():
        a = json.loads(f.read_text())
        a["param_bounds"] = {"alpfe": [0.05, 1.0]}
        v = 1.0 if a["seed"] < n_railed else 0.947 if a["seed"] < n_railed + n_inside else 0.2
        for _, key in V.COLLAPSES:
            a["params"]["alpfe"][key] = {leg: v for leg in LEGS}
        f.write_text(json.dumps(a))


def test_passes_at_the_bound_are_not_a_recovery(tmp_path) -> None:
    _railed_arm(tmp_path, "A1_fs", 45)
    _railed_arm(tmp_path, "A2_null", 0)
    a = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-")])["arms"]["A1_fs"]
    assert a["params"]["alpfe"]["verdict"] == "recovered"          # the old rule is blind to it
    assert a["rails"]["alpfe"] | {"legs_at_bound": 135, "legs": 150, "k_not_at_bound": 0} == a["rails"]["alpfe"]
    assert a["verdicts"]["alpfe"].startswith("AT THE BOUND")


def test_a_recovery_that_survives_without_the_railed_seeds_stands(tmp_path) -> None:
    for r in ("a", "b"):
        _railed_arm(tmp_path / r, "A1_fs", 10, 30)
        _railed_arm(tmp_path / r, "A2_null", 0)
    ra, rb = (_grade(tmp_path / r, [("A1_fs", "A2_null"), ("A2_null", "-")]) for r in ("a", "b"))
    assert ra["arms"]["A1_fs"]["verdicts"]["alpfe"] == "recovered"
    assert V.compare_jobs(ra, rb)["A1_fs"]["alpfe"]["replicated"]


def test_compare_jobs_refuses_a_railed_verdict(tmp_path) -> None:
    for r in ("a", "b"):
        _railed_arm(tmp_path / r, "A1_fs", 45)
        _railed_arm(tmp_path / r, "A2_null", 0)
    ra, rb = (_grade(tmp_path / r, [("A1_fs", "A2_null"), ("A2_null", "-")]) for r in ("a", "b"))
    assert not V.compare_jobs(ra, rb)["A1_fs"]["alpfe"]["replicated"]


def test_dt_partner_is_found_by_its_prefix(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20)
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A9_dtcheck", 19)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A9_dtcheck", "A2_null")])
    assert res["dt_agreement"]["alpfe"]["label"] == "agree"


def test_a_coarser_a9_cannot_vouch_for_an_unclean_a1(tmp_path) -> None:
    _write_arm(tmp_path, "A1_fs", 20, clamped_seeds=(1, 2, 3))
    _write_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A3_gs", 0, gs=True)
    _write_arm(tmp_path, "A9_dtcheck", 19)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A3_gs", "A2_null"),
                            ("A9_dtcheck", "A2_null")])
    assert "a1_via_a9" not in res
    assert res["arms"]["A1_fs"]["verdicts"]["alpfe"].startswith("NOT QUOTED")
    assert res["a3_contrast"]["alpfe"]["label"] == "no contrast established"


def test_every_path_names_the_bound(tmp_path) -> None:
    _railed_arm(tmp_path, "A1_fs", 45)
    _railed_arm(tmp_path, "A2_null", 0)
    _write_arm(tmp_path, "A3_gs", 0, gs=True)
    res = _grade(tmp_path, [("A1_fs", "A2_null"), ("A2_null", "-"), ("A3_gs", "A2_null")])
    assert res["bonferroni_A1"]["alpfe"].startswith("AT THE BOUND")
    assert res["a3_contrast"]["alpfe"]["label"] == "no contrast established"
    v = res["arms"]["A1_fs"]["seed_variance"]["alpfe"]["eqpac"]
    assert v["median_ratio"] == pytest.approx(1 / CARROLL["alpfe"])
