# Paper 1, Job C replication: what held on fresh seeds and what did not (#257)

> **Recorded 2026-12-18** from the grader log `GRADED_jobC_2245652.log` (array 2245651, seeds 250–299, tree `fcb42eb`)
> and its `MAIN RUN vs REPLICATION` block. Every count is copied from the tool's output; nothing is recomputed.
> The main run is [`2026-12-17_paper1_jobC_results.md`](2026-12-17_paper1_jobC_results.md) (seeds 200–249).
> Rules and words are those of the frozen pre-registration
> [`2026-12-17_prereg_paper1_corrected_rerun.md`](2026-12-17_prereg_paper1_corrected_rerun.md) §4–§6.
> Below, **A** is the main run and **B** is the replication. Counts are at the 0.40 band unless three are given
> (0.35 / 0.40 / 0.45; `diatomgraz` legs 0.05 / 0.10 / 0.15).

## Answer first

- **The replication is quotable.** All gates passed, A10 passes, 100/100 tasks completed, all 20 arms graded,
  every arm clean except A9.
- **The exact twin (A18) replicated.** `alpfe` 50/50 and 50/50, `scav_rat` 50/50 and 50/50 under all three collapses,
  `R_PICPOC` 50/50 and 50/50, every `diatomgraz` leg 50/50 and 50/50, no value at a bound in either run. The §5
  condition for "the method returns the box's own parameters" is **met**.
- **The fewer-data twin (A21) replicated on every parameter.**
- **With errors in the targets:** `scav_rat` and `R_PICPOC` survive 10% and 30% in both runs. `diatomgraz` legs
  survive 10% in both runs and are lost at 30% in both runs. `alpfe` is "at the bound, not a recovery" at both error
  sizes in both runs, so by §5 it is lost; its medians are 0.90–1.04× Carroll.
- **Real targets (A1):** `alpfe` is not recovered in both runs (0/50 and 0/50, below the null both times).
  `R_PICPOC` replicated (50/50, 50/50) and is anchor-set, not evidence for the method.
- **`scav_rat` on real targets did NOT replicate.** A reads "threshold-dependent", B reads "recovered", under all three
  collapses. The counts do not differ (20 vs 24, P = 0.55); the word does. By §5 only "recovered" counts, and by §6 a
  verdict must be the same in both runs. **We do not call `scav_rat` recovered on real data.**
- **`diatomgraz` on real targets:** the North Atlantic leg replicated as a leg-level signal (20/50 and 27/50,
  P = 0.23). The Southern Ocean leg did not (leg-level signal in A, threshold-dependent in B). The equatorial
  Pacific leg is not recovered in both runs.
- **The coarser step (A9) is not clean in either run** (32/50 and 37/50 clean seeds; 48 needed). It is not quoted,
  so the step-agreement test cannot be used in either run.

## What replicated (same word in both runs, two-sided Fisher P > 0.05, §4 applied)

