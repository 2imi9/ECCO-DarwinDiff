# Paper 1, Job D replication: what held in the second run (#257)

> **Recorded 2026-12-20** from the grader log `GRADED_jobD_2273511.log` (array 2273510, seeds 250–299, tree `e07b1e1`),
> its `MAIN RUN vs REPLICATION` block and the machine record `graded/verdicts.json` (md5s below). Counts are copied
> from the tool's output; numbers marked *computed here* were computed from the run's artifacts for this note. Final
> words are those of `verdicts.json`, after the bound rule; the block prints the tool's words before that rule, but its
> "replicated" flag applies it. The main run is [`2026-12-20_paper1_jobD_results.md`](2026-12-20_paper1_jobD_results.md)
> (seeds 200–249, array 2273358). Rules and words are those of the frozen pre-registration
> [`2026-12-17_prereg_paper1_corrected_rerun.md`](2026-12-17_prereg_paper1_corrected_rerun.md) §4–§6, its parent
> [`2026-12-16_prereg_paper1_time_reading_rerun.md`](2026-12-16_prereg_paper1_time_reading_rerun.md) §14, and the
> frozen addendum [`2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md`](2026-12-19_addendum_paper1_jobD_unit_corrected_rerun.md),
> under which Job D's verdicts replace Job C's in the paper.
> **A** is the main run and **B** the replication: different seeds, separately submitted jobs, one tree. Job D reuses
> Job C's seeds, so Job D against Job C is a repeat, not a new sample (addendum §7).
> Counts are at the 0.40 band unless three are given (0.35 / 0.40 / 0.45; `diatomgraz` legs 0.05 / 0.10 / 0.15).

## Answer first

- **The replication is quotable.** All gates passed and A10 passes (`alpfe` 50 vs 8, P = 1.9e-20; `R_PICPOC` 49;
  Southern Ocean `scav_rat` geometric 50). 100/100 tasks completed, all 20 arms verified (exit 0), every arm clean
  except A9.
- **The exact twin (A18) and the fewer-data twin (A21) replicated on every parameter.** In A18 `alpfe`, `scav_rat`
  (all three collapses), `R_PICPOC` and the three `diatomgraz` legs are 50/50 in both runs, with no value at a bound.
  The §5 condition "the method returns the box's own parameters" is **met**.
- **With target error:** at 10% every parameter is recovered in both runs, `alpfe` included (10 and 9 of 150 values
  at the bound; the word survives the bound rule). At 30% `scav_rat`, `R_PICPOC` and the growth pair replicated;
  `alpfe` did not (recovered in A, at the bound in B); the `diatomgraz` legs are lost in both runs.
- **Real targets (A1):** `alpfe` 0/50 and 0/50, below its null both times. `R_PICPOC` 50/50 and 50/50 with the
  anchor. The `diatomgraz` North Atlantic (27, 28) and Southern Ocean (18, 16) legs replicated as leg-level signal; the
  equatorial Pacific leg is not recovered in either run (28 and 30 of 50 values at the bound).
- **`scav_rat` on real targets did not replicate, again.** A reads threshold-dependent and B recovered, under all
  three collapses (arithmetic 19 vs 22, P = 0.68). Job C split the same way on the same seeds. It is not called
  recovered.
- **Without the anchor (A4), `R_PICPOC` is recovered in both runs** (12/50 and 15/50, P = 0.65), so it replicated.
  *Computed here*, at the 0.40 band: every passing seed has the North Atlantic and the Southern Ocean in band; the
  equatorial Pacific is in band for 1 and 0 seeds, with a median of 0.20–0.23× the published value.
- **Under the parent pre-registration's §14 the outcome is "Mixed", with A4 the failing condition, in both runs.** No
  "not supported" condition holds.
- **The reproduction check fails again on A10 only**, now in three of its five tasks. Table (i), Job C vs Job D,
  stays withheld.

