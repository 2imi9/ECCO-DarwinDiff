# Pre-registration: paper-1 corrected rerun, Job C (#257)

> **FROZEN 2026-12-17** (§9). No Job C data existed when this was committed.
> The owner approved the rerun and the added twin arms on 2026-12-17.
> Parent: [the Job A pre-registration](2026-12-16_prereg_paper1_time_reading_rerun.md). **Everything not listed here
> is unchanged from it** (yardstick, data and md5s, training, per-seed pass, §5 verdict words, §6 clean rule, §7 A10 and DT
> rules, §12). Reasons: [Job A results](2026-12-16_paper1_jobA_results.md), [cause tests](2026-12-16_paper1_cause_tests_results.md).

## 1. Questions

1. With the iron term corrected, does the method return the box's own parameters (self-twin), on fresh seeds?
2. How far does that survive errors in the targets, and the loss of the Darwin-type targets?
3. What do fits to the real targets give with correct code? (The table Job A could not supply.)

## 2. What changes from Job A

| item | Job A | Job C | why |
|---|---|---|---|
| iron-budget term | hand-written, wrong | `PINN_DFE1_EXACT=1`, from the model's own step | defect found after Job A |
| time step | 0.125 d, 400 steps | 0.0625 d, 800 steps | at 0.125 d only 7/10 corrected A1 seeds were free of clamping (cause test D3); rule needs 48/50 |
| DT check (A9) | 0.0625 d | 0.125 d | the partner is now the larger step |
| seeds | 0–49 | **200–249** main, **250–299** replication | neither appears in any earlier run we have a record of (100–149 were used in October) |
| single-basin arms A5–A8 | in | dropped | their one positive result sat at a bound; the paper no longer uses them |
| new twins | — | A19, A20, A21 | see §3 |
| rail rule | — | §4 | `alpfe` passed by sitting at its bound of 1.0 |

**The parent's §6 "quote A1 via A9" fallback does not apply**, because A9 is now the coarser step. If A1 is not clean, its verdicts are
not quoted. A9 is still compared with A1 under §7; a disagreement makes the verdict "DT-sensitive".

A10/A11 (old reading, old iron term, 0.25 d) stay exactly as they were. They only check the setup.

## 3. Arms: 20 arms × 5 chunks of 10 seeds = 100 tasks per run

A1, A2, A3, A4, A9, A10, A11, A14, A15, A16 (three basins with nulls), A17 and A18 as in Job A with the changes above. New,
all against the untrained null A2:

| arm | what it is |
|---|---|
| A19 `twin_noise10` | A18 with 10% error in the targets |
| A20 `twin_noise30` | A18 with 30% error |
| A21 `twin_fewobs` | A18 without the three Darwin-type target groups. It is the twin of A17: same terms, box-made data |

**The error.** Every target field gets its own error, and **every seed its own draw**, so 50 seeds are 50 noisy data sets. The
error is smooth in space (4×4 random grid, bilinearly stretched, rms 1 over the basin), because cell-by-cell noise averages
out. Absolute anchors are multiplied by exp(f·η). Pattern targets get f·η in units of their own spatial sd, then are z-scored
again. A19 and A20 use the same draw per seed, scaled, so they are paired and not independent. The anchor error keeps the median, not
the mean (the mean rises by about f²/2, 4.6% at f = 0.3). f = 0.1 or 0.3. These sizes are a choice; they are not the measured error of GEOTRACES or Daniels data.

## 4. Rail rule (new, applied to every arm)

A basin value is **at the bound** when it is in the top 3% of its parameter's allowed range, or within 3% above the lower
bound. The §5 test is repeated with such values counted as not passing, in the arm and in the null. A "recovered" or
"leg-level signal" verdict that does not survive is written **"at the bound, not a recovery"**, and cannot be replicated. The
raw counts are still printed. A10's setup rule is not changed by this. For `alpfe` the limit is 0.9715, which is 1.047× Carroll, so a
correct estimate (1.00×) is not affected.

## 5. How each result will be read

Every word below is the one on the tool's VERDICTS line (after the gates, the clean rule and §4). **"Recovered" means exactly that word. Everything
else counts as "not"**, including "threshold-dependent", "collapse-dependent", "at the bound", "not quoted" and "not graded". For `diatomgraz` it
means "leg-level signal", read leg by leg. If an arm is not graded or not clean, the A21/A17 table is not used for it.

- **A18.** "The method returns the box's own parameters" needs `alpfe`, `scav_rat` (all three collapses), `R_PICPOC` and at least
  one `diatomgraz` leg: recovered in both runs and replicated. `R_PICPOC` is required only as a check that the code works; it adds no evidence. `Smallgrow` and `Biggrow` are reported and not required.
- **A19/A20.** Per parameter: "survives f error" when recovered under the same rules. Otherwise "lost at f error". Median
  ratio to Carroll and its quartiles (printed by the tool) are given beside it. This is about this error model only.
