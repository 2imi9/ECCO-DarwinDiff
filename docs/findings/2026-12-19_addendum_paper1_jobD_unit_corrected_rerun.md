# Addendum, 2026-12-19: Job D, Job C repeated with the atmospheric CO2 unit corrected

> **FROZEN 2026-12-19.** No Job D task had run when this was committed. The owner approved the rerun and its GPU
> time (about 29 GPU hours) on 2026-12-19.
> Dated addendum to [the Job C pre-registration](2026-12-17_prereg_paper1_corrected_rerun.md), which is not changed.
> **Everything not listed here is Job C's.** Bare section numbers (§4, §5, ...) refer to the Job C pre-registration.

## 1. Why

The ten-seed test of the unit error ([results](2026-12-19_paper1_pco2_unit_test_results.md), rules in
[its addendum](2026-12-19_addendum_paper1_pco2_unit_test.md)) found `scav_rat`, `Smallgrow`, `Biggrow` and
`diatomgraz` "changed". Its consequence, fixed before the test ran: the results of the corrected set (Job C) are not
submitted, and both runs are repeated with the unit corrected. Job D is that repeat.

## 2. The one change

| item | Job C | Job D |
|---|---|---|
| atmospheric pCO2 given to the air-sea flux | in atm (about 0.00038) | in micro-atm: `PCO2_ATM_UATM=1` multiplies the cached field by 10^6 and stops if a finite value falls outside 200-600 |
| arms where it applies | none | all 20 arms except A10 and A11 |
| A10, A11 | legacy setup | unchanged |

Everything else is Job C's: the 20 arms (the 20 rows of `arms.tsv` are byte-identical to Job C's; only the header
comment differs), the seeds (200-249 main run, 250-299 replication), the data and their md5s, training, time step,
bounds, noise draws, the rail rule (§4), the words (§5), the replication rule and the stop rules (§6), and the grader
with its gates.

**A10 and A11 keep the atm value.** They check that the legacy flagship still gives its known result
([§7 of the Job A pre-registration](2026-12-16_prereg_paper1_time_reading_rerun.md)). That result was made with the
atm value, as it was made with the old iron term, which A10 and A11 also keep.

**The seeds are Job C's.** Job D repeats Job C. With the same seeds and the same noise draws, a difference between
the two comes from the unit alone.

## 3. Code and checks before any GPU task

The switch is in the base settings of `scripts/slurm/paper1_jobD/lib.sh`, and the legacy macro removes it. Every arm
is asserted before it runs, and every artifact must record the setting of its arm. With the switch off the runner is
Job C's: the switch entered the runner in commit `8985bfc`, off by default, and in the ten-seed test (tree `5b404a0`)
the arm with the switch off, P1, reproduced Job C's A1 values bit for bit.

A CPU job in the same tree runs first. The GPU array is submitted with `--dependency=afterok` on it.

1. The unit tests.
2. With the switch off, the losses of A1, A18 and A10 equal those of Job C's tree `fcb42eb` bit for bit.
3. With the switch on, the losses of A1 and A18 differ from those in check 2.
4. `PCO2_ATM_UATM=2` is refused.
5. The noise check of A19 and A20, as in Job C.
6. Every arm runs untrained through the real task path, then through the real grader. Every arm records the switch
   on, except A10 and A11.

The tree is the commit that adds this file; `GIT_SHA` in the staged tree names it. The code that differs from Job C's
code table (§9) is listed below; every file of that table not listed here has Job C's blob in this tree.

| file | git blob | against Job C |
|---|---|---|
| `scripts/run_v3.0_joint_multi_aoi.py` | `720b2f738ab1` | Job C's `494cef6b54d8` plus the switch (commit `8985bfc`) |
| `scripts/slurm/paper1_jobD/arms.tsv` | `da2223ea3d50` | used instead of `paper1_jobC/arms.tsv`; the same 20 rows |
| `scripts/slurm/paper1_jobD/lib.sh` | `ee7a6348e2d0` | used instead of `paper1_jobC/lib.sh`; adds the switch |
| `scripts/slurm/paper1_jobD/run.sbatch` | `793a7fa5674a` | used instead of `paper1_jobC/run.sbatch` |
| `scripts/slurm/paper1_jobD/check.sbatch` | `9c62677df901` | used instead of `paper1_jobC/check.sbatch` |
| `scripts/slurm/paper1_jobD/grade.sbatch` | `0ccc9bc1cc87` | used instead of `paper1_jobC/grade.sbatch` |
| `scripts/slurm/paper1_jobD/stage.sbatch` | `fb7b9f9fcf9e` | new; a copy of `paper1_pco2test/stage.sbatch` (not in Job C's table) |
| `scripts/slurm/paper1_jobD/compare_jobC.py` | `0927a506e5e5` | new; information only (section 4 of this addendum) |

## 4. Reading

- Job D's verdicts are read exactly as Job C's, each arm against Job D's own null. **In the paper they replace Job
  C's.**
- The replication is submitted after the main run is graded, whatever it shows. Job C's stop rules apply (§6).
- **Printed for information, never a verdict:** for each arm and parameter, Job C's word and counts beside Job D's,
  same seeds, with the median ratio to the published value per region. This table records what the unit changed.
  It is not a result: the results of Job C are not submitted (the consequence fixed in the unit-test addendum).
- **Reproduction check, reported, not a gate.** A10 and A11 run with the switch off, so every per-seed regional
  ratio should equal Job C's within 0.005. The untrained nulls should as well: their one epoch has a learning rate of
  0, and the network does not receive the CO2 field, so their values do not depend on its unit, provided that
  epoch's gradient is finite (a non-finite one shows here as a failure). If any of these arms does not reproduce,
  or the check cannot be made, the Job C vs Job D table is withheld until the cause is found. Job D's verdicts
  against its own nulls do not depend on this check.

## 5. What is already known (predictions are informed)

- Every arm's result with the old unit: Job C, both runs, graded.
- Seeds 200-209 of A1 and A18 with the unit corrected: the ten-seed test's P2 and P4 ran exactly these settings with
  the same runner (blob `720b2f738ab1`). P2 against P1 moved `scav_rat`, `Smallgrow`, `Biggrow` and `diatomgraz`;
  P4 returned `alpfe`, `scav_rat`, `R_PICPOC` and `diatomgraz` in 10 of 10 seeds.
- No other prediction is made. Three statements of the Job C pre-registration do not carry over, because no seed is
  fresh and every arm's result with the old unit is known: "on fresh seeds" in question 1 (§1), with its reason in
  the seeds row of §2 ("neither appears in any earlier run we have a record of"); "No prediction for A19, A20, A21 or
  the effect of the smaller step" (§7); and "Only the seeds are fresh" (§8).

## 6. Cost

Job C's two runs took 14.36 GPU hours (main run, array 2243006) and 14.58 (replication, array 2245651), summed from
`sacct`. Job D has the same arms, seeds and steps, so about 29 GPU hours: B200, one GPU per task, 100 tasks per run.

## 7. Limit

The same seeds make Job D a repeat of Job C, not a new sample. Job C's replication rule still asks for the second run.