## What replicated (same word in both runs, two-sided Fisher P > 0.05, §4 applied)

| arm | parameter | A | B | P |
|---|---|---|---|---|
| A18 exact twin | `alpfe`; `R_PICPOC` | 50; 50 | 50; 50 | 1.0 |
| A18 | `scav_rat` arith / geo / median | 50 / 50 / 50 | 50 / 50 / 50 | 1.0 |
| A18 | `diatomgraz` eqpac / natl / SO (≤0.10) | 50 / 50 / 50 | 50 / 50 / 50 | 1.0 |
| A18 | `Smallgrow`, `Biggrow` | 18, 23 | 21, 26 | 0.68, 0.69 |
| A19 twin, 10% error | `alpfe` | 50 (10/150 at the bound) | 50 (9/150) | 1.0 |
| A19 | `scav_rat` (all three); `R_PICPOC` | 50; 50 | 50; 50 | 1.0 |
| A19 | `diatomgraz` eqpac / natl / SO | 22 / 21 / 20 | 21 / 19 / 21 | 1.0 / 0.84 / 1.0 |
| A19 | `Smallgrow`, `Biggrow` | 15, 24 | 23, 26 | 0.15, 0.84 |
| A20 twin, 30% error | `scav_rat` arith / geo / median | 49 / 49 / 48 | 49 / 49 / 49 | 1.0 |
| A20 | `R_PICPOC` | 49 | 47 | 0.62 |
| A20 | `Smallgrow`, `Biggrow` | 13, 26 | 23, 25 | 0.060, 1.0 |
| A21 fewer-data twin | `alpfe`, `scav_rat` (all three), `R_PICPOC`, all three `diatomgraz` legs | 50 each | 50 each | 1.0 |
| A21 | `Smallgrow`, `Biggrow` | 13, 22 | 15, 26 | 0.82, 0.55 |
| A1 real targets | `R_PICPOC` (with the anchor) | 50 | 50 | 1.0 |
| A1 | `diatomgraz` natl, SO legs | 27, 18 | 28, 16 | 1.0, 0.83 |
| A4 anchor off | `R_PICPOC` | 12 | 15 | 0.65 |
| A4 | `diatomgraz` natl, SO legs | 30, 35 | 24, 31 | 0.32, 0.53 |
| A17 real, fewer target types | `R_PICPOC` | 33 | 35 | 0.83 |
| A14 measurements only | `R_PICPOC`, `Smallgrow`, `Biggrow` | 34, 16, 16 | 31, 15, 7 | 0.68, 1.0, 0.056 |
| A10 setup check | `R_PICPOC`; `diatomgraz` eqpac | 48; 13 | 49; 15 | 1.0; 0.82 |
| A16 eqpac only (global scalar) | `Smallgrow`, `Biggrow` | 50, 50 | 50, 50 | 1.0 |
| A16 natl only (global scalar) | `diatomgraz` natl | 50 | 50 | 1.0 |

The A16 arms are global-scalar and near-identical across seeds, so their counts are not independent successes (§6).
Two rows pass with P just above the line: A20 `Smallgrow` (13 vs 23, P = 0.060) and A14 `Biggrow` (16 vs 7,
P = 0.056). The arms whose outputs do not depend on the CO2 unit (A14, A16 na and so, A17, A21) give the same counts
as Job C's two runs, row for row; the main-run note found them bitwise equal to Job C's on seeds 200–249.

## What did not replicate, or cannot be called a recovery

