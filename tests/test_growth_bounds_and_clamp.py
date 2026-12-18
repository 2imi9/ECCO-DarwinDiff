"""Paper-1 rerun levers (#257): growth-bound override, clamp counter, arm-identity gates.

Guarantees, each pinned below:

* **Levers unset is the parent, bitwise.** ``DD_SMALLGROW_BOUNDS`` / ``DD_BIGGROW_BOUNDS``
  absent leave ``PARAM_BOUNDS`` and every forward exactly as the parent commit
  produced them (5d81bad, whose runtime code is 498c70d). Checked two ways: against the registry here, and, when ``DD_PARENT_SRC``
  names the parent's ``src/`` directory (the Slurm test job sets it from a ``git archive`` of
  the parent), by running the same forward cases under both trees in subprocesses and
  comparing with ``torch.equal``.
* **The bound lever moves exactly the parameter it names**, refuses malformed values, and is
  recorded (``BOUND_LEVERS``, ``param_bounds_record``).
* **The clamp counter does not change the forward.** The split step (pre-clamp + floor) is
  bitwise the floored step; ``clamp_counted_integrate`` returns bitwise the state
  ``carroll6_5pft_2layer_integrate`` returns; its counts equal an independent count.
* **Graders refuse to compare arms produced under different bounds.** ``verify_run`` flags a
  directory mixing arms (MIXED_ARM) and a null with other bounds (exit 8, BASELINE_MISMATCH);
  ``pooler_audit`` exits 2 on either.
"""

from __future__ import annotations

import importlib.util
import json
import os
import subprocess
import sys
from pathlib import Path

import pytest
import torch

import darwindiff.carroll6_5pft_2layer as c2l
from darwindiff.carroll6 import CARROLL_VALUES, PARAM_INDEX
from darwindiff.grading import ABSENT, identity, identity_mismatches

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
LEVERS = ("DD_ALPFE_HI", "DD_SMALLGROW_BOUNDS", "DD_BIGGROW_BOUNDS")


def _child_env(env: dict[str, str] | None, src: Path = SRC) -> dict[str, str]:
    child = dict(os.environ)
    for k in LEVERS + ("GROWTH_AS_TIMES",):
        child.pop(k, None)
    child["PYTHONPATH"] = str(src)
    child.update(env or {})
    return child


def _py(code: str, env: dict[str, str] | None = None, src: Path = SRC,
        check: bool = True) -> subprocess.CompletedProcess[str]:
    return subprocess.run([sys.executable, "-c", code], capture_output=True, text=True,
                          env=_child_env(env, src), check=check, cwd=str(ROOT))


_DUMP = ("import json;from darwindiff import carroll6 as c;"
         "print(json.dumps({'b': c.PARAM_BOUNDS.tolist(), 'mid': "
         "[c.prior_midpoint_offset(p) for p in c.PARAMS], "
         "'lev': getattr(c, 'BOUND_LEVERS', None)}))")


def _registry(env: dict[str, str] | None = None) -> dict:
    return json.loads(_py(_DUMP, env).stdout)


# --------------------------------------------------------------------------- bound lever
def test_growth_bound_lever_is_inert_when_unset() -> None:
    got = _registry()
    assert got["b"][PARAM_INDEX["Smallgrow"]] == [pytest.approx(0.10), pytest.approx(2.0)]
    assert got["b"][PARAM_INDEX["Biggrow"]] == [pytest.approx(0.10), pytest.approx(2.0)]
    assert got["lev"] == {k: None for k in LEVERS}


def test_growth_bound_lever_moves_only_its_parameter() -> None:
    base = _registry()
    for var, name in (("DD_SMALLGROW_BOUNDS", "Smallgrow"), ("DD_BIGGROW_BOUNDS", "Biggrow")):
        got = _registry({var: "0.2,10"})
        i = PARAM_INDEX[name]
        assert got["b"][i] == [pytest.approx(0.2), pytest.approx(10.0)]
        for j, (b, w) in enumerate(zip(base["b"], got["b"])):
            if j != i:
                assert b == w, f"{var} moved row {j}"
        assert got["lev"][var] == "0.2,10"
        # the prior midpoint follows the bounds: linear midpoint of 0.2-10 is 5.1
        carroll = float(CARROLL_VALUES[i])
        assert got["mid"][i] == pytest.approx(abs(5.1 - carroll) / carroll)


