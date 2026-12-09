/-
# EmuGates.P1 — output accuracy controls the P1 excess (claim T3)

P1 is the misfit-contour half of gate G-d. The pre-registration reads:

> "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. The emulator's answer lies
> inside the box's own 0.5σ contour in every direction. It is evaluated in the box."

In Lean the bracket is `p1Excess r uEmu uBox = ‖r uEmu‖² − ‖r uBox‖²` (see `EmuGates.Basic`),
where `r` is the BOX's whitened residual, `uEmu` is the emulator's answer `û_emu` and `uBox` is
the box's answer `û_box`; "P1 passes" is `p1Excess r uEmu uBox ≤ 1/4`. Throughout this file
`re` is the EMULATOR's whitened residual. Both residuals use the same data `y` and the same
whitening `s`, so `re u − r u = (ρ_emu(u) − ρ_box(u))/s` is the emulator's whitened OUTPUT
error at `u`, and `η` is a bound on its norm.

## What is proved

`W` is any normed group; take `EuclideanSpace ℝ (Fin m)` for `ℝ^m` with the Euclidean norm, for
which `chiSq` is the sum of squared whitened residuals (`chiSq_eq_sum_sq`).
`χ²_min` below is `chiSq r uBox`, the box misfit of the box's own answer.

* **T3 (a)** `norm_box_le` (two points only), `norm_box_le_on` (search set `S`):
  `‖r û_emu‖ ≤ ‖r û_box‖ + 2η`.
* **T3 (b)** `p1Excess_le`, `p1Excess_le_on`:
  `χ²_box(û_emu) − χ²_box(û_box) ≤ 4η‖r û_box‖ + 4η²`.
* **T3 (c)** `p1_of_exact_fit`, `p1_of_exact_fit_on`:
  if `‖r û_box‖ = 0` and `η ≤ 1/4` then P1 passes.
* **T3 (d)** `p1_of_accuracy`, `p1_of_accuracy_on` (pre-registered threshold `1/4`) and
  `p1Excess_le_of_cond`, `p1Excess_le_of_cond_on` (any threshold `p`, which covers the
  sensitivity rows `0.12` and `0.5`): P1 passes when `4η·√χ²_min + 4η² ≤ 1/4`.
* `t3_as_stated` collects (a) to (d) in one statement with the hypotheses worded as in the claim.
* **T3-X1** `norm_eq_sqrt_mul_sqrt_mean_sq`: on `ℝ^m` with `m > 0`,
  `‖x‖ = √m · √((∑ x_i²)/m)`, so an RMS output error `z` corresponds to `η = z·√m`;
  `p1_of_rms` restates T3 (d) with an RMS hypothesis; `rms_sharp` and `p1_rms_condition_sharp`
  show that the factor `√m` cannot be removed.
* **T3-X2** `two_eta_sharp`: the constant `2η` of T3 (a) is attained by a one-dimensional
  example (`two_eta_sharp_strict`, `two_eta_constant_optimal`: no constant below `2` works even
  when the emulator's minimiser is unique); `p1_condition_sharp` and `p1_certified_iff`: an
  accuracy level `η` guarantees P1 at box misfit level `a = √χ²_min` exactly when
  `4ηa + 4η² ≤ p`.
* Extras that are not part of the claim: `norm_box_le_general`, `p1Excess_le_general`
  (different accuracies at the two points, inexact emulator optimum); `p1Excess_le_of_norm_le`
  (only an upper bound on `√χ²_min` is known); `cond_iff_le_budget`, `p1Excess_le_of_le_budget`,
  `p1_of_le_budget` (the condition of T3 (d) solved for `η`); `eta_le_of_cond`,
  `eta_le_of_certified` (the accuracy that is needed shrinks like `1/√χ²_min`).

Each of these theorems is followed by an `example` that applies it to a concrete model with all
hypotheses discharged, so none of them is vacuous. The models are defined once: A (`boxA`,
`emuA`: one output, `χ²_min = 1`), B (`boxB`, `emuB`: one output, exact fit), V and W (`boxV`,
`emuV`, `boxW`, `emuW`: four outputs).

## What is not proved

* Nothing here shows that any emulator satisfies these hypotheses on real data.
* T3 is about the MISFIT of the emulator's answer, measured in the box. It gives no bound on the
  distance between `û_emu` and `û_box` in parameter space and it says nothing about P3
  (INVENTED / LOST), the structural half of G-d. The middle sentence of the quotation (the
  "0.5σ contour in every direction" reading of the number `0.25`) is not formalised here.
* The comparison `‖re û_emu‖ ≤ ‖re û_box‖` is a hypothesis. It holds when `û_emu` is a global
  minimiser of the emulator's misfit on a set that contains `û_box` (`norm_le_of_minimiser`).
  An optimiser that returns a local minimum, stops early, or minimises an objective with terms
  other than the misfit need not satisfy it; `norm_box_le_general` then applies with the
  shortfall entered as `δ`.
* The accuracy that T3 needs is pointwise (at the two answers, or uniformly on the search set)
  and is measured in the norm of the whole whitened output vector, which is `√m` times the
  per-output RMS error. An RMS error that is averaged over a test set of parameter points does
  not imply the pointwise bound used here.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.P1

/-! ## Helper facts about `chiSq` and `p1Excess` -/

section Helpers

/-- `χ²(u) ≥ 0`. -/
theorem chiSq_nonneg {U W : Type*} [NormedAddCommGroup W] (r : U → W) (u : U) :
    0 ≤ chiSq r u :=
  sq_nonneg _

/-- `√χ²(u) = ‖r(u)‖`. The square root is taken of `‖r u‖² ≥ 0`, so no junk value is involved. -/
theorem sqrt_chiSq {U W : Type*} [NormedAddCommGroup W] (r : U → W) (u : U) :
    Real.sqrt (chiSq r u) = ‖r u‖ :=
  Real.sqrt_sq (norm_nonneg _)

/-- Comparing misfits `χ²` is the same as comparing residual norms. -/
theorem chiSq_le_chiSq_iff {U W : Type*} [NormedAddCommGroup W] (r : U → W) (u v : U) :
    chiSq r u ≤ chiSq r v ↔ ‖r u‖ ≤ ‖r v‖ :=
  sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)

/-- Comparing misfits strictly is the same as comparing residual norms strictly. -/
theorem chiSq_lt_chiSq_iff {U W : Type*} [NormedAddCommGroup W] (r : U → W) (u v : U) :
    chiSq r u < chiSq r v ↔ ‖r u‖ < ‖r v‖ :=
  sq_lt_sq₀ (norm_nonneg _) (norm_nonneg _)

/-- The P1 excess written out: `χ²_box(û_emu) − χ²_box(û_box) = ‖r û_emu‖² − ‖r û_box‖²`. -/
theorem p1Excess_eq {U W : Type*} [NormedAddCommGroup W] (r : U → W) (uEmu uBox : U) :
    p1Excess r uEmu uBox = ‖r uEmu‖ ^ 2 - ‖r uBox‖ ^ 2 :=
  rfl

/-- On `ℝ^m` with the Euclidean norm, `χ²` is the sum of the squared whitened residuals. -/
theorem chiSq_eq_sum_sq {m : ℕ} {U : Type*} (r : U → EuclideanSpace ℝ (Fin m)) (u : U) :
    chiSq r u = ∑ i, r u i ^ 2 :=
  EuclideanSpace.real_norm_sq_eq (r u)

/-- The parenthesis of the claim: "`‖r̃ û_emu‖ ≤ ‖r̃ û_box‖` (true when `û_emu` minimises the
emulator's objective on `S`)". If `uEmu` minimises the emulator's misfit `chiSq re` on `S` and
`uBox ∈ S`, then `‖re uEmu‖ ≤ ‖re uBox‖`. -/
theorem norm_le_of_minimiser {U W : Type*} [NormedAddCommGroup W] {S : Set U} {re : U → W}
    {uEmu uBox : U}
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u) (hBox : uBox ∈ S) :
    ‖re uEmu‖ ≤ ‖re uBox‖ :=
  (chiSq_le_chiSq_iff re uEmu uBox).mp (hmin uBox hBox)

end Helpers

/-! ## Two concrete one-output models, used for the non-vacuity examples

Search set `S = [−1, 1]` (`exS`).

Model A (the box does not fit exactly). Box residual `1 + u²`, minimised on `S` at `û_box = 0`
with `‖r û_box‖ = 1`, so `χ²_min = 1`. Emulator residual `1 + (u − 1/50)²`, minimised on `S` at
`û_emu = 1/50`. Output error `|(u − 1/50)² − u²| = |−u/25 + 1/2500|`: at most `0.0404 ≤ 1/20`
on `S`, and equal to `1/2500` at each of the two answers.

Model B (exact fit). Box residual `u`, exact fit at `û_box = 0`. Emulator residual `u − 1/8`,
minimised at `û_emu = 1/8`. Output error `1/8` everywhere. -/

section Models

/-- The search set of the concrete models: `S = [−1, 1]`. -/
def exS : Set ℝ := Set.Icc (-1) 1

/-- Model A, box residual `1 + u²`. -/
def boxA : ℝ → ℝ := fun u => 1 + u ^ 2

/-- Model A, emulator residual `1 + (u − 1/50)²`. -/
def emuA : ℝ → ℝ := fun u => 1 + (u - 1 / 50) ^ 2

/-- The box's answer `0` of models A, B, V, W lies in `S`. -/
theorem mem_box : (0 : ℝ) ∈ exS := ⟨by norm_num, by norm_num⟩

/-- Model A: the emulator's answer `1/50` lies in `S`. -/
theorem memA_emu : (1 / 50 : ℝ) ∈ exS := ⟨by norm_num, by norm_num⟩

/-- Model A: the output error is at most `η = 1/20` on all of `S`. -/
theorem accA : ∀ u ∈ exS, ‖emuA u - boxA u‖ ≤ 1 / 20 := by
  intro u hu
  simp only [emuA, boxA]
  rw [Real.norm_eq_abs, abs_le]
  constructor <;> linarith [hu.1, hu.2]

/-- Model A: at the emulator's answer the output error is only `1/2500`. -/
theorem accA_emu : ‖emuA (1 / 50) - boxA (1 / 50)‖ ≤ 1 / 2500 := by
  norm_num [emuA, boxA]

/-- Model A: at the box's answer the output error is only `1/2500`. -/
theorem accA_box : ‖emuA 0 - boxA 0‖ ≤ 1 / 2500 := by
  norm_num [emuA, boxA]

/-- Model A: `û_emu = 1/50` minimises the emulator's misfit on `S`. -/
theorem minA_emu : ∀ u ∈ exS, chiSq emuA (1 / 50) ≤ chiSq emuA u := by
  intro u _
  rw [chiSq_le_chiSq_iff]
  simp only [emuA, Real.norm_eq_abs]
  rw [abs_of_nonneg (by positivity), abs_of_nonneg (by positivity)]
  linarith [sq_nonneg (u - 1 / 50)]

/-- Model A: `û_box = 0` minimises the box's misfit on `S`. -/
theorem minA_box : ∀ u ∈ exS, chiSq boxA 0 ≤ chiSq boxA u := by
  intro u _
  rw [chiSq_le_chiSq_iff]
  simp only [boxA, Real.norm_eq_abs]
  rw [abs_of_nonneg (by positivity), abs_of_nonneg (by positivity)]
  linarith [sq_nonneg u]