| arm | parameter | A | B | why |
|---|---|---|---|---|
| A1 | `scav_rat` arithmetic | 4 / 19 / 35, threshold-dependent | 13 / 22 / 35, recovered | word differs |
| A1 | `scav_rat` geometric | 5 / 9 / 20, threshold-dependent | 8 / 14 / 26, recovered | word differs |
| A1 | `scav_rat` median | 5 / 12 / 28, threshold-dependent | 12 / 16 / 26, recovered | word differs |
| A4 | `scav_rat` arith; geo; median | 7 / 18 / 27 recovered; 4 / 5 / 19 not recovered; 6 / 13 / 21 threshold-dependent | 5 / 16 / 30; 5 / 11 / 20; 5 / 11 / 19, all threshold-dependent | word differs, or not "recovered" |
| A4 | `diatomgraz` eqpac leg | 0 / 3 / 13, not recovered | 5 / 7 / 13, threshold-dependent | word differs |
| A17 | `scav_rat` | recovered: arithmetic 22 / 34 / 37, geometric 11 / 24 / 34, median 8 / 34 / 37 | collapse-dependent: arithmetic 19 / 34 / 35 and geometric 12 / 26 / 35 recovered, median 6 / 34 / 35 threshold-dependent | word differs (§5 rule 3) |
| A17 | `Biggrow` | 2, not recovered | 8, recovered | word differs |
| A20 | `alpfe` | 50, recovered; 38/150 at the bound, 40/50 without them | 50; 50/150 at the bound, 34/50 without them | at the bound in B (§4) |
| A20 | `diatomgraz` SO leg | 2 / 8 / 12, threshold-dependent | 4 / 5 / 11, not recovered | word differs |
| A10 | `alpfe` | 50; 129/150 at the bound | 50; 124/150 at the bound | at the bound in both runs |
| A10 | `scav_rat` | collapse-dependent: arithmetic and median recovered, geometric 7 threshold-dependent | the same; geometric 9 | not "recovered" in either run (§5 rule 3) |
| A10 | `Biggrow` | 9, recovered | 4, not recovered | word differs |
| A9 | everything | not clean (27/50) | not clean (32/50) | NOT QUOTED |

Per collapse, some `scav_rat` counts agree between runs (A17 arithmetic 34 and 34, geometric 24 and 26; A10
arithmetic 23 and 26, median 19 and 19), and the tool flags those single collapses. Rule 3 grades `scav_rat` as one
word over the three collapses, and only a "recovered" word is tested for replication, so neither arm's `scav_rat`
replicated. The Job C replication note listed the same per-collapse rows under "What replicated"; by the same rule they
did not replicate there either.

In every A1 `scav_rat` row the failing run fails only at the 0.35 band, on counts of 4–5 against a null of 0
(P = 0.059 and 0.028 against a line of 0.01); B has 8–13 there. By region at 0.40 (arithmetic / geometric / median)
the North Atlantic (39 / 12 / 31 in A, 41 / 15 / 32 in B) and the Southern Ocean (28 / 40 / 23, 26 / 40 / 22) barely
move; the equatorial Pacific moves from 1 / 1 / 1 to 9 / 9 / 9. *Computed here* from the per-seed records: at 0.35,
where the word is decided, the passes with the equatorial Pacific in band go from 1 to 8 under every collapse, while
the passes on the North Atlantic and the Southern Ocean alone go from 3 / 4 / 4 to 5 / 0 / 4. The equatorial Pacific
decides the word. The basin medians agree between
runs and still disagree with each other: 0.26 / 0.65 / 1.39× the published value in A and 0.28 / 0.68 / 1.39× in B
(eqpac / natl / SO).

## "Not recovered" verdicts that hold (same word, P > 0.05)

- **A1 `alpfe`:** 0/50 and 0/50 at every band, below the null in both runs (null 4 / 15 / 28 in A, 0 / 8 / 30 in
  B). Medians 0.38 / 0.25 / 0.21× in A and 0.34 / 0.24 / 0.21× in B. None at a bound.
- **A1 `Smallgrow`** 1 and 0; **`Biggrow`** 4 and 5; **`diatomgraz` eqpac leg** 1 and 2 (28/50 and 30/50 values at
  the bound).
- **A17 `alpfe`** 0 and 0; **`Smallgrow`** 5 and 6; all three **`diatomgraz` legs** 0 and 0, with values at the bound
  50 / 50 / 41 of 50 in A and 50 / 50 / 40 in B.
