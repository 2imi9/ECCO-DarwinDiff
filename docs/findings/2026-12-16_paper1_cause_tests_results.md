# Results: ten small cause tests for paper-1 Job A (#257)

> Plan, written first: [2026-12-16_plan_paper1_cause_tests.md](2026-12-16_plan_paper1_cause_tests.md). Slurm 2226336,
> 10/10 tasks COMPLETED, tree `32e87b6`, seeds 0–9, `verify_run` exit 0 on every arm. n = 10 per arm: these say **why**
> a fit failed, never how often it succeeds, and they change no Job A verdict and not the §14 judgement.

## Answer

1. **`scav_rat` in the self-twin: cause confirmed.** The hand-written iron-budget term stopped it. With the term computed
   from the exact model step the twin goes from 0/10 to **10/10 under all three collapses** (medians 1.03–1.05× the true
   value). Dropping the term gives the same counts.
2. **`alpfe` on real targets: the planned confirmation was not met.** The plan needed both diatom arms at 7/10 or more.
   Putting the fixed growth rates back gives 10/10, removing the silica target gives only 5/10. By the plan, only the
   fixed-rate change is named.
3. **The 10/10 is not a recovery.** With the old rates `alpfe` sits at its upper bound of 1.0 (28 of 30 basin values at
   0.97 or above), and 1.0 happens to be 1.08× Carroll. So the growth rates decide **which way `alpfe` is pushed**: up
   to the bound at the old rates, down to about 0.2× Carroll at the correct ones.
4. **Correcting the iron term does not rescue the real-target fit.** `alpfe` stays 0/10 and `scav_rat` stays about 3/10.

## Counts (per-AOI at least 2 of 3 within 40%, out of 10)

`scav_rat` is arithmetic/geometric/median. `alpfe` ratio is the median over seeds, ×Carroll, eqpac/natl/SO.

| arm | change | `alpfe` | `alpfe` ratio | at the bound (≥0.97), of 30 | `scav_rat` | `diatomgraz` legs ≤0.10 | `R_PICPOC` | Small/Biggrow |
|---|---|---|---|---|---|---|---|---|
| D0 | untrained null | 2 | 0.52/0.55/0.55 | 0 | 0/0/0 | 0/0/0 | 0 | 0/0 |
| D1 | A1 control | 0 | 0.18/0.20/0.19 | 0 | 3/4/3 | 0/4/0 | 10 | 0/0 |
| D2 | A1, iron term off | 0 | 0.27/0.23/0.20 | – | 4/4/4 | 0/6/2 | 10 | 0/0 |
| D3 | A1, iron term exact | 0 | 0.27/0.23/0.20 | 0 | 3/3/3 | 0/4/0 | 10 | 0/1 |
| D4 | twin control | 10 | 0.70/0.73/0.73 | 0 | **0/0/0** | 10/10/9 | 10 | 0/0 |
| D5 | twin, iron term off | 10 | 0.98/0.98/0.97 | – | **10/10/10** | 10/10/10 | 10 | 4/7 |
| D6 | twin, iron term exact | 10 | 0.98/0.98/0.97 | 0 | **10/10/10** | 10/10/10 | 10 | 4/7 |
| D7 | A1, silica target off | 5 | 0.60/0.53/0.57 | 7 | 0/0/0 | 0/0/0 | 10 | 0/0 |
| D8 | A1, fixed rates at old values | 10 | 1.07/1.08/1.08 | **28** | 7/5/7 | 2/0/0 | 10 | 0/0 |
| D9 | A1, exact term and silica off | 9 | 1.06/0.98/0.97 | 14 | 1/0/0 | 0/1/2 | 10 | 0/0 |

Controls: D1 and D4 agree with Job A's first ten seeds within the allowed 2 of 10 (D1 `scav_rat` 3/4/3 against 1/3/3;
everything else within 1). They are not identical. D2 and D3 have 7/10 seeds free of clamping (North Atlantic only);
the other trained arms checked (D1, D6, D7, D8, D9) have 10/10.

## What this means

- **The corrected twin is the first one here that returns all four target parameters**, plus `Biggrow` in 7/10 and
  `Smallgrow` in 4/10. `alpfe` is within 5% of the truth in 10/10 and is not at its bound. So the method works when the
  data come from the box itself. That is necessary, not sufficient: the twin has no noise and no model error.
- With the twin repaired, the remaining failures on real targets point to a **difference between the box and what it is
  fitted to**, not to the optimiser or a missing observation type in this setting.
- **Earlier `alpfe` passes sit at the bound too.** In the first ten seeds of Job A, the old-rate setup check A10 has 25
  of 30 values at 0.97 or above, and the Southern-Ocean-only arm A5 has 10 of 10. This is the known railing problem
  ([2026-08-05](2026-08-05_alpfe_rails_to_whatever_bound_it_is_given.md)). So the A5 wording "regionally identifiable
  in SO" in the [Job A record](2026-12-16_paper1_jobA_results.md) must not be quoted as an estimate of `alpfe`: it is
  a fit pinned to the bound.
- D9 has 9/10 but half its values at the bound and some far below it, so it is not a recovery either.
- `R_PICPOC` is 10/10 in every trained arm, whatever is changed. That fits the earlier finding that the Daniels
  ratio sets it almost directly.

## Not established

- Whether the corrected twin result holds at 50 seeds or on fresh seeds.
- Which of the three fixed rates (diatom, Syn, ProLL) matters: D8 changed all three together.
- Why silica removal only half restores `alpfe`. The subsurface iron target is the next suspect, not tested.
- Whether any corrected box matches the real targets. None was tried.

Outputs: `/scratch/USER/paper1rerun/diag_32e87b6` (30-day purge).