/-- Model A: the emulator's misfit at its answer is no larger than at the box's answer. -/
theorem optA : ‖emuA (1 / 50)‖ ≤ ‖emuA 0‖ :=
  norm_le_of_minimiser minA_emu mem_box

/-- Model A: `‖r û_box‖ = 1`; the box does not fit exactly. -/
theorem normA_box : ‖boxA 0‖ = 1 := by
  norm_num [boxA]

/-- Model A: `χ²_min = 1`. -/
theorem chiSqA_box : chiSq boxA 0 = 1 := by
  rw [chiSq, normA_box]
  norm_num

/-- Model A with the uniform accuracy `η = 1/20`: the condition of T3 (d),
`4·(1/20)·1 + 4·(1/20)² = 0.21 ≤ 0.25`. -/
theorem condA : 4 * (1 / 20) * Real.sqrt (chiSq boxA 0) + 4 * (1 / 20) ^ 2 ≤ 1 / 4 := by
  rw [sqrt_chiSq, normA_box]
  norm_num

/-- Model A with the two-point accuracy `η = 1/2500`: the condition of T3 (d) at the strict
sensitivity row `p = 0.12 = 3/25`. -/
theorem condA_row : 4 * (1 / 2500) * Real.sqrt (chiSq boxA 0) + 4 * (1 / 2500) ^ 2 ≤ 3 / 25 := by
  rw [sqrt_chiSq, normA_box]
  norm_num

/-- Model B, box residual `u`. -/
def boxB : ℝ → ℝ := fun u => u

/-- Model B, emulator residual `u − 1/8`. -/
def emuB : ℝ → ℝ := fun u => u - 1 / 8

/-- Model B: the emulator's answer `1/8` lies in `S`. -/
theorem memB_emu : (1 / 8 : ℝ) ∈ exS := ⟨by norm_num, by norm_num⟩

/-- Model B: the output error is `1/8` everywhere on `S`. -/
theorem accB : ∀ u ∈ exS, ‖emuB u - boxB u‖ ≤ 1 / 8 := by
  intro u _
  norm_num [emuB, boxB]

/-- Model B: `û_emu = 1/8` minimises the emulator's misfit on `S` (the misfit is `0` there). -/
theorem minB_emu : ∀ u ∈ exS, chiSq emuB (1 / 8) ≤ chiSq emuB u := by
  intro u _
  have h : chiSq emuB (1 / 8) = 0 := by simp [chiSq, emuB]
  rw [h]
  exact chiSq_nonneg _ _

/-- Model B: the emulator's misfit at its answer is no larger than at the box's answer. -/
theorem optB : ‖emuB (1 / 8)‖ ≤ ‖emuB 0‖ :=
  norm_le_of_minimiser minB_emu mem_box

/-- Model B: the box fits exactly at its own answer. -/
theorem normB_box : ‖boxB 0‖ = 0 := by
  simp [boxB]

end Models

/-! ## T3, pointwise form: hypotheses at the two answers only -/

section Pointwise

/-- **T3 (general form; an extra that is not part of the claim).**
The argument of T3 (a) with three separate error budgets: output error `ηe` at the emulator's
answer, output error `ηb` at the box's answer, and an emulator optimum that is only `δ`-good,
`‖re uEmu‖ ≤ ‖re uBox‖ + δ` (for instance an optimiser that stopped early). Then
`‖r uEmu‖ ≤ ‖r uBox‖ + (ηe + ηb + δ)`. T3 (a) is the case `ηe = ηb = η`, `δ = 0`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem norm_box_le_general {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {ηe ηb δ : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ ηe) (haccBox : ‖re uBox - r uBox‖ ≤ ηb)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖ + δ) :
    ‖r uEmu‖ ≤ ‖r uBox‖ + (ηe + ηb + δ) := by
  have h1 : ‖r uEmu‖ ≤ ‖re uEmu‖ + ‖re uEmu - r uEmu‖ := norm_le_norm_add_norm_sub _ _
  have h2 : ‖re uBox‖ ≤ ‖r uBox‖ + ‖re uBox - r uBox‖ := norm_le_norm_add_norm_sub' _ _
  linarith

-- Model B with an emulator "answer" `5/16` whose emulator misfit norm `3/16` is `δ = 1/16`
-- above the emulator misfit norm `1/8` at the box's answer.
example : ‖boxB (5 / 16)‖ ≤ ‖boxB 0‖ + (1 / 8 + 1 / 8 + 1 / 16) :=
  norm_box_le_general (accB _ ⟨by norm_num, by norm_num⟩) (accB _ mem_box)
    (by norm_num [emuB])

/-- **T3 (general form of the excess bound; an extra that is not part of the claim).**
With the three budgets of `norm_box_le_general` and `t = ηe + ηb + δ`, the P1 excess is at most
`2·t·‖r uBox‖ + t²`. T3 (b) is the case `t = 2η`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le_general {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {ηe ηb δ : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ ηe) (haccBox : ‖re uBox - r uBox‖ ≤ ηb)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖ + δ) :
    p1Excess r uEmu uBox ≤ 2 * (ηe + ηb + δ) * ‖r uBox‖ + (ηe + ηb + δ) ^ 2 := by
  have h := norm_box_le_general haccEmu haccBox hopt
  have hsq : ‖r uEmu‖ ^ 2 ≤ (‖r uBox‖ + (ηe + ηb + δ)) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) h 2
  have hexp : (‖r uBox‖ + (ηe + ηb + δ)) ^ 2
      = ‖r uBox‖ ^ 2 + (2 * (ηe + ηb + δ) * ‖r uBox‖ + (ηe + ηb + δ) ^ 2) := by ring
  rw [p1Excess_eq]
  linarith

-- Model B, same late "answer" `5/16`.
example : p1Excess boxB (5 / 16) 0
    ≤ 2 * (1 / 8 + 1 / 8 + 1 / 16) * ‖boxB 0‖ + (1 / 8 + 1 / 8 + 1 / 16) ^ 2 :=
  p1Excess_le_general (accB _ ⟨by norm_num, by norm_num⟩) (accB _ mem_box)
    (by norm_num [emuB])

/-- **T3 (a), pointwise form (the box misfit norm of the emulator's answer).**
`r` is the box's whitened residual, `re` the emulator's, `uEmu` the emulator's answer and `uBox`
the box's answer. Suppose the emulator's whitened output error is at most `η` at these two
points (`haccEmu`, `haccBox`), and the emulator's own misfit at its answer is no larger than its
misfit at the box's answer (`hopt`). Then, measured in the box,
`‖r uEmu‖ ≤ ‖r uBox‖ + 2η`.

Only the values of the two residuals at the two points enter: no search set, no minimisation
and no structure on the parameter space `U` are assumed, and `W` is an arbitrary normed group.
`0 ≤ η` is not assumed; it follows from `haccEmu`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem norm_box_le {U W : Type*} [NormedAddCommGroup W] {r re : U → W} {uEmu uBox : U}
    {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) :
    ‖r uEmu‖ ≤ ‖r uBox‖ + 2 * η := by
  have h := norm_box_le_general haccEmu haccBox (δ := 0) (by linarith)
  linarith

-- Model A with the two-point accuracy `η = 1/2500`.
example : ‖boxA (1 / 50)‖ ≤ ‖boxA 0‖ + 2 * (1 / 2500) :=
  norm_box_le accA_emu accA_box optA

/-- **T3 (b), pointwise form (the P1 excess is controlled by the output error).**
Under the hypotheses of T3 (a) the P1 excess, i.e. the box misfit of the emulator's answer
minus the box misfit of the box's answer, satisfies
`χ²_box(û_emu) − χ²_box(û_box) = ‖r uEmu‖² − ‖r uBox‖² ≤ 4η‖r uBox‖ + 4η²`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le {U W : Type*} [NormedAddCommGroup W] {r re : U → W} {uEmu uBox : U}
    {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) :
    p1Excess r uEmu uBox ≤ 4 * η * ‖r uBox‖ + 4 * η ^ 2 := by
  have h := norm_box_le haccEmu haccBox hopt
  have hsq : ‖r uEmu‖ ^ 2 ≤ (‖r uBox‖ + 2 * η) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) h 2
  have hexp : (‖r uBox‖ + 2 * η) ^ 2 = ‖r uBox‖ ^ 2 + (4 * η * ‖r uBox‖ + 4 * η ^ 2) := by ring
  rw [p1Excess_eq]
  linarith

-- Model A with the two-point accuracy `η = 1/2500`.
example : p1Excess boxA (1 / 50) 0 ≤ 4 * (1 / 2500) * ‖boxA 0‖ + 4 * (1 / 2500) ^ 2 :=
  p1Excess_le accA_emu accA_box optA

/-- **T3 (b), written with `χ²_min`.** The bound of T3 (b) with `‖r uBox‖` written as
`√χ²_box(û_box) = Real.sqrt (chiSq r uBox)`; the two are equal by `sqrt_chiSq`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le_sqrt_chiSq {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) :
    p1Excess r uEmu uBox ≤ 4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 := by
  rw [sqrt_chiSq]
  exact p1Excess_le haccEmu haccBox hopt

-- Model A with the two-point accuracy `η = 1/2500`.
example : p1Excess boxA (1 / 50) 0
    ≤ 4 * (1 / 2500) * Real.sqrt (chiSq boxA 0) + 4 * (1 / 2500) ^ 2 :=
  p1Excess_le_sqrt_chiSq accA_emu accA_box optA

