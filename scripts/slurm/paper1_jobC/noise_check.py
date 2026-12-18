"""Forward-only checks of TWIN_NOISE and the per-seed targets (no training). Run by check.sbatch in an A18/A19-like
environment with NB23_SEEDS set. Mode `dump F.pt`: save every loss at the untrained start and at the truth.
Mode `noise`: check the noise itself. Exit 1 on any failure."""
import sys
from pathlib import Path

import torch

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts" / "analysis"))
import paper1_rerun_probe as P  # noqa: E402

mode, arg, runner = sys.argv[1], sys.argv[2], Path(sys.argv[3])
R = P.import_runner(runner)
truth = R.CARROLL_VALUES.to(R.device)


def losses(b):
    pt = truth.view(-1, 1, 1, 1).expand(len(R.PARAM_NAMES), R.N_SEEDS, b["H"], b["W"]).contiguous()
    with torch.no_grad():
        return R.aoi_loss(b, P.untrained_params(R, b))[0].cpu(), R.aoi_loss(b, pt)[0].cpu()


res = {b["key"]: losses(b) for b in R.bundles}
for k, (u, t) in res.items():
    print(f"[noise_check] {k}: untrained {u.tolist()}  truth {t.tolist()}")
if mode == "dump":
    torch.save(res, arg)
    sys.exit(0)

f, bad = R.TWIN_NOISE, []
for ai, b in enumerate(R.bundles):
    m = b["mask_dev"].cpu()
    for fi, name in enumerate(R._TWIN_NOISE_FIELDS):
        eta = R._red_noise(b["H"], b["W"], m, ai, fi)
        rms = eta[:, m].pow(2).mean(1).sqrt()
        if not torch.allclose(rms, torch.ones_like(rms), atol=1e-5):
            bad.append(f"{b['key']}/{name}: rms {rms.tolist()}")
        if R.N_SEEDS > 1 and torch.equal(eta[0], eta[1]):
            bad.append(f"{b['key']}/{name}: two seeds share one realisation")
    for name in R._TWIN_NOISE_FIELDS:
        t = b["chl_z"][name] if name.startswith("Chl") else b.get(name)
        if t is None or (t.dim() == 2 and not bool(t[b["mask_dev"]].any())):
            print(f"[noise_check] {b['key']}/{name}: no target here (absent or neutral)")
        elif t.dim() != 3 or t.shape[0] != R.N_SEEDS:
            bad.append(f"{b['key']}/{name}: not per seed, shape {tuple(t.shape)}")
    if not bool((res[b["key"]][1] > 1e-4).all()):
        bad.append(f"{b['key']}: loss at the truth is ~0, so the noise did not reach the loss")
    # One seed's loss must not depend on the other seeds' targets: swap two seeds' noisy targets.
    pt = truth.view(-1, 1, 1, 1).expand(len(R.PARAM_NAMES), R.N_SEEDS, b["H"], b["W"]).contiguous()
    c = dict(b)
    for name in R._TWIN_NOISE_FIELDS:
        if b.get(name) is not None and not name.startswith("Chl") and b[name].dim() == 3:
            c[name] = b[name].flip(0)
    c["chl_z"] = {k: (v.flip(0) if v.dim() == 3 else v) for k, v in b["chl_z"].items()}
    with torch.no_grad():
        sw = R.aoi_loss(c, pt)[0].cpu()
    if not torch.allclose(sw.flip(0), res[b["key"]][1], rtol=1e-4):
        bad.append(f"{b['key']}: per-seed losses do not follow their own targets: {sw.tolist()}")
print(f"[noise_check] noise={f} " + ("OK" if not bad else "FAIL"))
for x in bad:
    print("  " + x)
sys.exit(1 if bad else 0)
