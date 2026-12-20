#!/bin/bash -l
#SBATCH --account=SLURM_ACCOUNT
#SBATCH -p cpu
# (one node of the original cluster was excluded here)
#SBATCH -c 2
#SBATCH --mem=16G
#SBATCH -t 1:00:00
#SBATCH -J p1-jobD-grade
#SBATCH --export=NONE
#SBATCH -o /scratch/USER/paper1rerun/logs/GRADED_jobD_%j.log
# Argument: first seed, 200 (main) or 250 (replication; then also compared with the main run).
# Grades the paper-1 Job D (#257; Job C repeated with the atmospheric CO2 in micro-atm), server-side, so the result
# exists on disk without a session. Design: docs/findings/2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md.
# A copy of paper1_jobC/grade.sbatch. Changes against it:
#   1. job name p1-jobD-grade, log GRADED_jobD_%j.log; this header (also: the parameter defaults are this job's,
#      the durable-copy example names Job D);
#   2. sources scripts/slurm/paper1_jobD/lib.sh (arm table paper1_jobD/arms.tsv); root ${P1_JOBD}_s<first seed>;
#      the main-vs-replication comparison (first seed 250) reads ${P1_JOBD}_s200/graded/verdicts.json;
#   3. the log's first line names Job D;
#   4. NEW, after everything that decides the exit code, INFORMATION ONLY: scripts/slurm/paper1_jobD/compare_jobC.py
#      prints (i) JOB C vs JOB D, same first seed: per arm and parameter, the verdict words and counts of both
#      runs' graded/verdicts.json and the median ratio to the published value per region in each run; (ii) the
#      REPRODUCTION CHECK: A10_leg_fs, A11_leg_null and every untrained null arm, every per-seed regional ratio
#      within 0.005 of Job C's same arm and seed. Job C's root is ${P1_JOBC_REF}_s<first seed>. The CPU check
#      (P1_OUT, no first seed) points it at _s200, where the helper opens only graded/verdicts.json and the chunk
#      markers: no Job C artifact has the check's seeds 100-101, so (ii) compares no value there and ends NOT
#      EVALUATED. Every line of it says "information, not a verdict" or "reported, not a gate"; its exit code is
#      ignored and GRADE_FAILED is not touched after compare-jobs.
# Submit with --dependency=afterany:<array_id> from the same tree_<sha> as the array (run.sbatch).
#
# THE VERDICTS come from ONE tool, scripts/analysis/paper1_verdicts.py, which computes exactly
# what the pre-registration specifies (one-sided Fisher on arm vs in-job null counts, three
# collapses, all bands, diatomgraz legs, alpfe <=0.30 for arm and null, below-null, the clean-seed
# rule, Wilson intervals, the n=49 descriptive case, A1-vs-A9 and A1-vs-A3 McNemar, the A10 rule,
# Bonferroni sensitivity). Its JSON ($G/verdicts.json) is the machine-readable record.
#
# Gates, per arm, before anything is graded (each recorded in the verdict JSON):
#   * every chunk's artifact marker is OK from this tree (run.sbatch / lib.sh p1_run_chunk);
#     otherwise the arm is NOT GRADED, whatever JSONs exist;
#   * n == NEED for the arm and its null, else NOT GRADED (the tool prints the descriptive rows);
#   * verify_run --expect-seeds NEED [--baseline NULL] exit 0 (exit 8 = null under other bounds or
#     map). The exit code of every verify_run is passed to the verdict tool, which refuses
#     non-zero;
#   * null identity (grading.NULL_IDENTITY_KEYS); A3 vs A2 is the one labelled exception.
# The legacy graders (grade_recovery, pooler_audit) still run, unchanged, for continuity with
# earlier records. Their P values are NOT the prereg statistic and are never quoted as verdicts.
#
# Parameters (defaults = this job; the CPU check overrides them): P1_OUT (job root), P1_NEED
# (seeds per arm), P1_SEEDS (seed range), P1_NCHUNK (chunks per arm).
#
# DURABLE COPY (documented, NOT executed by this script; /scratch purges at 30 days). After
# reading the GRADED log, from the login node:
#   ssh CLUSTER 'sbatch -A SLURM_ACCOUNT -p cpu -c 1 -t 0:30:00 --wrap "rsync -a /scratch/USER/paper1rerun/jobD_<sha>_s<first seed>/ /work/GROUP/SLURM_ACCOUNT/runs/paper1rerun_jobD_s<first seed>_<YYYY-MM-DD>/"'
# and record the destination and `sacct` ids in the Job D record commit.
set -uo pipefail
P1_TREE=${SLURM_SUBMIT_DIR:?}
cd "$P1_TREE" || exit 3
# shellcheck disable=SC1091
source scripts/slurm/paper1_jobD/lib.sh
module load miniforge3 >/dev/null 2>&1
source ~/dd_venv/bin/activate
export PYTHONPATH=$P1_TREE/src PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=2 MKL_NUM_THREADS=2
S0=${1:-}
case $S0 in 200|250) ;; *) [ -n "${P1_OUT:-}" ] || { echo "first seed must be 200 or 250, got '$S0'"; exit 3; } ;; esac
S=${P1_OUT:-${P1_JOBD}_s$S0}
NEED=${P1_NEED:-50}
SEEDS=${P1_SEEDS:-$S0-$(( ${S0:-0} + 49 ))}
NCHUNK=${P1_NCHUNK:-5}
G=$S/graded
mkdir -p "$G"
VS=$G/verify_status.txt
: > "$VS"
P6=alpfe,scav_rat,Smallgrow,Biggrow,diatomgraz,R_PICPOC
GRADE_FAILED=0
echo "### paper-1 Job D (Job C with the atmospheric CO2 in micro-atm), graded $(date -u +%F_%T), tree $(cat GIT_SHA), root $S, n=$NEED, chunks=$NCHUNK, map=$P1_GROWTH_MAP"