| arm | parameter | A | B | P |
|---|---|---|---|---|
| A18 exact twin | `alpfe` | 50/50 | 50/50 | 1.0 |
| A18 | `scav_rat` arith / geo / median | 50 / 50 / 50 | 50 / 50 / 50 | 1.0 |
| A18 | `R_PICPOC` | 50/50 | 50/50 | 1.0 |
| A18 | `diatomgraz` eqpac / natl / SO (≤0.10) | 50 / 50 / 50 | 50 / 50 / 50 | 1.0 |
| A18 | `Biggrow` | 19/50 | 23/50 | 0.54 |
| A19 twin, 10% error | `scav_rat` (all three) | 50/50 | 49/50 | 1.0 |
| A19 | `R_PICPOC` | 50/50 | 50/50 | 1.0 |
| A19 | `diatomgraz` eqpac / natl / SO | 17 / 20 / 19 | 22 / 19 / 21 | 0.41 / 1.0 / 0.84 |
| A19 | `Smallgrow`, `Biggrow` | 19, 25 | 23, 28 | 0.54, 0.69 |
| A20 twin, 30% error | `scav_rat` arith / geo / median | 40 / 40 / 40 | 41 / 41 / 43 | 1.0 / 1.0 / 0.60 |
| A20 | `R_PICPOC` | 49/50 | 47/50 | 0.62 |
| A20 | `Smallgrow`, `Biggrow` | 14, 17 | 17, 16 | 0.67, 1.0 |
| A21 fewer-data twin | `alpfe`, `scav_rat` (all three), `R_PICPOC`, all three `diatomgraz` legs | 50/50 each | 50/50 each | 1.0 |
| A21 | `Smallgrow`, `Biggrow` | 13, 22 | 15, 26 | 0.82, 0.55 |
| A1 real targets | `R_PICPOC` (anchor-set) | 50/50 | 50/50 | 1.0 |
| A1 | `diatomgraz` natl leg | 20/50 | 27/50 | 0.23 |
| A17 real, fewer terms | `R_PICPOC` (anchor-set) | 33/50 | 35/50 | 0.83 |
| A17 | `scav_rat` arith, geo | 34, 24 | 34, 26 | 1.0, 0.84 |
| A14 observations only | `R_PICPOC`, `Smallgrow`, `Biggrow` | 34, 16, 16 | 31, 15, 7 | 0.68, 1.0, 0.056 |
| A4 anchor off | `diatomgraz` natl, SO legs | 31, 29 | 26, 32 | 0.42, 0.68 |
| A10 legacy setup | `R_PICPOC`; `scav_rat` arith, median; `diatomgraz` eqpac | 48; 23, 19; 12 | 48; 23, 15; 16 | 1.0; 1.0, 0.53; 0.50 |
| A16 eqpac only (global scalar) | `Smallgrow`, `Biggrow` | 50, 50 | 50, 50 | 1.0 |
| A16 natl only (global scalar) | `diatomgraz` natl | 50/50 | 50/50 | 1.0 |

The A16 arms are global-scalar and near-identical across seeds, so their counts are not independent successes (§6).
`Biggrow` in A14 passes the rule with P = 0.056, just above the 0.05 line, on counts of 16 and 7.

## What did not replicate, or cannot be called a recovery

| arm | parameter | A | B | why |
|---|---|---|---|---|
| A1 | `scav_rat` arith | 6 / 20 / 32 threshold-dependent | 10 / 24 / 33 recovered | word differs |
| A1 | `scav_rat` geometric | 5 / 12 / 20 threshold-dependent | 10 / 21 / 29 recovered | word differs |
| A1 | `scav_rat` median | 5 / 16 / 23 threshold-dependent | 12 / 19 / 28 recovered | word differs |
| A1 | `diatomgraz` SO leg | 8 / 12 / 20 leg-level signal | 5 / 10 / 22 threshold-dependent | word differs |
| A17 | `scav_rat` median | 8 / 34 / 37 recovered | 6 / 34 / 35 threshold-dependent | word differs, so `scav_rat` fails "all three collapses" |
| A17 | `Biggrow` | 2/50 not recovered | 8/50 recovered | word differs |
| A18 | `Smallgrow` | 6 / 19 / 38 threshold-dependent | 15 / 26 / 41 recovered | word differs |
| A19, A20 | `alpfe` | 50, 48; at the bound 37/150, 39/150 | 50, 50; at the bound 33/150, 51/150 | "at the bound, not a recovery" in both runs (§4) |
| A10 | `alpfe` | 50/50; at the bound 129/150 | 50/50; at the bound 125/150 | at the bound in both runs |
| A10 | `scav_rat` geometric | 8/50 threshold-dependent | 7/50 threshold-dependent | not "recovered" in either run |
| A10 | `Biggrow` | 9/50 recovered | 5/50 not recovered | word differs |
| A4 | `scav_rat` arith | 11/50 threshold-dependent | 15/50 recovered | word differs |
| A9 | everything | not clean (32/50) | not clean (37/50) | NOT QUOTED |

In every A1 `scav_rat` row the run that fails does so only at the 0.35 band (P = 0.013 and 0.028 against a line of
0.01), on counts of 5–6 against 10–12. This is the same knife edge the pass-band note describes; the replication
rule is doing its job by refusing to settle it. The basin medians agree between runs and still disagree with each
other: 0.30 / 0.69 / 1.42× Carroll in A and 0.38 / 0.74 / 1.41× in B (eqpac / natl / SO).

## "Not recovered" verdicts that hold (same word, P > 0.05)

