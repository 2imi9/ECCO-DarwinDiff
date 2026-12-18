# Pre-registration: paper-1 rerun under the growth-time reading, Job A and Job B (#257)

> **FROZEN 2026-12-16**, for the code at commit `9d87f42`. The commit that introduces this banner is the freeze
> commit; it changes only this document relative to `9d87f42`, and its tree is the one submitted. It exists before
> any Job A submission. Any later change is an addendum with its own date, never an edit in place.
> The owner's decisions are in §10. Checks on `9d87f42` (CPU, no training): unit tests 284 passed, 1 xfailed; all
> arm-environment checks and negative controls passed (2217471); gate-3 probe 8/8 tasks, untrained log-map starts
> clamp-free at both DT (2217472); smoke 42/42 chunks OK under both maps (2217473), graded end to end (2217474).
> Not checked: any GPU or compiled run (§10), and `research_map_db.py check` on this new file.
> Sources of the choices: `PAPER1_SCOPE_FREEZE_2026-12-14.md` (§5, §5a, §6, §9) and the decision sheet rows
> C1–C7 (both in the owner's emu0d worktree, not in git), and the plan
> `docs/research_notes/2026-12-10_paper1_growth_time_reading_impact_and_rerun_plan.md` §3–§6.
> No Job A or Job B data exist when this is written. The predictions in §8 are **informed**: they are made
> after the October time-reading runs, recorded in `2026-12-16_october_growth_time_rerun_reconstructed.md`.

## 1. Questions

- **Primary (lead result, A1):** under Darwin's growth-time reading of `Smallgrow`/`Biggrow` (light factor 1.0,
  growth bounds 0.2–10 d, DT 0.125 d), which of the six parameters does the flagship DINN recover against
  Carroll's published values, each judged against its own in-job untrained null?
- **Secondary:** is a verdict anchor-driven (A4), per-cell-driven (A3), regional (A5–A8), DT-sensitive (A9);
  what does an observations-only fit recover (A14, A15, A16); can the Darwin-output targets explain an `alpfe`
  failure (A17); can the time-read box recover its own parameters at light 1.0 (A18)?
- **Setup check (not a result):** does the legacy flagship still reproduce inside this job (A10, A11)?

The rate reading is not reported as a result (owner decision C4). A10/A11 exist only as the setup falsifier.

## 2. Yardstick

Carroll's published optima, as in `src/darwindiff/carroll6.py`: `alpfe` 0.92831, `scav_rat`
10.41124 × 0.005 / 86400 s⁻¹, `Smallgrow` 0.66098, `Biggrow` 0.43148 (read as days under the time reading),
`diatomgraz` 0.83003, `R_PICPOC` **0.04245** (not the 0.041886 that v05 loads; 1.3% apart, stated in methods).
"Recovered" means "agrees with Carroll within the band". Carroll is a yardstick, not ground truth. Agreement is a
consistency check, never a discovery.

## 3. Code, data, seeds

- **Code.** Runtime files as at commit `9d87f42` (git blob ids): runner `scripts/run_v3.0_joint_multi_aoi.py`
  `4fafd23a`, box `src/darwindiff/carroll6_5pft_2layer.py` `5833de27`,
  registry `src/darwindiff/carroll6.py` `5b873c99`, config `scripts/configs/flagship_geo1.sh`
  `ab98440d`, arm table `scripts/slurm/paper1_jobA/arms.tsv` `6795448a`,
  `lib.sh` `7e905740`, `run.sbatch` `85cbb201`, `stage.sbatch` `ffcfa58c`, `inputs.md5` `6566fd11`,
  `gpu_probe.sbatch` `320b6872`.
  **Graders** (pinned too, so no grading rule can change after the data exist): verdict tool
  `scripts/analysis/paper1_verdicts.py` `6e96ce37`, `grade.sbatch`
  `56a2b5d8`, `src/darwindiff/grading.py` `3f5a83c7`,
  `src/darwindiff/diagnostics.py` `9211aaa1`, `scripts/verify_run.py` `cfd75e8a`,
  `scripts/grade_recovery.py` `c09e70e9`, `scripts/analysis/pooler_audit.py`
  `07e08f85`. The submitted tree is a `git archive` of the freeze commit, staged on
  AICR with a `GIT_SHA` file, and graded from the same tree. The freeze commit changes only this document
  relative to `9d87f42`. Any other runtime or grader change voids this pre-registration.
