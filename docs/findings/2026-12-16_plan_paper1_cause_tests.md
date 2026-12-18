# Plan: small tests of why `scav_rat` (twin) and `alpfe` (A1) failed in paper-1 Job A (#257)

> **Written 2026-12-16 before any of these runs exist.** Approved by the owner the same day. n = 10 seeds (0–9, the
> same seeds as Job A's first chunk), so this is a cause test, not a recovery result and not a replication. It cannot
> change any Job A verdict or the §14 judgement.

Two suspected causes ([Job A results](2026-12-16_paper1_jobA_results.md)):

1. **Iron-budget term.** The PINN term's hand-written surface-iron budget omits the Eppley factor and the layer 1–2
   iron diffusion, so it penalises the true parameters in the self-twin.
2. **Diatoms.** Under the time reading the fixed diatom rate is 2.32 instead of 0.43 per day. The box's biogenic
   silica is then far above the POSi target, and lowering `alpfe` (the iron supply) is the main way to reduce it.

| arm | Job A arm | change | expected, if the cause is right |
|---|---|---|---|
| D0 | A2 | none (untrained null) | as Job A |
| D1 | A1 | none (control) | as Job A chunk 0: `alpfe` 0/10 |
| D2 | A1 | PINN weight 0 | `alpfe` stays at 0–2/10 |
| D3 | A1 | PINN from the exact model step | `alpfe` stays at 0–2/10 |
| D4 | A18 twin | none (control) | as Job A chunk 0: `scav_rat` 0/10 |
| D5 | A18 twin | PINN weight 0 | `scav_rat` at least 8/10 in all three collapses |
| D6 | A18 twin | PINN from the exact model step | same as D5 |
| D7 | A1 | POSi weight 0 | `alpfe` at least 7/10 |
| D8 | A1 | fixed diatom, Syn, ProLL at legacy rates | `alpfe` at least 7/10 |
| D9 | A1 | D3 and D7 together | `alpfe` at least 7/10 |

**Reading.** Per-AOI at least 2 of 3 within 40% of Carroll, as in Job A; `scav_rat` in all three collapses.

- **Cause 1 confirmed** if D6 reaches 8/10 and D4 stays at 2/10 or below. If D5 and D6 both stay at 2 or below, the
  term is wrong but is not what stops the twin. Anything between is "partly".
- **Cause 2 confirmed** if D7 and D8 both reach 7/10 (7/10 against 0/10 is one-sided Fisher P = 0.002) and D1 stays at
  2 or below. If only one does, that arm's change is named and nothing more. If neither does but the `alpfe` ratio to
  Carroll rises, it is a contributor, and the subsurface iron target is the next suspect.
- D1 or D4 disagreeing with Job A's first chunk by more than 2 of 10 makes the job unusable.
- All parameters are printed for all arms, whatever the outcome. D8 is a probe of the cause, not a proposed model:
  fixed rates at the legacy value are not how Darwin reads them.

Code: `scripts/slurm/paper1_diag/`; switches `PINN_DFE1_EXACT` and `FIXED_PFT_RATES_LEGACY` in the runner, both off by
default. This commit changes the runner, so its tree is not the one pinned for Job A or Job B.
