# Paper 1, Job A: results under the growth-time reading (#257)

> **Added after the cause tests** ([results](2026-12-16_paper1_cause_tests_results.md)): the twin failed on `scav_rat` because of the
> iron-budget term (10/10 once corrected, n = 10). The `alpfe` passes in A10 and A5 sit at the upper bound of 1.0, so
> "regionally identifiable in SO" below is the graded word, not an estimate of `alpfe`. No verdict below is changed.

> **Recorded 2026-12-16** from the machine record `graded/verdicts.json` (md5 below). Every count here is copied
> from that file or from the grader's text tables beside it; nothing is recomputed. Rules, words and the §14
> standard are those of the frozen pre-registration
> [`2026-12-16_prereg_paper1_time_reading_rerun.md`](2026-12-16_prereg_paper1_time_reading_rerun.md).
> **Seeds 0–49 overlap October and the flagship, so nothing here is replicated.** Job B (seeds 100–149) is on
> hold pending the owner's decision.
> **Every Job A verdict is provisional until a corrected rerun**, because of the defect below.

## Known defect found after grading

The iron-budget PINN residual in the runner (`scripts/run_v3.0_joint_multi_aoi.py:2346-2369`) does not match the
box it is meant to describe (`src/darwindiff/carroll6_5pft_2layer.py`, `fe_uptake` and `dDFe_1`): it omits the
Eppley temperature factor gamma_T on iron uptake and the layer 1–2 iron diffusion that the box step includes. Found
while diagnosing the A18 twin; the code mismatch was confirmed by reading both files.

- At the twin's true parameters every data term is 0, but the loss is 0.509, all of it from the PINN term; the
  fitted twin point has a lower loss, 0.211 (Slurm 2225350 and 2225472). So the twin's optimum is pulled away from
  truth by the PINN term. The A18 `scav_rat` median is 1.097e-06 against Carroll 6.025e-07, about 1.8× **high**.
- It affects every arm run with `NB23_PINN_WEIGHT=3`: **A1, A3, A4, A5, A7, A9, A10, A17, A18**. A14 and A16 run
  with the PINN weight at 0 and are not affected.
- **Its effect on A1's verdicts, `R_PICPOC` included, is not measured.** No count below has been corrected.
- The frozen §14 judgement, "Not supported", stands as graded: it is a statement about this job under the frozen
  rules, and a defect found afterwards does not rewrite it.

## Interpretation: `R_PICPOC` is set by the anchor, not recovered through the box

The grader's word for `R_PICPOC` is "recovered", and that word stands as graded. It is **not** evidence that the
method recovers a parameter through the box dynamics:

- In the default box, surface PIC and POC are made at rates R × mortality and mortality and sink with the same
  rate (`W_SINK_PIC = W_SINK` = 0.1/d; `src/darwindiff/carroll6_5pft_2layer.py:195,579,614`). So the surface
  PIC/POC ratio relaxes to R itself.
- The Daniels loss (`scripts/run_v3.0_joint_multi_aoi.py:2513-2518`) fits that same ratio to the observed CP:PP.
  The anchor therefore sets R almost directly.
- The observed Daniels cell geometric means alone already fall inside the 40% band: 0.0392 in eqpac and 0.0336 in
  natl, which are 0.92× and 0.79× Carroll's 0.04245. (These come from the coordinator's audit, `scratchpad/rpic_audit`.
  They are not recomputed here.)
- The untrained 0/50 is fixed by the bounds (0.005–1.5). Untrained medians are 17.4–17.9× Carroll, so the null
  carries no information. A4 (anchor off, 1/50) and A3 (global scalar, 0/50) show only that the anchor and a per-cell output
  carry R; neither shows identification through the box dynamics.
- The twin's 50/50 is near-tautological for the same reason.
- A1's fitted values are biased high. Medians over all 50 seeds of the per-AOI values are 1.28×, 1.19× and 1.18×
  Carroll (eqpac, natl, SO).
- The Daniels target is independent of Darwin, so older "not circular against Darwin" statements remain true.
  They do not make this a recovery by the model.

## Answer first

