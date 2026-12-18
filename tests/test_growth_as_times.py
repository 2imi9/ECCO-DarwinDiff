"""GROWTH_AS_TIMES (issue #257) and the runner's DT_DAYS, ported for the 0-D emulator study
(scripts/analysis/emu0d/DEVIATIONS.md D-ORCH-3).

Three guarantees, each a test below:

* **Flag unset is the legacy box, bitwise.** The module's growth expressions before the port are
  rebuilt by reversing the port's exact text edits (``_REVERSE_PORT``) and executed as a second
  module. With the flag off, step, integrate, ``npp_from_state`` and
  ``phytoplankton_process_rates`` of the two modules agree with ``torch.equal`` (float32 and
  float64, Eppley on and off, one cell and a batched grid). Paper 1 and every other user of the
  runner depend on this.
* **Flag on reads the growth pair and the three fixed growth constants as times in days:**
  mu = 1/x. The flagged forward equals the legacy forward given the reciprocals.
* **Invalid values are refused.** The runner accepts GROWTH_AS_TIMES only as "0" (or unset) and
  "1", and DT_DAYS only as a positive finite number; unset DT_DAYS is exactly 0.25. The runner's
  own statements are executed here against a fake environment (the runner itself needs AICR data
  to import).
"""

from __future__ import annotations

import ast
import contextlib
import math
import re
import types
from collections.abc import Iterator
from pathlib import Path

import pytest
import torch

import darwindiff.carroll6_5pft_2layer as c2l
from darwindiff.carroll6 import CARROLL_VALUES
from darwindiff.carroll6_5pft import MU_DEFAULT_DIATOM, MU_DEFAULT_PROLL, MU_DEFAULT_SYN

_ROOT = Path(__file__).resolve().parents[1]
_MODULE_SRC = Path(c2l.__file__)
_RUNNER = _ROOT / "scripts" / "run_v3.0_joint_multi_aoi.py"
_I_SMALL, _I_BIG = 2, 3  # Smallgrow, Biggrow in the 6-vector

_HDR = "    mu_diatom, mu_lge, mu_syn, mu_proLL, mu_proHL = max_growth_rates(params)\n"
_OLD_HDR = "    mu_proHL = params[I_SMALLGROW]\n    mu_lge = params[I_BIGGROW]\n"
# (text after the port, the same text before it). Applied in order; each must occur exactly once.
_REVERSE_PORT: tuple[tuple[str, str], ...] = (
    # npp_from_state
    (_HDR + "    f_fe = DFe_1 / (DFe_1 + K_FE)\n",
     _OLD_HDR + "    f_fe = DFe_1 / (DFe_1 + K_FE)\n"),
    ("        mu_diatom * P_diatom\n", "        MU_DEFAULT_DIATOM * P_diatom\n"),
    ("        + mu_syn * P_syn\n", "        + MU_DEFAULT_SYN * P_syn\n"),
    ("        + mu_proLL * P_proLL\n", "        + MU_DEFAULT_PROLL * P_proLL\n"),
    # phytoplankton_process_rates
    (_HDR + "    growth = torch.stack(", "    growth = torch.stack("),
    ("            mu_diatom * f_fe * light_field * gamma_t * phyto[0],",
     "            MU_DEFAULT_DIATOM * f_fe * light_field * gamma_t * phyto[0],"),
    ("            mu_lge * f_fe * light_field * gamma_t * phyto[1],",
     "            params[I_BIGGROW] * f_fe * light_field * gamma_t * phyto[1],"),
    ("            mu_syn * f_fe * light_field * gamma_t * phyto[2],",
     "            MU_DEFAULT_SYN * f_fe * light_field * gamma_t * phyto[2],"),
    ("            mu_proLL * f_fe * light_field * gamma_t * phyto[3],",
     "            MU_DEFAULT_PROLL * f_fe * light_field * gamma_t * phyto[3],"),
    ("            mu_proHL * f_fe * light_field * gamma_t * phyto[4],",
     "            params[I_SMALLGROW] * f_fe * light_field * gamma_t * phyto[4],"),
    ("\n        mu_diatom * f_fe * light_field * gamma_t\n",
     "\n        MU_DEFAULT_DIATOM * f_fe * light_field * gamma_t\n"),
    # carroll6_5pft_2layer_step
    (_HDR + "    g_diatom", _OLD_HDR + "    g_diatom"),
    ("    growth_diatom = mu_diatom * f_fe", "    growth_diatom = MU_DEFAULT_DIATOM * f_fe"),
    ("    growth_syn    = mu_syn    * f_fe", "    growth_syn    = MU_DEFAULT_SYN    * f_fe"),
    ("    growth_proLL  = mu_proLL  * f_fe", "    growth_proLL  = MU_DEFAULT_PROLL  * f_fe"),
)