- **Output.** `/scratch/USER/paper1rerun/jobA_<tree sha>`, one root per code tree, so a resubmission under
  a new tree cannot mix with an old one. `run.sbatch` refuses to rerun a chunk whose marker is already OK.
- **Data.** GEOTRACES IDP2025 and the three target caches from `~/dd_data` (read in place); IC caches and the
  Daniels file from `~/DarwinDiff/snapshots/dd_gat_prove`, copied into the staged tree **once**, before the
  array, by `stage.sbatch` (`lib.sh p1_stage_data`: copy to a temporary name, rename into place, never
  overwrite a differing file) which writes an md5 manifest `data/P1_STAGE.md5` covering all eight inputs.
  Every array task only verifies the manifest (`p1_verify_data`, `md5sum -c`) and never copies, and also
  checks each input against the md5 fixed here before any data, in `scripts/slurm/paper1_jobA/inputs.md5`.
- **Seeds.** Job A: 0–49, as 5 chunks of 10 seeds (chunk c = seeds 10c…10c+9), pooled per arm, never 50
  seeds in one process. These are the flagship seeds and October's first set, so Job A is **not** fresh with
  respect to October. Job B: 100–149, fresh with respect to both.
- **Training.** Width 16, 2000 epochs, lr 5e-3, per-AOI weights {1, 2, 2}, 50-day window. Null arms:
  `NB23_LR=0 NB23_N_EPOCHS=1`.

## 4. Arms (Job A, one array, 21 arms × 5 chunks = 105 tasks)

Base for every arm except A10/A11 ("NEW"): `flagship_geo1.sh` plus
`GROWTH_AS_TIMES=1 DT_DAYS=0.125 N_STEPS=400 DD_SMALLGROW_BOUNDS=0.2,10 DD_BIGGROW_BOUNDS=0.2,10 CLAMP_COUNT=1`,
plus the log growth map, `PARAM_LOG_SCALE=Smallgrow,Biggrow` (O1; `lib.sh` `P1_GROWTH_MAP_FROZEN=log`, and
`run.sbatch` refuses any other setting). A10/A11 are always linear, as the published flagship was.
`GROWTH_LIGHT_FACTOR` must be unset (light 1.0). OBS = `DARWIN_PATTERN_W=0 POC_SUB_W=0 CHL1_W_EXTRA=0
NB23_PINN_WEIGHT=0 DARWIN_IC=0 MLD_CHANNEL=1` (GEOTRACES, Daniels and POSi anchors stay at weight 1).

| arm | overrides on the base | graded against | role |
|---|---|---|---|
| A1 `fs` | none | A2 | **lead result** |
| A2 `null` | null | — | in-job null for A1, A3, A4, A9, A17, A18 |
| A3 `gs` | `GLOBAL_SCALAR=1` | A2 (contrast only) | is the per-cell field load-bearing |
| A4 `aoff` | `DANIELS_RPICPOC_W=0` | A2 | is `R_PICPOC` anchor-driven |
| A5 / A6 | `AOIS=southernoceanpac DANIELS_RPICPOC_W=0 POSI_W=0` (+ null) | A6 | single-AOI SO (see O3) |
| A7 / A8 | `AOIS=natlsubpolar` (+ null) | A8 | single-AOI North Atlantic |
| A9 | `DT_DAYS=0.0625 N_STEPS=800` | A2 | DT check |
| A10 / A11 | `GROWTH_AS_TIMES=0`, `DT_DAYS` unset (0.25), `N_STEPS=200`, registry growth bounds 0.10–2.0 (+ null) | A11 | setup falsifier |
| A14 / A15 | OBS (+ null) | A15 | observations-only fit |
| A16 eq/na/so | OBS `GLOBAL_SCALAR=1`, one AOI each (SO also `DANIELS_RPICPOC_W=0 POSI_W=0`), each with its own null | own null | global-scalar control for A14 |
| A17 | `DARWIN_PATTERN_W=0 POC_SUB_W=0 CHL1_W_EXTRA=0` | A2 | attribution: Darwin-output targets |
| A18 | `TWIN_TARGET=end TWIN_ANCHORS=1` | A2 | time-read self-twin at light 1.0 |

