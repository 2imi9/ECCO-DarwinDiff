#!/bin/bash -l
#SBATCH --account=SLURM_ACCOUNT
#SBATCH -p cpu
# (one node of the original cluster was excluded here)
#SBATCH -c 2
#SBATCH --mem=32G
#SBATCH -t 3:00:00
#SBATCH -J p1-jobD-check
#SBATCH --export=NONE
#SBATCH -o /scratch/USER/paper1rerun/logs/p1-jobDcheck_%j.out
# CPU checks before Job D is submitted. No training; nothing it prints is a result.
#   1. unit tests; 2. (a) with the switch off the Job D runner's losses equal those of Job C's tree fcb42eb, bit for
#   bit, on A1, the twin and the legacy arm; (b) with the switch on (the arms' own environments) the losses of A1 and
#   the twin change; (c) the runner refuses PCO2_ATM_UATM=2; 3. the noise does what it says; 4. every arm goes
#   through the real task path untrained (2 seeds), its artifacts record pco2_atm_uatm as the arm requires, then the
#   real grader runs on that output.
# A copy of paper1_jobC/check.sbatch. Changes against it:
#   1. job name p1-jobD-check, log p1-jobDcheck_%j.out, this header;
#   2. sources scripts/slurm/paper1_jobD/lib.sh; work directory W=$P1_ROOT/jobDcheck_<job id>;
#   3. the old tree is Job C's staged tree $P1_ROOT/tree_fcb42eb (was the cause-test tree tree_32e87b6), and the job
#      stops with FAIL at once if it is missing or its GIT_SHA does not start with fcb42eb;
#   4. #1 is Job C's list: no file under tests/ mentions PCO2_ATM_UATM (grep, 2026-12-19);
#   5. #2 is replaced by (a) switch off = Job C's runner, bit for bit (each arm's environment from p1_env, then
#      PCO2_ATM_UATM unset; Job C's dump call and bitwise block), (b) switch on changes the loss (A1_fs, A18_twin with
#      their own environment, Job D tree; FAIL when every loss of the dump is bitwise equal to (a)'s Job D dump),
#      (c) PCO2_ATM_UATM=2 is refused (as paper1_pco2test/check.sbatch);
#   6. #3 as Job C (scripts/slurm/paper1_jobC/noise_check.py, unchanged in this tree; A19/A20 now carry the switch);
#   7. #4 also prints, per arm, the pco2_atm_uatm its artifacts record (True on every arm except A10_leg_fs and
#      A11_leg_null) and FAILs on a mismatch; it runs paper1_jobD/grade.sbatch, leaves the information-only lines of
#      compare_jobC.py out of the grader summary and prints instead that helper's "### compare_jobC.py" lines and
#      every line in which it reports an arm it could not compare or a JSON it could not write (none of them counts
#      in FAIL). No Job C artifact has seeds 100-101, so there the helper's reproduction check compares no value and
#      ends NOT EVALUATED by construction. The grader runs with PYTHONUNBUFFERED=1 (output order only, no value),
#      so a traceback sits where it happened; when the grader does not exit 3, the last 20 lines BEFORE that
#      helper's block are printed (the verdict tool's end or traceback), then the GRADE_FAILED line.
# Submit from the staged tree after stage.sbatch; run.sbatch is then held on this job:
#   ssh CLUSTER 'cd /scratch/USER/paper1rerun/tree_<sha> && sbatch --parsable --dependency=afterok:<stage job> scripts/slurm/paper1_jobD/check.sbatch'
set -uo pipefail
P1_TREE=${SLURM_SUBMIT_DIR:?}; cd "$P1_TREE" || exit 3
source scripts/slurm/paper1_jobD/lib.sh
module load miniforge3 >/dev/null 2>&1; source ~/dd_venv/bin/activate
export PYTHONPATH=$P1_TREE/src PYTHONDONTWRITEBYTECODE=1 OMP_NUM_THREADS=2 MKL_NUM_THREADS=2
OLD=$P1_ROOT/tree_$P1_JOBC_SHA
case $(cat "$OLD/GIT_SHA" 2>/dev/null) in
  "$P1_JOBC_SHA"*) ;;
  *) echo "Job C's staged tree $OLD is missing or its GIT_SHA does not start with $P1_JOBC_SHA"; echo "### CHECKS FAIL=1"; exit 1 ;;
esac
W=$P1_ROOT/jobDcheck_$SLURM_JOB_ID; mkdir -p "$W"; FAIL=0
p1_verify_data "$P1_TREE" || exit 3
mapfile -t TAGS < <(p1_tags)

echo "#### 1 unit tests"
python -m pytest -q -p no:cacheprovider --basetemp="$W/pytest" tests/test_paper1_verdicts.py tests/test_growth_as_times.py \
  tests/test_growth_bounds_and_clamp.py tests/test_verify_run.py tests/test_grading_module.py 2>&1 | tail -15
[ "${PIPESTATUS[0]}" -eq 0 ] || FAIL=1

echo "#### 2a switch off = Job C's runner (tree $P1_JOBC_SHA), bitwise"
for TAG in A1_fs A18_twin A10_leg_fs; do
  for T in old new; do
    TREE=$P1_TREE; [ $T = old ] && TREE=$OLD
    ( P1_COMPILE=0 p1_env "$TAG" && unset PCO2_ATM_UATM && export NB23_SEEDS=100,101 OUTPUT_DIR=$W/d_$T PYTHONPATH=$TREE/src && mkdir -p "$OUTPUT_DIR" \
      && python scripts/slurm/paper1_jobC/noise_check.py dump "$W/${TAG}_$T.pt" "$TREE/scripts/run_v3.0_joint_multi_aoi.py" > "$W/${TAG}_$T.log" 2>&1 ) \
      || { echo "  dump $TAG $T FAILED"; tail -5 "$W/${TAG}_$T.log"; FAIL=1; }
  done
  python - "$W/${TAG}_old.pt" "$W/${TAG}_new.pt" "$TAG" <<'PY' || FAIL=1
