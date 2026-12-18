# Paper 1, Job C main run: results of the corrected rerun (#257)

> **Recorded 2026-12-17** from the grader log `GRADED_jobC_2243007.log` and the machine record `graded/verdicts.json`
> (md5 below). Every count is copied from the tool's output; nothing is recomputed. Rules and words are those of the
> frozen pre-registration [`2026-12-17_prereg_paper1_corrected_rerun.md`](2026-12-17_prereg_paper1_corrected_rerun.md)
> and its parent [`2026-12-16_prereg_paper1_time_reading_rerun.md`](2026-12-16_prereg_paper1_time_reading_rerun.md).
> **Seeds 200–249. Nothing here is replicated.** The replication (seeds 250–299, array 2245651, grader 2245652) was
> submitted after grading, as §6 requires. Every sentence below is provisional until it is graded.
> The research map is not updated in this commit: it is updated once, with the replication.

## Answer first

- **All gates passed and A10 passes**, so the run is quotable. All 20 arms graded, 100/100 tasks completed.
- **The exact twin (A18) returns the four main parameters.** `alpfe` 50/50, `scav_rat` 50/50 under all three
  collapses, `R_PICPOC` 50/50, all three `diatomgraz` legs 50/50 at every band. No value at a bound. The §5 condition
  for "the method returns the box's own parameters" is met in this run and still needs the replication.
- **With errors in the targets, `scav_rat` and `R_PICPOC` survive and `diatomgraz` does not.** `alpfe` is graded
  "at the bound, not a recovery" at both error sizes, so by §5 it is "lost", although its medians are 0.93–0.97×.
- **On real targets (A1) the picture of Job A stands.** `alpfe` 0/50, below its null. `R_PICPOC` 50/50, anchor-set.
  `scav_rat` is now **threshold-dependent** (20/12/16 at 0.40, but P > 0.01 at 0.35) and labelled DT-sensitive.
- **The fewer-data twin (A21) recovers everything, and the real-data fit with the same terms (A17) does not recover
  `alpfe`, the growth pair or any `diatomgraz` leg.** By the §5 table: these target types are enough when the box is
  right; on real data something else differs (box, forcing or data error; not separated).

## Twins (all against the null A2; counts at 0.35 / 0.40 / 0.45, `diatomgraz` legs at 0.05 / 0.10 / 0.15)

Null A2: `alpfe` 4 / 15 / 28 (≤0.30: 1), `Smallgrow` 0 / 0 / 1, everything else 0.

| parameter | A18 exact | A19 10% error | A20 30% error | A21 fewer targets |
|---|---|---|---|---|
| `alpfe` | 50 / 50 / 50, recovered | 50 / 50 / 50, **at the bound** (37/150) | 48 / 48 / 50, **at the bound** (39/150) | 50 / 50 / 50, recovered |
| `alpfe` ≤0.30 | 50 | 50 | 43 | 50 |
| `scav_rat` arithmetic | 50 / 50 / 50, recovered | 50 / 50 / 50, recovered | 39 / 40 / 42, recovered | 50 / 50 / 50, recovered |
| `scav_rat` geometric | 50 / 50 / 50 | 50 / 50 / 50 | 39 / 40 / 42 | 50 / 50 / 50 |
| `scav_rat` median | 50 / 50 / 50 | 50 / 50 / 50 | 39 / 40 / 43 | 50 / 50 / 50 |
| `R_PICPOC` | 50 / 50 / 50, recovered | 50 / 50 / 50, recovered | 47 / 49 / 50, recovered | 50 / 50 / 50, recovered |
| `Smallgrow` | 6 / 19 / 38, threshold-dependent | 15 / 19 / 26, recovered | 13 / 14 / 15, recovered | 12 / 13 / 41, recovered |
| `Biggrow` | 19 / 19 / 19, recovered | 24 / 25 / 27, recovered | 16 / 17 / 20, recovered | 22 / 22 / 22, recovered |
| `diatomgraz` eqpac | 50 / 50 / 50, leg-level signal | 9 / 17 / 33, leg-level signal | 4 / 6 / 10, not recovered | 50 / 50 / 50, leg-level signal |
| `diatomgraz` natl | 50 / 50 / 50, leg-level signal | 12 / 20 / 30, leg-level signal | 6 / 8 / 11, threshold-dependent | 50 / 50 / 50, leg-level signal |
| `diatomgraz` SO | 50 / 50 / 50, leg-level signal | 9 / 19 / 27, leg-level signal | 2 / 7 / 11, threshold-dependent | 50 / 50 / 50, leg-level signal |
| joint trio at 0.40 (printed) | 50 | 50 | 38 | 50 |