mapfile -t TAGS < <(p1_tags)
verified_null=" "
for NUL in $(for t in "${TAGS[@]}"; do [ "$(p1_null_of "$t")" = "-" ] && echo "$t"; done); do
  n=$(ls "$S/$NUL"/*.json 2>/dev/null | wc -l)
  echo; echo "================ NULL $NUL (n=$n/$NEED)"
  if ! p1_markers_ok "$S" "$NUL" "$NCHUNK"; then echo "  ARTIFACT MARKERS NOT OK -- arms on it NOT GRADED"; GRADE_FAILED=2; continue; fi
  if [ "$n" -ne "$NEED" ]; then echo "  INCOMPLETE NULL ($n of $NEED seeds) -- arms on it NOT GRADED"; GRADE_FAILED=2; continue; fi
  python scripts/verify_run.py "$S/$NUL" --expect-seeds $NEED > "$G/${NUL}_verify.txt" 2>&1; vr=$?
  echo "$NUL $vr" >> "$VS"
  echo "  verify_run null: exit=$vr"
  if [ "$vr" -ne 0 ]; then echo "  VERIFY FAILED NULL -- NOT GRADED"; tail -20 "$G/${NUL}_verify.txt"; GRADE_FAILED=2; continue; fi
  python scripts/grade_recovery.py "$S/$NUL" --expect-seeds $NEED --params $P6 --json "$G/${NUL}_grade.json" || GRADE_FAILED=2
  verified_null="$verified_null$NUL "
done

for ARM in "${TAGS[@]}"; do
  NUL=$(p1_null_of "$ARM")
  [ "$NUL" = "-" ] && continue
  n=$(ls "$S/$ARM"/*.json 2>/dev/null | wc -l)
  echo; echo "================ $ARM vs $NUL (n=$n/$NEED)"
  case $ARM in A3_*) echo "  (architecture differs from its null: a contrast with A1, not a recovery claim)";; esac
  if ! p1_markers_ok "$S" "$ARM" "$NCHUNK"; then echo "  ARTIFACT MARKERS NOT OK -- NOT GRADED"; GRADE_FAILED=2; continue; fi
  if [ "$n" -ne "$NEED" ]; then echo "  INCOMPLETE ($n of $NEED seeds) -- NOT GRADED"; GRADE_FAILED=2; continue; fi
  case "$verified_null" in *" $NUL "*) ;; *) echo "  NULL $NUL NOT VERIFIED -- NOT GRADED"; GRADE_FAILED=2; continue;; esac
  python scripts/verify_run.py "$S/$ARM" --expect-seeds $NEED --baseline "$S/$NUL" > "$G/${ARM}_verify.txt" 2>&1; vr=$?
  echo "$ARM $vr" >> "$VS"
  echo "  verify_run arm vs null: exit=$vr"
  if [ "$vr" -ne 0 ]; then
    echo "  VERIFY FAILED -- NOT GRADED"; grep -E "X |BASELINE_MISMATCH|MIXED_ARM|exit" "$G/${ARM}_verify.txt" | head -20
    GRADE_FAILED=2; continue
  fi
  echo "  --- legacy graders (continuity only; their P values are not the prereg statistic)"
  for B in 0.35 0.40 0.45; do
    python scripts/grade_recovery.py "$S/$ARM" --expect-seeds $NEED --params $P6 --cal-max $B \
      --json "$G/${ARM}_grade_b$B.json" > "$G/${ARM}_grade_b$B.txt" 2>&1 || GRADE_FAILED=2
    python scripts/analysis/pooler_audit.py "$S/$ARM" --null "$S/$NUL" --band $B --legs \
      --json "$G/${ARM}_pooler_b$B.json" > "$G/${ARM}_pooler_b$B.txt" 2>&1; POOLER_RC=$?
    [ "$POOLER_RC" -eq 0 ] || { echo "  POOLER AUDIT FAILED (exit=$POOLER_RC) -- NOT GRADED"; GRADE_FAILED=2; }
  done
done

echo; echo "================ VERDICTS (scripts/analysis/paper1_verdicts.py; prereg §5-§7, §12)"
python scripts/analysis/paper1_verdicts.py grade --root "$S" --arms-tsv "$P1_ARMS_TSV" \
  --seeds "$SEEDS" --expect-chunks "$NCHUNK" --tree-sha "$(cat GIT_SHA)" --verify-status "$VS" \
  --json "$G/verdicts.json"
VR=$?
echo "  verdict tool exit=$VR (0 = every arm passed every gate; 2 = some arm refused or not graded; 3 = A10 failed, nothing may be quoted)"
[ "$VR" -eq 0 ] || GRADE_FAILED=$VR

if [ "$S0" = 250 ]; then
  echo; echo "================ MAIN RUN vs REPLICATION (compare-jobs)"
  python scripts/analysis/paper1_verdicts.py compare-jobs "${P1_JOBD}_s200/graded/verdicts.json" "$G/verdicts.json" \
    --json "$G/compare_s200_s250.json" || { echo "  COMPARE FAILED"; GRADE_FAILED=2; }
fi
# ---------------- NEW in Job D. INFORMATION ONLY: nothing below changes GRADE_FAILED or the exit code.
JC=${P1_JOBC_REF}_s${S0:-200}
echo "================ JOB C vs JOB D and the REPRODUCTION CHECK ($JC vs $S; scripts/slurm/paper1_jobD/compare_jobC.py) -- information, not a verdict"
python scripts/slurm/paper1_jobD/compare_jobC.py --root "$S" --jobc-root "$JC" --jobc-sha "$P1_JOBC_SHA" \
  --arms-tsv "$P1_ARMS_TSV" --seeds "$SEEDS" --expect-chunks "$NCHUNK" --json "$G/compare_jobC.json"
echo "  compare_jobC.py exit=$? (ignored: information, not a verdict)"
echo; echo "### GRADE_FAILED=$GRADE_FAILED  $(date -u +%F_%T)"
exit "$GRADE_FAILED"