- **A10 passes, so Job A is quotable (provisionally, see the defect above).** Every arm is graded and numerically clean; every gate passed.
- **By the frozen §14 standard, the track is "Not supported".** §14 needs the self-twin (A18) to recover all four
  of `alpfe`, `scav_rat`, `diatomgraz`, `R_PICPOC`. A18 recovers three: `scav_rat` is **0/50 under all three
  collapses**. A replication job cannot change this outcome. The PINN defect above moves the twin's loss minimum away from truth;
  how much of the `scav_rat` failure that explains is not measured.
- **`R_PICPOC` is graded "recovered"** (A1 50/50 against an untrained 0/50; anchor off (A4) 1/50; global scalar (A3)
  0/50; DT 0.0625 (A9) 49/50, agreeing; twin (A18) 50/50). As the interpretation section explains, the Daniels anchor
  sets that value almost directly. It is not evidence for the method. It is not replicated, and the PINN defect's
  effect on it is not measured.
- **`alpfe` is not recovered** (0/50 against an untrained 10/50, below the null). The twin recovers it (50/50), so
  under §9 the failure comes from a difference between the box's outputs and its targets. **Which difference is
  not established.** Removing the Darwin-output targets (A17) also gives 0/50, so they are not sufficient to
  explain it.
- **`scav_rat` meets every grading rule in A1 (23/20/24 of 50, arithmetic/geometric/median, against 0/50) but the
  twin fails, so under §9 it is reported as "not supported by the twin".**
- The rate-reading counts in older documents (`alpfe` 49/50, trio 25/50, SO `scav_rat` 30/50 and the rest) are
  **not paper 1's result**.

## A1, the lead result (n = 50, null A2, per-AOI ≥2-of-3)

Counts are arm/null. Bands 0.35 / 0.40 / 0.45 (for `diatomgraz` legs 0.05 / 0.10 / 0.15).

| parameter | A1 count at the three bands | verdict (§5) | A9 (DT 0.0625) at the middle band | twin A18 at the middle band | reported as |
|---|---|---|---|---|---|
| `R_PICPOC` | 50/0, 50/0, 50/0 | recovered | 49/0, agrees | 50/0 recovered | **recovered** |
| `alpfe` | 0/2, 0/10, 0/21 (≤0.30: 0/0) | not recovered, below null | 0/10, agrees | 50/10 recovered | **not recovered**; cause not established |
| `scav_rat` arithmetic | 13/0, 23/0, 31/0 | recovered | 22/0, agrees | 0/0 | **not supported by the twin** |
| `scav_rat` geometric | 10/0, 20/0, 36/0 | recovered | 19/0, agrees | 0/0 | (same) |
| `scav_rat` median | 14/0, 24/0, 30/0 | recovered | 20/0, agrees | 0/0 | (same) |
| `diatomgraz` eqpac leg | 1/0, 3/0, 11/0 (P = 0.12 at ≤0.10) | not recovered | 4/0, agrees | 50/0 leg-level signal | not recovered |
| `diatomgraz` natl leg | 11/0, 22/0, 34/0 | leg-level signal | 20/0, agrees | 50/0, threshold-dependent (0/0 at ≤0.05) | leg-level signal; **not supported by the twin** |
| `diatomgraz` SO leg | 10/0, 16/0, 18/0 | leg-level signal | 11/0, agrees | 42/0, threshold-dependent (0/0 at ≤0.05) | leg-level signal; **not supported by the twin** |
| `Smallgrow` | 1/1, 1/1, 1/1 | not recovered | 1/1, agrees | 0/1 | not recovered (twin also fails) |
| `Biggrow` | 1/0, 1/0, 1/0 | not recovered | 0/0, agrees | 0/0 | not recovered (twin also fails) |

- `alpfe` median 0.178 against Carroll 0.928 (0.19×). The joint trio is 0/50 under every collapse (printed, not graded).
- `scav_rat` legs at 0.40, arithmetic/geometric/median: eqpac 11/10/12, natl 45/32/42, SO 15/25/18 (all against 0).
  The North Atlantic carries it, as in October.