/-- **T3 (d), pointwise form, any threshold `p`.**
Under the hypotheses of T3 (a), if `4η·√χ²_min + 4η² ≤ p` with `χ²_min = χ²_box(û_box)`, then
the P1 excess is at most `p`. The pre-registered threshold is `p = 1/4` (`p1_of_accuracy`); the
sensitivity rows are `p = 0.12` and `p = 0.5`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." and "Thresholds: ... P1 ≤ 0.25 (rows 0.12, 0.5); ...". -/
theorem p1Excess_le_of_cond {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {η p : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖)
    (hcond : 4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 ≤ p) :
    p1Excess r uEmu uBox ≤ p :=
  (p1Excess_le_sqrt_chiSq haccEmu haccBox hopt).trans hcond

-- The Lean thresholds `1/4`, `3/25`, `1/2` are the pre-registered `0.25` and its rows.
example : (1 / 4 : ℝ) = 0.25 ∧ (3 / 25 : ℝ) = 0.12 ∧ (1 / 2 : ℝ) = 0.5 := by norm_num

-- Model A with the two-point accuracy `η = 1/2500`, at the strict sensitivity row `p = 0.12`.
example : p1Excess boxA (1 / 50) 0 ≤ 3 / 25 :=
  p1Excess_le_of_cond accA_emu accA_box optA condA_row

/-- **T3 (d), with an upper bound on the box misfit (an extra that is not part of the claim).**
Under the hypotheses of T3 (a), if `‖r uBox‖ ≤ a` (an upper bound `a` on `√χ²_min` is enough;
its exact value is not needed) and `4ηa + 4η² ≤ p`, then the P1 excess is at most `p`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le_of_norm_le {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {η a p : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) (hbox : ‖r uBox‖ ≤ a)
    (hcond : 4 * η * a + 4 * η ^ 2 ≤ p) :
    p1Excess r uEmu uBox ≤ p := by
  have h := p1Excess_le haccEmu haccBox hopt
  have hη0 : 0 ≤ η := (norm_nonneg _).trans haccEmu
  have hmul : η * ‖r uBox‖ ≤ η * a := mul_le_mul_of_nonneg_left hbox hη0
  linarith

-- Model A with `η = 1/2500`, knowing only that `‖r û_box‖ ≤ 2`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 4 :=
  p1Excess_le_of_norm_le accA_emu accA_box optA (a := 2) (by rw [normA_box]; norm_num)
    (by norm_num)

/-- **T3 (d), pointwise form, pre-registered threshold (output accuracy implies P1).**
Under the hypotheses of T3 (a), if `4η·√χ²_min + 4η² ≤ 1/4`, where
`χ²_min = χ²_box(û_box) = chiSq r uBox`, then P1 passes:
`χ²_box(û_emu) − χ²_box(û_box) ≤ 1/4`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_accuracy {U W : Type*} [NormedAddCommGroup W] {r re : U → W} {uEmu uBox : U}
    {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖)
    (hcond : 4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1Excess_le_of_cond haccEmu haccBox hopt hcond

-- Model A (`χ²_min = 1`) with `η = 1/20`: `4·(1/20)·1 + 4·(1/20)² = 0.21 ≤ 0.25`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 4 :=
  p1_of_accuracy (accA _ memA_emu) (accA _ mem_box) optA condA

/-- **T3 (c), general bound (exact fit).** Under the hypotheses of T3 (a), if the box fits
exactly at its own answer, `‖r uBox‖ = 0`, then the P1 excess is at most `4η²`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le_of_exact_fit {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) (hfit : ‖r uBox‖ = 0) :
    p1Excess r uEmu uBox ≤ 4 * η ^ 2 := by
  have h := p1Excess_le haccEmu haccBox hopt
  rw [hfit] at h
  linarith

-- Model B (exact fit) with `η = 1/8`.
example : p1Excess boxB (1 / 8) 0 ≤ 4 * (1 / 8) ^ 2 :=
  p1Excess_le_of_exact_fit (accB _ memB_emu) (accB _ mem_box) optB normB_box

/-- **T3 (c), pointwise form (exact fit).**
Under the hypotheses of T3 (a), if the box fits exactly at its own answer, `‖r uBox‖ = 0`
(for instance noise-free twin data generated by the box itself), and `η ≤ 1/4`, then P1 passes:
`χ²_box(û_emu) − χ²_box(û_box) ≤ 1/4`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_exact_fit {U W : Type*} [NormedAddCommGroup W] {r re : U → W} {uEmu uBox : U}
    {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) (hfit : ‖r uBox‖ = 0) (hη : η ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 := by
  have h := p1Excess_le_of_exact_fit haccEmu haccBox hopt hfit
  have hη0 : 0 ≤ η := (norm_nonneg _).trans haccEmu
  have hsq : η ^ 2 ≤ (1 / 4) ^ 2 := pow_le_pow_left₀ hη0 hη 2
  linarith

-- Model B (exact fit) with `η = 1/8 ≤ 1/4`.
example : p1Excess boxB (1 / 8) 0 ≤ 1 / 4 :=
  p1_of_exact_fit (accB _ memB_emu) (accB _ mem_box) optB normB_box (by norm_num)

end Pointwise

/-! ## T3, set form: accuracy on a search set `S`, `û_emu` a minimiser of the emulator on `S`

`S` is the set over which both optimisations run; in the pre-registration it is the range box
`{u | ∀ j, |u_j| ≤ τ}`. The emulator's objective is its own misfit `χ²_emu = chiSq re`. -/

section SetForm

/-- **T3, the claim as stated (parts (a) to (d) in one statement).**
Let `S` be any set, `r re : U → W` with `‖re u − r u‖ ≤ η` on `S`, and `uBox, uEmu ∈ S` with
`‖re uEmu‖ ≤ ‖re uBox‖`. Then
(a) `‖r uEmu‖ ≤ ‖r uBox‖ + 2η`;
(b) `‖r uEmu‖² − ‖r uBox‖² ≤ 4η‖r uBox‖ + 4η²`;
(c) if `‖r uBox‖ = 0` and `η ≤ 1/4`, the P1 excess is at most `1/4`;
(d) if `4η·√χ²_min + 4η² ≤ 1/4` with `χ²_min = chiSq r uBox`, the P1 excess is at most `1/4`.
The comparison `‖re uEmu‖ ≤ ‖re uBox‖` holds when `uEmu` minimises the emulator's misfit on `S`
(`norm_le_of_minimiser`); the theorems with the suffix `_on` are stated in that form.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem t3_as_stated {U W : Type*} [NormedAddCommGroup W] {S : Set U} {r re : U → W} {η : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) {uBox uEmu : U} (hBox : uBox ∈ S) (hEmu : uEmu ∈ S)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) :
    ‖r uEmu‖ ≤ ‖r uBox‖ + 2 * η ∧
    ‖r uEmu‖ ^ 2 - ‖r uBox‖ ^ 2 ≤ 4 * η * ‖r uBox‖ + 4 * η ^ 2 ∧
    (‖r uBox‖ = 0 → η ≤ 1 / 4 → p1Excess r uEmu uBox ≤ 1 / 4) ∧
    (4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 ≤ 1 / 4 → p1Excess r uEmu uBox ≤ 1 / 4) :=
  ⟨norm_box_le (hacc uEmu hEmu) (hacc uBox hBox) hopt,
    p1Excess_le (hacc uEmu hEmu) (hacc uBox hBox) hopt,
    fun hfit hη => p1_of_exact_fit (hacc uEmu hEmu) (hacc uBox hBox) hopt hfit hη,
    fun hcond => p1_of_accuracy (hacc uEmu hEmu) (hacc uBox hBox) hopt hcond⟩

-- Model A: parts (a), (b) and (d), with the premise of (d) discharged.
example : ‖boxA (1 / 50)‖ ≤ ‖boxA 0‖ + 2 * (1 / 20)
    ∧ ‖boxA (1 / 50)‖ ^ 2 - ‖boxA 0‖ ^ 2 ≤ 4 * (1 / 20) * ‖boxA 0‖ + 4 * (1 / 20) ^ 2
    ∧ p1Excess boxA (1 / 50) 0 ≤ 1 / 4 :=
  have h := t3_as_stated accA mem_box memA_emu optA
  ⟨h.1, h.2.1, h.2.2.2 condA⟩

-- Model B (exact fit): part (c) with both premises discharged.
example : p1Excess boxB (1 / 8) 0 ≤ 1 / 4 :=
  (t3_as_stated accB mem_box memB_emu optB).2.2.1 normB_box (by norm_num)

/-- **T3 (a), set form.**
Let `S` be any set of parameter vectors. Suppose the emulator's whitened output error is at most
`η` everywhere on `S` (`hacc`), both answers lie in `S`, and the emulator's answer `uEmu`
minimises the emulator's own misfit `χ²_emu = chiSq re` over `S` (`hmin`). Then, measured in the
box, `‖r uEmu‖ ≤ ‖r uBox‖ + 2η`.

`uBox` is not required to minimise anything: the statement holds for every comparison point of
`S`, in particular for the box's optimum.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem norm_box_le_on {U W : Type*} [NormedAddCommGroup W] {S : Set U} {r re : U → W}
    {uEmu uBox : U} {η : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u) :
    ‖r uEmu‖ ≤ ‖r uBox‖ + 2 * η :=
  norm_box_le (hacc uEmu hEmu) (hacc uBox hBox) (norm_le_of_minimiser hmin hBox)

-- Model A on `S = [−1, 1]` with `η = 1/20`.
example : ‖boxA (1 / 50)‖ ≤ ‖boxA 0‖ + 2 * (1 / 20) :=
  norm_box_le_on accA memA_emu mem_box minA_emu

/-- **T3 (b), set form.**
Under the hypotheses of T3 (a) in set form (output error at most `η` on `S`, both answers in
`S`, `uEmu` a minimiser of the emulator's misfit on `S`),
`χ²_box(û_emu) − χ²_box(û_box) ≤ 4η‖r uBox‖ + 4η²`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le_on {U W : Type*} [NormedAddCommGroup W] {S : Set U} {r re : U → W}
    {uEmu uBox : U} {η : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u) :
    p1Excess r uEmu uBox ≤ 4 * η * ‖r uBox‖ + 4 * η ^ 2 :=
  p1Excess_le (hacc uEmu hEmu) (hacc uBox hBox) (norm_le_of_minimiser hmin hBox)

-- Model A on `S = [−1, 1]` with `η = 1/20`.
example : p1Excess boxA (1 / 50) 0 ≤ 4 * (1 / 20) * ‖boxA 0‖ + 4 * (1 / 20) ^ 2 :=
  p1Excess_le_on accA memA_emu mem_box minA_emu

/-- **T3 (d), set form, any threshold `p`.** Under the hypotheses of T3 (a) in set form, if
`4η·√χ²_min + 4η² ≤ p` with `χ²_min = chiSq r uBox`, then the P1 excess is at most `p`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." and "Thresholds: ... P1 ≤ 0.25 (rows 0.12, 0.5); ...". -/
theorem p1Excess_le_of_cond_on {U W : Type*} [NormedAddCommGroup W] {S : Set U}
    {r re : U → W} {uEmu uBox : U} {η p : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u)
    (hcond : 4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 ≤ p) :
    p1Excess r uEmu uBox ≤ p :=
  p1Excess_le_of_cond (hacc uEmu hEmu) (hacc uBox hBox) (norm_le_of_minimiser hmin hBox) hcond

-- Model A on `S = [−1, 1]` with `η = 1/20`, at the lenient sensitivity row `p = 0.5`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 2 :=
  p1Excess_le_of_cond_on accA memA_emu mem_box minA_emu (condA.trans (by norm_num))

/-- **T3 (d), set form, pre-registered threshold (output accuracy on `S` implies P1).**
Let `S` be any set. If the emulator's whitened output error is at most `η` on `S`, both answers
lie in `S`, the emulator's answer minimises the emulator's misfit over `S`, and
`4η·√χ²_min + 4η² ≤ 1/4` with `χ²_min = χ²_box(û_box) = chiSq r uBox`, then P1 passes:
`χ²_box(û_emu) − χ²_box(û_box) ≤ 1/4`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_accuracy_on {U W : Type*} [NormedAddCommGroup W] {S : Set U} {r re : U → W}
    {uEmu uBox : U} {η : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u)
    (hcond : 4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1Excess_le_of_cond_on hacc hEmu hBox hmin hcond

-- Model A on `S = [−1, 1]`: `χ²_min = 1`, `η = 1/20`, `4·(1/20)·1 + 4·(1/20)² = 0.21 ≤ 0.25`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 4 :=
  p1_of_accuracy_on accA memA_emu mem_box minA_emu condA

/-- **T3 (c), set form (exact fit).**
Under the hypotheses of T3 (a) in set form, if the box fits exactly at its own answer,
`‖r uBox‖ = 0`, and `η ≤ 1/4`, then P1 passes.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_exact_fit_on {U W : Type*} [NormedAddCommGroup W] {S : Set U} {r re : U → W}
    {uEmu uBox : U} {η : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u)
    (hfit : ‖r uBox‖ = 0) (hη : η ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1_of_exact_fit (hacc uEmu hEmu) (hacc uBox hBox) (norm_le_of_minimiser hmin hBox) hfit hη

-- Model B on `S = [−1, 1]`: exact fit, `η = 1/8 ≤ 1/4`.
example : p1Excess boxB (1 / 8) 0 ≤ 1 / 4 :=
  p1_of_exact_fit_on accB memB_emu mem_box minB_emu normB_box (by norm_num)

/-- **T3 (d), set form, stated with Mathlib's `IsMinOn`.** The same statement as
`p1_of_accuracy_on` with "`uEmu` minimises the emulator's misfit on `S`" written as
`IsMinOn (chiSq re) S uEmu`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_accuracy_isMinOn {U W : Type*} [NormedAddCommGroup W] {S : Set U}
    {r re : U → W} {uEmu uBox : U} {η : ℝ}
    (hacc : ∀ u ∈ S, ‖re u - r u‖ ≤ η) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : IsMinOn (chiSq re) S uEmu)
    (hcond : 4 * η * Real.sqrt (chiSq r uBox) + 4 * η ^ 2 ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1_of_accuracy_on hacc hEmu hBox (isMinOn_iff.mp hmin) hcond

-- Model A on `S = [−1, 1]`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 4 :=
  p1_of_accuracy_isMinOn accA memA_emu mem_box (isMinOn_iff.mpr minA_emu) condA

/-- A remark, not part of the claim: if `uBox` minimises the BOX misfit on `S` and `uEmu ∈ S`,
the P1 excess is nonnegative. Together with T3 (b) the excess then lies in
`[0, 4η‖r uBox‖ + 4η²]`. -/
theorem p1Excess_nonneg_on {U W : Type*} [NormedAddCommGroup W] {S : Set U} {r : U → W}
    {uEmu uBox : U}
    (hEmu : uEmu ∈ S) (hminBox : ∀ u ∈ S, chiSq r uBox ≤ chiSq r u) :
    0 ≤ p1Excess r uEmu uBox :=
  sub_nonneg.mpr (hminBox uEmu hEmu)

-- Model A on `S = [−1, 1]`.
example : 0 ≤ p1Excess boxA (1 / 50) 0 :=
  p1Excess_nonneg_on memA_emu minA_box

end SetForm

/-! ## T3-X1: the accuracy `η` is `√m` times the RMS output error

For a residual vector in `ℝ^m` the norm in T3 is the Euclidean norm of the whole whitened
difference. An accuracy quoted as an RMS over the `m` outputs is smaller by the factor `√m`. -/

section RMS

/-- The root-mean-square of the `m` coordinates of `x ∈ ℝ^m`: `rms x = √((∑ i, x_i²)/m)`.
For `m = 0` the quotient is `0/0`, a junk value; apart from `rms_nonneg`, every statement about
`rms` below assumes `0 < m`. -/
def rms {m : ℕ} (x : EuclideanSpace ℝ (Fin m)) : ℝ :=
  Real.sqrt ((∑ i, x i ^ 2) / m)

/-- An RMS is nonnegative. -/
theorem rms_nonneg {m : ℕ} (x : EuclideanSpace ℝ (Fin m)) : 0 ≤ rms x :=
  Real.sqrt_nonneg _

/-- **T3-X1 (Euclidean norm = `√m` × RMS).**
For `x ∈ ℝ^m` with `m > 0`: `‖x‖ = √m · √((∑ i, x_i²)/m)`. Hence if `z` is the RMS over the `m`
outputs of the whitened emulator-minus-box difference at a point, the accuracy `η` of T3 at that
point is `z·√m`, not `z`.

The identity fixes the meaning of `η` in T3, which backs the pre-registration sentence
"P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is evaluated in the box."
Context, not formalised by this identity: "Forward accuracy (a) and gradient accuracy (b) are
reported and gate nothing: forward accuracy does not certify invertibility." -/
theorem norm_eq_sqrt_mul_sqrt_mean_sq {m : ℕ} (hm : 0 < m) (x : EuclideanSpace ℝ (Fin m)) :
    ‖x‖ = Real.sqrt m * Real.sqrt ((∑ i, x i ^ 2) / m) := by
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  rw [← Real.sqrt_mul hm'.le, mul_div_cancel₀ _ hm'.ne', ← EuclideanSpace.real_norm_sq_eq,
    Real.sqrt_sq (norm_nonneg x)]

-- The identity at the concrete vector `(1, 7) ∈ ℝ²`.
example : ‖(!₂[1, 7] : EuclideanSpace ℝ (Fin 2))‖
    = Real.sqrt ((2 : ℕ) : ℝ)
      * Real.sqrt ((∑ i, (!₂[1, 7] : EuclideanSpace ℝ (Fin 2)) i ^ 2) / ((2 : ℕ) : ℝ)) :=
  norm_eq_sqrt_mul_sqrt_mean_sq (by norm_num) _

-- The definition is the usual RMS: the RMS of `(1, 7)` is `√((1 + 49)/2) = 5`.
example : rms (!₂[1, 7] : EuclideanSpace ℝ (Fin 2)) = 5 := by
  have h : ((1 : ℝ) ^ 2 + 7 ^ 2) / 2 = 5 ^ 2 := by norm_num
  simp only [rms, Fin.sum_univ_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Nat.cast_ofNat]
  rw [h, Real.sqrt_sq (by norm_num)]

/-- T3-X1 written with `rms`: `‖x‖ = √m · rms x` for `m > 0`. -/
theorem norm_eq_sqrt_mul_rms {m : ℕ} (hm : 0 < m) (x : EuclideanSpace ℝ (Fin m)) :
    ‖x‖ = Real.sqrt m * rms x :=
  norm_eq_sqrt_mul_sqrt_mean_sq hm x

/-- An RMS bound `rms x ≤ z` is the norm bound `‖x‖ ≤ z·√m` (for `m > 0`). -/
theorem norm_le_of_rms_le {m : ℕ} (hm : 0 < m) {x : EuclideanSpace ℝ (Fin m)} {z : ℝ}
    (h : rms x ≤ z) : ‖x‖ ≤ z * Real.sqrt m := by
  rw [norm_eq_sqrt_mul_rms hm x, mul_comm]
  exact mul_le_mul_of_nonneg_right h (Real.sqrt_nonneg _)

/-- The RMS of a vector whose `m > 0` coordinates all equal `c` is `|c|`. -/
theorem rms_const {m : ℕ} (hm : 0 < m) (c : ℝ) :
    rms (WithLp.toLp 2 (fun _ : Fin m => c)) = |c| := by
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  simp only [rms, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  rw [mul_div_cancel_left₀ _ hm'.ne', Real.sqrt_sq_eq_abs]

/-- The Euclidean norm of a vector whose `m > 0` coordinates all equal `c` is `√m·|c|`. -/
theorem norm_toLp_const {m : ℕ} (hm : 0 < m) (c : ℝ) :
    ‖(WithLp.toLp 2 (fun _ : Fin m => c) : EuclideanSpace ℝ (Fin m))‖ = Real.sqrt m * |c| := by
  rw [norm_eq_sqrt_mul_rms hm, rms_const hm]

/-- The difference of two constant vectors is the constant vector of the difference. -/
theorem toLp_const_sub_const {m : ℕ} (x y : ℝ) :
    (WithLp.toLp 2 (fun _ : Fin m => x) : EuclideanSpace ℝ (Fin m))
        - WithLp.toLp 2 (fun _ : Fin m => y)
      = WithLp.toLp 2 (fun _ : Fin m => x - y) := by
  ext i
  simp

/-! ### Two concrete four-output models

Model V: every one of the `m = 4` coordinates of the box residual is `1/2 + u²` and of the
emulator residual `1/2 + (u − 1/100)²`. So `‖r u‖ = √4·(1/2 + u²) = 1 + 2u²`, the box is
minimised at `û_box = 0` with `χ²_min = 1`, the emulator at `û_emu = 1/100`, and the RMS output
error on `S = [−1, 1]` is `|−u/50 + 1/10000| ≤ 0.0201 ≤ 1/40`. Hence `z = 1/40` and
`η = z·√4 = 1/20`.

Model W (exact fit): coordinates `u` (box) and `u − 1/16` (emulator); RMS output error `1/16`,
`η = 1/8`. -/

/-- `√4 = 2`, with `4` the cast of the natural number of outputs. -/
theorem sqrt_four : Real.sqrt ((4 : ℕ) : ℝ) = 2 := by
  rw [show (((4 : ℕ) : ℝ)) = 2 ^ 2 by norm_num]
  exact Real.sqrt_sq (by norm_num)

/-- Model V, box residual: all four coordinates equal `1/2 + u²`. -/
def boxV : ℝ → EuclideanSpace ℝ (Fin 4) :=
  fun u => WithLp.toLp 2 (fun _ => 1 / 2 + u ^ 2)

/-- Model V, emulator residual: all four coordinates equal `1/2 + (u − 1/100)²`. -/
def emuV : ℝ → EuclideanSpace ℝ (Fin 4) :=
  fun u => WithLp.toLp 2 (fun _ => 1 / 2 + (u - 1 / 100) ^ 2)

-- `chiSq_eq_sum_sq` at model V: `χ²` is the sum of the four squared whitened residuals.
example : chiSq boxV 0 = ∑ i, boxV 0 i ^ 2 :=
  chiSq_eq_sum_sq boxV 0

/-- Model V: the RMS output error is at most `z = 1/40` on `S`. -/
theorem rmsV : ∀ u ∈ exS, rms (emuV u - boxV u) ≤ 1 / 40 := by
  intro u hu
  simp only [emuV, boxV]
  rw [toLp_const_sub_const, rms_const (by norm_num), abs_le]
  constructor <;> linarith [hu.1, hu.2]

/-- Model V: `‖r u‖ = 1 + 2u²`. -/
theorem normV_box (u : ℝ) : ‖boxV u‖ = 1 + 2 * u ^ 2 := by
  simp only [boxV]
  rw [norm_toLp_const (by norm_num), sqrt_four, abs_of_nonneg (by positivity)]
  ring

/-- Model V: `‖re u‖ = 1 + 2(u − 1/100)²`. -/
theorem normV_emu (u : ℝ) : ‖emuV u‖ = 1 + 2 * (u - 1 / 100) ^ 2 := by
  simp only [emuV]
  rw [norm_toLp_const (by norm_num), sqrt_four, abs_of_nonneg (by positivity)]
  ring

/-- Model V: the emulator's answer `1/100` lies in `S`. -/
theorem memV_emu : (1 / 100 : ℝ) ∈ exS := ⟨by norm_num, by norm_num⟩

/-- Model V: `û_emu = 1/100` minimises the emulator's misfit on `S`. -/
theorem minV_emu : ∀ u ∈ exS, chiSq emuV (1 / 100) ≤ chiSq emuV u := by
  intro u _
  rw [chiSq_le_chiSq_iff, normV_emu, normV_emu]
  linarith [sq_nonneg (u - 1 / 100)]

/-- Model V: the emulator's misfit at its answer is no larger than at the box's answer. -/
theorem optV : ‖emuV (1 / 100)‖ ≤ ‖emuV 0‖ :=
  norm_le_of_minimiser minV_emu mem_box

/-- Model V: the RMS condition, `4·(1/20)·1 + 4·(1/20)² = 0.21 ≤ 0.25`. -/
theorem condV : 4 * (1 / 40 * Real.sqrt ((4 : ℕ) : ℝ)) * Real.sqrt (chiSq boxV 0)
    + 4 * (1 / 40 * Real.sqrt ((4 : ℕ) : ℝ)) ^ 2 ≤ 1 / 4 := by
  rw [sqrt_chiSq, normV_box, sqrt_four]
  norm_num

/-- Model V: the RMS condition multiplied out. -/
theorem condV' : 4 * (1 / 40) * Real.sqrt ((4 : ℕ) : ℝ) * Real.sqrt (chiSq boxV 0)
    + 4 * (1 / 40) ^ 2 * ((4 : ℕ) : ℝ) ≤ 1 / 4 := by
  rw [sqrt_chiSq, normV_box, sqrt_four]
  norm_num

/-- Model W, box residual: all four coordinates equal `u`. -/
def boxW : ℝ → EuclideanSpace ℝ (Fin 4) :=
  fun u => WithLp.toLp 2 (fun _ => u)

/-- Model W, emulator residual: all four coordinates equal `u − 1/16`. -/
def emuW : ℝ → EuclideanSpace ℝ (Fin 4) :=
  fun u => WithLp.toLp 2 (fun _ => u - 1 / 16)

/-- Model W: the RMS output error is `1/16` at every `u`. -/
theorem rmsW (u : ℝ) : rms (emuW u - boxW u) ≤ 1 / 16 := by
  simp only [emuW, boxW]
  rw [toLp_const_sub_const, rms_const (by norm_num)]
  norm_num

/-- Model W: the box fits exactly at its own answer `0`. -/
theorem normW_box : ‖boxW 0‖ = 0 := by
  simp only [boxW]
  rw [norm_toLp_const (by norm_num)]
  norm_num

/-- Model W: the emulator's misfit vanishes at its answer `1/16`. -/
theorem optW : ‖emuW (1 / 16)‖ ≤ ‖emuW 0‖ := by
  have h : ‖emuW (1 / 16)‖ = 0 := by
    simp only [emuW]
    rw [norm_toLp_const (by norm_num)]
    norm_num
  rw [h]
  exact norm_nonneg _

/-- **T3-X1 (T3 (b) with an RMS hypothesis).**
Residuals in `ℝ^m`, `m > 0`. If the RMS over the `m` outputs of the emulator's whitened output
error is at most `z` at the two answers, and `‖re uEmu‖ ≤ ‖re uBox‖`, then the P1 excess is at
most `4(z√m)·√χ²_min + 4(z√m)²`: T3 (b) with `η = z·√m`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1Excess_le_rms {m : ℕ} {U : Type*} {r re : U → EuclideanSpace ℝ (Fin m)}
    {uEmu uBox : U} {z : ℝ} (hm : 0 < m)
    (hrmsEmu : rms (re uEmu - r uEmu) ≤ z) (hrmsBox : rms (re uBox - r uBox) ≤ z)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) :
    p1Excess r uEmu uBox
      ≤ 4 * (z * Real.sqrt m) * Real.sqrt (chiSq r uBox) + 4 * (z * Real.sqrt m) ^ 2 :=
  p1Excess_le_sqrt_chiSq (norm_le_of_rms_le hm hrmsEmu) (norm_le_of_rms_le hm hrmsBox) hopt

-- Model V: four outputs, `z = 1/40`.
example : p1Excess boxV (1 / 100) 0
    ≤ 4 * (1 / 40 * Real.sqrt ((4 : ℕ) : ℝ)) * Real.sqrt (chiSq boxV 0)
      + 4 * (1 / 40 * Real.sqrt ((4 : ℕ) : ℝ)) ^ 2 :=
  p1Excess_le_rms (by norm_num) (rmsV _ memV_emu) (rmsV _ mem_box) optV

/-- **T3-X1 (T3 (d) with an RMS hypothesis: the condition is on `z·√m`).**
Residuals in `ℝ^m`, `m > 0`. Suppose the RMS over the `m` outputs of the emulator's whitened
output error is at most `z` at the emulator's answer and at the box's answer, and
`‖re uEmu‖ ≤ ‖re uBox‖`. If `4(z√m)·√χ²_min + 4(z√m)² ≤ 1/4` with `χ²_min = chiSq r uBox`,
then P1 passes.

Caveat for the reader: the condition involves `z·√m`, so with exact fit it asks for
`z ≤ 1/(4√m)`; and `z` must bound the RMS at the two answers themselves. An RMS that is also
averaged over a test set of parameter points does not give this bound.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_rms {m : ℕ} {U : Type*} {r re : U → EuclideanSpace ℝ (Fin m)}
    {uEmu uBox : U} {z : ℝ} (hm : 0 < m)
    (hrmsEmu : rms (re uEmu - r uEmu) ≤ z) (hrmsBox : rms (re uBox - r uBox) ≤ z)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖)
    (hcond : 4 * (z * Real.sqrt m) * Real.sqrt (chiSq r uBox) + 4 * (z * Real.sqrt m) ^ 2
      ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  (p1Excess_le_rms hm hrmsEmu hrmsBox hopt).trans hcond

-- Model V: four outputs, `χ²_min = 1`, RMS output error `z = 1/40`, so `η = z·√4 = 1/20` and
-- the condition reads `4·(1/20)·1 + 4·(1/20)² = 0.21 ≤ 0.25`.
example : p1Excess boxV (1 / 100) 0 ≤ 1 / 4 :=
  p1_of_rms (by norm_num) (rmsV _ memV_emu) (rmsV _ mem_box) optV condV

/-- `p1_of_rms` with the condition multiplied out: `(z√m)² = z²·m`, so the condition reads
`4·z·√m·√χ²_min + 4·z²·m ≤ 1/4`. -/
theorem p1_of_rms' {m : ℕ} {U : Type*} {r re : U → EuclideanSpace ℝ (Fin m)}
    {uEmu uBox : U} {z : ℝ} (hm : 0 < m)
    (hrmsEmu : rms (re uEmu - r uEmu) ≤ z) (hrmsBox : rms (re uBox - r uBox) ≤ z)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖)
    (hcond : 4 * z * Real.sqrt m * Real.sqrt (chiSq r uBox) + 4 * z ^ 2 * m ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 := by
  refine p1_of_rms hm hrmsEmu hrmsBox hopt ?_
  have hsq : Real.sqrt (m : ℝ) ^ 2 = m := Real.sq_sqrt (Nat.cast_nonneg m)
  have hexp : 4 * (z * Real.sqrt m) * Real.sqrt (chiSq r uBox) + 4 * (z * Real.sqrt m) ^ 2
      = 4 * z * Real.sqrt m * Real.sqrt (chiSq r uBox) + 4 * z ^ 2 * Real.sqrt (m : ℝ) ^ 2 := by
    ring
  rw [hexp, hsq]
  exact hcond

-- Model V.
example : p1Excess boxV (1 / 100) 0 ≤ 1 / 4 :=
  p1_of_rms' (by norm_num) (rmsV _ memV_emu) (rmsV _ mem_box) optV condV'

/-- **T3-X1 (set form of `p1_of_rms`).** Residuals in `ℝ^m`, `m > 0`; RMS output error at most
`z` at every point of the search set `S`; both answers in `S`; the emulator's answer minimises
the emulator's misfit on `S`. If `4(z√m)·√χ²_min + 4(z√m)² ≤ 1/4` then P1 passes.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_rms_on {m : ℕ} {U : Type*} {S : Set U} {r re : U → EuclideanSpace ℝ (Fin m)}
    {uEmu uBox : U} {z : ℝ} (hm : 0 < m)
    (hrms : ∀ u ∈ S, rms (re u - r u) ≤ z) (hEmu : uEmu ∈ S) (hBox : uBox ∈ S)
    (hmin : ∀ u ∈ S, chiSq re uEmu ≤ chiSq re u)
    (hcond : 4 * (z * Real.sqrt m) * Real.sqrt (chiSq r uBox) + 4 * (z * Real.sqrt m) ^ 2
      ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1_of_rms hm (hrms uEmu hEmu) (hrms uBox hBox) (norm_le_of_minimiser hmin hBox) hcond

-- Model V on `S = [−1, 1]`.
example : p1Excess boxV (1 / 100) 0 ≤ 1 / 4 :=
  p1_of_rms_on (by norm_num) rmsV memV_emu mem_box minV_emu condV

/-- **T3-X1 (T3 (c) with an RMS hypothesis).** Residuals in `ℝ^m`, `m > 0`, exact fit of the
box at its own answer. If the RMS output error is at most `z` at the two answers,
`‖re uEmu‖ ≤ ‖re uBox‖` and `z·√m ≤ 1/4`, then P1 passes.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_rms_exact_fit {m : ℕ} {U : Type*} {r re : U → EuclideanSpace ℝ (Fin m)}
    {uEmu uBox : U} {z : ℝ} (hm : 0 < m)
    (hrmsEmu : rms (re uEmu - r uEmu) ≤ z) (hrmsBox : rms (re uBox - r uBox) ≤ z)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) (hfit : ‖r uBox‖ = 0) (hz : z * Real.sqrt m ≤ 1 / 4) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1_of_exact_fit (norm_le_of_rms_le hm hrmsEmu) (norm_le_of_rms_le hm hrmsBox) hopt hfit hz

-- Model W: four outputs, exact fit, RMS output error `z = 1/16`, `z·√4 = 1/8 ≤ 1/4`.
example : p1Excess boxW (1 / 16) 0 ≤ 1 / 4 :=
  p1_of_rms_exact_fit (by norm_num) (rmsW _) (rmsW _) optW normW_box
    (by rw [sqrt_four]; norm_num)

end RMS

/-! ## T3-X2: sharpness

The example is one-dimensional in the parameter and in the residual. On the search set
`S = [0, 1]` the box residual is `r(u) = a + 2ηu` and the emulator residual is the constant
`a + η`. The output error is `|η(1 − 2u)| ≤ η` on `S`; the box is minimised at `û_box = 0` with
`‖r û_box‖ = a`; the emulator is flat, so every point of `S` minimises it, in particular
`û_emu = 1`, where the box residual is `a + 2η`. -/

section Sharp

/-- The box residual of the sharpness example: `r(u) = a + 2ηu`. -/
def sharpBox (a η : ℝ) : ℝ → ℝ := fun u => a + 2 * η * u

/-- The emulator residual of the sharpness example: the constant `a + η`. -/
def sharpEmu (a η : ℝ) : ℝ → ℝ := fun _ => a + η

/-- The output error of the sharpness example is at most `η` on `[0, 1]`. -/
theorem sharp_accuracy {a η : ℝ} (hη : 0 ≤ η) :
    ∀ u ∈ Set.Icc (0 : ℝ) 1, ‖sharpEmu a η u - sharpBox a η u‖ ≤ η := by
  intro u hu
  have h0 := mul_nonneg hη hu.1
  have h1 := mul_nonneg hη (sub_nonneg.mpr hu.2)
  simp only [sharpEmu, sharpBox, Real.norm_eq_abs]
  rw [abs_le]
  constructor <;> linarith

/-- The emulator of the sharpness example is flat, so `u = 1` minimises its misfit. -/
theorem sharp_emu_min (a η : ℝ) (u : ℝ) : chiSq (sharpEmu a η) 1 ≤ chiSq (sharpEmu a η) u :=
  le_refl _

/-- The box of the sharpness example is minimised on `[0, 1]` at `u = 0`. -/
theorem sharp_box_min {a η : ℝ} (ha : 0 ≤ a) (hη : 0 ≤ η) :
    ∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq (sharpBox a η) 0 ≤ chiSq (sharpBox a η) u := by
  intro u hu
  have h := mul_nonneg hη hu.1
  rw [chiSq_le_chiSq_iff]
  simp only [sharpBox, Real.norm_eq_abs, mul_zero, add_zero]
  rw [abs_of_nonneg ha, abs_of_nonneg (by linarith)]
  linarith

/-- The box misfit norm of the sharpness example at the box's answer `u = 0` is `a`. -/
theorem sharp_norm_box {a : ℝ} (η : ℝ) (ha : 0 ≤ a) : ‖sharpBox a η 0‖ = a := by
  simp only [sharpBox, Real.norm_eq_abs, mul_zero, add_zero]
  exact abs_of_nonneg ha

/-- The box misfit norm of the sharpness example at the emulator's answer `u = 1` is `a + 2η`. -/
theorem sharp_norm_emu {a η : ℝ} (ha : 0 ≤ a) (hη : 0 ≤ η) : ‖sharpBox a η 1‖ = a + 2 * η := by
  simp only [sharpBox, Real.norm_eq_abs, mul_one]
  exact abs_of_nonneg (by linarith)

/-- The P1 excess of the sharpness example is exactly `4ηa + 4η²`. -/
theorem sharp_p1Excess (a η : ℝ) : p1Excess (sharpBox a η) 1 0 = 4 * η * a + 4 * η ^ 2 := by
  simp only [p1Excess, chiSq, sharpBox, Real.norm_eq_abs, sq_abs]
  ring

/-- **T3-X2 (the constant `2η` is sharp).**
For every box misfit level `a ≥ 0` and every accuracy `η ≥ 0` there are a box residual `r` and
an emulator residual `re` on `ℝ` (one parameter, one output) and two points of `S = [0, 1]`
such that every hypothesis of T3 holds in its strongest form (output error at most `η` on all
of `S`; `uEmu` minimises the emulator's misfit on `S`; `uBox` minimises the box's misfit on
`S`, with `‖r uBox‖ = a`) and both conclusions of T3 hold with equality:
`‖r uEmu‖ = ‖r uBox‖ + 2η` and `χ²_box(û_emu) − χ²_box(û_box) = 4η‖r uBox‖ + 4η²`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem two_eta_sharp {a η : ℝ} (ha : 0 ≤ a) (hη : 0 ≤ η) :
    ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
      uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ η) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
      ‖r uBox‖ = a ∧
      ‖r uEmu‖ = ‖r uBox‖ + 2 * η ∧
      p1Excess r uEmu uBox = 4 * η * ‖r uBox‖ + 4 * η ^ 2 := by
  refine ⟨sharpBox a η, sharpEmu a η, 1, 0, ⟨zero_le_one, le_rfl⟩, ⟨le_rfl, zero_le_one⟩,
    sharp_accuracy hη, fun u _ => sharp_emu_min a η u, sharp_box_min ha hη,
    sharp_norm_box η ha, ?_, ?_⟩
  · rw [sharp_norm_emu ha hη, sharp_norm_box η ha]
  · rw [sharp_p1Excess, sharp_norm_box η ha]

-- An instance: `a = 1`, `η = 1/8`.
example : ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
    uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ 1 / 8) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
    ‖r uBox‖ = 1 ∧
    ‖r uEmu‖ = ‖r uBox‖ + 2 * (1 / 8) ∧
    p1Excess r uEmu uBox = 4 * (1 / 8) * ‖r uBox‖ + 4 * (1 / 8) ^ 2 :=
  two_eta_sharp (by norm_num) (by norm_num)

/-- **T3-X2 (the condition of T3 (d) is sharp).**
Let `a ≥ 0` (the value of `√χ²_min`), `η ≥ 0` and a threshold `p` with `p < 4ηa + 4η²`, i.e.
the condition of T3 (d) fails. Then there are box and emulator residuals on `ℝ` and two points
of `S = [0, 1]` satisfying every hypothesis of T3 in its strongest form (output error at most
`η` on `S`, `uEmu` a minimiser of the emulator's misfit on `S`, `uBox` a minimiser of the box's
misfit on `S`, `√χ²_box(û_box) = a`) for which the P1 excess is above `p`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_condition_sharp {a η p : ℝ} (ha : 0 ≤ a) (hη : 0 ≤ η)
    (hfail : p < 4 * η * a + 4 * η ^ 2) :
    ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
      uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ η) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
      Real.sqrt (chiSq r uBox) = a ∧
      p < p1Excess r uEmu uBox := by
  refine ⟨sharpBox a η, sharpEmu a η, 1, 0, ⟨zero_le_one, le_rfl⟩, ⟨le_rfl, zero_le_one⟩,
    sharp_accuracy hη, fun u _ => sharp_emu_min a η u, sharp_box_min ha hη, ?_, ?_⟩
  · rw [sqrt_chiSq, sharp_norm_box η ha]
  · rw [sharp_p1Excess]
    exact hfail

-- An instance: exact fit (`a = 0`) and `η = 1/2 > 1/4`; the excess can exceed `1/4`.
example : ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
    uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ 1 / 2) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
    Real.sqrt (chiSq r uBox) = 0 ∧
    1 / 4 < p1Excess r uEmu uBox :=
  p1_condition_sharp (a := 0) (η := 1 / 2) (p := 1 / 4) le_rfl (by norm_num) (by norm_num)

/-- **T3-X2 (worst-case characterisation).**
Fix a box misfit level `a ≥ 0`, an accuracy `η ≥ 0` and a threshold `p`. The P1 excess is at
most `p` for EVERY one-parameter, one-output box/emulator pair that satisfies the hypotheses of
T3 (a) with `‖r uBox‖ = a` if and only if `4ηa + 4η² ≤ p`. So the condition of T3 (d) is not
merely sufficient: it is exactly what output accuracy `η` can guarantee.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_certified_iff {a η p : ℝ} (ha : 0 ≤ a) (hη : 0 ≤ η) :
    (∀ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
        ‖re uEmu - r uEmu‖ ≤ η → ‖re uBox - r uBox‖ ≤ η → ‖re uEmu‖ ≤ ‖re uBox‖ →
        ‖r uBox‖ = a → p1Excess r uEmu uBox ≤ p)
      ↔ 4 * η * a + 4 * η ^ 2 ≤ p := by
  constructor
  · intro h
    have h' := h (sharpBox a η) (sharpEmu a η) 1 0
      (sharp_accuracy hη 1 ⟨zero_le_one, le_rfl⟩) (sharp_accuracy hη 0 ⟨le_rfl, zero_le_one⟩)
      (le_refl _) (sharp_norm_box η ha)
    rwa [sharp_p1Excess] at h'
  · intro h r re uEmu uBox haccEmu haccBox hopt hfit
    have h' := p1Excess_le haccEmu haccBox hopt
    rw [hfit] at h'
    exact h'.trans h

-- Exact fit, `η = 1/4`: P1 is guaranteed (`4·(1/4)·0 + 4·(1/4)² = 1/4`).
example : ∀ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
    ‖re uEmu - r uEmu‖ ≤ 1 / 4 → ‖re uBox - r uBox‖ ≤ 1 / 4 → ‖re uEmu‖ ≤ ‖re uBox‖ →
    ‖r uBox‖ = 0 → p1Excess r uEmu uBox ≤ 1 / 4 :=
  (p1_certified_iff le_rfl (by norm_num)).mpr (by norm_num)

-- Exact fit, `η = 1/2`: P1 is not guaranteed (`4·(1/2)² = 1 > 1/4`).
example : ¬ ∀ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
    ‖re uEmu - r uEmu‖ ≤ 1 / 2 → ‖re uBox - r uBox‖ ≤ 1 / 2 → ‖re uEmu‖ ≤ ‖re uBox‖ →
    ‖r uBox‖ = 0 → p1Excess r uEmu uBox ≤ 1 / 4 := fun h =>
  absurd ((p1_certified_iff le_rfl (by norm_num)).mp h) (by norm_num)

end Sharp

/-! ## T3-X2, continued: sharpness with a unique emulator minimiser

In `two_eta_sharp` the emulator is flat, so its minimiser on `S` is not unique. The next example
shows that uniqueness does not help: with box residual `a + (2η − ε)u` and emulator residual
`a + η − εu` the emulator has the unique minimiser `û_emu = 1` on `S = [0, 1]` and the box
misfit norm there is `‖r û_box‖ + 2η − ε`, for any `0 < ε ≤ η`. -/

section SharpStrict

/-- The box residual of the strict sharpness example: `r(u) = a + (2η − ε)u`. -/
def strictBox (a η ε : ℝ) : ℝ → ℝ := fun u => a + (2 * η - ε) * u

/-- The emulator residual of the strict sharpness example: `re(u) = a + η − εu`. -/
def strictEmu (a η ε : ℝ) : ℝ → ℝ := fun u => a + η - ε * u

/-- The output error of the strict example is `|η(1 − 2u)| ≤ η` on `[0, 1]`. -/
theorem strict_accuracy {a η ε : ℝ} (hη : 0 ≤ η) :
    ∀ u ∈ Set.Icc (0 : ℝ) 1, ‖strictEmu a η ε u - strictBox a η ε u‖ ≤ η := by
  intro u hu
  have h0 := mul_nonneg hη hu.1
  have h1 := mul_nonneg hη (sub_nonneg.mpr hu.2)
  simp only [strictEmu, strictBox, Real.norm_eq_abs]
  rw [abs_le]
  constructor <;> linarith

/-- The emulator of the strict example has the unique minimiser `u = 1` on `[0, 1]`. -/
theorem strict_emu_min {a η ε : ℝ} (ha : 0 ≤ a) (hε : 0 < ε) (hεη : ε ≤ η) :
    ∀ u ∈ Set.Icc (0 : ℝ) 1, u ≠ 1 → chiSq (strictEmu a η ε) 1 < chiSq (strictEmu a η ε) u := by
  intro u hu hne
  have hlt : u < 1 := lt_of_le_of_ne hu.2 hne
  have h1 : ε * u < ε := mul_lt_of_lt_one_right hε hlt
  rw [chiSq_lt_chiSq_iff]
  simp only [strictEmu, Real.norm_eq_abs, mul_one]
  rw [abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]
  linarith

/-- The box of the strict example is minimised on `[0, 1]` at `u = 0`. -/
theorem strict_box_min {a η ε : ℝ} (ha : 0 ≤ a) (hεη : ε ≤ η) (hη : 0 ≤ η) :
    ∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq (strictBox a η ε) 0 ≤ chiSq (strictBox a η ε) u := by
  intro u hu
  have h : 0 ≤ (2 * η - ε) * u := mul_nonneg (by linarith) hu.1
  rw [chiSq_le_chiSq_iff]
  simp only [strictBox, Real.norm_eq_abs, mul_zero, add_zero]
  rw [abs_of_nonneg ha, abs_of_nonneg (by linarith)]
  linarith

/-- **T3-X2 (the constant `2η` is approached with a unique emulator minimiser).**
For every `a ≥ 0` and `0 < ε ≤ η` there are box and emulator residuals on `ℝ` and two points of
`S = [0, 1]` with: output error at most `η` on `S`; `uEmu` the UNIQUE minimiser of the
emulator's misfit on `S`; `uBox` a minimiser of the box's misfit on `S` with `‖r uBox‖ = a`;
and `‖r uEmu‖ = ‖r uBox‖ + 2η − ε`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem two_eta_sharp_strict {a η ε : ℝ} (ha : 0 ≤ a) (hε : 0 < ε) (hεη : ε ≤ η) :
    ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
      uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ η) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, u ≠ uEmu → chiSq re uEmu < chiSq re u) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
      ‖r uBox‖ = a ∧
      ‖r uEmu‖ = ‖r uBox‖ + 2 * η - ε := by
  have hη : 0 ≤ η := le_trans hε.le hεη
  have hbox : ‖strictBox a η ε 0‖ = a := by
    simp only [strictBox, Real.norm_eq_abs, mul_zero, add_zero]
    exact abs_of_nonneg ha
  have hemu : ‖strictBox a η ε 1‖ = a + 2 * η - ε := by
    simp only [strictBox, Real.norm_eq_abs, mul_one]
    rw [abs_of_nonneg (by linarith)]
    ring
  refine ⟨strictBox a η ε, strictEmu a η ε, 1, 0, ⟨zero_le_one, le_rfl⟩, ⟨le_rfl, zero_le_one⟩,
    strict_accuracy hη, strict_emu_min ha hε hεη, strict_box_min ha hεη hη, hbox, ?_⟩
  rw [hemu, hbox]