Median ratio to Carroll, eqpac / natl / SO (inter-quartile range in the log):

| parameter | A18 | A19 | A20 | A21 |
|---|---|---|---|---|
| `alpfe` | 0.98 / 0.98 / 0.98 | 0.97 / 0.97 / 0.95 | 0.96 / 0.95 / 0.93 | 0.99 / 0.99 / 0.99 |
| `scav_rat` | 1.03 / 1.03 / 1.04 | 1.02 / 1.06 / 1.10 | 1.04 / 1.18 / 1.24 | 1.02 / 1.01 / 1.03 |
| `R_PICPOC` | 1.02 / 1.00 / 1.09 | 1.01 / 1.00 / 1.11 | 1.03 / 1.02 / 1.18 | 1.02 / 1.00 / 1.13 |
| `diatomgraz` | 1.00 / 1.00 / 1.00 | 0.99 / 0.95 / 0.95 | 1.05 / 0.85 / 0.82 | 1.00 / 1.00 / 0.99 |
| `Smallgrow` | 0.62 / 0.62 / 0.63 | 0.88 / 0.96 / 0.97 | 0.74 / 1.32 / 1.71 | 0.59 / 0.58 / 0.60 |
| `Biggrow` | 2.68 / 2.66 / 2.65 | 1.24 / 1.38 / 1.47 | 1.53 / 2.11 / 2.65 | 3.24 / 3.19 / 3.18 |

Read under §5:

- **A18:** condition met in this run for `alpfe`, `scav_rat` (three collapses), `R_PICPOC` and all `diatomgraz` legs.
  `R_PICPOC` is a code check only.
- **A19/A20, per parameter:** `scav_rat` survives 10% and 30%. `R_PICPOC` survives both. `Smallgrow` and `Biggrow` are
  graded recovered at both, at 14–25 of 50. `diatomgraz` survives 10% as leg-level signal in all three legs and is
  lost at 30% in all three. `alpfe` is **lost at 10% and at 30% by the rule**, because the verdict does not survive
  the rail rule. The reason is visible in the numbers: the upper bound is 1.077× Carroll and the rail limit 1.047×,
  so an error of a few percent upward puts a correct estimate at the rail. This is a statement about the bound and
  this truth value, about this error model only.
- **Growth pair:** the twin's values are bimodal across seeds (`Smallgrow` inter-quartile 0.59–1.35×, `Biggrow`
  0.97–3.15× in A18). Counts of 13–25/50 are graded "recovered" against a null of 0, but most seeds are far from the
  truth. A18 `Smallgrow` is threshold-dependent. Not required by §5; not a headline.
- **A21 with A17** (same terms; box-made against real data):

| parameter | A21 | A17 | §5 sentence |
|---|---|---|---|
| `alpfe` | recovered 50 | not, 0/15, below null | enough when the box is right; on real data something else differs |
| `scav_rat` | recovered 50/50/50 | recovered 34/24/34 | consistent |
| `R_PICPOC` | recovered 50 | recovered 33 | consistent (anchor-set, not evidence) |
| `Smallgrow`, `Biggrow` | recovered 13, 22 | not, 5 and 2 | enough when the box is right; something else differs |
| `diatomgraz` legs | leg-level signal 50/50/50 | not, 0/0/0 (values at the bound 50, 50, 41 of 50) | enough when the box is right; something else differs |

## A1, real targets (null A2)

A1 is clean (50/50 seeds). No A1 value is at a bound except `diatomgraz` eqpac (28/50) and natl (2/50).

| parameter | A1 at 0.35 / 0.40 / 0.45 (null) | verdict | twin A18 | read with the twin (parent §9) |
|---|---|---|---|---|
| `R_PICPOC` | 50 / 50 / 50 (0) | recovered | recovered | anchor-set; never evidence for the method |
| `alpfe` | 0 / 0 / 0 (4 / 15 / 28); ≤0.30: 0 (1) | not recovered, below null | recovered | box–target difference, cause not established |
| `scav_rat` arithmetic | 6 / 20 / 32 (0) | threshold-dependent | recovered | not a recovery; DT-sensitive |
| `scav_rat` geometric | 5 / 12 / 20 (0) | threshold-dependent | recovered | (same) |
| `scav_rat` median | 5 / 16 / 23 (0) | threshold-dependent | recovered | (same) |
| `diatomgraz` eqpac | 1 / 3 / 11 (0) | not recovered | leg-level signal | box–target difference |
| `diatomgraz` natl | 8 / 20 / 36 (0) | leg-level signal | leg-level signal | leg-level signal, supported by the twin |
| `diatomgraz` SO | 8 / 12 / 20 (0) | leg-level signal | leg-level signal | leg-level signal, supported by the twin |
| `Smallgrow` | 0 / 0 / 0 (0 / 0 / 1) | not recovered | threshold-dependent | not identifiable here |
| `Biggrow` | 4 / 4 / 6 (0) | not recovered | recovered (19) | box–target difference |

