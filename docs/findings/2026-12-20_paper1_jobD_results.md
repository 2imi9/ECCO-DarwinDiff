# Paper 1, Job D main run: Job C repeated with the atmospheric CO2 in micro-atm (#257)

> **Recorded 2026-12-20** from the grader log `GRADED_jobD_2273359.log` (array 2273358, seeds 200–249, tree `e07b1e1`)
> and the machine record `graded/verdicts.json` (md5 below). Every count is copied from the tool's output; numbers
> marked *computed here* were computed from the run's artifacts for this note. Rules and words are those of the frozen
> pre-registration [`2026-12-17_prereg_paper1_corrected_rerun.md`](2026-12-17_prereg_paper1_corrected_rerun.md), its
> parent [`2026-12-16_prereg_paper1_time_reading_rerun.md`](2026-12-16_prereg_paper1_time_reading_rerun.md), and the
> frozen addendum [`2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md`](2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md),
> under which Job D's verdicts, each against Job D's own null, **replace Job C's in the paper**.
> **Seeds 200–249, the main run alone.** The replication (seeds 250–299, array 2273510, grader 2273511) was
> submitted with a Slurm `afterok` dependency on this grade, so it could start only because every §6 stop rule passed.
> The research map is updated once, with the replication.
> **The replication is reported in [`2026-12-20_paper1_jobD_replication.md`](2026-12-20_paper1_jobD_replication.md)**,
> which gives the final §14 reading. This note records the main run; its §14 section was updated after the replication.
> Counts are at 0.35 / 0.40 / 0.45 unless marked; `diatomgraz` legs at 0.05 / 0.10 / 0.15.

## Answer first

- **All gates passed and A10 passes**, so the run is quotable. 100/100 tasks completed; all 6 nulls and 14 arms
  verified (`verify_run` exit 0); n = 50/50 everywhere. A10: `alpfe` 50/50 vs 15/50 (P = 2.1e-15), `R_PICPOC` 48/50
  vs 0/50 (P = 1.3e-26), `scav_rat` Southern Ocean geometric 50/50 vs 0/50 (P = 9.9e-30). The `alpfe` count rests on
  the upper bound (129/150 leg values at it), which the A10 rule permits.
- **The exact twin (A18) returns the box's own parameters.** `alpfe`, `scav_rat` (all three collapses) and `R_PICPOC`
  50/50 at every band; all three `diatomgraz` legs 50/50; no value at a bound.
- **With errors in the targets, everything but `diatomgraz` survives.** At 10% error every parameter is recovered and
  all three `diatomgraz` legs keep leg-level signal. At 30% `alpfe`, `scav_rat`, `R_PICPOC` and the growth pair are
  recovered; the `diatomgraz` legs fall to "not recovered" or "threshold-dependent".
- **On real targets (A1):** `R_PICPOC` recovered (47 / 50 / 50); `alpfe` 0/50, below its null; `scav_rat`
  threshold-dependent (arithmetic 4 / 19 / 35, P = 0.059 at 0.35); `diatomgraz` leg-level signal in the North Atlantic
  (15 / 27 / 41) and the Southern Ocean (11 / 18 / 29), not in the equatorial Pacific; the growth pair not recovered.
- **Without the Daniels anchor (A4), `R_PICPOC` is still graded "recovered"**: 10 / 12 / 15 vs 0 / 0 / 0
  (P = 1.2e-4 at 0.40). It rests on one binding region (below). Under the parent pre-registration's §14 this is the
  named example of a **"Mixed"** outcome; the replication repeats it (15/50), so the final reading is the same.
- **The reproduction check fails, on one batch of ten A10 seeds only.** It is reported, not a gate. The cause is not
  the code change; the mechanism is not identified. As the addendum requires, the Job C vs Job D table is withheld.
  Job D's verdicts against its own nulls do not depend on it.

## Twins (all against the null A2)

Null A2: `alpfe` 4 / 15 / 28 (≤0.30: 1), `Smallgrow` 0 / 0 / 1, `diatomgraz` aggregate 24 / 38 / 43, everything else 0.