-- An instance: `a = 1`, `η = 1/8`, `ε = 1/100`.
example : ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
    uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ 1 / 8) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, u ≠ uEmu → chiSq re uEmu < chiSq re u) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
    ‖r uBox‖ = 1 ∧
    ‖r uEmu‖ = ‖r uBox‖ + 2 * (1 / 8) - 1 / 100 :=
  two_eta_sharp_strict (by norm_num) (by norm_num) (by norm_num)

/-- **T3-X2 (no constant below `2` works).**
For every `c < 2`, every `a ≥ 0` and every `η > 0` there are box and emulator residuals on `ℝ`
and two points of `S = [0, 1]` with: output error at most `η` on `S`; `uEmu` the unique
minimiser of the emulator's misfit on `S`; `uBox` a minimiser of the box's misfit on `S` with
`‖r uBox‖ = a`; and `‖r uEmu‖ > ‖r uBox‖ + cη`. So `2η` in T3 (a) cannot be replaced by `cη`
for any `c < 2`, even if the emulator's optimum is unique.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem two_eta_constant_optimal {c a η : ℝ} (hc : c < 2) (ha : 0 ≤ a) (hη : 0 < η) :
    ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
      uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ η) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, u ≠ uEmu → chiSq re uEmu < chiSq re u) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
      ‖r uBox‖ = a ∧
      ‖r uBox‖ + c * η < ‖r uEmu‖ := by
  have hpos : 0 < (2 - c) * η := mul_pos (sub_pos.mpr hc) hη
  have hhalf : 0 < (2 - c) * η / 2 := by linarith
  obtain ⟨r, re, uEmu, uBox, h1, h2, h3, h4, h5, h6, h7⟩ :=
    two_eta_sharp_strict (ε := min η ((2 - c) * η / 2)) ha (lt_min hη hhalf) (min_le_left _ _)
  have hε : min η ((2 - c) * η / 2) ≤ (2 - c) * η / 2 := min_le_right _ _
  refine ⟨r, re, uEmu, uBox, h1, h2, h3, h4, h5, h6, ?_⟩
  rw [h7]
  linarith