- **A21 with A17** (same terms, box-made against real data):

| A21 | A17 | what we will say |
|---|---|---|
| recovered | not | These target types are enough in a world where the box is right; on real data something else differs (box, forcing or data error; not separated). |
| not | not | These target types are not enough even with perfect data. The real-data failure needs no further cause. |
| recovered | recovered | Consistent. |
| not | recovered | A warning about A17's verdict, reported as "not supported by the twin". |

- **A1** is read with A18 by the Job A §9 table. A1's verdict on X is never called a recovery if A18 fails on X.
- **`R_PICPOC` is never evidence for the method**, in any arm: the Daniels ratio sets it almost directly. Its verdicts are printed
  with that sentence.
- If A10 fails, nothing from that run is quoted (§7 of the parent).
- **No arm is added, dropped or re-tuned after the data are seen.** A failure is reported as a failure.

## 6. Replication

The second run (seeds 250–299) uses the same tree, the same 20 arms and the same rules. It is submitted after the main run is graded,
**whatever the main run shows**. Only two things stop it: A10 fails, or the main run's markers, seed count, `verify_run` or null-identity gates fail for
some arm. Then the cause is fixed and the main run is repeated first. Every "recovered" verdict of the main run is tested:
it replicates under the parent's §11 rule (same verdict against its own null, two-sided Fisher P > 0.05 between counts) and §4. A
"not recovered" verdict holds when the second run gives the same word and P > 0.05. The global-scalar arms are near-identical
across seeds, so their counts are not independent successes.

## 7. What is already known (predictions are informed)

Ten-seed cause tests at 0.125 d: corrected twin `scav_rat` 10/10/10, `alpfe` 10, `diatomgraz` legs 10/10/10, `Biggrow` 7, `Smallgrow` 4;
corrected A1 `alpfe` 0, `scav_rat` 3/3/3, `R_PICPOC` 10. Expected: A18 succeeds, A1 fails on `alpfe`, A10 passes. **No prediction** for
A19, A20, A21 or the effect of the smaller step.

## 8. Limits

- Ten-seed pilots shaped this design. The rail rule was written after seeing `alpfe` at its bound. Only the seeds are fresh.
- The twin is made by the same box that is fitted. Passing it is necessary, not sufficient.
- One error model, two sizes; errors in forcing, initial state or the box itself are not tested.
- Everything in the parent's §13 still applies, except that the seeds no longer overlap October.

## 9. Code


**Frozen 2026-12-17**, before any Job C task ran. The tree is the commit that contains this text; `GIT_SHA` in the staged tree names it.
`run.sbatch` refuses a draft, and the array is submitted with `--dependency=afterok` on `check.sbatch` run in the same tree.

- **Time-step pilot** (job 2242570, tree `32e87b6`, corrected A1, seeds 0–9, 0.0625 d / 800 steps, 2000 epochs): **10/10 seeds with zero
  clamped and zero non-finite cell-steps in every basin.** This fixed the time step. Ten clean seeds do not guarantee 48 of 50, and the
  pilot covers A1 only. Its values were seen: `alpfe` 0.11–0.43× Carroll on every leg, `R_PICPOC` 0.83–1.44×. They are not
  a result and are not pooled with Job C. It took 1126 s, so a run costs about 18 GPU hours and both runs about 36.
- **CPU checks** (job 2242713, tree `bddae83`): all passed. With the noise off, the losses equal those of `32e87b6` bit for bit on A1, the
  twin and the legacy arm; all 20 arms ran untrained through the real task path and the grader.
- **After those checks** one Opus reviewer read the design and code. Fixed since: the bound rule on every path, no vouching by a
  coarser A9, the checks on every noisy field, the wording of §5 and §6, the draft guard, and the seeds (100–149 had been used in October).

| file | git blob |
|---|---|
| `scripts/run_v3.0_joint_multi_aoi.py` | `494cef6b54d8` |
| `scripts/analysis/paper1_verdicts.py` | `28072b63b3b3` |
| `scripts/verify_run.py` | `cfd75e8a7a9b` |
| `src/darwindiff/grading.py` | `3f5a83c75de2` |
| `src/darwindiff/carroll6.py` | `5b873c99b399` |
| `scripts/slurm/paper1_jobC/arms.tsv` | `cdb8a3e2d9c3` |
| `scripts/slurm/paper1_jobC/lib.sh` | `be100f27ffce` |
| `scripts/slurm/paper1_jobC/run.sbatch` | `a6c6fb2b861a` |
| `scripts/slurm/paper1_jobC/grade.sbatch` | `cb071324b3c8` |
| `scripts/slurm/paper1_jobC/check.sbatch` | `96b9fc37225e` |
| `scripts/slurm/paper1_jobC/noise_check.py` | `78d6028743d0` |