| parameter | A18 exact | A19 10% error | A20 30% error | A21 fewer targets |
|---|---|---|---|---|
| `alpfe` | 50 / 50 / 50, recovered | 50 / 50 / 50, recovered (10/150 at the bound) | 50 / 50 / 50, recovered (38/150 at the bound) | 50 / 50 / 50, recovered |
| `alpfe` ≤0.30 | 50 | 50 | 49 | 50 |
| `scav_rat` arithmetic | 50 / 50 / 50, recovered | 50 / 50 / 50, recovered | 48 / 49 / 50, recovered | 50 / 50 / 50, recovered |
| `scav_rat` geometric | 50 / 50 / 50 | 50 / 50 / 50 | 48 / 49 / 50 | 50 / 50 / 50 |
| `scav_rat` median | 50 / 50 / 50 | 50 / 50 / 50 | 48 / 48 / 50 | 50 / 50 / 50 |
| `R_PICPOC` | 50 / 50 / 50, recovered | 50 / 50 / 50, recovered | 48 / 49 / 50, recovered | 50 / 50 / 50, recovered |
| `Smallgrow` | 17 / 18 / 40, recovered | 12 / 15 / 29, recovered | 12 / 13 / 17, recovered | 12 / 13 / 41, recovered |
| `Biggrow` | 22 / 23 / 24, recovered | 24 / 24 / 24, recovered | 25 / 26 / 26, recovered | 22 / 22 / 22, recovered |
| `diatomgraz` eqpac | 50 / 50 / 50, leg-level signal | 8 / 22 / 32, leg-level signal | 1 / 6 / 12, not recovered | 50 / 50 / 50, leg-level signal |
| `diatomgraz` natl | 50 / 50 / 50, leg-level signal | 10 / 21 / 30, leg-level signal | 5 / 10 / 10, threshold-dependent | 50 / 50 / 50, leg-level signal |
| `diatomgraz` SO | 50 / 50 / 50, leg-level signal | 8 / 20 / 26, leg-level signal | 2 / 8 / 12, threshold-dependent | 50 / 50 / 50, leg-level signal |
| `diatomgraz` aggregate (printed) | 50 / 50 / 50 | 50 / 50 / 50 | 34 / 35 / 38 | 50 / 50 / 50 |
| trio @0.40, arith / geo / median (printed) | 50 / 50 / 50 | 50 / 50 / 50 | 48 / 48 / 47 | 50 / 50 / 50 |

Medians of the ratio to the true value: `alpfe`, `scav_rat` and `R_PICPOC` 0.96–1.15 in every twin and region;
`diatomgraz` 0.94–1.00, except at 30% error (0.82–1.08). The growth pair is recovered in counts but spread wide
(`Biggrow` upper quartiles up to 4.9×).

## A1, real targets (null A2)

| parameter | counts, arm vs null | word |
|---|---|---|
| `alpfe` | 0 / 0 / 0 vs 4 / 15 / 28 (≤0.30: 0 vs 1) | not recovered, **below the null** |
| `scav_rat` arithmetic | 4 / 19 / 35 vs 0 (P = 0.059, 2.3e-07, 2.1e-15) | threshold-dependent |
| `scav_rat` geometric | 5 / 9 / 20 vs 0 | threshold-dependent |
| `scav_rat` median | 5 / 12 / 28 vs 0 | threshold-dependent |
| `R_PICPOC` | 47 / 50 / 50 vs 0 | recovered |
| `Smallgrow` | 1 / 1 / 1 vs 0 / 0 / 1 | not recovered |
| `Biggrow` | 2 / 4 / 4 vs 0 | not recovered |
| `diatomgraz` eqpac | 0 / 1 / 7 vs 0 | not recovered (28/50 values at the bound) |
| `diatomgraz` natl | 15 / 27 / 41 vs 0 | leg-level signal |
| `diatomgraz` SO | 11 / 18 / 29 vs 0 | leg-level signal |
| `diatomgraz` aggregate (printed, not graded) | 47 / 48 / 49 vs 24 / 38 / 43 | — |

- `scav_rat` by region at 0.40 (arithmetic / geometric / median): eqpac 1 / 1 / 1, natl 39 / 12 / 31,
  SO 28 / 40 / 23. The North Atlantic carries the arithmetic count and the Southern Ocean the geometric one.
- Medians of the ratio to the published value (eqpac / natl / SO): `alpfe` 0.38 / 0.25 / 0.21; `scav_rat`
  0.26 / 0.65 / 1.39; `R_PICPOC` 1.27 / 1.19 / 1.26; `diatomgraz` 1.17 / 0.97 / 0.87; `Smallgrow` 0.39 / 2.00 / 2.36;
  `Biggrow` 0.76 / 2.09 / 3.29. Trio at 0.40: 0/50 under all three collapses.
- **DT check (A9): NOT QUOTED** (27/50 seeds clean, 23 clamped), so the step-agreement test is not used, as in the
  Job C replication. A1 is clean, so its verdicts are quoted as they stand.
- **Bonferroni sensitivity** (P < 0.00125): `R_PICPOC` recovered; `diatomgraz` natl and SO recovered; `scav_rat`
  collapse-dependent (arithmetic threshold-dependent, geometric not recovered, median threshold-dependent); the rest
  not recovered.