import sys, torch
a, b = (torch.load(f) for f in sys.argv[1:3])
ok = a.keys() == b.keys() and all(torch.equal(x, y) for k in a for x, y in zip(a[k], b[k]))
print(f"  {sys.argv[3]}: bitwise equal = {ok}; loss at truth {[a[k][1][0].item() for k in a]}")
sys.exit(0 if ok else 1)
PY
done

echo "#### 2b switch on changes the loss (Job D tree, each arm's own environment)"
for TAG in A1_fs A18_twin; do
  ( P1_COMPILE=0 p1_env "$TAG" && export NB23_SEEDS=100,101 OUTPUT_DIR=$W/d_on PYTHONPATH=$P1_TREE/src && mkdir -p "$OUTPUT_DIR" \
    && python scripts/slurm/paper1_jobC/noise_check.py dump "$W/${TAG}_on.pt" "$P1_TREE/scripts/run_v3.0_joint_multi_aoi.py" > "$W/${TAG}_on.log" 2>&1 ) \
    || { echo "  dump $TAG on FAILED"; tail -5 "$W/${TAG}_on.log"; FAIL=1; }
  grep -h "atmospheric pCO2 (" "$W/${TAG}_on.log" | sed 's/^/    /'
  python - "$W/${TAG}_new.pt" "$W/${TAG}_on.pt" "$TAG" <<'PY' || FAIL=1
import sys, torch
a, b = (torch.load(f) for f in sys.argv[1:3])
same = a.keys() == b.keys() and all(torch.equal(x, y) for k in a for x, y in zip(a[k], b[k]))
same_truth = a.keys() == b.keys() and all(torch.equal(a[k][1], b[k][1]) for k in a)
print(f"  {sys.argv[3]}: loss at truth, switch off (2a, Job D tree) {[a[k][1][0].item() for k in a]}; switch on {[b[k][1][0].item() for k in b]}")
print(f"  {sys.argv[3]}: loss at truth bitwise equal = {same_truth}; every loss (untrained and at truth) bitwise equal = {same} (must be False)")
sys.exit(1 if same else 0)
PY
done

echo "#### 2c PCO2_ATM_UATM=2 is refused"
( export PCO2_ATM_UATM=2 NB23_SEEDS=200; python -c 'import runpy, sys; sys.argv=["x"]; runpy.run_path("scripts/run_v3.0_joint_multi_aoi.py", run_name="not_main")' \
    > "$W/badvalue.log" 2>&1 ); r=$?
if [ $r -ne 0 ] && grep -q "PCO2_ATM_UATM='2'" "$W/badvalue.log"; then echo "  refused (rc=$r)"; else echo "  NOT REFUSED (rc=$r)"; tail -5 "$W/badvalue.log"; FAIL=1; fi

echo "#### 3 noise"
for TAG in A19_twin_noise10 A20_twin_noise30; do
  ( P1_COMPILE=0 p1_env "$TAG" && export NB23_SEEDS=100,101 OUTPUT_DIR=$W/n && mkdir -p "$OUTPUT_DIR" \
    && python scripts/slurm/paper1_jobC/noise_check.py noise - scripts/run_v3.0_joint_multi_aoi.py 2>&1 | grep -A20 '^\[noise_check\]\|Error'; exit "${PIPESTATUS[0]}" ) \
    || { echo "  $TAG FAILED"; FAIL=1; }
done

echo "#### 4 every arm, untrained, then the grader"
for TAG in "${TAGS[@]}"; do
  ( P1_SMOKE=1 P1_COMPILE=0 p1_run_chunk "$TAG" 0 "$W/smoke" 100,101 > "$W/smoke_$TAG.log" 2>&1 ); r=$?
  echo "  $TAG rc=$r $(grep -h 'differs from A1' "$W/smoke_$TAG.log")"
  [ $r -eq 0 ] || { tail -8 "$W/smoke_$TAG.log"; FAIL=1; }
  case $TAG in A10_*|A11_*) WANT=False ;; *) WANT=True ;; esac
  GOT=$(python -c 'import glob, json, os, sys; print(sorted({str(json.load(open(f)).get("pco2_atm_uatm", "<absent>")) for f in glob.glob(os.path.join(sys.argv[1], "*_seed*_*.json"))}))' "$W/smoke/$TAG")
  echo "    recorded pco2_atm_uatm $GOT, expected ['$WANT']"
  [ "$GOT" = "['$WANT']" ] || { echo "    PCO2_ATM_UATM RECORD MISMATCH on $TAG"; FAIL=1; }
done
P1_OUT=$W/smoke P1_NEED=2 P1_SEEDS=100-101 P1_NCHUNK=1 PYTHONUNBUFFERED=1 \
  bash -l scripts/slurm/paper1_jobD/grade.sbatch > "$W/grade.log" 2>&1; r=$?
echo "  grader rc=$r (3 = A10 failed, expected untrained)"; grep -E "GATE|NOT GRADED|Error|verify_run" "$W/grade.log" | grep -vE "information, not a verdict|reported, not a gate" | sort | uniq -c | head -60
grep -hE "^### compare_jobC.py|not compared \(|could not write" "$W/grade.log" | sed 's/^/  /'
[ $r -eq 3 ] || { sed '/^================ JOB C vs JOB D/,$d' "$W/grade.log" | tail -20
                  grep -h "^### GRADE_FAILED" "$W/grade.log"; FAIL=1; }
echo "### CHECKS FAIL=$FAIL"; exit $FAIL