- **A14 `alpfe`, `scav_rat`, all `diatomgraz` legs:** 0 and 0 (legs at the bound 50 / 50 / 28 in A, 50 / 50 / 31 in
  B).
- **A20 `diatomgraz`:** eqpac 6 and 6, not recovered; natl 10 and 11, threshold-dependent in both.
- **A3 (global scalar) `R_PICPOC`:** 0 and 0, so the per-cell field is load-bearing for `R_PICPOC` in both runs.

## A4 by region, both runs (*computed here*)

| run | eqpac in band | natl | SO | ≥2-of-3 (graded) | of which natl + SO | cell-weighted (not graded) | medians eqpac / natl / SO [IQR] |
|---|---|---|---|---|---|---|---|
| A | 1 | 30 | 12 | 12 | 12 | 37 | 0.23 [0.19, 0.29] / 1.30 [1.12, 1.75] / 1.66 [1.41, 2.21] |
| B | 0 | 30 | 15 | 15 | 15 | 33 | 0.20 [0.16, 0.27] / 1.20 [1.05, 1.87] / 1.60 [1.32, 2.22] |

- The count is the Southern Ocean leg's. The North Atlantic is in band for 30 of 50 seeds in both runs, the
  equatorial Pacific almost never.
- Band sensitivity: A 10 / 12 / 15, B 14 / 15 / 16. The count rises with the band and does not peak at 0.40.
- At 0.45 one seed of A (seed 220) has all three regions in band; at 0.40 none does.
- With the anchor (A1) the same parameter is 50/50 in both runs, with regional medians 1.18–1.27. *Computed here* the
  same way, at 0.40: the equatorial Pacific is in band in 44 and 47 seeds, the North Atlantic in 50 and 50, the
  Southern Ocean in 45 and 44, and all three in 39 and 41. Without the anchor the equatorial Pacific is in band in 1
  and 0 seeds, and its median is 5.7 to 7.9 times smaller than in the other two regions.
- The anchor is the only difference between A1 and A4. Turning it off leaves passes under the ≥2-of-3 rule on the
  North Atlantic and the Southern Ocean alone. This per-region split was not pre-registered.

## The §5 readings, with both runs

1. **A18.** Met: `alpfe`, `scav_rat` (all three collapses), `R_PICPOC` and all three `diatomgraz` legs are recovered
   in both runs and replicated. `R_PICPOC` adds no evidence. `Smallgrow` (18, 21) and `Biggrow` (23, 26) replicated
   too.
2. **A19 / A20.** `scav_rat` and `R_PICPOC` survive 10% and 30% error. `diatomgraz` legs survive 10% and are lost at
   30%. `alpfe` survives 10% in both runs and 30% only in A: in B 50 of 150 values are at the bound, that is in the
   top 3% of the allowed range, above 1.047× the published value (the upper bound itself is 1.077×). This is about
   this error model only.
3. **A21 with A17.** As in Job C: the outputs of both arms do not depend on the CO2 unit (bitwise equal to Job C's
   in the main run). A21 recovers every parameter in both runs. A17 recovers no `alpfe`, `Smallgrow` or `diatomgraz`
   leg in either. Table row "recovered / not": these target types are enough in a world where the box is right; on real data
   something else differs (box, forcing or data error; not separated). For `scav_rat` the row differs between runs:
   "recovered / recovered" ("Consistent.") in A, and "recovered / not" in B, where A17's word is collapse-dependent.
   A17's `scav_rat` did not replicate, so it is not called recovered.
4. **A1 with A18.** The twin returns `alpfe` and the real-data fit does not, in both runs (0.21–0.38× the published
   value). The failure is not a failure of the optimiser on a well-posed problem.

## Reading under the parent pre-registration's §14 (final)