- **A1 `alpfe`:** 0/50 and 0/50 at every band, below the null in both runs (null 4/15/28 in A, 0/8/30 in B).
  Medians 0.30 / 0.24 / 0.21× in A and 0.26 / 0.23 / 0.20× in B. None at a bound.
- **A1 `Smallgrow`** 0 and 0; **`Biggrow`** 4 and 3; **`diatomgraz` eqpac leg** 3 and 4 (28/50 and 32/50 at the bound).
- **A4 (anchor off) `R_PICPOC`:** 0/50 and 0/50. **A3 (global scalar) `R_PICPOC`:** 0/50 and 0/50; the per-cell
  field is load-bearing for `R_PICPOC` in both runs. `R_PICPOC` is set by its anchor and by the per-cell field.
- **A17 `alpfe`** 0 and 0; **`Smallgrow`** 5 and 6; all three **`diatomgraz` legs** 0 and 0, with 40–50 of 50 values
  at the bound in B.
- **A14 `alpfe`, `scav_rat`, all `diatomgraz` legs:** 0 and 0.
- **A20 `diatomgraz`:** eqpac 6 and 4 (not recovered), natl 8 and 9, SO 7 and 7 (threshold-dependent): lost at 30%.

## The §5 readings, with both runs

1. **A18.** Met: `alpfe`, `scav_rat` (all three collapses), `R_PICPOC` and all three `diatomgraz` legs are recovered in
   both runs and replicated. `R_PICPOC` adds no evidence. `Biggrow` replicated as recovered with bimodal estimates
   (eqpac median 2.68× [0.97, 3.15] in A and 1.68× [0.97, 3.10] in B); `Smallgrow` did not replicate.
2. **A19 / A20.** `scav_rat` survives 10% and 30% error. `R_PICPOC` survives both. `diatomgraz` legs survive 10% and
   are lost at 30%. `alpfe` is lost at both by the bound rule; its upper bound (1.0) is 1.077× Carroll, so the rule
   fires on estimates that are close to the truth. This is about this error model only.
3. **A21 with A17.** A21 recovers every parameter in both runs. A17 does not recover `alpfe`, `Smallgrow` or any
   `diatomgraz` leg in either run. Table row "recovered / not": these target types are enough in a world where the
   box is right; on real data something else differs (box, forcing or data error; not separated). For `scav_rat` A17
   is recovered under the arithmetic and geometric collapses in both runs and not under the median in B, so by rule 3
   it did not replicate; we say "consistent under two collapses, not established".
4. **A1 with A18.** The twin returns `alpfe` and the real-data fit does not, in both runs. The failure is not a
   failure of the optimiser on a well-posed problem.

## Gates and bookkeeping

- Replication: `### all gates passed: True`, verdict tool exit 0, `GRADE_FAILED=0`, graded 2026-12-18 05:58 (cluster
  log time). A10 setup falsifier passes: `alpfe` 50 (need 45), `R_PICPOC` 48, Southern Ocean `scav_rat` geometric 50.
- Null A2 in B: `alpfe` 0 / 8 / 30 (≤0.30: 0), `Smallgrow` 1 / 1 / 1, `scav_rat`, `Biggrow`, `R_PICPOC` 0.
  The aggregate `diatomgraz` null passes 37/50 at 0.40, as expected from its prior midpoint; legs are graded at ≤0.10,
  where the null is 0/50.
- Bonferroni sensitivity for A1 in B (P < 0.00125): `scav_rat` recovered, `diatomgraz` natl recovered, SO
  threshold-dependent. In A both `diatomgraz` legs became threshold-dependent under this correction. So the natl leg
  is robust to the correction in one run of two.
- No arm was added, dropped or re-tuned. No number here comes from pooling the two runs.

## What this does and does not support

Supported by two independent 50-seed runs: the method returns the box's own `alpfe`, `scav_rat` and `diatomgraz`
from exact box-made targets; of the parameters not set by an anchor, `scav_rat` is the most robust to target error (`R_PICPOC` passes 49 and 47 at 30%); on real targets `alpfe` is
not recovered and `R_PICPOC` is set by its anchor; the real-data failure of `alpfe` does not come from too few
target types.

Not supported: any recovery of `scav_rat` on real data; any `diatomgraz` signal on real data outside the North
Atlantic leg; any statement about the time step from A9; any statement about `alpfe` under target error other than
"the bound rule fires".
