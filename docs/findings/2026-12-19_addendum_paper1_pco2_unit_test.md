# Addendum, 2026-12-19: ten-seed test of the atmospheric CO2 unit error

Dated addendum to `2026-12-17_prereg_paper1_corrected_rerun.md`. That file is not changed.
Written before the test was submitted. No output of it has been seen.

## The error

The driver passes the atmospheric CO2 pressure to the flux function in atm
(about 0.00038); the function expects micro-atm (about 380). Confirmed on the
cluster from the three target caches (0.000382, 0.000383, 0.000379). Every run
of the corrected set carries it. See `2026-12-19_paper1_box_vs_darwin_forward.md`.

## Question

Does correcting the unit change any graded result of the main fit?

## Design

One submission, ten seeds (200 to 209, the first ten of the main run), same
code tree for all arms. The correction is a switch that is off by default, so
the uncorrected arm runs the code of the corrected set unchanged.

| arm | setting |
|---|---|
| P1 | main fit, unit as in the corrected set (uncorrected) |
| P2 | main fit, unit corrected |
| P3 | untrained control |
| P4 | exact twin, unit corrected |

Checks of the test itself:
- P1 must reproduce the main run of the corrected set for seeds 200 to 209
  (same regional values to the printed precision). If it does not, the test is
  void and the difference is investigated first.
- P4 must return `alpfe`, `scav_rat`, `R_PICPOC` and `diatomgraz` in at least
  9 of 10 seeds, with no value at a bound. If it does not, the corrected code
  is not validated and P2 is not interpreted.

## Words fixed in advance

Grading as in the corrected set (at least two of three regions, 40 % band;
`scav_rat` under the three averages; `diatomgraz` per region at 10 %).

For each parameter, P2 against P1:
- **changed**: the number of passing seeds differs by 3 or more of 10 (for
  `scav_rat`, under any of the three averages; for `diatomgraz`, in any
  region), or the median ratio to the published value differs by more than
  10 % of its P1 value in any region.
- **no change seen at ten seeds**: otherwise.

Ten seeds cannot show that there is no effect. They can only show a large one.

## Consequences fixed in advance

- If any parameter is "changed": the results of the corrected set are not
  submitted. Both runs are repeated with the unit corrected.
- If none is "changed": the error and this test are reported in the paper.
  Whether both runs are repeated anyway is the owner's decision.
- In both cases the unit is corrected in the code that is released.

## Readings fixed before submission (2026-12-19)

Three phrases above needed an exact reading for the grading script. Fixed
before the test was submitted; no output had been seen.

1. "P1 must reproduce the main run": every per-seed regional ratio to the
   published value agrees with the main run within 0.005.
2. "P4 must return `diatomgraz`": at least 2 of 3 regions within 10 % in at
   least 9 of 10 seeds. Per-region counts are printed beside it. "No value at a
   bound" is checked under all three averages.
3. The median-ratio part of "changed" uses the arithmetic average for every
   parameter, and all three averages for `scav_rat`. Verdicts are printed for
   all six parameters; the consequence clause applies to any of them.

GPU cost expected: about 0.6 GPU hours (three trained arms and one untrained
control, ten seeds each), with a CPU check of every script before any GPU job.