A12 and A13 are dropped (C6; A13 was never on the sheet). **Config assertions** (enforced by `lib.sh` before
the runner starts, and checked against the artifact afterwards): each arm differs from A1 only in its declared
keys; window N_STEPS × DT = 50 d; time arms have bounds 0.2,10 and DT 0.125/400 (A9 0.0625/800); legacy arms
have `GROWTH_AS_TIMES=0`, no `DT_DAYS`, 200 steps, no bound levers; no light factor; `CLAMP_COUNT=1`; null arms
lr 0 / 1 epoch; trained arms lr 5e-3 / 2000 epochs; `PARAM_LOG_SCALE` as the growth-map switch says (empty
under `linear`, and always empty on A10/A11). The artifact must record the requested growth reading, DT, steps,
bounds, bounding map, epochs, lr, AOIs, IC, MLD channel, anchor weights, twin setting, the clamp counter and all
three collapse keys (`lib.sh p1_artifact_check`). Each chunk writes a marker
`markers/<arm>_c<chunk>.status` (`lib.sh p1_run_chunk`): `FAIL` from the start, `OK <tree sha>` only after the
runner exited 0 and the artifact check passed. **An arm is not graded unless all 5 of its chunk markers are OK
from the graded tree** (`grade.sbatch p1_markers_ok` and `paper1_verdicts.markers_ok`), whatever JSONs exist.

## 5. Grading rules

**Who decides.** Every rule in §5–§7, §11 and §12 is computed by one tool,
`scripts/analysis/paper1_verdicts.py` (run by `grade.sbatch`, which writes `graded/verdicts.json` and a table);
the function that decides each rule is named next to it below. The legacy graders (`grade_recovery.py`,
`pooler_audit.py`) still run for continuity, but their P values (a one-sample binomial against the null's point
rate with a rule-of-three floor) are **not** this document's statistic and are never quoted as a verdict.

**Denominators.** n = 50 per arm and per null. `verify_run --expect-seeds 50 --baseline <null>` must exit 0;
exit 8 (null made under other bounds or another bounding map) or MIXED_ARM means not graded (`grade.sbatch`
passes every verify_run exit code to the tool: `grade_job`). The null must also match the arm on
`grading.NULL_IDENTITY_KEYS` (bounds, bounding map, `global_scalar`, MLD channel, Darwin IC, input-channel
count; `null_identity_check`); A3 against A2 is the one labelled exception (contrast only, below). A chunk that fails
for infrastructure reasons (task never reached epoch 1, node fault, timeout) may be resubmitted **once**, same
tree and environment, before any grading, and the resubmission is recorded. A seed that goes non-finite in
training is a result, not resubmitted: the arm is then "not graded (n = 49/50)", and its counts are printed with
denominator 50, the bad seed counted as not recovered, labelled descriptive only (October `gat_aoff` precedent).
A seed is non-finite when its `loss_final` or any collapsed parameter value it records is not finite
(`Arm._reduce`; `grade_arm` sets `descriptive_only`). A missing seed is treated the same way. Non-finite
cell-steps in the final-forward clamp counter are a clean-seed matter (§6), not a denominator one.

**Per-seed pass.** Per-AOI ≥2-of-3 (a seed passes a parameter when at least two of eqpac/natl/SO legs are
within the band of Carroll, relative error ≤ band). Single-AOI arms pass on their one leg. Never the
cell-weighted metric (`Arm.passes`).

**Recovered (verdict on one parameter in one arm).** All of:
1. one-sided Fisher exact P < 0.01 for the arm's count against its in-job null's count, at band 0.40
   (`fisher_one_sided`, `band_rows`);
