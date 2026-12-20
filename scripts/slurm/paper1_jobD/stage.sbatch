#!/bin/bash -l
#SBATCH --account=SLURM_ACCOUNT
#SBATCH -p cpu
# (one node of the original cluster was excluded here)
#SBATCH -c 1
#SBATCH --mem=8G
#SBATCH -t 0:20:00
#SBATCH -J p1-jobD-stage
#SBATCH --export=NONE
#SBATCH -o /scratch/USER/paper1rerun/logs/p1-jobD-stage_%j.out
# Paper-1 Job D (#257: Job C repeated with the atmospheric CO2 in micro-atm): stage the read-only inputs into the code
# tree ONCE, before the array. Design: docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md.
# A copy of paper1_pco2test/stage.sbatch. Changes against it:
#   1. job name p1-jobD-stage, log p1-jobD-stage_%j.out, this header and the path in the usage line;
#   2. sources scripts/slurm/paper1_jobD/lib.sh (its staging, manifest and verification are Job C's, unchanged).
# The switch pre-flight below is kept as it is.
# As paper1_jobA/stage.sbatch (used for Job C): the four small inputs (Daniels file, three IC caches) are copied
# from the snapshot into the tree under temporary names and renamed; the three target caches and the GEOTRACES
# file under $HOME/dd_data are NOT copied, only recorded and md5-verified against the pre-registered sums
# (paper1_jobA/inputs.md5). Then a read-only pre-flight of the switch: the cached apCO2 must be in atm, and
# x1e6 must put every finite value in [200, 600] micro-atm -- the same test the runner applies under
# PCO2_ATM_UATM=1 -- so a unit surprise fails here, on a CPU, not in a GPU task.
# Submit with the tree as working directory (see README in the commit message / report):
#   sbatch --parsable --chdir=/scratch/USER/paper1rerun/tree_<sha> /scratch/USER/paper1rerun/tree_<sha>/scripts/slurm/paper1_jobD/stage.sbatch
set -uo pipefail
P1_TREE=$(pwd -P)
[ -f "$P1_TREE/GIT_SHA" ] || { echo "NOT A STAGED TREE (no GIT_SHA in $P1_TREE): submit with --chdir=tree_<sha>"; exit 3; }
cd "$P1_TREE" || exit 3
# shellcheck disable=SC1091
source scripts/slurm/paper1_jobD/lib.sh || exit 3
grep -q 'PCO2_ATM_UATM = os.environ.get("PCO2_ATM_UATM", "0")' scripts/run_v3.0_joint_multi_aoi.py \
  || { echo "this tree's runner has no PCO2_ATM_UATM switch"; exit 3; }
p1_stage_data "$P1_TREE" || exit 3
p1_verify_data "$P1_TREE" || exit 3
echo "[stage] verified $(date -u +%F_%T) tree=$(cat GIT_SHA)"; cat "$P1_TREE/$P1_MANIFEST_REL"

module load miniforge3 >/dev/null 2>&1
# shellcheck disable=SC1090
source ~/dd_venv/bin/activate
export PYTHONPATH=$P1_TREE/src PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
echo "[preflight] cached atmospheric pCO2 (read-only)"
python - "$HOME/dd_data/ecco_darwin_v5/cache" <<'PY'
import sys
from pathlib import Path
import numpy as np
from darwindiff.safe_load import safe_torch_load
root, bad = Path(sys.argv[1]), []
for name in ("equatorial_pacific", "north_atlantic_subpolar", "southern_ocean_pacific"):
    f = root / f"eqpac_targets_{name}.pt"
    d = safe_torch_load(f, map_location="cpu")
    a = np.asarray(d["pco2_atm_field"])
    fin = a[np.isfinite(a)]
    conv = (a.astype(np.float64) * 1.0e6).astype(np.float32)
    cf = conv[np.isfinite(conv)]
    if fin.size == 0:
        print(f"  {name}: shape {a.shape}, no finite value")
        bad.append(f"{name}: no finite value")
        continue
    print(f"  {name}: shape {a.shape}, finite {fin.size}, NaN {a.size - fin.size}; "
          f"as cached [{fin.min():.6g}, {fin.max():.6g}]; x1e6 [{cf.min():.2f}, {cf.max():.2f}]")
    if not fin.max() < 0.01:
        bad.append(f"{name}: cached max {fin.max():.6g} is not in atm")
    elif cf.min() < 200.0 or cf.max() > 600.0:
        bad.append(f"{name}: x1e6 range [{cf.min():.2f}, {cf.max():.2f}] outside [200, 600] (the runner would refuse)")
print("[preflight] " + ("OK" if not bad else "FAIL"))
for b in bad:
    print("  " + b)
sys.exit(1 if bad else 0)
PY
rc=$?
[ "$rc" -eq 0 ] || { echo "PREFLIGHT FAILED (rc=$rc): do not submit the array"; exit 3; }
echo "[stage] done $(date -u +%F_%T)"
