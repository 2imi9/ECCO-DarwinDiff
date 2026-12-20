#!/bin/bash -l
#SBATCH --account=SLURM_ACCOUNT
#SBATCH -p cpu
# (one node of the original cluster was excluded here)
#SBATCH -c 1
#SBATCH --mem=2G
#SBATCH -t 0:10:00
#SBATCH -J p1-stage
#SBATCH --export=NONE
#SBATCH -o /scratch/USER/paper1rerun/logs/p1-stage_%j.out
# Paper-1 rerun (#257): stage the read-only inputs into the code tree ONCE, before any array.
# One process: copies go to a temporary name and are renamed into place; the md5 manifest
# (data/P1_STAGE.md5) is written the same way, then verified. Array tasks only verify it
# (lib.sh p1_verify_data) and never copy, so no task can read a partially written input.
#   ssh CLUSTER 'cd /scratch/USER/paper1rerun/tree_<sha> && sbatch --wait scripts/slurm/paper1_jobA/stage.sbatch'
set -uo pipefail
P1_TREE=${SLURM_SUBMIT_DIR:?}
cd "$P1_TREE" || exit 3
[ -f GIT_SHA ] || { echo "NOT A STAGED TREE (no GIT_SHA)"; exit 3; }
# shellcheck disable=SC1091
source scripts/slurm/paper1_jobA/lib.sh
p1_stage_data "$P1_TREE" || exit 3
p1_verify_data "$P1_TREE" || exit 3
echo "[stage] verified $(date -u +%F_%T) tree=$(cat GIT_SHA)"; cat "$P1_TREE/$P1_MANIFEST_REL"