2. the same holds at **both** neighbouring bands, 0.35 and 0.45 (`verdict_word`);
3. `scav_rat`: 1–2 hold under the arithmetic, geometric **and** median collapses. If they hold under some
   collapses only, the verdict is "collapse-dependent", stated with the collapses named; the arithmetic number is
   never quoted alone (`collapse_rule`). Every other parameter is judged on the arithmetic collapse (the
   canonical `per_aoi_recovered` key), with the geometric and median rows printed beside it;
4. `diatomgraz`: graded **per leg** at ≤0.10 against the same leg of the null, with neighbours 0.05 and 0.15.
   Its aggregate at 0.40 is printed and never used as a verdict (its prior sits inside that band)
   (`diatomgraz_legs`);
5. `alpfe`: verdict at 0.40 as above; the ≤0.30 count and its null count are always printed next to it
   (`grade_param`, key `alpfe_le_0.30`);
6. the arm is numerically clean (§6; `clean_rule`, applied in `final_verdicts`).

For orientation (arithmetic, not a rule): against a 0/50 null, one-sided Fisher needs k ≥ 7/50 (k = 6 gives
P ≈ 0.013, k = 7 P ≈ 0.006). The tool computes P from both counts; `tests/test_paper1_verdicts.py` pins
7/50 vs 0/50 (pass) and 19/50 vs 10/50 (fail, P ≈ 0.04), the two cases where the legacy binomial disagrees.

**Other verdict words.** *Leg-level signal in basin X*: the X leg of a 3-AOI arm beats the X leg of its null by
rules 1–3 (used for `diatomgraz`, and for `scav_rat` legs as description). *Regionally identifiable in X*: the
single-AOI X arm (A5 SO, A7 natl) passes rules 1–3 against its own null. *Not recovered*: rule 1 fails.
*Threshold-dependent*: rule 1 holds at 0.40 but not at a neighbour. *Below null*: the count is lower than the null's
at one-sided Fisher P < 0.01 in the other direction (described, not a verdict; `verdict_word`, `below_null`).
The joint trio count is printed, not graded (`trio`). In the tool's output a single-AOI arm's "recovered" is
this document's "regionally identifiable in X", and a 3-AOI arm's `diatomgraz` leg label "leg-level signal" is
the word above; `scav_rat` legs are printed per collapse as description.

**A3 (global scalar)** has no matched global-scalar null in Job A. It is read only as a contrast with A1: "the
per-cell field is load-bearing for X" when A1 recovers X and A3's count is lower than A1's at exact two-sided
McNemar P < 0.01 on the paired seeds (`a3_contrast`, `mcnemar_exact`; at 0.40, `scav_rat` per collapse,
`diatomgraz` per leg at ≤0.10). No recovery claim is made from A3 (O4); the tool labels each of its rows
"contrast only".

**Seed variance.** Wilson 95% intervals on every count, arm and null (`wilson`), per-AOI median and IQR of
relative error and median per-AOI `log_sd` (`seed_variance`).

## 6. Clamp rule

The clamp counter runs one extra no-grad forward of the final parameters and records clamped and non-finite
cell-steps per field and AOI, cells exactly 0 at day 50, and the first clamp step.
- An arm is **numerically clean** when at least 48 of 50 seeds (≥95%) have zero clamped and zero non-finite
  cell-steps in every AOI (and finite parameters); a seed without a clamp counter makes the arm not clean
  (`clean_rule`). The rule applies to fitted arms; nulls are reported.
- An arm that is not clean has its verdicts **not quoted** (`final_verdicts`). Only A1 has a smaller-DT partner
  (A9). If A1 is not clean, its verdicts are quoted only where A9 is clean and agrees (§7; `a1_via_a9`). For any
  other arm, the verdict waits for a smaller-DT arm in a later job.
- Every arm's clamp fraction and day-50 zero-cell count are printed regardless.
- What is known before data (gate-3 probe, array 2216154): at these bounds, 12/40/20 of 64 growth corners clamp
  DFe₁ at DT 0.125 with the Darwin IC (eqpac/natl/SO), 32/40/48 with the literature IC (A14 environment); every
  clamping corner has a growth time at 0.2 d. Carroll's values and the 50 untrained seeds are clamp-free. So
  gate 3's "clamp-free corners" requirement is **not met**, and this rule is what stands in for it (O2).