-- An instance: `c = 19/10`, `a = 0`, `η = 1`.
example : ∃ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
    uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, ‖re u - r u‖ ≤ 1) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, u ≠ uEmu → chiSq re uEmu < chiSq re u) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
    ‖r uBox‖ = 0 ∧
    ‖r uBox‖ + 19 / 10 * 1 < ‖r uEmu‖ :=
  two_eta_constant_optimal (by norm_num) le_rfl (by norm_num)

end SharpStrict

/-! ## T3-X1, continued: the factor `√m` is sharp

The one-dimensional example is copied onto all `m` outputs: every coordinate of the box
residual is `a/√m + 2zu`, every coordinate of the emulator residual is `a/√m + z`. The RMS
output error is `|z(1 − 2u)| ≤ z` on `S = [0, 1]`, while the Euclidean norms are those of the
one-dimensional example with `η = z√m`. -/

section SharpRMS

/-- Box residual of the `m`-output sharpness example: every coordinate is `a/√m + 2zu`.
For `m = 0` the quotient `a/√m` is a junk value; every statement about this example assumes
`0 < m`. -/
def sharpBoxVec (m : ℕ) (a z : ℝ) : ℝ → EuclideanSpace ℝ (Fin m) :=
  fun u => WithLp.toLp 2 (fun _ => a / Real.sqrt m + 2 * z * u)