- The `diatomgraz` aggregate at 0.40 (49/32) is printed only; its prior sits inside that band.
- A9 agrees with A1 on all ten rows (same word, McNemar P > 0.05). A1 is clean, so no verdict goes through A9.
- **Bonferroni** (P < 0.00125, 8 primary tests) changes no verdict.
- The twin rows read under §9: `R_PICPOC` R/R, consistent. `alpfe` R/F, box–target difference, cause not
  established. `scav_rat` F/R, not supported by the twin. Growth pair F/F, not identifiable in the box from these
  target types at this setting. `diatomgraz` eqpac R/F (box–target difference); natl and SO F/R (not supported by
  the twin), because the twin's natl and SO legs are threshold-dependent, not recovered.

## Control and secondary arms

All arms clean (≥48/50 seeds without clamp or non-finite cell-steps): 50/50 everywhere except **A14, 48/50**
(2 seeds clamped), which is still clean by the ≥48 rule.

| arm | what differs from A1 | verdicts (count at the middle band, arm/null) | read under the pre-registration |
|---|---|---|---|
| A3 global scalar | `GLOBAL_SCALAR=1`, contrast only | `R_PICPOC` 0/50; `scav_rat` 0 under all three collapses; `Smallgrow` 50; `diatomgraz` legs 50/50/50 | per-cell field **load-bearing for `R_PICPOC`** (McNemar P = 1.8e-15) **and for `scav_rat`** (P ≤ 1.9e-06 per collapse). No recovery claim from A3. Its seeds are near-identical: the inter-quartile range of relative error across seeds is at most 0.03 for every parameter, so 50/50 there is not 50 independent successes |
| A4 anchor off | Daniels weight 0 | `R_PICPOC` 1/0 not recovered; `scav_rat` collapse-dependent (median recovered 15/0, arithmetic and geometric threshold-dependent 14/0); `diatomgraz` natl 32/0 and SO 28/0 leg-level signal, eqpac 5/0 not | `R_PICPOC` is anchor-driven |
| A5 SO only | one AOI, no Daniels, no POSi | `alpfe` 50/11 recovered (≤0.30: 50/0); `scav_rat` 1/0 not; `R_PICPOC` 0/0 not (unanchored); `diatomgraz` SO leg 1/0 not | `alpfe` **regionally identifiable in SO** (seed spread narrow: relative error 0.071–0.075 inter-quartile). `scav_rat` is not regionally identifiable in SO |
| A7 natl only | one AOI | `R_PICPOC` 37/0 recovered; `scav_rat` 4/0 not; `alpfe` 0/10 not, below null; `Biggrow` 7/0 and `diatomgraz` natl 12/0 threshold-dependent | `R_PICPOC` **regionally identifiable in natl**; `scav_rat` not |
| A14 observations-only | no Darwin-output targets, no PINN, literature IC, MLD channel | `R_PICPOC` 29/0, `Smallgrow` 11/0, `Biggrow` 9/0 recovered; `alpfe` 0/16 not, below null; `scav_rat` 0/0 all collapses; `diatomgraz` legs 0/0, 0/0, 0/0 | `R_PICPOC`: recovered with and without Darwin-output targets; SO has no Daniels coverage (SO leg 23/0), so the SO part rests on the other basins and the network. Growth pair (A14 R, A1 F, A17 F): A1's failure comes from at least one of PINN residual, IC or MLD channel, or their interaction; not separated. `alpfe`: four changes together do not recover it, which does not show the box is at fault. `scav_rat` and `diatomgraz` natl/SO (A14 F, A1 R): which change is responsible is not separated |
| A16 eq / na / so | OBS, global scalar, one AOI each, own null | eq: `Smallgrow` 50/0 and `Biggrow` 50/0 recovered, `R_PICPOC` 0/0, `diatomgraz` eqpac threshold-dependent. na: `diatomgraz` natl 50/0 recovered, all else not. so: `alpfe` threshold-dependent (null 50/50 at 0.45), `R_PICPOC` 0/0 (unanchored, no weight) | A14 `R_PICPOC` R with A16 F in every basin: the A14 result needs something A16 lacks, not attributed to the per-cell field alone. A14 growth pair R with A16 R in eqpac only. **A16 arms are near-deterministic across seeds** (inter-quartile range of relative error at most 0.13, on `R_PICPOC` in SO, and their null counts are all 0 or 50), so each 50/50 or 0/50 is in effect one outcome, not 50 |
| A17 Darwin targets off | three Darwin-output weights 0 | `alpfe` 0/10 not, below null; `R_PICPOC` 39/0 recovered; `scav_rat` 45/0, 27/0, 41/0 recovered; `diatomgraz` legs 0/0, 0/0, 0/0; growth pair 0 | `alpfe` F/F: Darwin-output targets are **not sufficient to explain** the failure; PINN residual, IC, box physics and anchor content are not separated. `diatomgraz` natl/SO F/R: the Darwin-output targets carry the information A1 uses for those legs. `R_PICPOC`, `scav_rat` R/R: nothing to attribute |
| A18 self-twin | box targets at Carroll's values, light 1.0 | `R_PICPOC` 50/0, `alpfe` 50/10 (≤0.30: 50/0) recovered; `diatomgraz` eqpac 50/0 leg-level signal, natl 50/0 and SO 42/0 threshold-dependent; `scav_rat` 0/0 under all three collapses; growth pair 0 | see the A1 table. A twin pass is necessary, not sufficient |
| A10 setup falsifier | legacy rate reading | `alpfe` 49/10, `R_PICPOC` 50/0, SO `scav_rat` geometric 49/0, each ≥45 and Fisher P < 0.01 | **passes**. Setup check only; never a result (C4) |