- The counter sees the final forward only, not training. Clamped cells pass zero gradient, so training may
  route around them; that is not measured.

## 7. Setup falsifier (A10) and DT agreement (A9)

**A10 passes** when, at band 0.40, `alpfe` ≥ 45/50, `R_PICPOC` ≥ 45/50, and the SO leg of `scav_rat` under the
geometric collapse ≥ 45/50, each also beating A11 at one-sided Fisher P < 0.01 (the SO leg against A11's SO
geometric leg; `alpfe` and `R_PICPOC` on the arithmetic collapse) (`a10_rule`).
**If A10 fails, no number from Job A is quoted anywhere**, including in the map. We diff the A10 environment and
tree against the published flagship's, fix the cause, and resubmit the **whole** Job A as a new job under a dated
addendum. A10's numbers are never reported as a result in the paper (C4).

**DT agreement.** For each parameter (and each `diatomgraz` leg at ≤0.10, `scav_rat` under each collapse), A1
and A9 **agree** when both: (a) they reach the same verdict word under §5 against A2, and (b) the exact two-sided
McNemar test on their paired per-seed pass indicators (at 0.40; `diatomgraz` legs at ≤0.10) gives P > 0.05
(`dt_agreement`). If they disagree, A1's verdict on that
parameter is reported as "DT-sensitive", both counts are given, and it is not a headline. A non-significant
McNemar is not proof of equivalence (§13). If A9 is not graded, agreement is not established: A1 is then reported as
"DT not checked" and is not a headline. When A10 fails, the tool prefixes every verdict "NOT QUOTED, A10 failed" and exits 3.

## 8. What was already known (predictions are informed)

October (DT 0.25, 200 steps, bounds 0.10–2.0, light 1.0; seeds 0–49 and 50–99), per-AOI
≥2-of-3 at 0.40: time-read flagship `alpfe` **0/50 and 0/50** (median 0.17× Carroll), `R_PICPOC` 50/50,
`Smallgrow` 1/50, `Biggrow` 0/50; `scav_rat` legs moved from SO to natl (gat2 legs a/g/m: natl 45/31/39, SO
13/15/10); `diatomgraz` eqpac at ≤0.10 7/50 and 1/50; anchor off `R_PICPOC` 1/49 and 1/50; global scalar
`Smallgrow` 50/50, `diatomgraz` 50/50, others 0/50. Legacy flagship in the same jobs: `alpfe` 49/50, `R_PICPOC`
50 and 49/50, SO `scav_rat` geometric 49 and 50/50. Time-read self-twin exists only at light 0.30 (`Biggrow`
20/50 and 15/50; others 50/50). The best-fitting October setting (light 0.44, loss 32.0) gave `alpfe` 0/50. Gate-3
probe: at the 0.2–10 d linear map, untrained growth times sit near 5.0–5.15 d and leave `P_proHL`/`P_lge` at
0.056×/0.11× their initial value at day 50 (Carroll: 1.17×/4.05×).

**Informed predictions (not criteria):** A1 `alpfe` near 0/50; `R_PICPOC` recovered; growth pair not recovered;
`scav_rat` natl-leaning; A4 `R_PICPOC` collapses; A10 passes. Bounds, DT and the untrained start all differ from
October, so any of these may fail. **No precedent** exists for A14–A18 under the time reading (July's
observations-only run, job 232937, used the rate reading).

## 9. Interpretation rules for A14, A16, A17, A18 (decided now, for every outcome)

"R" = recovered under §5, "F" = not. Each table is read per parameter. No row attributes a result to a single
cause unless only one factor differs.