def test_both_growth_levers_together_match_the_owner_bounds() -> None:
    got = _registry({"DD_SMALLGROW_BOUNDS": "0.2,10", "DD_BIGGROW_BOUNDS": "0.2, 10"})
    for name in ("Smallgrow", "Biggrow"):
        assert got["b"][PARAM_INDEX[name]] == [pytest.approx(0.2), pytest.approx(10.0)]


@pytest.mark.parametrize("value", ["0.2", "0.2,10,3", "0,10", "-1,10", "10,0.2", "2,2",
                                   "0.2,inf", "nan,10", "a,b"])
def test_growth_bound_lever_refuses_malformed_values(value: str) -> None:
    out = _py("import darwindiff.carroll6", {"DD_SMALLGROW_BOUNDS": value}, check=False)
    assert out.returncode != 0
    assert "DD_SMALLGROW_BOUNDS" in out.stderr or "could not convert" in out.stderr


def test_param_bounds_record_is_the_registry_in_force() -> None:
    code = ("import json;from darwindiff import carroll6 as c;"
            "print(json.dumps([c.param_bounds_record(), c.PARAM_NAMES]))")
    rec, names = json.loads(_py(code, {"DD_BIGGROW_BOUNDS": "0.2,10"}).stdout)
    assert list(rec) == names
    assert rec["Biggrow"] == [0.2, 10.0]
    assert rec["Smallgrow"] == [0.1, 2.0]


# --------------------------------------------------------------------------- clamp counter
def _state0(dtype: torch.dtype) -> torch.Tensor:
    return torch.tensor([
        5.0e-4, 0.4, 0.3, 0.02, 0.001, 0.65,
        0.5, 0.025, 2050.0 * 1.025, 2350.0 * 1.025,
        5.0e-4, 0.05, 0.003, 2150.0 * 1.025, 2400.0 * 1.025,
    ], dtype=dtype)


def _batch(dtype: torch.dtype, growth: tuple[float, float]) -> tuple[torch.Tensor, ...]:
    """[15, 4, 3, 2] state and [6, 4, 3, 2] params: Carroll, scav_rat at its top bound, and
    two growth corners. With GROWTH_AS_TIMES=1 a growth time of 0.1 d is the stiff case."""
    g = torch.Generator().manual_seed(1216)
    s0 = _state0(dtype)[:, None, None, None].expand(15, 4, 3, 2).clone()
    p = CARROLL_VALUES.to(dtype)[:, None, None, None].expand(6, 4, 3, 2).clone()
    p[1, 1] = 3e-6
    p[2, 2], p[3, 2] = growth[0], growth[0]
    p[2, 3], p[3, 3] = growth[1], growth[0]
    T = 5.0 + 25.0 * torch.rand((3, 2), generator=g, dtype=dtype)
    return s0, p, T


@pytest.mark.parametrize("dtype", [torch.float32, torch.float64])
@pytest.mark.parametrize("gat", [False, True])
def test_split_step_is_the_floored_step(dtype: torch.dtype, gat: bool, monkeypatch) -> None:
    monkeypatch.setattr(c2l, "GROWTH_AS_TIMES", gat)
    s0, p, T = _batch(dtype, (0.1, 2.0))
    a = c2l.carroll6_5pft_2layer_step(s0, p, 0.25, T)
    b = c2l.carroll6_5pft_2layer_step_preclamp(s0, p, 0.25, T).clamp(min=0.0)
    assert torch.equal(a, b)


@pytest.mark.parametrize("dtype", [torch.float32, torch.float64])
@pytest.mark.parametrize("gat,dt,n", [(False, 0.25, 200), (True, 0.25, 200), (True, 0.125, 400)])
def test_counted_integrate_returns_the_same_state(dtype, gat, dt, n, monkeypatch) -> None:
    monkeypatch.setattr(c2l, "GROWTH_AS_TIMES", gat)
    s0, p, T = _batch(dtype, (0.1, 2.0))
    ref = c2l.carroll6_5pft_2layer_integrate(s0, p, dt=dt, n_steps=n, T=T)
    got, cnt = c2l.clamp_counted_integrate(s0, p, dt, n, T=T)
    torch.testing.assert_close(got, ref, rtol=0.0, atol=0.0, equal_nan=True)
    assert cnt["clamped"].shape == (15, 4)
    assert cnt["first_clamp_step"].shape == (4,)