/-- Emulator residual of the `m`-output sharpness example: every coordinate is `a/√m + z`
(used only for `0 < m`). -/
def sharpEmuVec (m : ℕ) (a z : ℝ) : ℝ → EuclideanSpace ℝ (Fin m) :=
  fun _ => WithLp.toLp 2 (fun _ => a / Real.sqrt m + z)

/-- The RMS output error of the `m`-output example is at most `z` on `[0, 1]`. -/
theorem sharpVec_rms {m : ℕ} (hm : 0 < m) {a z : ℝ} (hz : 0 ≤ z) :
    ∀ u ∈ Set.Icc (0 : ℝ) 1, rms (sharpEmuVec m a z u - sharpBoxVec m a z u) ≤ z := by
  intro u hu
  have h0 := mul_nonneg hz hu.1
  have h1 := mul_nonneg hz (sub_nonneg.mpr hu.2)
  simp only [sharpEmuVec, sharpBoxVec]
  rw [toLp_const_sub_const, rms_const hm, abs_le]
  constructor <;> linarith

/-- The box misfit norm of the `m`-output example at `u ≥ 0` is `a + 2(z√m)u`. -/
theorem sharpVec_norm {m : ℕ} (hm : 0 < m) {a z u : ℝ} (ha : 0 ≤ a) (hz : 0 ≤ z)
    (hu : 0 ≤ u) : ‖sharpBoxVec m a z u‖ = a + 2 * (z * Real.sqrt m) * u := by
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  have hs : 0 < Real.sqrt m := Real.sqrt_pos.mpr hm'
  have hc : 0 ≤ a / Real.sqrt m + 2 * z * u := by positivity
  simp only [sharpBoxVec]
  rw [norm_toLp_const hm, abs_of_nonneg hc, mul_add, mul_div_cancel₀ _ hs.ne']
  ring

/-- **T3-X1 (the factor `√m` is sharp).**
For every number of outputs `m > 0`, every box misfit level `a ≥ 0` and every RMS level `z ≥ 0`
there are a box residual and an emulator residual `ℝ → ℝ^m` and two points of `S = [0, 1]` such
that: the RMS over the `m` outputs of the output error is at most `z` at every point of `S`;
`uEmu` minimises the emulator's misfit on `S`; `uBox` minimises the box's misfit on `S` with
`‖r uBox‖ = a`; and the conclusions of T3 hold with equality for `η = z√m`:
`‖r uEmu‖ = ‖r uBox‖ + 2z√m` and the P1 excess equals `4(z√m)‖r uBox‖ + 4(z√m)²`.
So an RMS output error `z` certifies P1 only through `z√m`.

This sharpness statement concerns the hypothesis of T3, which backs the pre-registration
sentence "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is evaluated in the
box." -/
theorem rms_sharp {m : ℕ} (hm : 0 < m) {a z : ℝ} (ha : 0 ≤ a) (hz : 0 ≤ z) :
    ∃ (r re : ℝ → EuclideanSpace ℝ (Fin m)) (uEmu uBox : ℝ),
      uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, rms (re u - r u) ≤ z) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
      ‖r uBox‖ = a ∧
      ‖r uEmu‖ = ‖r uBox‖ + 2 * (z * Real.sqrt m) ∧
      p1Excess r uEmu uBox
        = 4 * (z * Real.sqrt m) * ‖r uBox‖ + 4 * (z * Real.sqrt m) ^ 2 := by
  have hs : 0 ≤ z * Real.sqrt m := mul_nonneg hz (Real.sqrt_nonneg _)
  have hbox : ‖sharpBoxVec m a z 0‖ = a := by
    rw [sharpVec_norm hm ha hz le_rfl]
    ring
  have hemu : ‖sharpBoxVec m a z 1‖ = a + 2 * (z * Real.sqrt m) := by
    rw [sharpVec_norm hm ha hz zero_le_one]
    ring
  refine ⟨sharpBoxVec m a z, sharpEmuVec m a z, 1, 0, ⟨zero_le_one, le_rfl⟩,
    ⟨le_rfl, zero_le_one⟩, sharpVec_rms hm hz, fun u _ => le_refl _, ?_, hbox, ?_, ?_⟩
  · intro u hu
    rw [chiSq_le_chiSq_iff, hbox, sharpVec_norm hm ha hz hu.1]
    linarith [mul_nonneg hs hu.1]
  · rw [hemu, hbox]
  · rw [p1Excess_eq, hemu, hbox]
    ring