- Median ratio to Carroll, eqpac / natl / SO: `alpfe` 0.30 / 0.24 / 0.21; `scav_rat` 0.30 / 0.69 / 1.42;
  `R_PICPOC` 1.28 / 1.19 / 1.21; `diatomgraz` 1.18 / 0.93 / 0.82.
- `scav_rat` legs at 0.40, arithmetic / geometric / median: eqpac 3 / 3 / 4, natl 42 / 19 / 37, SO 22 / 35 / 20.
  The three basins give values that differ by a factor of almost 5.
- Joint trio 0/50 under every collapse (printed).
- **Bonferroni** (P < 0.00125): the `diatomgraz` natl and SO legs become threshold-dependent. No other word changes.
- **DT (A9, step 0.125 d): A9 is not numerically clean, 32/50 clean seeds, 18 clamped.** Its verdicts are not quoted.
  This confirms the reason for the smaller step. The tool labels `scav_rat` DT-sensitive because the words differ
  (A9 "recovered", 20 / 12 / 14 at 0.40); the paired counts are almost the same (McNemar P = 1.0, 1.0, 0.75). All
  other rows agree. Under the parent's §7 `scav_rat` is not a headline.

## Controls and secondary arms (all clean, 50/50)

| arm | result at 0.40, arm (null) | read |
|---|---|---|
| A3 global scalar | `R_PICPOC` 0, `scav_rat` 0 / 0 / 0, `Smallgrow` 50, `diatomgraz` legs 50 / 50 / 50 | contrast only. Per-cell field load-bearing for `R_PICPOC` (McNemar P = 1.8e-15). Seeds near-identical (`R_PICPOC` 2.18× in all). The `scav_rat` contrast is "not established" because A1 is not "recovered" |
| A4 anchor off | `R_PICPOC` 0 (0); medians 0.42 / 4.56 / 4.49×. `scav_rat` 11 / 8 / 11, threshold-dependent | `R_PICPOC` is anchor-driven |
| A14 measurements only | `R_PICPOC` 34, `Smallgrow` 16, `Biggrow` 16 recovered; `alpfe` 0 (12) below null; `scav_rat` 0; `diatomgraz` legs 0 with values at the bound (50, 50, 28 of 50) | as in Job A |
| A16 eq / na / so | eq: `Smallgrow` 50, `Biggrow` 50 recovered, `diatomgraz` threshold-dependent. na: `diatomgraz` 50 recovered. so: `alpfe` 50 (0), threshold-dependent (null 50 at 0.45), median 1.03× | near-deterministic across seeds; each count is in effect one outcome |
| A17 no Darwin patterns | see the A21 table | |
| A10 setup check | `alpfe` 50 (15), `R_PICPOC` 48 (0), SO `scav_rat` geometric 50 (0): **passes** | setup only. `alpfe` at the bound in 129/150 values |

## What is not established

- Replication of anything.
- Why `alpfe` fails on real targets. A21 shows the target types suffice when the box is right. Box structure,
  forcing and data error are not separated.
- Whether `alpfe` would survive target error with a wider upper bound. Not tested; no arm is added (§5).
- Any real-target estimate of `scav_rat`.
- Training-time clamping: the counter sees the final forward only.

## Provenance

| item | value |
|---|---|
| tree | `tree_fcb42eb` (freeze commit `fcb42eb`) |
| array | job 2243006, 100/100 tasks COMPLETED, 14.36 h summed task elapsed time (GPU) |
| grading | job 2243007, verdict tool exit 0, `all gates passed: True`, `GRADE_FAILED=0`, log stamp 2026-12-18_01:23:25 |
| output root | `/scratch/USER/paper1rerun/jobC_fcb42eb_s200` (30-day scratch purge; **not copied to durable storage**, the copy awaits the owner's approval) |
| machine record | `graded/verdicts.json`, md5 `5aa34167a4f073d6305a99f3f039a8f3` |
| replication | array 2245651, grader 2245652, submitted 2026-12-17 20:24 EST from the same tree |