def test_counts_match_an_independent_count(monkeypatch) -> None:
    monkeypatch.setattr(c2l, "GROWTH_AS_TIMES", True)
    s0, p, T = _batch(torch.float64, (0.1, 2.0))
    mask = torch.tensor([[1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=torch.float64)
    _, cnt = c2l.clamp_counted_integrate(s0, p, 0.25, 200, mask=mask, T=T)
    s = s0
    want = torch.zeros(15, 4, dtype=torch.int64)
    first = torch.zeros(4, dtype=torch.int64)
    for k in range(1, 201):
        pre = c2l.carroll6_5pft_2layer_step_preclamp(s, p, 0.25, T)
        neg = (pre < 0) & (mask > 0)
        want += neg.flatten(2).sum(2)
        hit = neg.flatten(2).sum(2).sum(0) > 0
        first = torch.where((first == 0) & hit, torch.full_like(first, k), first)
        s = pre.clamp(min=0.0)
    assert torch.equal(cnt["clamped"], want)
    assert torch.equal(cnt["first_clamp_step"], first)
    assert torch.equal(cnt["zero_final"], ((s == 0) & (mask > 0)).flatten(2).sum(2))
    # Carroll (member 0) is clamp-free; the 0.1 d growth corner under the time reading is not
    # (rerun plan section 3: growth corners {0.1, 2}^2 clamp at every DT >= 0.125).
    assert int(cnt["clamped"][:, 0].sum()) == 0
    assert int(cnt["clamped"][:, 2:].sum()) > 0


def test_counter_is_reported_per_field() -> None:
    assert len(c2l.TRACER_NAMES_2LAYER) == c2l.N_TRACERS_2LAYER
    assert c2l.TRACER_NAMES_2LAYER[c2l.I_DFE_1] == "DFe_1"
    assert c2l.TRACER_NAMES_2LAYER[c2l.I_PROHL] == "P_proHL"
    assert c2l.TRACER_NAMES_2LAYER[c2l.I_ALK_2] == "ALK_2"


def test_runner_counter_is_opt_in_and_after_training() -> None:
    """Static: CLAMP_COUNT defaults off, refuses junk, and the counter runs after the timed
    training loop and before the recovery report, writing `clamp_counter` and `param_bounds`."""
    src = (ROOT / "scripts" / "run_v3.0_joint_multi_aoi.py").read_text(encoding="utf-8")
    assert 'os.environ.get("CLAMP_COUNT", "0")' in src
    i_done = src.index('print(f"\\nDone in {elapsed')
    i_clamp = src.index("clamp_by_aoi[bundle[\"key\"]] = clamp_report(bundle, _pb)")
    i_report = src.index("# ============================== Recovery report")
    assert i_done < i_clamp < i_report
    assert '"param_bounds": param_bounds_record(),' in src
    assert '"clamp_counter": (' in src
    # the counter must never write back into training state
    block = src[i_clamp - 900:i_clamp + 200]
    assert "optimizer" not in block and ".backward(" not in block


# --------------------------------------------------------------------------- parent falsifier
_PARENT = os.environ.get("DD_PARENT_SRC", "")

_FWD = r"""
import json, math, sys, torch
import darwindiff.carroll6 as c
import darwindiff.carroll6_5pft_2layer as m
GATS = (False,) if sys.argv[2] == "legacy" else (False, True)
out = {"bounds": c.PARAM_BOUNDS}
g = torch.Generator().manual_seed(257)
st = torch.tensor([5.0e-4, 0.4, 0.3, 0.02, 0.001, 0.65, 0.5, 0.025, 2050.0*1.025,
                   2350.0*1.025, 5.0e-4, 0.05, 0.003, 2150.0*1.025, 2400.0*1.025])
theta = torch.randn(6, 5, 3, 2, generator=g) * 3.0
for ls in (None, "scav_rat", "Smallgrow,Biggrow"):
    out[f"bp.{ls}"] = c.bounded_params(theta, c.PARAM_BOUNDS, log_mask=c.log_mask_from_names(ls))
for dtype in (torch.float32, torch.float64):
    s0 = st.to(dtype)[:, None, None, None].expand(15, 5, 3, 2).clone()
    u = (torch.rand((6, 5, 3, 2), generator=g, dtype=dtype) * 2 - 1) * math.log(1.5)
    p = c.CARROLL_VALUES.to(dtype)[:, None, None, None] * torch.exp(u)
    p[2, 3], p[3, 3] = 0.1, 0.1
    p[2, 4], p[3, 4] = 10.0, 0.2
    T = 5.0 + 25.0 * torch.rand((3, 2), generator=g, dtype=dtype)
    for gat in GATS:
        for epp in (False, True):
            m.USE_EPPLEY_T = epp
            if hasattr(m, "GROWTH_AS_TIMES"):
                m.GROWTH_AS_TIMES = gat
            for dt, n in ((0.25, 200), (0.125, 400)):
                k = f"{dtype}.{gat}.{epp}.{dt}"
                out["step." + k] = m.carroll6_5pft_2layer_step(s0, p, dt, T)
                out["int." + k] = m.carroll6_5pft_2layer_integrate(s0, p, dt=dt, n_steps=n, T=T)
torch.save(out, sys.argv[1])
"""


def _fwd_pair(tmp_path: Path, parent: Path, mode: str) -> tuple[dict, dict]:
    files = {}
    for tag, src in (("parent", parent), ("head", SRC)):
        f = tmp_path / f"{tag}.pt"
        subprocess.run([sys.executable, "-c", _FWD, str(f), mode], env=_child_env(None, src),
                       check=True, capture_output=True, text=True, cwd=str(tmp_path))
        files[tag] = torch.load(f)
    return files["parent"], files["head"]


@pytest.mark.skipif(not _PARENT, reason="DD_PARENT_SRC (parent tree src/) not set")
def test_levers_unset_reproduce_the_parent_bitwise(tmp_path: Path) -> None:
    a, b = _fwd_pair(tmp_path, Path(_PARENT), "all")
    assert a.keys() == b.keys() and len(a) > 30
    for k in a:
        torch.testing.assert_close(b[k], a[k], rtol=0.0, atol=0.0, equal_nan=True, msg=k)


_PREPORT = os.environ.get("DD_PREPORT_SRC", "")


@pytest.mark.skipif(not _PREPORT, reason="DD_PREPORT_SRC (80a36e0 src/) not set")
def test_legacy_forward_reproduces_the_pre_port_code_bitwise(tmp_path: Path) -> None:
    """Flag and levers unset, head equals the code BEFORE the growth-time port (80a36e0), not
    only the reverse-edited reconstruction in test_growth_as_times.py. Uncompiled, forward."""
    a, b = _fwd_pair(tmp_path, Path(_PREPORT), "legacy")
    assert a.keys() == b.keys() and len(a) > 15
    for k in a:
        torch.testing.assert_close(b[k], a[k], rtol=0.0, atol=0.0, equal_nan=True, msg=k)


# --------------------------------------------------------------------------- grader gates
def _load_verify():
    spec = importlib.util.spec_from_file_location("_verify_run_gb", ROOT / "scripts" / "verify_run.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


V = _load_verify()
_AOIS = ("eqpac", "natlsubpolar", "southernoceanpac")
_OWNER = {"Smallgrow": [0.2, 10.0], "Biggrow": [0.2, 10.0]}


def _bounds(growth: dict | None = None) -> dict:
    b = {"alpfe": [0.05, 1.0], "scav_rat": [3e-8, 3e-6], "Smallgrow": [0.1, 2.0],
         "Biggrow": [0.1, 2.0], "diatomgraz": [0.05, 1.0], "R_PICPOC": [0.005, 1.5]}
    b.update(growth or {})
    return b


def _seed(seed: int, *, bounds: dict | None, dt: float = 0.125, n_steps: int = 400,
          gat: bool = True, log_scale: str = "") -> dict:
    params = {}
    for p in V.PARAMS:
        v = V.CARROLL[p]
        params[p] = {
            "joint_recovered": v, "joint_carroll_published": v,
            "per_aoi_recovered": {a: v for a in _AOIS},
            "per_aoi_recovered_geom": {a: v for a in _AOIS},
            "per_aoi_recovered_median": {a: v for a in _AOIS},
            "per_aoi_log_sd": {a: 0.1 for a in _AOIS},
        }
    d = {"seed": seed, "n_seeds_in_batch": 10, "params": params, "dt_days": dt,
         "n_steps": n_steps, "growth_as_times": gat, "param_log_scale": log_scale}
    if bounds is not None:
        d["param_bounds"] = bounds
    return d


def _write(d: Path, recs: list[dict]) -> Path:
    d.mkdir(parents=True, exist_ok=True)
    for r in recs:
        (d / f"seed{r['seed']}.json").write_text(json.dumps(r), encoding="utf-8")
    return d


def test_identity_helpers() -> None:
    a = identity({"param_bounds": _bounds(), "dt_days": 0.25})
    assert a["n_steps"] == ABSENT
    assert identity_mismatches(a, a) == []
    b = dict(a, param_bounds=_bounds(_OWNER))
    assert any(m.startswith("param_bounds") for m in identity_mismatches(a, b))
    # absent on both sides is not a mismatch; absent on one side is
    assert identity_mismatches({"x": ABSENT}, {"x": ABSENT}) == []
    assert identity_mismatches({"x": ABSENT}, {"x": 1}) != []


def test_verify_run_flags_a_directory_mixing_arms(tmp_path: Path) -> None:
    recs = [_seed(s, bounds=_bounds(_OWNER)) for s in range(9)]
    recs.append(_seed(9, bounds=_bounds(_OWNER), n_steps=200))  # a chunk run without N_STEPS
    res = V.verify_config_dir(_write(tmp_path / "a1", recs), expect_seeds=10)
    assert res["status"] == "DISCREPANCY"
    assert any("MIXED_ARM" in d and "n_steps" in d for d in res["discrepancies"])


def test_verify_run_accepts_a_consistent_arm(tmp_path: Path) -> None:
    res = V.verify_config_dir(
        _write(tmp_path / "a1", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)]), 10)
    assert res["status"] == "VERIFIED"
    assert res["identity"]["param_bounds"]["Smallgrow"] == [0.2, 10.0]


def _verify_cli(run: Path, null: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run([sys.executable, str(ROOT / "scripts" / "verify_run.py"), str(run),
                           "--baseline", str(null), "--expect-seeds", "10"],
                          capture_output=True, text=True, cwd=str(ROOT), check=False)


def test_verify_run_refuses_a_null_with_other_bounds(tmp_path: Path) -> None:
    run = _write(tmp_path / "a10", [_seed(s, bounds=_bounds(), dt=0.25, n_steps=200,
                                          gat=False) for s in range(10)])
    null = _write(tmp_path / "a2", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    out = _verify_cli(run, null)
    assert out.returncode == 8, out.stdout
    assert "BASELINE_MISMATCH" in out.stdout


def test_verify_run_refuses_a_null_with_another_bounding_map(tmp_path: Path) -> None:
    run = _write(tmp_path / "fs", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    null = _write(tmp_path / "nl", [_seed(s, bounds=_bounds(_OWNER),
                                          log_scale="Smallgrow,Biggrow") for s in range(10)])
    assert _verify_cli(run, null).returncode == 8


def test_verify_run_accepts_a_null_differing_only_in_dt(tmp_path: Path) -> None:
    """A9 (DT 0.0625) is read against A2 (DT 0.125): the untrained prior does not depend on DT."""
    run = _write(tmp_path / "a9", [_seed(s, bounds=_bounds(_OWNER), dt=0.0625, n_steps=800)
                                   for s in range(10)])
    null = _write(tmp_path / "a2", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    out = _verify_cli(run, null)
    assert out.returncode == 0, out.stdout


def test_verify_run_refuses_a_recorded_run_against_an_unrecorded_null(tmp_path: Path) -> None:
    run = _write(tmp_path / "fs", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    null = _write(tmp_path / "old", [_seed(s, bounds=None) for s in range(10)])
    assert _verify_cli(run, null).returncode == 8


def _pooler(run: Path, null: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run([sys.executable, str(ROOT / "scripts" / "analysis" / "pooler_audit.py"),
                           str(run), "--null", str(null), "--legs"],
                          capture_output=True, text=True, cwd=str(ROOT), check=False)


def test_pooler_audit_refuses_a_null_with_other_bounds(tmp_path: Path) -> None:
    run = _write(tmp_path / "a10", [_seed(s, bounds=_bounds()) for s in range(10)])
    null = _write(tmp_path / "a2", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    out = _pooler(run, null)
    assert out.returncode == 2
    assert "ARM IDENTITY" in out.stdout


def test_pooler_audit_passes_matched_bounds(tmp_path: Path) -> None:
    run = _write(tmp_path / "a1", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    null = _write(tmp_path / "a2", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    out = _pooler(run, null)
    assert out.returncode == 0, out.stdout + out.stderr


def test_contract_report_refuses_mismatched_bounds(tmp_path: Path) -> None:
    run = _write(tmp_path / "a1", [_seed(s, bounds=_bounds(_OWNER)) for s in range(10)])
    null = _write(tmp_path / "a11", [_seed(s, bounds=_bounds()) for s in range(10)])
    out = subprocess.run([sys.executable, str(ROOT / "scripts" / "analysis" / "contract_report.py"),
                          "--run", str(run), "--baseline", str(null)],
                         capture_output=True, text=True, cwd=str(ROOT), check=False)
    assert out.returncode == 1, out.stdout + out.stderr
    assert "ARM IDENTITY" in out.stdout
