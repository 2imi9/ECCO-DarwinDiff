# The atmospheric CO2 unit error changes four parameters: the corrected set must be rerun

Date: 2026-12-19. Rules fixed in advance: `2026-12-19_addendum_paper1_pco2_unit_test.md`
(including the readings fixed before submission). Tree `5b404a0`; Slurm jobs 2264806
(stage), 2264807 (CPU check), 2264808 (four GPU arms, 0.87 GPU hours in total), 2264809
(grade). Graded log: `/scratch/USER/paper1rerun/logs/GRADED_pco2test_2264809.log`
(30-day purge; local copy in the git-ignored `docs/paper/`).

Status: one job, ten seeds (200-209). Valid by both checks of the addendum.

## Checks of the test itself

- **P1 reproduces the main run of the corrected set:** 540 of 540 regional
  values bitwise equal to Job C (`jobC_fcb42eb_s200/A1_fs`) for seeds 200-209.
- **P4, the exact twin with the unit corrected, passes:** `alpfe`, `scav_rat`,
  `R_PICPOC` 10/10 and `diatomgraz` 10/10 in every region, no value at a bound.
  The corrected code is validated.

## P2 (unit corrected) against P1 (as in the corrected set)

Median ratio to the published value (eqpac, natl, SO), arithmetic average unless stated:

| parameter | P1 | P2 | pass count P1 -> P2 | verdict (addendum words) |
|---|---|---|---|---|
| `alpfe` | 0.380, 0.249, 0.204 | 0.409, 0.260, 0.210 | 0 -> 0 | no change seen at ten seeds |
| `scav_rat` | 0.270, 0.660, 1.432 | 0.245, 0.610, 1.376 | arith 2 -> 1, geom 0 -> 1, median 3 -> 2 | changed (geometric natl -10.1 %, median eqpac -10.6 %) |
| `Smallgrow` | 0.414, 2.394, 3.205 | 0.388, 1.764, 2.238 | 0 -> 1 | changed (natl -26 %, SO -30 %) |
| `Biggrow` | 0.704, 2.066, 3.269 | 0.614, 1.959, 3.301 | 2 -> 1 | changed (eqpac -13 %) |
| `diatomgraz` | 1.171, 0.883, 0.752 | 1.173, 0.999, 0.874 | per region 0/3/3 -> 0/5/5 at 10 % | changed (natl +13 %, SO +16 %) |
| `R_PICPOC` | 1.275, 1.185, 1.286 | 1.285, 1.186, 1.310 | 10 -> 10 | no change seen at ten seeds |

Untrained control (P3): `alpfe` 4/10, every other parameter 0/10.

## Consequence (fixed in advance)

At least one parameter is "changed", so **the results of the corrected set are not
submitted. Both runs are repeated with the unit corrected** (`PCO2_ATM_UATM=1`).
The released code must carry the correction.

## What this does and does not show

- The error moves the real-target fits of `scav_rat`, the growth pair and
  `diatomgraz` by 10-30 % in their regional medians. For `diatomgraz` the move
  is toward the published value in the North Atlantic and the Southern Ocean.
- It does not touch the twin's ability to return the parameters (P4).
- Ten seeds show that the effect exists, not its size at 50 seeds.
- `alpfe` and `R_PICPOC`, the two parameters most cited in the draft, show no
  change at ten seeds.