@pytest.fixture(scope="module")
def legacy() -> types.ModuleType:
    """The 2-layer module with the port reversed: the growth law as it was before the flag."""
    src = _MODULE_SRC.read_text(encoding="utf-8")
    for new, old in _REVERSE_PORT:
        assert src.count(new) == 1, f"port text not found exactly once: {new!r}"
        src = src.replace(new, old)
    assert "= max_growth_rates(" not in src
    for name in ("mu_diatom", "mu_syn", "mu_proLL"):
        assert name not in src, name
    mod = types.ModuleType("_c2l_before_growth_as_times")
    mod.__file__ = str(_MODULE_SRC)
    exec(compile(src, str(_MODULE_SRC), "exec"), mod.__dict__)
    return mod


@contextlib.contextmanager
def _set(mod: types.ModuleType, **values: object) -> Iterator[None]:
    saved = {k: getattr(mod, k) for k in values}
    try:
        for k, v in values.items():
            setattr(mod, k, v)
        yield
    finally:
        for k, v in saved.items():
            setattr(mod, k, v)


def _state0(dtype: torch.dtype) -> torch.Tensor:
    """The 15-tracer state of tests/test_carroll6_5pft_2layer.py."""
    return torch.tensor([
        5.0e-4, 0.4, 0.3, 0.02, 0.001, 0.65,
        0.5, 0.025, 2050.0 * 1.025, 2350.0 * 1.025,
        5.0e-4, 0.05, 0.003, 2150.0 * 1.025, 2400.0 * 1.025,
    ], dtype=dtype)


def _cases(dtype: torch.dtype) -> list[tuple[torch.Tensor, torch.Tensor, torch.Tensor]]:
    """(state0, params, T): one cell at Carroll, and a [3, 2] grid with per-cell parameters
    inside range L (u uniform in +-ln 1.5) and a per-cell temperature."""
    g = torch.Generator().manual_seed(257)
    one = (_state0(dtype), CARROLL_VALUES.to(dtype), torch.tensor(27.0, dtype=dtype))
    s0 = _state0(dtype)[:, None, None].expand(15, 3, 2).clone()
    u = (torch.rand((6, 3, 2), generator=g, dtype=dtype) * 2.0 - 1.0) * math.log(1.5)
    params = CARROLL_VALUES.to(dtype)[:, None, None] * torch.exp(u)
    T = 5.0 + 25.0 * torch.rand((3, 2), generator=g, dtype=dtype)
    return [one, (s0, params, T)]


def _forward(mod: types.ModuleType, s0: torch.Tensor, params: torch.Tensor, T: torch.Tensor,
             dt: float, n_steps: int) -> dict[str, torch.Tensor]:
    final = mod.carroll6_5pft_2layer_integrate(s0, params, dt=dt, n_steps=n_steps, T=T,
                                               S=35.0, wind=7.0)
    rates = mod.phytoplankton_process_rates(final, params, T=T)
    return {"final": final, "npp": mod.npp_from_state(final, params, T=T),
            **{f"rates.{k}": v for k, v in rates.items()}}


def _assert_bitwise(a: torch.Tensor, b: torch.Tensor, what: str) -> None:
    """Exactly equal, value by value (a NaN must sit where the other has a NaN)."""
    torch.testing.assert_close(a, b, rtol=0.0, atol=0.0, equal_nan=True, msg=what)


# --------------------------------------------------------------------------- flag unset
def test_flag_defaults_off() -> None:
    assert c2l.GROWTH_AS_TIMES is False


def test_legacy_branch_returns_the_objects_the_inline_expressions_used() -> None:
    p = CARROLL_VALUES.double()
    with _set(c2l, GROWTH_AS_TIMES=False):
        mu = c2l.max_growth_rates(p)
    assert mu[0] is MU_DEFAULT_DIATOM and mu[2] is MU_DEFAULT_SYN and mu[3] is MU_DEFAULT_PROLL
    assert torch.equal(mu[1], p[_I_BIG]) and torch.equal(mu[4], p[_I_SMALL])


@pytest.mark.parametrize("dtype", [torch.float32, torch.float64])
@pytest.mark.parametrize("eppley", [False, True])
def test_flag_unset_reproduces_the_legacy_forward_bitwise(legacy: types.ModuleType,
                                                          dtype: torch.dtype,
                                                          eppley: bool) -> None:
    with _set(c2l, GROWTH_AS_TIMES=False, USE_EPPLEY_T=eppley), _set(legacy, USE_EPPLEY_T=eppley):
        for s0, params, T in _cases(dtype):
            new = _forward(c2l, s0, params, T, dt=0.25, n_steps=200)
            old = _forward(legacy, s0, params, T, dt=0.25, n_steps=200)
            assert new.keys() == old.keys()
            for k in new:
                assert new[k].dtype == old[k].dtype, k
                _assert_bitwise(new[k], old[k], k)