| §14 "minimum evidence" condition | A (seeds 200–249) | B (seeds 250–299) |
|---|---|---|
| A10 passes | yes | yes |
| A18 recovers all four (`diatomgraz`: at least one leg) | yes | yes, replicated |
| `R_PICPOC` passes in A1 (quotable, not DT-sensitive) | yes: 47 / 50 / 50 | yes: 49 / 50 / 50 |
| `R_PICPOC` "not recovered" in A4 | **no**: recovered, 10 / 12 / 15 | **no**: recovered, 14 / 15 / 16 (replicated, P = 0.65) |
| A1 vs A3 contrast "per-cell field load-bearing" | yes | yes |
| the replication repeats A1's `R_PICPOC` | — | yes: 50 and 50, P = 1.0 |

§14 names this case: "Mixed: anything else (for example A4 still recovers `R_PICPOC`). Reported as mixed, with the
failing condition named." **Final reading: Mixed; the failing condition is A4, in both runs.** No "not supported"
condition holds: A18 recovers all four, `R_PICPOC` passes in A1, and the replication repeats it. The "stronger
evidence" level needs the minimum first, so it does not apply, although the `diatomgraz` North Atlantic and Southern
Ocean legs pass in A1 and replicate. As before, `R_PICPOC` is not evidence for the method in any arm (corrected
pre-registration §5).

## The reproduction check, run B (reported, not a gate)

From the grader log, section (ii): every per-seed regional ratio within 0.005 of Job C's same arm and seed.

| arm | values | bitwise equal | result |
|---|---|---|---|
| A10 setup check | 2700 | 1083 | **FAIL**: 636 differ at two decimals; largest difference 2.37 (seed 261, `Smallgrow` median eqpac: Job D 0.554 vs Job C 2.926) |
| A11, A2, A15 and the three A16 nulls | 2700 or 900 each | all | PASS |

*Computed here*, seed by seed (final loss and every parameter):

- A10 differs in seeds 260–289 and is bitwise equal in seeds 250–259 and 290–299. These are whole tasks: tasks 26,
  27 and 28 of each array differ, tasks 25 and 29 are equal. The 1083 equal values are the 20 equal seeds
  (20 × 54 = 1080) and 3 `alpfe` values that sit at the upper bound (within 3e-4 of 1.0) and coincide.
- In run A one task of five differed (task 26). Thirty seeds diverging independently would form exactly three whole
  tasks with probability C(5, 3) / C(50, 30) ≈ 2.1e-13, so again the difference is set when a task starts.
- Nodes, Job C replication (array 2245651) → Job D replication (array 2273510): task 25 node A → node B (equal);
  task 26 node C → node D, task 27 node E → node F, task 28 node G → node H (all differ); task 29 node C → node C (equal).
  Task 25 is equal across two different nodes, so node identity alone does not decide it. The mechanism is not
  identified.
- Size: every count the grader prints for A10 moved by at most 4 seeds between Job C and Job D (`scav_rat` median at
  0.40: 15 vs 19), and no A10 word changed. In run A the largest move was one seed.

Consequence, unchanged from the main-run note: the addendum's premise, that with the same seeds a Job C vs Job D
difference comes from the unit alone, does not hold seed by seed, so table (i) stays withheld. Job D's verdicts
against its own nulls, and the replication between A and B, do not depend on it. The cause test stays not run, by the
owner's decision of 2026-12-20.

## Gates and bookkeeping

- B: `### all gates passed: True`, verdict tool exit 0, `GRADE_FAILED=0`, log stamp 2026-12-20_12:24:01 (UTC).
  100/100 tasks COMPLETED; `verify_run` exit 0 for all 20 arms; n = 50/50 everywhere.
- Null A2 in B: `alpfe` 0 / 8 / 30 (≤0.30: 0), `Smallgrow` 1 / 1 / 1, every other parameter 0. The aggregate
  `diatomgraz` null passes 37/50 at 0.40, as expected from its prior midpoint; legs are graded at ≤0.10, where the null
  is 0/50.