- **A1 vs A3 contrast:** `R_PICPOC` "per-cell field load-bearing" (A1 50, A3 0, McNemar P = 1.8e-15). No other
  parameter has a contrast established.

## A4: `R_PICPOC` without the Daniels anchor

- Graded "recovered": 10 / 12 / 15 vs 0 / 0 / 0 (P = 1.2e-4 at 0.40).
- *Computed here*, per region at 0.40: equatorial Pacific 1/50 in band, North Atlantic 30/50, Southern Ocean 12/50.
  The 12 seeds with at least two regions in band are the count, so **the Southern Ocean is the binding region** and
  the equatorial Pacific never contributes. A cell-weighted count would read 37/50; it is not the graded metric.
- Medians (eqpac / natl / SO): 0.23 / 1.30 / 1.66 (interquartile ranges 0.19–0.29, 1.12–1.75, 1.41–2.21). With the
  anchor (A1) the same parameter is 50/50 with medians 1.19–1.27.
- Other A4 words: `alpfe` not recovered, below the null; `scav_rat` collapse-dependent (arithmetic 7 / 18 / 27
  recovered, geometric 4 / 5 / 19 not recovered, median 6 / 13 / 21 threshold-dependent); `diatomgraz` natl
  11 / 30 / 44 and SO 23 / 35 / 43 leg-level signal, eqpac 0 / 3 / 13 not recovered; the growth pair not recovered.

## Controls and secondary arms (all clean, 50/50, except A9)

| arm | result, arm (null) | read |
|---|---|---|
| A3 global scalar | `R_PICPOC` 0 / 0 / 0, `scav_rat` 0, `alpfe` 0, `Smallgrow` 50 / 50 / 50, `Biggrow` 0 / 50 / 50, `diatomgraz` legs 50 / 50 / 50 | contrast only (labelled identity exception). Seeds near-identical: `R_PICPOC` 2.18× and `scav_rat` 2.11× in every region |
| A9 DT check | 27/50 clean | NOT QUOTED; the step-agreement test is not used |
| A10 setup check (null A11) | `alpfe` 50 / 50 / 50 (4 / 15 / 28), `R_PICPOC` 46 / 48 / 48 (0), `scav_rat` SO leg 50 / 50 / 50 under every collapse; `Biggrow` 9 / 9 / 10 recovered (28/150 at the bound); `diatomgraz` eqpac 7 / 13 / 20 leg-level signal, natl and SO 0 | setup only, **passes**. `alpfe` word "at the bound, not a recovery" (129/150) |
| A14 measurements only (null A15) | `R_PICPOC` 22 / 34 / 45, `Smallgrow` 10 / 16 / 17, `Biggrow` 16 / 16 / 16 recovered; `alpfe` 0 (4 / 12 / 30), below the null; `scav_rat` 0 (SO leg 21 / 22 / 25); `diatomgraz` legs 0, with values at the bound (50, 50, 28 of 50) | |
| A16 eq / na / so | eq: `Smallgrow` 44 / 50 / 50, `Biggrow` 50 / 50 / 50 recovered, `diatomgraz` eqpac 0 / 50 / 50 threshold-dependent. na: `diatomgraz` natl 50 / 50 / 50 recovered. so: `alpfe` 50 / 50 / 50 (null 0 / 0 / 50), threshold-dependent, ≤0.30 50 vs 0, median 1.03× | near-deterministic across seeds; each count is in effect one outcome |
| A17 no Darwin patterns, real targets | `scav_rat` recovered under all three collapses (arithmetic 22 / 34 / 37, geometric 11 / 24 / 34, median 8 / 34 / 37); `R_PICPOC` 7 / 33 / 45 recovered; `alpfe` 0, below the null; growth pair not recovered; `diatomgraz` legs not recovered, values at the bound (50, 50, 41 of 50) | compare A21, the twin with the same target types, which recovers everything |

## The reproduction check (reported, not a gate)

From the grader log, section (ii): every per-seed regional ratio within 0.005 of Job C's same arm and seed.

| arm | values | bitwise equal | result |
|---|---|---|---|
| A10 setup check | 2700 | 2165 | **FAIL**: largest difference 1.21 (seed 217, `scav_rat` median eqpac: 2.457 vs 1.245) |
| A11 and the five untrained nulls | 2700 or 900 each | all | PASS |

*Computed here*, seed by seed over all 20 arms (final loss and every parameter):

- **A10 differs in seeds 210–219 only**, which are exactly one task (task 26 of each array). The other 40 seeds are
  bitwise equal. The divergence is visible by epoch 250.
- Arms the unit cannot reach (A14, A16 na, A16 so, A17, A21) are bitwise equal on 50/50 seeds, with the switch on.
  A16 eq is equal on 44/50; six seeds differ in the last bit (about 1e-7 relative).