# --------------------------------------------------------------------------- flag on
def test_flag_on_gives_inverse_growth_rates() -> None:
    p = CARROLL_VALUES.double()
    with _set(c2l, GROWTH_AS_TIMES=True):
        mu = c2l.max_growth_rates(p)
    assert mu[0] == 1.0 / MU_DEFAULT_DIATOM
    assert mu[2] == 1.0 / MU_DEFAULT_SYN and mu[3] == 1.0 / MU_DEFAULT_PROLL
    assert torch.equal(mu[1], 1.0 / p[_I_BIG]) and torch.equal(mu[4], 1.0 / p[_I_SMALL])
    # The theta0 rates INTERP-ORCH-8 measured in the flagged box: 2.3176 and 1.5129 per day.
    assert float(mu[1]) == pytest.approx(2.3176, abs=5e-5)
    assert float(mu[4]) == pytest.approx(1.5129, abs=5e-5)


@pytest.mark.parametrize("dtype", [torch.float32, torch.float64])
def test_flag_on_is_the_legacy_box_given_reciprocal_growth(legacy: types.ModuleType,
                                                           dtype: torch.dtype) -> None:
    """mu = 1/x for the growth pair AND the three fixed growth constants: the flagged forward is
    the legacy forward run with every growth number replaced by its reciprocal."""
    inverted = {"MU_DEFAULT_DIATOM": 1.0 / MU_DEFAULT_DIATOM,
                "MU_DEFAULT_SYN": 1.0 / MU_DEFAULT_SYN,
                "MU_DEFAULT_PROLL": 1.0 / MU_DEFAULT_PROLL,
                "USE_EPPLEY_T": True}
    with _set(c2l, GROWTH_AS_TIMES=True, USE_EPPLEY_T=True), _set(legacy, **inverted):
        for s0, params, T in _cases(dtype):
            p_inv = params.clone()
            p_inv[_I_SMALL:_I_BIG + 1] = 1.0 / params[_I_SMALL:_I_BIG + 1]
            new = _forward(c2l, s0, params, T, dt=0.125, n_steps=100)
            old = _forward(legacy, s0, p_inv, T, dt=0.125, n_steps=100)
            for k in new:
                _assert_bitwise(new[k], old[k], k)


def test_flag_on_changes_the_forward() -> None:
    s0, params, T = _cases(torch.float64)[0]
    with _set(c2l, GROWTH_AS_TIMES=False):
        off = c2l.carroll6_5pft_2layer_integrate(s0, params, dt=0.125, n_steps=40, T=T)
    with _set(c2l, GROWTH_AS_TIMES=True):
        on = c2l.carroll6_5pft_2layer_integrate(s0, params, dt=0.125, n_steps=40, T=T)
    assert not torch.equal(on, off)
    assert torch.isfinite(on).all()


def test_keep_fixed_growth_rates_legacy_changes_only_the_fixed_rates() -> None:
    """The diagnostic switch: fixed constants back at their legacy rates, learned pair still times."""
    p = CARROLL_VALUES.double()
    saved = {k: getattr(c2l, k) for k in ("MU_DEFAULT_DIATOM", "MU_DEFAULT_SYN", "MU_DEFAULT_PROLL")}
    try:
        with _set(c2l, GROWTH_AS_TIMES=True):
            c2l.keep_fixed_growth_rates_legacy()
            mu = c2l.max_growth_rates(p)
    finally:
        for k, v in saved.items():
            setattr(c2l, k, v)
    assert mu[0] == pytest.approx(MU_DEFAULT_DIATOM, rel=1e-12)
    assert mu[2] == pytest.approx(MU_DEFAULT_SYN, rel=1e-12)
    assert mu[3] == pytest.approx(MU_DEFAULT_PROLL, rel=1e-12)
    assert torch.equal(mu[1], 1.0 / p[_I_BIG]) and torch.equal(mu[4], 1.0 / p[_I_SMALL])
    with _set(c2l, GROWTH_AS_TIMES=False), pytest.raises(ValueError, match="GROWTH_AS_TIMES"):
        c2l.keep_fixed_growth_rates_legacy()


def test_module_growth_goes_through_max_growth_rates_only() -> None:
    """No function but max_growth_rates reads a growth constant or the growth pair directly, so
    the flag cannot be applied in one place and missed in another."""
    tree = ast.parse(_MODULE_SRC.read_text(encoding="utf-8"))
    direct = {"MU_DEFAULT_DIATOM", "MU_DEFAULT_SYN", "MU_DEFAULT_PROLL", "I_SMALLGROW", "I_BIGGROW"}
    fns = [n for n in tree.body if isinstance(n, ast.FunctionDef)]
    assert "max_growth_rates" in {f.name for f in fns}
    for fn in fns:
        # keep_fixed_growth_rates_legacy only inverts the constants max_growth_rates reads (diagnostic).
        if fn.name in ("max_growth_rates", "keep_fixed_growth_rates_legacy"):
            continue
        used = {n.id for n in ast.walk(fn) if isinstance(n, ast.Name)} & direct
        assert not used, (fn.name, sorted(used))