- DT check (A9): not clean in either run (27/50 and 32/50 clean seeds; 48 needed), so it is not quoted and the
  step-agreement test is not used, as in the Job C replication. A1 is clean, so its verdicts are quoted as they stand.
- A1 vs A3 contrast: `R_PICPOC` per-cell field load-bearing in both runs (50 vs 0, P = 1.8e-15). `scav_rat` reads
  load-bearing in B only, under all three collapses (22 / 14 / 16 vs 0; P = 4.8e-07, 1.2e-04, 3.1e-05); in A, where
  A1 `scav_rat` was threshold-dependent, no contrast was established. Not replicated.
- Bonferroni sensitivity for A1 (P < 0.00125): `R_PICPOC` recovered in both runs; `diatomgraz` natl recovered in both;
  SO recovered in A and threshold-dependent in B; `scav_rat` collapse-dependent in both.
- Both runs grade the same 20 arms from the same frozen tree. No number here comes from pooling the two runs.
- B's output root and logs were copied to durable project storage on 2026-12-20, with A's; a dry-run comparison found
  no difference. Slurm records: array 2273510 has 100 tasks COMPLETED (14.67 h summed), grader 2273511 COMPLETED 0:0.

## What this does and does not support

Supported by two separately submitted 50-seed runs (CO2 in micro-atm, tree `e07b1e1`):

- the method returns the box's own `alpfe`, `scav_rat` and `diatomgraz` from exact box-made targets, and from the
  fewer target types of A21;
- `scav_rat` and `R_PICPOC` survive 10% and 30% target error; `diatomgraz` legs and `alpfe` survive 10%;
- on real targets `alpfe` is not recovered (0.21–0.38× the published value, below its null), although the twin with
  the same target types recovers it;
- on real targets the `diatomgraz` North Atlantic and Southern Ocean legs carry a leg-level signal;
- `R_PICPOC` passes with its anchor (50/50 in both runs; the equatorial Pacific in band in 44 and 47 seeds); without
  the anchor it still passes in 12 and 15 of 50 seeds, at the 0.40 band always through the North Atlantic and the
  Southern Ocean, never the equatorial Pacific. `R_PICPOC` is never evidence for the method.

Not supported: any recovery of `scav_rat` on real data; any `diatomgraz` signal on real data in the equatorial
Pacific; `alpfe` under 30% target error; any statement from A9; the §14 "minimum evidence" (A4 fails), and with it
the reading that the outcome supports `R_PICPOC` only; any reading of the Job C vs Job D table (i), or any attribution
of a Job C vs Job D difference to the CO2 unit; any cause for the non-reproducing A10 tasks.

## Provenance

| item | value |
|---|---|
| tree | `tree_e07b1e1` (freeze commit `e07b1e1`), the same as the main run |
| array | job 2273510 (`afterok:2273359`), 100/100 tasks COMPLETED, 14.67 h summed task elapsed time (GPU); the main run took 14.62 h |
| grading | job 2273511 (`afterany:2273510,afterok:2273359`), COMPLETED 0:0, verdict tool exit 0, `all gates passed: True`, `GRADE_FAILED=0`, log stamp 2026-12-20_12:24:01 (UTC) |
| output root | `jobD_e07b1e1_s250`; copied to durable project storage on 2026-12-20 |
| machine records | grader log md5 `2f61ded0b5c94f0068ad90840821a963`; `graded/verdicts.json` md5 `c5880cac904171354a20739a936a4f12`; `compare_jobC.json` md5 `372204d5a8de0d73c86fb9c4389c42f6`; main-vs-replication record `compare_s200_s250.json` md5 `3b54a7b388eb455d0134e6bd8b521532` |
| main run | [`2026-12-20_paper1_jobD_results.md`](2026-12-20_paper1_jobD_results.md): array 2273358, grader 2273359 |