## §14 judgement

| §14 condition | Job A | holds |
|---|---|---|
| A10 passes | yes | yes |
| A18 recovers all four | `R_PICPOC`, `alpfe`, `diatomgraz` (eqpac leg) yes; `scav_rat` 0/50 | **no** |
| `R_PICPOC` passes in A1, clean, not DT-sensitive | 50/50, clean, A9 agrees | yes |
| A4 `R_PICPOC` not recovered | 1/50 | yes |
| A1-vs-A3 contrast "per-cell field load-bearing" for `R_PICPOC` | P = 1.8e-15 | yes |
| Job B replicates A1's `R_PICPOC` | Job B on hold | — |

**Outcome: Not supported** ("any one of: A18 does not recover all four"). Every other Minimum-evidence condition that
Job A can test holds for `R_PICPOC`, but those conditions are met by an anchor-set value (see the interpretation section).
Under §14 even a "minimum" outcome would have supported `R_PICPOC` only.

## What is not established

- Replication of anything. Seeds 0–49 are October's first set and the flagship's.
- Why `alpfe` fails in A1 while the twin recovers it. A17 and A14 rule out the Darwin-output targets alone as a
  sufficient cause; nothing else is separated. Two separate diagnoses are in progress; no cause is offered here.
- How much of the twin's `scav_rat` failure, and of any A1 verdict, the PINN defect explains. No corrected run exists.
- Whether the A14 growth-pair recoveries (11/50, 9/50) or the A5 `alpfe` SO result survive fresh seeds.
- Anything about training-time clamping: the counter sees the final forward only.
- Tests run: 8 primary (A1), 70 secondary verdict words (A4, A5, A7, A9, A14, A16 ×3, A17, A18), 10 A3 contrasts,
  10 DT-agreement rows; no family-wise correction beyond the Bonferroni sensitivity on A1.

## Provenance

| item | value |
|---|---|
| submitted tree | freeze commit `4f4461d` (`git archive`, `GIT_SHA` file); runtime code as at `9d87f42` |
| GPU probe | job 2218627, COMPLETED |
| array | job 2218628, 105/105 tasks COMPLETED exit 0:0, all chunk markers OK from the graded tree, 7.51 h summed task elapsed time (GPU) |
| grading | job 2218629, verdict tool exit 0, `all_gates_passed: true`, graded 2026-12-16 23:11 |
| seeds | 0–49, 5 chunks of 10 per arm |
| output root | `/scratch/USER/paper1rerun/jobA_4f4461d` (30-day scratch purge; **not yet copied to durable storage**, the copy awaits the owner's approval) |
| machine record | `graded/verdicts.json`, md5 `75a446752cb59a7f72f6270644f8105b` |
| medians | from the grader text tables `graded/<arm>_grade_b0.40.txt` (descriptive; their P values are not this document's statistic) |