**A18, self-twin** (targets and anchors regenerated by the box at Carroll's values; noise-free).

| A18 | A1 | what we will say |
|---|---|---|
| R | F | The time-read box at light 1.0 can identify X from its own outputs, so A1's failure is not in-box non-identifiability at this setting; it comes from a difference between the box's outputs and the targets it is fitted to. Which difference is not established by A18. |
| F | F | X is not identifiable in the box from these target types at this setting (bounds, map, budget). A1's failure cannot be blamed on box–target mismatch. |
| R | R | Consistent; nothing to attribute. |
| F | R | Recovery on real targets is not explained by in-box identifiability; treated as a warning about A1's X verdict, which is then reported as "not supported by the twin". |

A twin pass is necessary, not sufficient: real targets have noise and structure the twin lacks.

**A17** (A1 with the three Darwin-output target weights at 0; PINN residual, Darwin IC and anchors kept).

| A17 | A1 | what we will say |
|---|---|---|
| R | F | Removing the Darwin-output targets is sufficient to restore X in this configuration; the three terms are named jointly, not singly. |
| F | F | The Darwin-output targets are not sufficient to explain the failure. Remaining candidates (PINN residual, IC, box physics, anchor content) are not separated. |
| F | R | The Darwin-output targets carry the information A1 uses for X. |
| R | R | Nothing to attribute. |

**A14** (differs from A1 in four ways: Darwin-output targets, PINN residual, IC, MLD channel) read with A17.

| A14 | A1 | A17 | what we will say |
|---|---|---|---|
| R | F | R | Consistent with the Darwin-output targets causing A1's failure; A14 alone does not show it. |
| R | F | F | A1's failure comes from at least one of PINN residual, IC or MLD channel, or their interaction; not separated. |
| F | F | any | Removing the Darwin-output targets plus three other changes does not recover X. This does not show the box is at fault. |
| F | R | any | A configuration with Darwin-output targets off, PINN off, literature IC and the MLD channel does not recover X; which change is responsible is not separated. |
| R | R | any | X is recovered with and without Darwin-output targets. |

Wording limits for A14: "observations-only" describes the fitted targets only; forcing and MLD come from Darwin.
Never "independent of Darwin" or "cross-validated". `R_PICPOC` has no Daniels coverage in the SO, so an A14 pass
there rests on the other basins plus network extrapolation, and is said so.

**A16** (global scalar, single AOI, observations-only; the control the map requires before any A14 claim).
Read per basin against its own null.
- A14 R and A16 R in the same basins: the A14 result does not need the per-cell field; it is reported as such.
- A14 R and A16 F: the A14 result needs something A16 lacks. A16 differs in both architecture and AOI coupling,
  so it is **not** attributed to the per-cell field alone.
- A14 F: A16 is reported descriptively, with no claim either way.
- A16 SO runs without Daniels and POSi: its `R_PICPOC` verdict is labelled "unanchored" and carries no weight.
- No A14 claim reaches the paper without its A16 row beside it.

**If `alpfe` is 0/50 in A1** (the informed expectation), the paper says: "Under the growth-time reading at
light 1.0, the flagship does not recover `alpfe` (0/50 against an untrained k/50; median m× Carroll; ≤0.30
count also 0/50 if so)." The reason clause comes **only** from the A18/A17/A14 rows above. With no row
supporting a reason, the text says "the cause is not established". It does not say "non-identifiable" unless
A18 fails, and does not say "box–data mismatch" unless A18 passes. October's observation that the best-fitting
light setting gave `alpfe` 0/50 may be cited as prior context, labelled as October and as a different setting.

## 10. Owner decisions (2026-12-16) and what stays open by design

- **O1. Log map** for `Smallgrow`/`Biggrow` on every arm except A10/A11. Reason: the linear map starts every run
  near 5.1 d (8–12× from Carroll, learned groups depleted); the log map starts near 1.41 d (2–3×). Every published
  run was linear, so this is a change from all earlier results, and no fit has been trained under it.
- **O2. Bounds stay 0.2–10 d**, with the ≥48/50 clean-seed rule of §6.
- **O3. A5–A8 use the flagship configuration** on one AOI. They are a new test, not a replication of July's
  observations-only single-AOI runs.
- **O4. A3 has no matched global-scalar null in Job A.** It stays a contrast, and no recovery claim is made from it.
- **O5. The Bonferroni sensitivity (§12) is computed and reported.** It never changes a verdict word.
- **O6. Grader additions** are in `scripts/analysis/paper1_verdicts.py` (tests: `tests/test_paper1_verdicts.py`).
- **Compiled path and GPU memory.** No GPU run of this code exists. `gpu_probe.sbatch` (A9, 800 steps, the largest
  arm; 10 seeds, lr 0, 1 epoch, compiled) must exit 0 before the array is submitted. It is untrained and gives no
  result. If it fails for memory, the chunk size changes under a dated addendum, with no other change.

## 11. Job B (replication, seeds 100–149)

- Separate later submission, after Job A is graded and recorded. Same runtime files and config as Job A's
  freeze commit. Before submission, a dated addendum lists **exactly which Job A verdicts Job B tests**; only
  those can be called replicated.
- Arms: A1, A2, A3, A4, A14, A15, plus the single-AOI pair behind any regional claim (A5/A6 and/or A7/A8), and
  the A16 pair(s) behind any A14 claim. No A3 null (O4).
- **Replicated** when Job B meets the same §5 criteria against **its own** in-job null, and the Job A and Job B
  counts do not differ (two-sided Fisher P > 0.05; `compare_jobs`). Otherwise the verdict is written as "not replicated" and stays
  in the text. Job B is compared with Job A only on verdicts against each job's own null, never on timings or
  bitwise values. Splitting Job A in half is not replication.

## 12. Multiple comparisons

No family-wise correction is applied to the per-verdict P < 0.01. Protection comes from requiring the result at
three bands, under three collapses for `scav_rat`, and on fresh seeds (Job B). The **primary family** is A1's
six parameters with `diatomgraz` as three legs: 8 tests. As a sensitivity (O5), each primary verdict is also
reported at P < 0.01/8 = 0.00125 (`bonferroni`). Everything outside A1 is secondary. Counts of tests run are stated in the
record.

## 13. Known limits

- A surrogate-to-model study: A1 fits Darwin output plus a few real anchors (`DARWIN_PATTERN_W=1`).
- Carroll is a yardstick, not truth; missing it does not prove the box wrong.
- Light 1.0 only; `alpfe` was light-sensitive in October.
- Job A seeds overlap October and the flagship; only Job B is fresh.
- McNemar P > 0.05 (DT agreement) is weak evidence of equivalence at n = 50.
- Power is low where the null is high (`diatomgraz` aggregate, `alpfe` null near 10/50 in October).
- The clamp counter sees the final forward only; per-cell fields beyond per-AOI summaries are not stored.
- A3 and A16-vs-A14 comparisons change more than one factor.
- The SO has no Daniels coverage; `R_PICPOC` in SO-only arms is unanchored.
- The October pre-registration is lost; this document does not inherit its criteria.
- The research map, STATUS.md and CLAUDE.md are updated only in the commit that records Job A (C7).

## 14. Is the track promising? (the standard, written before any data)

Judged on the words of §5 and §7, after Job B. "The four" are `alpfe`, `scav_rat`, `diatomgraz`, `R_PICPOC`.
For `diatomgraz`, "recovered" here means at least one basin leg passes rule 4. "Passes in A1" means quotable under
§6 (clean, or via a clean agreeing A9) and not DT-sensitive (§7).

| outcome | all of these must hold |
|---|---|
| **Minimum evidence** | A10 passes. A18 recovers all four. `R_PICPOC` passes in A1, is "not recovered" in A4, and the A1-vs-A3 contrast reads "per-cell field load-bearing". Job B replicates A1's `R_PICPOC`. |
| **Stronger evidence** | The above, and at least one more of the four passes in A1 and replicates in Job B. |
| **Not supported** | Any one of: A18 does not recover all four; `R_PICPOC` does not pass in A1; Job B does not replicate it. |
| **Mixed** | Anything else (for example A4 still recovers `R_PICPOC`). Reported as mixed, with the failing condition named. |

If A10 fails, nothing is judged until the whole job is rerun (§7). The expectation is informed, not blind: in October
(other bounds, DT 0.25, linear map) `R_PICPOC` was 50/50, 1/50 with the anchor off, and 0/50 with a global scalar.
Under this standard a "minimum" outcome supports `R_PICPOC` only. It is not evidence about the other parameters.