/-- `√25 = 5`, with `25` the cast of a natural number of outputs. -/
theorem sqrt_twentyfive : Real.sqrt ((25 : ℕ) : ℝ) = 5 := by
  rw [show (((25 : ℕ) : ℝ)) = 5 ^ 2 by norm_num]
  exact Real.sqrt_sq (by norm_num)

-- An instance for the README caveat: `m = 25` outputs, exact fit (`a = 0`), RMS output error
-- at most `z = 1/10` everywhere on `S`. The P1 excess is `4·(z√m)² = 1`, four times the
-- threshold `1/4`.
example : ∃ (r re : ℝ → EuclideanSpace ℝ (Fin 25)) (uEmu uBox : ℝ),
    uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, rms (re u - r u) ≤ 1 / 10) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
    ‖r uBox‖ = 0 ∧ p1Excess r uEmu uBox = 1 := by
  obtain ⟨r, re, uEmu, uBox, h1, h2, h3, h4, h5, h6, -, h8⟩ :=
    rms_sharp (m := 25) (a := 0) (z := 1 / 10) (by norm_num) le_rfl (by norm_num)
  refine ⟨r, re, uEmu, uBox, h1, h2, h3, h4, h5, h6, ?_⟩
  rw [h8, h6, sqrt_twentyfive]
  norm_num

