#!/bin/bash -l
#SBATCH --account=SLURM_ACCOUNT
#SBATCH -p b200-batch
#SBATCH --gres=gpu:b200:1
#SBATCH --mem=250G
#SBATCH -t 1:30:00
#SBATCH -J p1-jobD
#SBATCH --array=0-99
#SBATCH --export=NONE
#SBATCH -o /scratch/USER/paper1rerun/logs/p1-jobD_%A_%a.out
# Paper-1 Job D (#257): Job C repeated with the atmospheric CO2 in micro-atm (lib.sh P1_NEW sets PCO2_ATM_UATM=1;
# A10/A11 exempt). Design: docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md.
# 20 arms (arms.tsv) x 5 chunks of 10 seeds. task = row*5 + chunk.
# A copy of paper1_jobC/run.sbatch. Changes against it (same Slurm resources):
#   1. job name p1-jobD, log p1-jobD_%A_%a.out, this header and the usage below;
#   2. the pre-registration test also requires docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md:
#      both files must exist and neither may contain "DRAFT, not frozen";
#   3. sources scripts/slurm/paper1_jobD/lib.sh; output root ROOT=${P1_JOBD}_s<first seed> (jobD_<sha>_s200 / _s250);
#   4. the P1_SMOKE refusal names Job D.
# The ONE argument is the first seed: 200 = main run (seeds 200-249), 250 = replication (250-299).
# Both design files must be committed before this is submitted. From the staged tree, after stage.sbatch and
# check.sbatch ran in the same tree, held on the check:
#   ssh CLUSTER 'cd /scratch/USER/paper1rerun/tree_<sha> && sbatch --dependency=afterok:<check job> scripts/slurm/paper1_jobD/run.sbatch 200'
set -uo pipefail
P1_TREE=${SLURM_SUBMIT_DIR:?}
cd "$P1_TREE" || exit 3
[ -f GIT_SHA ] || { echo "NOT A STAGED TREE (no GIT_SHA): submit from tree_<sha>"; exit 3; }
S0=${1:-}
case $S0 in 200|250) ;; *) echo "first seed must be 200 or 250, got '$S0'"; exit 3 ;; esac
# shellcheck disable=SC1091
PREREG=docs/findings/2026-12-17_prereg_paper1_corrected_rerun.md
[ -f "$PREREG" ] && ! grep -q "DRAFT, not frozen" "$PREREG" || { echo "pre-registration missing or still a draft"; exit 3; }
ADDENDUM=docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md
[ -f "$ADDENDUM" ] && ! grep -q "DRAFT, not frozen" "$ADDENDUM" || { echo "Job D addendum $ADDENDUM missing or still a draft"; exit 3; }
source scripts/slurm/paper1_jobD/lib.sh
module load miniforge3 cuda/13.1.1 >/dev/null 2>&1
source ~/dd_venv/bin/activate
export PYTHONPATH=$P1_TREE/src PYTHONDONTWRITEBYTECODE=1

I=${SLURM_ARRAY_TASK_ID:?}
mapfile -t TAGS < <(p1_tags)
[ "${#TAGS[@]}" -eq 20 ] || { echo "ARM TABLE HAS ${#TAGS[@]} ROWS, EXPECTED 20"; exit 3; }
A=$(( I / 5 )); K=$(( I % 5 ))
[ "$A" -lt "${#TAGS[@]}" ] || { echo "task $I beyond the arm table"; exit 3; }
TAG=${TAGS[$A]}
p1_verify_data "$P1_TREE" || exit 3
[ "$P1_GROWTH_MAP" = "$P1_GROWTH_MAP_FROZEN" ] \
  || { echo "P1_GROWTH_MAP=$P1_GROWTH_MAP is not the frozen setting $P1_GROWTH_MAP_FROZEN"; exit 3; }
[ "${P1_SMOKE:-0}" = 0 ] || { echo "P1_SMOKE set in a Job D task"; exit 3; }
ROOT=${P1_JOBD}_s$S0
if grep -qs "^OK " "$ROOT/markers/${TAG}_c$K.status"; then echo "chunk already OK: refusing to rerun $TAG c$K"; exit 3; fi
C0=$(( S0 + K * 10 ))
P1_COMPILE=1 p1_run_chunk "$TAG" "$K" "$ROOT" "$(seq -s, $C0 $(( C0 + 9 )))"
exit $?