# --------------------------------------------------------------------------- the runner
def _runner_tree() -> ast.Module:
    return ast.parse(_RUNNER.read_text(encoding="utf-8"), filename=str(_RUNNER))


def _growth_flag_nodes() -> list[ast.stmt]:
    """The runner's top-level statements that read GROWTH_AS_TIMES: read, refuse, set."""
    src = _RUNNER.read_text(encoding="utf-8")
    nodes = [n for n in ast.parse(src).body if n.lineno < 400
             and "GROWTH_AS_TIMES" in (ast.get_source_segment(src, n) or "")]
    assert len(nodes) == 3, [ast.dump(n)[:80] for n in nodes]
    return nodes


def _dt_nodes() -> list[ast.stmt]:
    body = _runner_tree().body
    idx = [i for i, n in enumerate(body) if isinstance(n, ast.Assign)
           and any(isinstance(t, ast.Name) and t.id == "DT" for t in n.targets)]
    assert len(idx) == 1, idx
    nodes = body[idx[0]:idx[0] + 2]
    assert isinstance(nodes[1], ast.If)
    return nodes


def _exec_runner(nodes: list[ast.stmt], env: dict[str, str]) -> dict[str, object]:
    ns: dict[str, object] = {"os": types.SimpleNamespace(environ=dict(env)),
                             "_layer2": types.SimpleNamespace()}
    exec(compile(ast.Module(body=nodes, type_ignores=[]), str(_RUNNER), "exec"), ns)
    return ns


@pytest.mark.parametrize("env,want", [({}, False), ({"GROWTH_AS_TIMES": "0"}, False),
                                      ({"GROWTH_AS_TIMES": "1"}, True)])
def test_runner_reads_the_growth_flag(env: dict[str, str], want: bool) -> None:
    ns = _exec_runner(_growth_flag_nodes(), env)
    assert ns["_layer2"].GROWTH_AS_TIMES is want


@pytest.mark.parametrize("value", ["true", "True", "yes", "2", "01", " 1", "1 ", ""])
def test_runner_refuses_an_invalid_growth_flag(value: str) -> None:
    with pytest.raises(ValueError, match="GROWTH_AS_TIMES"):
        _exec_runner(_growth_flag_nodes(), {"GROWTH_AS_TIMES": value})


def test_runner_dt_defaults_to_the_legacy_step_exactly() -> None:
    ns = _exec_runner(_dt_nodes(), {})
    assert type(ns["DT"]) is float and ns["DT"] == 0.25
    assert _exec_runner(_dt_nodes(), {"DT_DAYS": "0.125"})["DT"] == 0.125


@pytest.mark.parametrize("value", ["0", "-0.125", "nan", "inf", "abc", ""])
def test_runner_refuses_an_invalid_dt(value: str) -> None:
    with pytest.raises(ValueError):
        _exec_runner(_dt_nodes(), {"DT_DAYS": value})


def test_runner_growth_terms_go_through_max_growth_rates() -> None:
    """aoi_loss's PINN and Black et al. iron-export terms take their growth rates from the
    module (two calls), never from MU_DEFAULT_* or params_b[P.Smallgrow / P.Biggrow] directly."""
    src = _RUNNER.read_text(encoding="utf-8")
    assert "MU_DEFAULT" not in src
    fn = next(n for n in _runner_tree().body
              if isinstance(n, ast.FunctionDef) and n.name == "aoi_loss")
    calls = [n for n in ast.walk(fn) if isinstance(n, ast.Call)
             and isinstance(n.func, ast.Attribute) and n.func.attr == "max_growth_rates"]
    assert len(calls) == 2
    direct = [n for n in ast.walk(fn) if isinstance(n, ast.Subscript)
              and isinstance(n.slice, ast.Attribute) and n.slice.attr in ("Smallgrow", "Biggrow")]
    assert not direct


def test_no_script_reads_mu_default_off_the_runner() -> None:
    """The runner no longer imports MU_DEFAULT_*, so a script that reads them off the imported
    runner module (``R.MU_DEFAULT_DIATOM``) would raise AttributeError at run time. Two did
    (observation_design.py, two_anchor_realbox.py); both now read the 2-layer module."""
    pat = re.compile(r"\bR\.MU_DEFAULT_")
    offenders = []
    for path in sorted((_ROOT / "scripts").rglob("*.py")):
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        for i, line in enumerate(lines, 1):
            if pat.search(line):
                offenders.append(f"{path.relative_to(_ROOT)}:{i}")
    assert not offenders, offenders