/-- **T3-X1 (the RMS condition is sharp).** Let `m > 0`, `a ≥ 0`, `z ≥ 0` and a threshold `p`
with `p < 4(z√m)a + 4(z√m)²`. Then there are residuals `ℝ → ℝ^m` and two points of `S = [0, 1]`
with RMS output error at most `z` on `S`, `uEmu` a minimiser of the emulator's misfit on `S`,
`uBox` a minimiser of the box's misfit on `S`, `√χ²_box(û_box) = a`, and P1 excess above `p`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_rms_condition_sharp {m : ℕ} (hm : 0 < m) {a z p : ℝ} (ha : 0 ≤ a) (hz : 0 ≤ z)
    (hfail : p < 4 * (z * Real.sqrt m) * a + 4 * (z * Real.sqrt m) ^ 2) :
    ∃ (r re : ℝ → EuclideanSpace ℝ (Fin m)) (uEmu uBox : ℝ),
      uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, rms (re u - r u) ≤ z) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
      (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
      Real.sqrt (chiSq r uBox) = a ∧
      p < p1Excess r uEmu uBox := by
  obtain ⟨r, re, uEmu, uBox, h1, h2, h3, h4, h5, h6, -, h8⟩ := rms_sharp hm ha hz
  refine ⟨r, re, uEmu, uBox, h1, h2, h3, h4, h5, ?_, ?_⟩
  · rw [sqrt_chiSq, h6]
  · rw [h8, h6]
    exact hfail

-- An instance: `m = 25` outputs, exact fit, RMS output error at most `1/10` on `S`, and P1
-- fails (`4·(1/10·5)² = 1 > 1/4`).
example : ∃ (r re : ℝ → EuclideanSpace ℝ (Fin 25)) (uEmu uBox : ℝ),
    uEmu ∈ Set.Icc (0 : ℝ) 1 ∧ uBox ∈ Set.Icc (0 : ℝ) 1 ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, rms (re u - r u) ≤ 1 / 10) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq re uEmu ≤ chiSq re u) ∧
    (∀ u ∈ Set.Icc (0 : ℝ) 1, chiSq r uBox ≤ chiSq r u) ∧
    Real.sqrt (chiSq r uBox) = 0 ∧
    1 / 4 < p1Excess r uEmu uBox :=
  p1_rms_condition_sharp (m := 25) (a := 0) (z := 1 / 10) (p := 1 / 4) (by norm_num) le_rfl
    (by norm_num) (by rw [sqrt_twentyfive]; norm_num)

end SharpRMS

/-! ## Extra (not part of the claim): the condition of T3 (d) solved for `η` -/

section Budget

/-- For `a ≥ 0` (the value of `√χ²_min`), `η ≥ 0` and a threshold `p ≥ 0`, the condition
`4ηa + 4η² ≤ p` of T3 (d) is equivalent to `η ≤ (√(a² + p) − a)/2`. (`p ≥ 0` keeps the square
root away from its junk value.) -/
theorem cond_iff_le_budget {a η p : ℝ} (ha : 0 ≤ a) (hη : 0 ≤ η) (hp : 0 ≤ p) :
    4 * η * a + 4 * η ^ 2 ≤ p ↔ η ≤ (Real.sqrt (a ^ 2 + p) - a) / 2 := by
  have h0 : 0 ≤ 2 * η + a := by linarith
  have h1 : 0 ≤ a ^ 2 + p := by positivity
  have key : 2 * η + a ≤ Real.sqrt (a ^ 2 + p) ↔ (2 * η + a) ^ 2 ≤ a ^ 2 + p :=
    Real.le_sqrt h0 h1
  constructor
  · intro h
    have h2 : 2 * η + a ≤ Real.sqrt (a ^ 2 + p) := key.mpr (by linarith)
    linarith
  · intro h
    have h2 : (2 * η + a) ^ 2 ≤ a ^ 2 + p := key.mp (by linarith)
    linarith

-- The numbers of model A: `a = 1`, `η = 1/20`, `p = 1/4`.
example : (1 / 20 : ℝ) ≤ (Real.sqrt (1 ^ 2 + 1 / 4) - 1) / 2 :=
  (cond_iff_le_budget (by norm_num) (by norm_num) (by norm_num)).mp (by norm_num)

/-- **T3 (d) with an explicit accuracy budget, any threshold `p ≥ 0` (an extra that is not part
of the claim).** Under the hypotheses of T3 (a), the P1 excess is at most `p` as soon as
`η ≤ (√(χ²_min + p) − √χ²_min)/2`, where `χ²_min = chiSq r uBox`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." and "Thresholds: ... P1 ≤ 0.25 (rows 0.12, 0.5); ...". -/
theorem p1Excess_le_of_le_budget {U W : Type*} [NormedAddCommGroup W] {r re : U → W}
    {uEmu uBox : U} {η p : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖) (hp : 0 ≤ p)
    (hη : η ≤ (Real.sqrt (chiSq r uBox + p) - Real.sqrt (chiSq r uBox)) / 2) :
    p1Excess r uEmu uBox ≤ p := by
  have hη0 : 0 ≤ η := (norm_nonneg _).trans haccEmu
  have ha : 0 ≤ Real.sqrt (chiSq r uBox) := Real.sqrt_nonneg _
  have hsq : Real.sqrt (chiSq r uBox) ^ 2 = chiSq r uBox := Real.sq_sqrt (chiSq_nonneg r uBox)
  refine p1Excess_le_of_cond haccEmu haccBox hopt ?_
  rw [cond_iff_le_budget ha hη0 hp, hsq]
  exact hη

-- Model A at the lenient row `p = 1/2`: budget `(√(3/2) − 1)/2 ≥ (6/5 − 1)/2 = 1/10 ≥ 1/20`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 2 := by
  refine p1Excess_le_of_le_budget (accA _ memA_emu) (accA _ mem_box) optA (by norm_num) ?_
  have h : (6 / 5 : ℝ) ≤ Real.sqrt (1 + 1 / 2) :=
    (Real.le_sqrt (by norm_num) (by norm_num)).mpr (by norm_num)
  rw [chiSqA_box, Real.sqrt_one]
  linarith

/-- **T3 (d) with an explicit accuracy budget, pre-registered threshold (an extra that is not
part of the claim).** Under the hypotheses of T3 (a), P1 passes as soon as
`η ≤ (√(χ²_min + 1/4) − √χ²_min)/2`, where `χ²_min = chiSq r uBox`. For `χ²_min = 0` the budget
is `1/4`, which is T3 (c).

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem p1_of_le_budget {U W : Type*} [NormedAddCommGroup W] {r re : U → W} {uEmu uBox : U}
    {η : ℝ}
    (haccEmu : ‖re uEmu - r uEmu‖ ≤ η) (haccBox : ‖re uBox - r uBox‖ ≤ η)
    (hopt : ‖re uEmu‖ ≤ ‖re uBox‖)
    (hη : η ≤ (Real.sqrt (chiSq r uBox + 1 / 4) - Real.sqrt (chiSq r uBox)) / 2) :
    p1Excess r uEmu uBox ≤ 1 / 4 :=
  p1Excess_le_of_le_budget haccEmu haccBox hopt (by norm_num) hη

-- Model A: `χ²_min = 1`, budget `(√(5/4) − 1)/2 ≥ (11/10 − 1)/2 = 1/20 = η`.
example : p1Excess boxA (1 / 50) 0 ≤ 1 / 4 := by
  refine p1_of_le_budget (accA _ memA_emu) (accA _ mem_box) optA ?_
  have h : (11 / 10 : ℝ) ≤ Real.sqrt (1 + 1 / 4) :=
    (Real.le_sqrt (by norm_num) (by norm_num)).mpr (by norm_num)
  rw [chiSqA_box, Real.sqrt_one]
  linarith

-- The budget at `χ²_min = 2` is `(√(9/4) − √2)/2 = (3/2 − √2)/2 ≈ 0.043`.
example : (Real.sqrt (2 + 1 / 4) - Real.sqrt 2) / 2 = (3 / 2 - Real.sqrt 2) / 2 := by
  rw [show (2 : ℝ) + 1 / 4 = (3 / 2) ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]

-- The budget at exact fit is `1/4`, the hypothesis of T3 (c).
example : (Real.sqrt (0 + 1 / 4) - Real.sqrt 0) / 2 = (1 / 4 : ℝ) := by
  rw [show (0 : ℝ) + 1 / 4 = (1 / 2) ^ 2 by norm_num, Real.sqrt_sq (by norm_num), Real.sqrt_zero]
  norm_num

/-- A consequence of the condition of T3 (d): for `a > 0`, `4ηa + 4η² ≤ p` forces
`η ≤ p/(4a)`. With `p = 1/4` and `a = √χ²_min` this reads `η ≤ 1/(16·√χ²_min)`: the worse the
box fits its data, the more output accuracy the condition asks for. -/
theorem eta_le_of_cond {a η p : ℝ} (ha : 0 < a) (h : 4 * η * a + 4 * η ^ 2 ≤ p) :
    η ≤ p / (4 * a) := by
  rw [le_div_iff₀ (by positivity)]
  linarith [sq_nonneg η]

-- The numbers of model A: `a = 1`, `η = 1/20`, `p = 1/4`, and indeed `1/20 ≤ 1/16`.
example : (1 / 20 : ℝ) ≤ 1 / 4 / (4 * 1) :=
  eta_le_of_cond one_pos (by norm_num)

/-- **T3-X2 (the accuracy that is needed shrinks like `1/√χ²_min`).**
Let `a > 0`, `η ≥ 0` and a threshold `p`. If output accuracy `η` guarantees a P1 excess of at
most `p` for EVERY one-parameter, one-output box/emulator pair that satisfies the hypotheses of
T3 (a) with `‖r uBox‖ = a`, then `η ≤ p/(4a)`. For the pre-registered `p = 1/4` this is
`η ≤ 1/(16·√χ²_min)`. This is a property of the problem and not of the proof of T3: the
hypothesis quantifies over all such pairs, so no argument that uses only the output accuracy
`η` and the value `‖r uBox‖ = a` can certify P1 for a larger `η`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. ... It is
evaluated in the box." -/
theorem eta_le_of_certified {a η p : ℝ} (ha : 0 < a) (hη : 0 ≤ η)
    (h : ∀ (r re : ℝ → ℝ) (uEmu uBox : ℝ),
      ‖re uEmu - r uEmu‖ ≤ η → ‖re uBox - r uBox‖ ≤ η → ‖re uEmu‖ ≤ ‖re uBox‖ →
      ‖r uBox‖ = a → p1Excess r uEmu uBox ≤ p) :
    η ≤ p / (4 * a) :=
  eta_le_of_cond ha ((p1_certified_iff ha.le hη).mp h)

-- Non-vacuous: at `a = 1`, `η = 1/20`, `p = 1/4` the guarantee holds (by T3), so the hypothesis
-- of `eta_le_of_certified` is satisfiable.
example : (1 / 20 : ℝ) ≤ 1 / 4 / (4 * 1) :=
  eta_le_of_certified one_pos (by norm_num)
    ((p1_certified_iff zero_le_one (by norm_num)).mpr (by norm_num))

end Budget

end EmuGates.P1