- Arms the unit reaches (A1, A3, A4, A9, A18, A19, A20) differ on every seed, as they should. A2's parameters are
  equal and only its loss differs, because the unit enters the loss.

What the cause is, and is not:

- **Not the code change.** A10 runs with the switch off, where the new code returns the field untouched; the CPU
  check (addendum §3, check 2) found the A1, A18 and A10 losses bitwise equal to Job C's with the switch off.
- **GPU runs here are not bitwise reproducible**, which is already settled: determinism is never requested
  (`2026-08-02_reproducibility_controls_rerun.md` §3, a note of the working repository not included here).
- **What is new is the pattern.** All ten seeds of one task moved and none of the other forty did. Ten seeds that
  diverged independently would form exactly one task with probability 5 / C(50, 10) ≈ 4.9e-10 (*computed here*). The
  difference is therefore set when a task starts (for example a different kernel choice by the compiler, or a
  different compile-cache state), not seed by seed. The mechanism is not identified, and it is not known which run is
  the unusual one: Job C's tasks 25 and 26 ran at the same time on one node, Job D's one after the other on another.
- **Size.** Single seeds move a lot (seed 217 by a factor of two), but every count the grader prints for A10 moved by
  at most one seed and no word changed.

Consequence: the addendum's premise, that with the same seeds a difference between Job C and Job D comes from the
unit alone, does not hold seed by seed. *Computed here*: in A10 batch 1 the mean per-region difference is
0.015–0.054, the same order as the Job C vs Job D differences in A1 (0.03–0.10). The Job C vs Job D table stays
withheld. A cause test was proposed (rerun A10 seeds 210–219 several times from each tree, with fresh and warm compile
caches and once with deterministic settings; about 40 GPU-minutes) and **not run**, by the owner's decision of
2026-12-20.

## Reading under the parent pre-registration's §14 (final, with the replication)

| §14 "minimum evidence" condition | run 1 |
|---|---|
| A10 passes | yes |
| A18 recovers all four (`diatomgraz`: at least one leg) | yes |
| `R_PICPOC` passes in A1 (quotable, not DT-sensitive) | yes: 47 / 50 / 50, A1 clean (A9 not clean, so no step-agreement test) |
| `R_PICPOC` "not recovered" in A4 | **no**: recovered, 10 / 12 / 15 |
| A1 vs A3 contrast "per-cell field load-bearing" | yes |
| the replication repeats A1's `R_PICPOC` | yes, in the replication (50/50; see the replication note) |

§14 names this case: "Mixed: anything else (for example A4 still recovers `R_PICPOC`). Reported as mixed, with the
failing condition named." The failing condition is A4. No "not supported" condition holds. The replication repeats
both A1's and A4's `R_PICPOC` (A4 15/50), so the final reading is Mixed, failing at A4 in both runs. As before,
`R_PICPOC` is not evidence for the method in any arm (corrected pre-registration §5).

## What is not established

- Replication of anything here; it is in the replication note. A4's `R_PICPOC` recovery did repeat (15/50), again
  resting on the Southern Ocean leg.
- Why one A10 task did not reproduce, and which run is the unusual one.
- `diatomgraz` in the equatorial Pacific on real targets: 28/50 values at the bound.
- `alpfe` in A10 rests on the upper bound.

## Provenance

| item | value |
|---|---|
| tree | `tree_e07b1e1` (freeze commit `e07b1e1`); runner blob `720b2f738ab1`, Job C's `494cef6b54d8` (+44 / −2 lines: the unit switch and its record) |
| array | job 2273358, 100/100 tasks COMPLETED, 14.62 h summed task elapsed time (GPU); Job C's main run took 14.36 h |
| grading | job 2273359, COMPLETED 0:0, verdict tool exit 0, `all gates passed: True`, `GRADE_FAILED=0`, log stamp 2026-12-20_02:50:23 (UTC) |
| pre-submission check | job 2273357 (`check.sbatch`, submitted with the array) |
| output root | `jobD_e07b1e1_s200`; copied with the Job A and Job C roots, the three trees and the logs to durable project storage on 2026-12-20, and kept there by the owner's decision of the same day. This settles the open item in the Job C results doc, whose root "awaits the owner's approval" for that copy |
| machine records | grader log md5 `281e70f65eaad449fdf0ff55b9dab1b3`; `graded/verdicts.json` md5 `5f0456ecf27a308916ac2d35c704c79b`; `compare_jobC.json` md5 `a416b96789f6e6931d9bfb74d88081e6` |
| replication | array 2273510 (`afterok:2273359`), grader 2273511 (`afterany:2273510,afterok:2273359`), same tree |
