/-
# EmuGates.FisherError — T2b: closed form for the reported Fisher error `E_F`

Pre-registration sentence formalised here:

> Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
> (F_emu + I/τ², F_box + I/τ²).

Setting. `J : V →L[ℝ] W` is the box Jacobian, `J + E` the emulator Jacobian, and the
Jacobian error satisfies `‖E‖ ≤ δ` (operator norm), as in the Jacobian-error certificate.
`F_box = JᵀJ`, `F_emu = (J+E)ᵀ(J+E)` enter through their quadratic forms `fisherForm J`,
`fisherForm (J + E)`. `E_F ≤ t` is `FisherErrLe τ qe qb t` of `EmuGates.Basic` (a bound on
`|½ ln|` of every generalised Rayleigh quotient of the regularised forms) and the two-sided
ratio bound is `RatioLe τ κ qe qb`.

What this file proves (general `τ > 0`; the pre-registered instances `τ = τPre = ln 1.5`,
`c = cPre = 0.64` are in section 6):

* `regularised_two_sided`, `ratioLe_of_opNorm_le` — **T2b**: with `x = δ·τ` and `κ ≥ 1` such
  that `x ≤ (κ − 1)/√κ`, for all `v`
  `‖(J+E)v‖² + ‖v‖²/τ² ≤ κ·(‖Jv‖² + ‖v‖²/τ²)`, and the mirror inequality.
* `fisherErrLe_arsinh` — **T2b, closed form**: `E_F ≤ arsinh(δ·τ/2)`.
* `le_div_sqrt_iff_arsinh_le_of_one_le` (and `le_div_sqrt_iff_arsinh_le` for all `κ > 0`),
  `ratioLe_forall_iff_fisherErrLe` — **T2b, "equivalently"**: the condition `x ≤ (κ − 1)/√κ` is
  the condition `arsinh(x/2) ≤ ½ ln κ`, and the family of ratio bounds is the same statement as
  the single bound `E_F ≤ arsinh(x/2)`.
* `sharp_one_dim`, `sharp_one_dim_explicit_of_pos`, `sharp`, `exists_fisherErrLe_iff`,
  `exists_ratioLe_iff`, `isLeast_uniform_bound`, `isLeast_uniform_bound_euclidean` —
  **T2b, sharpness**: for every `δ ≥ 0` there is a pair `(J, E)` with `‖E‖ = δ` whose Fisher
  error is exactly `arsinh(δ·τ/2)`; this holds between any two nontrivial real normed spaces,
  in particular in one dimension (`E = δ`, `J = δ/(κ − 1)`). So the closed form is exact.
* Remarks (section 5): how the reported `E_F` relates to the INVENTED / LOST rule, and the
  comparison of the Jacobian-error budget obtained through `E_F`, `δτ ≤ (1 − c)/√c`, with the
  budget `δτ ≤ √(1 − c)` of the direct certificate (`9/20` versus `3/5` at `c = 0.64`).
  These go beyond the T2b target and gate nothing.

What this file does not prove: that the maximum over generalised eigenvalues equals the
supremum over Rayleigh quotients (Courant–Fischer; `EmuGates.Basic` takes the Rayleigh form
as the definition), the direct certificate itself, and anything about an emulator on real
data.
-/
import EmuGates.Basic

namespace EmuGates.FisherError

/-! ## 1. The scalar core -/

/-- The quadratic inequality behind T2b. With `a = ‖J v‖`, `n = ‖v‖/τ`, `x = δ τ` the claim
`(a + x n)² + n² ≤ κ (a² + n²)` reads `(κ−1) a² − 2 x a n + (κ−1−x²) n² ≥ 0`; it holds as soon
as `κ ≥ 1` and `κ x² ≤ (κ−1)²`. No sign condition on `a`, `n`, `x` is needed. -/
theorem quad_le {a n x κ : ℝ} (hκ : 1 ≤ κ) (hxκ : κ * x ^ 2 ≤ (κ - 1) ^ 2) :
    (a + x * n) ^ 2 + n ^ 2 ≤ κ * (a ^ 2 + n ^ 2) := by
  rcases hκ.eq_or_lt with h | h
  · subst h
    have hx2 : x ^ 2 ≤ 0 := by linarith
    have hx : x = 0 := pow_eq_zero_iff (two_ne_zero) |>.mp (le_antisymm hx2 (sq_nonneg x))
    subst hx
    simp
  · have h1 : 0 < κ - 1 := sub_pos.mpr h
    have key : 0 ≤ (κ - 1) * (κ * (a ^ 2 + n ^ 2) - ((a + x * n) ^ 2 + n ^ 2)) := by
      have e : (κ - 1) * (κ * (a ^ 2 + n ^ 2) - ((a + x * n) ^ 2 + n ^ 2)) =
          ((κ - 1) * a - x * n) ^ 2 + ((κ - 1) ^ 2 - κ * x ^ 2) * n ^ 2 := by ring
      rw [e]
      have h2 : 0 ≤ ((κ - 1) ^ 2 - κ * x ^ 2) * n ^ 2 :=
        mul_nonneg (sub_nonneg.mpr hxκ) (sq_nonneg n)
      have h3 := sq_nonneg ((κ - 1) * a - x * n)
      linarith
    have := nonneg_of_mul_nonneg_right key h1
    linarith

/-- For `κ ≥ 1` the quadratic form of `quad_le` is positive semidefinite **exactly when**
`κ x² ≤ (κ−1)²`: the condition used in T2b cannot be weakened at the level of this
inequality. (The witnesses are `a = x`, `n = κ − 1`, and `a = x`, `n = 1` when `κ = 1`.) -/
theorem quad_le_iff {x κ : ℝ} (hκ : 1 ≤ κ) :
    (∀ a n : ℝ, (a + x * n) ^ 2 + n ^ 2 ≤ κ * (a ^ 2 + n ^ 2)) ↔ κ * x ^ 2 ≤ (κ - 1) ^ 2 := by
  refine ⟨fun h => ?_, fun h a n => quad_le hκ h⟩
  have h1 := h x (κ - 1)
  rcases hκ.eq_or_lt with hk | hk
  · subst hk
    have h2 := h x 1
    nlinarith [sq_nonneg x]
  · have hpos : 0 < κ - 1 := sub_pos.mpr hk
    have e : κ * (x ^ 2 + (κ - 1) ^ 2) - ((x + x * (κ - 1)) ^ 2 + (κ - 1) ^ 2) =
        (κ - 1) * ((κ - 1) ^ 2 - κ * x ^ 2) := by ring
    have h2 : 0 ≤ (κ - 1) * ((κ - 1) ^ 2 - κ * x ^ 2) := by rw [← e]; linarith
    have := nonneg_of_mul_nonneg_right h2 hpos
    linarith

/-- For `x ≥ 0` and `κ ≥ 1`, the condition `x ≤ (κ − 1)/√κ` of T2b is the polynomial
condition `κ x² ≤ (κ − 1)²`. -/
theorem le_div_sqrt_iff_sq {x κ : ℝ} (hx : 0 ≤ x) (hκ : 1 ≤ κ) :
    x ≤ (κ - 1) / Real.sqrt κ ↔ κ * x ^ 2 ≤ (κ - 1) ^ 2 := by
  have hκ0 : 0 ≤ κ := by linarith
  have hs : 0 < Real.sqrt κ := Real.sqrt_pos.mpr (by linarith)
  have hs2 : Real.sqrt κ ^ 2 = κ := Real.sq_sqrt hκ0
  rw [le_div_iff₀ hs]
  have h0 : 0 ≤ x * Real.sqrt κ := by positivity
  have h1 : 0 ≤ κ - 1 := by linarith
  have e : κ * x ^ 2 = (x * Real.sqrt κ) ^ 2 := by rw [mul_pow, hs2]; ring
  rw [e]
  exact (sq_le_sq₀ h0 h1).symm

/-- `sinh(½ ln κ) = (κ − 1)/(2√κ)` for `κ > 0`. -/
theorem sinh_half_log {κ : ℝ} (hκ : 0 < κ) :
    Real.sinh (1 / 2 * Real.log κ) = (κ - 1) / Real.sqrt κ / 2 := by
  have hs : 0 < Real.sqrt κ := Real.sqrt_pos.mpr hκ
  have h1 : 1 / 2 * Real.log κ = Real.log (Real.sqrt κ) := by
    rw [Real.log_sqrt hκ.le]; ring
  have h2 : Real.sqrt κ ^ 2 = κ := Real.sq_sqrt hκ.le
  rw [h1, Real.sinh_eq, Real.exp_neg, Real.exp_log hs, div_left_inj₀ (two_ne_zero),
    eq_div_iff hs.ne', sub_mul, inv_mul_cancel₀ hs.ne', ← sq, h2]

/-- **T2b (equivalence of the two conditions).** For `κ > 0` (in particular for the `κ ≥ 1`
of T2b) and every real `x`:
`x ≤ (κ − 1)/√κ` if and only if `arsinh(x/2) ≤ ½ ln κ`.
With `x = δ·τ` the left side is the hypothesis of the two-sided bound with factor `κ`; the
right side says that the closed-form value `arsinh(δτ/2)` is at most the Fisher-error level
`½ ln κ` that the factor `κ` stands for (`fisherErrLe_iff_ratioLe`: `E_F ≤ t` is the ratio
bound with `κ = exp(2t)`).

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."

Changed vs target: none in substance; the target states it for `1 ≤ κ` (that literal form is
`le_div_sqrt_iff_arsinh_le_of_one_le` below), here the weaker hypothesis `0 < κ` suffices. -/
theorem le_div_sqrt_iff_arsinh_le {x κ : ℝ} (hκ : 0 < κ) :
    x ≤ (κ - 1) / Real.sqrt κ ↔ Real.arsinh (x / 2) ≤ 1 / 2 * Real.log κ := by
  rw [← Real.arsinh_sinh (1 / 2 * Real.log κ), Real.arsinh_le_arsinh, sinh_half_log hκ]
  constructor <;> intro h <;> linarith

/-- **T2b (equivalence of the two conditions, with the hypothesis of the target).** For
`κ ≥ 1` and every real `x`: `x ≤ (κ − 1)/√κ` if and only if `arsinh(x/2) ≤ ½ ln κ`. This is
the case `κ ≥ 1` of `le_div_sqrt_iff_arsinh_le`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem le_div_sqrt_iff_arsinh_le_of_one_le {x κ : ℝ} (hκ : 1 ≤ κ) :
    x ≤ (κ - 1) / Real.sqrt κ ↔ Real.arsinh (x / 2) ≤ 1 / 2 * Real.log κ :=
  le_div_sqrt_iff_arsinh_le (lt_of_lt_of_le one_pos hκ)

/-- The closed-form value is where the condition of T2b holds with equality: for
`κ = exp(2·arsinh(x/2))` one has `(κ − 1)/√κ = x` (this is `2 sinh(arsinh(x/2)) = x`). -/
theorem sub_one_div_sqrt_exp_two_arsinh (x : ℝ) :
    (Real.exp (2 * Real.arsinh (x / 2)) - 1) / Real.sqrt (Real.exp (2 * Real.arsinh (x / 2))) =
      x := by
  have h := sinh_half_log (Real.exp_pos (2 * Real.arsinh (x / 2)))
  rw [Real.log_exp, show (1 : ℝ) / 2 * (2 * Real.arsinh (x / 2)) = Real.arsinh (x / 2) by ring,
    Real.sinh_arsinh] at h
  linarith

/-- `√4 = 2` (used by the examples). -/
theorem sqrt_four : Real.sqrt 4 = 2 := by
  rw [show (4 : ℝ) = 2 ^ 2 by norm_num]
  exact Real.sqrt_sq (by norm_num)

/-- Non-vacuity of the equivalence: `x = 3/2`, `κ = 4` satisfies both sides
(`(4 − 1)/√4 = 3/2`). -/
example : Real.arsinh ((3 / 2 : ℝ) / 2) ≤ 1 / 2 * Real.log 4 :=
  (le_div_sqrt_iff_arsinh_le_of_one_le (by norm_num)).mp (by rw [sqrt_four]; norm_num)

/-- ... and `x = 2`, `κ = 4` violates both sides, so neither side is trivially true. -/
example : ¬ Real.arsinh ((2 : ℝ) / 2) ≤ 1 / 2 * Real.log 4 := fun h => by
  have h' := (le_div_sqrt_iff_arsinh_le (x := (2 : ℝ)) (κ := 4) (by norm_num)).mpr h
  rw [sqrt_four] at h'
  norm_num at h'

/-! ## 2. T2b: the two-sided bound and the closed form -/

section Maps

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- One side of T2b in scalar form: if `0 ≤ b ≤ a + δ m` (think `b = ‖(J+E)v‖`, `a = ‖Jv‖`,
`m = ‖v‖`) then `b² + m²/τ² ≤ κ (a² + m²/τ²)`. -/
theorem regularised_le_of_le {τ δ κ a b m : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ) (hκ : 1 ≤ κ)
    (hx : δ * τ ≤ (κ - 1) / Real.sqrt κ) (hb : 0 ≤ b) (hab : b ≤ a + δ * m) :
    b ^ 2 + m ^ 2 / τ ^ 2 ≤ κ * (a ^ 2 + m ^ 2 / τ ^ 2) := by
  have hxκ : κ * (δ * τ) ^ 2 ≤ (κ - 1) ^ 2 := (le_div_sqrt_iff_sq (by positivity) hκ).mp hx
  have hq := quad_le (a := a) (n := m / τ) hκ hxκ
  have e1 : δ * τ * (m / τ) = δ * m := by field_simp
  have e2 : (m / τ) ^ 2 = m ^ 2 / τ ^ 2 := div_pow m τ 2
  rw [e1, e2] at hq
  have hb2 : b ^ 2 ≤ (a + δ * m) ^ 2 := pow_le_pow_left₀ hb hab 2
  linarith

/-- **T2b (two-sided bound, explicit form).** Let `J` be the box Jacobian and `J + E` the
emulator Jacobian with `‖E‖ ≤ δ` (operator norm), let `τ > 0`, and let `κ ≥ 1` satisfy
`δ·τ ≤ (κ − 1)/√κ`. Then for every direction `v`

  `‖(J+E)v‖² + ‖v‖²/τ² ≤ κ·(‖Jv‖² + ‖v‖²/τ²)`   and the mirror inequality
  `‖Jv‖² + ‖v‖²/τ² ≤ κ·(‖(J+E)v‖² + ‖v‖²/τ²)`.

That is: every generalised Rayleigh quotient of the pencil `(F_emu + I/τ², F_box + I/τ²)`
lies in `[1/κ, κ]`, with no assumption on `J`. `V`, `W` are arbitrary real normed spaces
(take `EuclideanSpace ℝ (Fin d)` for `ℝ^d`); the proof uses only the triangle inequality and
`‖E v‖ ≤ ‖E‖ ‖v‖`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem regularised_two_sided {τ δ κ : ℝ} (hτ : 0 < τ) {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ)
    (hκ : 1 ≤ κ) (hx : δ * τ ≤ (κ - 1) / Real.sqrt κ) (v : V) :
    ‖(J + E) v‖ ^ 2 + ‖v‖ ^ 2 / τ ^ 2 ≤ κ * (‖J v‖ ^ 2 + ‖v‖ ^ 2 / τ ^ 2) ∧
      ‖J v‖ ^ 2 + ‖v‖ ^ 2 / τ ^ 2 ≤ κ * (‖(J + E) v‖ ^ 2 + ‖v‖ ^ 2 / τ ^ 2) := by
  have hδ : 0 ≤ δ := (norm_nonneg E).trans hE
  have hEv : ‖E v‖ ≤ δ * ‖v‖ := E.le_of_opNorm_le hE v
  constructor
  · apply regularised_le_of_le hτ hδ hκ hx (norm_nonneg _)
    calc ‖(J + E) v‖ = ‖J v + E v‖ := by rw [add_apply]
      _ ≤ ‖J v‖ + ‖E v‖ := norm_add_le _ _
      _ ≤ ‖J v‖ + δ * ‖v‖ := by linarith
  · apply regularised_le_of_le hτ hδ hκ hx (norm_nonneg _)
    calc ‖J v‖ = ‖(J + E) v - E v‖ := by rw [add_apply, add_sub_cancel_right]
      _ ≤ ‖(J + E) v‖ + ‖E v‖ := norm_sub_le _ _
      _ ≤ ‖(J + E) v‖ + δ * ‖v‖ := by linarith

/-- **T2b (two-sided bound, ratio form).** The same statement in the vocabulary of
`EmuGates.Basic`: if `‖E‖ ≤ δ`, `τ > 0`, `κ ≥ 1` and `δ·τ ≤ (κ − 1)/√κ`, then
`F_emu + I/τ² ⪯ κ (F_box + I/τ²)` and `F_box + I/τ² ⪯ κ (F_emu + I/τ²)`, where
`F_box = JᵀJ` and `F_emu = (J+E)ᵀ(J+E)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem ratioLe_of_opNorm_le {τ δ κ : ℝ} (hτ : 0 < τ) {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ)
    (hκ : 1 ≤ κ) (hx : δ * τ ≤ (κ - 1) / Real.sqrt κ) :
    RatioLe τ κ (fisherForm (J + E)) (fisherForm J) :=
  fun v => regularised_two_sided hτ hE hκ hx v

/-- Non-vacuity of the two-sided bound: on `ℝ`, box Jacobian `1`, Jacobian error `1/2`,
`τ = 1`, `κ = 4` (`δτ = 1/2 ≤ (4 − 1)/√4 = 3/2`). -/
example : RatioLe (1 : ℝ) 4
    (fisherForm (ContinuousLinearMap.id ℝ ℝ + (1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
    (fisherForm (ContinuousLinearMap.id ℝ ℝ)) := by
  have hE : ‖(1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ‖ ≤ 1 / 2 := by
    rw [norm_smul, ContinuousLinearMap.norm_id, Real.norm_eq_abs, abs_of_pos (by norm_num),
      mul_one]
  exact ratioLe_of_opNorm_le one_pos hE (by norm_num) (by rw [sqrt_four]; norm_num)

/-- **T2b (closed form).** If the Jacobian error has `‖E‖ ≤ δ` and `τ > 0`, then
`E_F ≤ arsinh(δ·τ/2)`: for every nonzero direction `x`,

  `|½ ln ( xᵀ(F_emu + I/τ²)x / xᵀ(F_box + I/τ²)x )| ≤ arsinh(δ·τ/2)`,

with `F_box = JᵀJ`, `F_emu = (J+E)ᵀ(J+E)`. The bound does not depend on the box Jacobian
`J`. (With `t = arsinh(δτ/2)` and `κ = exp(2t)` one has `(κ − 1)/√κ = 2 sinh t = δτ`, see
`sub_one_div_sqrt_exp_two_arsinh`, so this is the two-sided bound at the smallest `κ` that
T2b allows.)

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem fisherErrLe_arsinh {τ δ : ℝ} (hτ : 0 < τ) {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ) :
    FisherErrLe τ (fisherForm (J + E)) (fisherForm J) (Real.arsinh (δ * τ / 2)) := by
  have hδ : 0 ≤ δ := (norm_nonneg E).trans hE
  have ht0 : 0 ≤ Real.arsinh (δ * τ / 2) := Real.arsinh_nonneg_iff.mpr (by positivity)
  rw [fisherErrLe_iff_ratioLe hτ (fisherForm_nonneg _) (fisherForm_nonneg _) (fisherForm_zero _)
    (fisherForm_zero _)]
  apply ratioLe_of_opNorm_le hτ hE (Real.one_le_exp (by linarith))
  rw [le_div_sqrt_iff_arsinh_le (Real.exp_pos _), Real.log_exp]
  linarith

/-- **T2b (closed form, for two Jacobians).** For any emulator Jacobian `Je` and box Jacobian
`Jb` and `τ > 0`: `E_F ≤ arsinh(‖Je − Jb‖·τ/2)`. This is `fisherErrLe_arsinh` with
`E = Je − Jb` and `δ = ‖E‖`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem fisherErrLe_arsinh_norm_sub {τ : ℝ} (hτ : 0 < τ) (Je Jb : V →L[ℝ] W) :
    FisherErrLe τ (fisherForm Je) (fisherForm Jb) (Real.arsinh (‖Je - Jb‖ * τ / 2)) := by
  have h := fisherErrLe_arsinh hτ (J := Jb) (E := Je - Jb) le_rfl
  rwa [add_sub_cancel] at h

/-- Non-vacuity of the closed form: it applies to every pair of Jacobians `ℝ^d → ℝ^m`
(Euclidean norms, so `‖E‖` is the largest singular value of `E`), with `δ = ‖E‖` and the
pre-registered `τ = ln 1.5`; every hypothesis is discharged. -/
example (d m : ℕ) (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m)) :
    FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) (Real.arsinh (‖E‖ * τPre / 2)) :=
  fisherErrLe_arsinh τPre_pos le_rfl

/-- Non-vacuity of the two-Jacobian form: any emulator and box Jacobians `ℝ^d → ℝ^m`, with the
pre-registered `τ = ln 1.5`. -/
example (d m : ℕ) (Je Jb : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m)) :
    FisherErrLe τPre (fisherForm Je) (fisherForm Jb) (Real.arsinh (‖Je - Jb‖ * τPre / 2)) :=
  fisherErrLe_arsinh_norm_sub τPre_pos Je Jb

/-- **T2b (closed form on a subspace).** The bound survives restriction to any subspace `S`
of parameter space, for instance the coordinates not at a bound: for the restricted Jacobians
`J|_S`, `(J+E)|_S` (whose Fisher matrices are the compressions of `F_box`, `F_emu` to `S`) and
the identity of `S`, still `E_F ≤ arsinh(δ·τ/2)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."; the structural comparison is "one eigenvalue
test on the free subspace". -/
theorem fisherErrLe_arsinh_restrict {τ δ : ℝ} (hτ : 0 < τ) {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ)
    (S : Submodule ℝ V) :
    FisherErrLe τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL))
      (Real.arsinh (δ * τ / 2)) := by
  have hE' : ‖E.comp S.subtypeL‖ ≤ δ :=
    calc ‖E.comp S.subtypeL‖ ≤ ‖E‖ * ‖S.subtypeL‖ := ContinuousLinearMap.opNorm_comp_le _ _
      _ ≤ ‖E‖ * 1 := mul_le_mul_of_nonneg_left S.norm_subtypeL_le (norm_nonneg E)
      _ ≤ δ := by rw [mul_one]; exact hE
  have h := fisherErrLe_arsinh hτ (J := J.comp S.subtypeL) hE'
  rwa [← ContinuousLinearMap.add_comp] at h

/-- The restricted regularised form is the restriction of the regularised form: for `s ∈ S`
it is `‖J s‖² + ‖s‖²/τ²`. -/
example (τ : ℝ) (J : V →L[ℝ] W) (S : Submodule ℝ V) (s : S) :
    regForm τ (fisherForm (J.comp S.subtypeL)) s = ‖J (s : V)‖ ^ 2 + ‖(s : V)‖ ^ 2 / τ ^ 2 :=
  rfl

/-- Non-vacuity of the subspace version: every pair of Jacobians `ℝ^d → ℝ^m` and every
subspace `S` of `ℝ^d`, with `δ = ‖E‖` and the pre-registered `τ = ln 1.5`. -/
example (d m : ℕ) (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m))
    (S : Submodule ℝ (EuclideanSpace ℝ (Fin d))) :
    FisherErrLe τPre (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL))
      (Real.arsinh (‖E‖ * τPre / 2)) :=
  fisherErrLe_arsinh_restrict τPre_pos le_rfl S

end Maps

/-! ## 3. "Equivalently": the family of ratio bounds is the single bound on `E_F` -/

section Forms

variable {V : Type*} [NormedAddCommGroup V]

/-- `E_F ≤ s` and `s ≤ t` give `E_F ≤ t`. -/
theorem fisherErrLe_mono {τ s t : ℝ} {qe qb : V → ℝ} (hst : s ≤ t)
    (h : FisherErrLe τ qe qb s) : FisherErrLe τ qe qb t :=
  fun x hx => (h x hx).trans hst

/-- **T2b ("equivalently", at the level of forms).** Let `qe`, `qb` be nonnegative forms
vanishing at `0` (for instance two Fisher forms), `τ > 0` and `x ≥ 0`. Then the family of
two-sided bounds of T2b,

  "for every `κ ≥ 1` with `x ≤ (κ − 1)/√κ`: `qe + I/τ² ⪯ κ (qb + I/τ²)` and
   `qb + I/τ² ⪯ κ (qe + I/τ²)`",

holds if and only if `E_F ≤ arsinh(x/2)`. So the two formulations of T2b (`x = δ·τ`) are the
same statement about the pair of forms, not merely two consequences of `‖E‖ ≤ δ`.
(`x ≥ 0` cannot be dropped: for `x < 0` and `qe = qb` on a nontrivial space the left side
holds and the right side fails. For `x = δ·τ` with `‖E‖ ≤ δ` it holds automatically.)

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem ratioLe_forall_iff_fisherErrLe {τ x : ℝ} (hτ : 0 < τ) (hx : 0 ≤ x) {qe qb : V → ℝ}
    (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0) :
    (∀ κ : ℝ, 1 ≤ κ → x ≤ (κ - 1) / Real.sqrt κ → RatioLe τ κ qe qb) ↔
      FisherErrLe τ qe qb (Real.arsinh (x / 2)) := by
  constructor
  · intro h
    rw [fisherErrLe_iff_ratioLe hτ hqe hqb hqe0 hqb0]
    have ht0 : 0 ≤ Real.arsinh (x / 2) := Real.arsinh_nonneg_iff.mpr (by positivity)
    apply h _ (Real.one_le_exp (by linarith))
    rw [le_div_sqrt_iff_arsinh_le (Real.exp_pos _), Real.log_exp]
    linarith
  · intro h κ hκ hxκ
    have hκ0 : 0 < κ := by linarith
    have ht : Real.arsinh (x / 2) ≤ 1 / 2 * Real.log κ :=
      (le_div_sqrt_iff_arsinh_le hκ0).mp hxκ
    have h' := fisherErrLe_mono ht h
    rw [fisherErrLe_iff_ratioLe hτ hqe hqb hqe0 hqb0] at h'
    have e : Real.exp (2 * (1 / 2 * Real.log κ)) = κ := by
      rw [show 2 * (1 / 2 * Real.log κ) = Real.log κ by ring]
      exact Real.exp_log hκ0
    rwa [e] at h'

/-- The hypothesis `x ≥ 0` of `ratioLe_forall_iff_fisherErrLe` cannot be dropped: for
`x = -1`, `τ = 1` and `qe = qb = 0` on `ℝ`, every two-sided bound with `κ ≥ 1` holds, but
`E_F ≤ arsinh(-1/2)` fails because the right-hand side is negative. -/
example :
    (∀ κ : ℝ, 1 ≤ κ → (-1 : ℝ) ≤ (κ - 1) / Real.sqrt κ →
        RatioLe 1 κ (fun _ : ℝ => (0 : ℝ)) (fun _ : ℝ => (0 : ℝ))) ∧
      ¬ FisherErrLe 1 (fun _ : ℝ => (0 : ℝ)) (fun _ : ℝ => (0 : ℝ))
        (Real.arsinh ((-1 : ℝ) / 2)) := by
  constructor
  · intro κ hκ _ v
    simp only [regForm]
    have hn : 0 ≤ ‖v‖ ^ 2 / (1 : ℝ) ^ 2 := by positivity
    constructor <;> nlinarith
  · intro h
    have h1 := h 1 one_ne_zero
    have hneg : Real.arsinh ((-1 : ℝ) / 2) < 0 := Real.arsinh_neg_iff.mpr (by norm_num)
    exact absurd ((abs_nonneg _).trans h1) (not_le.mpr hneg)

end Forms

section FormsMaps

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T2b ("equivalently", for Jacobians).** For any two Jacobians `Je`, `Jb`, `τ > 0` and
`δ ≥ 0`: "for every `κ ≥ 1` with `δ·τ ≤ (κ − 1)/√κ`, the two-sided bound with factor `κ`
holds" if and only if `E_F ≤ arsinh(δ·τ/2)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem ratioLe_forall_iff_fisherErrLe_fisherForm {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ)
    (Je Jb : V →L[ℝ] W) :
    (∀ κ : ℝ, 1 ≤ κ → δ * τ ≤ (κ - 1) / Real.sqrt κ →
        RatioLe τ κ (fisherForm Je) (fisherForm Jb)) ↔
      FisherErrLe τ (fisherForm Je) (fisherForm Jb) (Real.arsinh (δ * τ / 2)) :=
  ratioLe_forall_iff_fisherErrLe hτ (by positivity) (fisherForm_nonneg _) (fisherForm_nonneg _)
    (fisherForm_zero _) (fisherForm_zero _)

/-- Non-vacuity: for the concrete pair on `ℝ` (box Jacobian `1`, error `1/2`, `τ = 1`) both
sides of the equivalence hold. -/
example :
    (∀ κ : ℝ, 1 ≤ κ → (1 / 2 : ℝ) * 1 ≤ (κ - 1) / Real.sqrt κ →
        RatioLe 1 κ
          (fisherForm (ContinuousLinearMap.id ℝ ℝ + (1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
          (fisherForm (ContinuousLinearMap.id ℝ ℝ))) ∧
      FisherErrLe 1
        (fisherForm (ContinuousLinearMap.id ℝ ℝ + (1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm (ContinuousLinearMap.id ℝ ℝ)) (Real.arsinh ((1 / 2 : ℝ) * 1 / 2)) := by
  have hE : ‖(1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ‖ ≤ 1 / 2 := by
    rw [norm_smul, ContinuousLinearMap.norm_id, Real.norm_eq_abs, abs_of_pos (by norm_num),
      mul_one]
  have h := fisherErrLe_arsinh (J := ContinuousLinearMap.id ℝ ℝ) one_pos hE
  exact ⟨(ratioLe_forall_iff_fisherErrLe_fisherForm one_pos (by norm_num) _ _).mpr h, h⟩

end FormsMaps

/-! ## 4. Sharpness: the closed form is exact

The extremal pair is a multiple of a single norm-one map `P`:
box Jacobian `J = (e^{-t}/τ)·P` and Jacobian error `E = δ·P`, with `t = arsinh(δτ/2)`.
Then `J + E = (e^{t}/τ)·P`, and along a direction `v` on which `P` attains its norm
(`‖P v‖ = ‖v‖`) the generalised Rayleigh quotient is
`(e^{2t} + 1)/(e^{-2t} + 1) = e^{2t}`, so `½ ln` of it is exactly `t`.
In one dimension `P = id`, `v = 1`. The worst case is a direction along which the box's
conditional σ is `τ·e^{t}`, of the order of the range width: there the box information
`‖Jv‖² = e^{-2t}‖v‖²/τ²` is comparable to the regularisation `‖v‖²/τ²`. -/

section Sharp

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- `2 sinh(arsinh(x/2)) = x`, written with exponentials: `e^t − e^{-t} = x` for
`t = arsinh(x/2)`. -/
theorem exp_arsinh_sub_inv (x : ℝ) :
    Real.exp (Real.arsinh (x / 2)) - (Real.exp (Real.arsinh (x / 2)))⁻¹ = x := by
  have h := Real.sinh_arsinh (x / 2)
  rw [Real.sinh_eq, Real.exp_neg] at h
  linarith

/-- With `u = exp(arsinh(x/2))`: `u² = 1 + x u`. -/
theorem exp_arsinh_sq (x : ℝ) :
    Real.exp (Real.arsinh (x / 2)) ^ 2 = 1 + x * Real.exp (Real.arsinh (x / 2)) := by
  have h := exp_arsinh_sub_inv x
  have hu : 0 < Real.exp (Real.arsinh (x / 2)) := Real.exp_pos _
  field_simp at h
  linarith

/-- The extremal emulator Jacobian: `(e^{-t}/τ)·P + δ·P = (e^{t}/τ)·P` for
`t = arsinh(δτ/2)`. -/
theorem extremal_add {τ : ℝ} (hτ : τ ≠ 0) (δ : ℝ) (P : V →L[ℝ] W) :
    (Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P + δ • P =
      (Real.exp (Real.arsinh (δ * τ / 2)) / τ) • P := by
  rw [← add_smul]
  congr 1
  have h := exp_arsinh_sq (δ * τ)
  have hu : 0 < Real.exp (Real.arsinh (δ * τ / 2)) := Real.exp_pos _
  rw [Real.exp_neg]
  field_simp
  linarith

/-- The box Jacobian of the extremal pair in the form of the hand derivation: for `δ > 0`,
`τ > 0` and `κ = exp(2·arsinh(δτ/2))` one has `κ > 1` and `δ/(κ − 1) = e^{-t}/τ` with
`t = arsinh(δτ/2)`. (The right-hand side is used below because it also makes sense at
`δ = 0`.) -/
theorem extremal_box_eq {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 < δ) :
    1 < Real.exp (2 * Real.arsinh (δ * τ / 2)) ∧
      δ / (Real.exp (2 * Real.arsinh (δ * τ / 2)) - 1) =
        Real.exp (-Real.arsinh (δ * τ / 2)) / τ := by
  have hu : 0 < Real.exp (Real.arsinh (δ * τ / 2)) := Real.exp_pos _
  have ht : 0 < Real.arsinh (δ * τ / 2) := Real.arsinh_pos_iff.mpr (by positivity)
  have h2 : Real.exp (2 * Real.arsinh (δ * τ / 2)) = Real.exp (Real.arsinh (δ * τ / 2)) ^ 2 := by
    rw [two_mul, Real.exp_add, sq]
  have h := exp_arsinh_sq (δ * τ)
  have hκ : 1 < Real.exp (2 * Real.arsinh (δ * τ / 2)) := Real.one_lt_exp_iff.mpr (by linarith)
  refine ⟨hκ, ?_⟩
  have hne : Real.exp (2 * Real.arsinh (δ * τ / 2)) - 1 ≠ 0 := by linarith
  rw [Real.exp_neg, div_eq_div_iff hne hτ.ne', h2, h]
  field_simp
  ring

/-- **T2b (sharpness: the Rayleigh quotient of the extremal pair).** Let `τ > 0`, `δ` real,
`t = arsinh(δτ/2)`, and let `P` be a continuous linear map and `v` a vector with
`‖P v‖ = ‖v‖`. For the box Jacobian `J = (e^{-t}/τ)·P` and the Jacobian error `E = δ·P`,

  `‖(J+E)v‖² + ‖v‖²/τ² = e^{2t} · (‖Jv‖² + ‖v‖²/τ²)`:

the generalised Rayleigh quotient at `v` equals `κ = exp(2·arsinh(δτ/2))` exactly.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem regForm_extremal {τ : ℝ} (hτ : 0 < τ) (δ : ℝ) (P : V →L[ℝ] W) {v : V}
    (hv : ‖P v‖ = ‖v‖) :
    regForm τ (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P + δ • P)) v =
      Real.exp (2 * Real.arsinh (δ * τ / 2)) *
        regForm τ (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P)) v := by
  rw [extremal_add hτ.ne']
  have hu : 0 < Real.exp (Real.arsinh (δ * τ / 2)) := Real.exp_pos _
  have h2 : Real.exp (2 * Real.arsinh (δ * τ / 2)) = Real.exp (Real.arsinh (δ * τ / 2)) ^ 2 := by
    rw [two_mul, Real.exp_add, sq]
  simp only [regForm, fisherForm_apply, smul_apply, norm_smul, hv, Real.norm_eq_abs, mul_pow,
    sq_abs, h2, Real.exp_neg]
  field_simp
  ring

/-- **T2b (sharpness: the Fisher error of the extremal pair).** In the situation of
`regForm_extremal` with `v ≠ 0`: `½ ln` of the generalised Rayleigh quotient at `v` is exactly
`arsinh(δ·τ/2)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem half_log_ratio_extremal {τ : ℝ} (hτ : 0 < τ) (δ : ℝ) (P : V →L[ℝ] W) {v : V}
    (hv0 : v ≠ 0) (hv : ‖P v‖ = ‖v‖) :
    1 / 2 * Real.log
        (regForm τ (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P + δ • P)) v /
          regForm τ (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P)) v) =
      Real.arsinh (δ * τ / 2) := by
  have hb : 0 < regForm τ (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P)) v :=
    regForm_pos hτ (fisherForm_nonneg _) hv0
  rw [regForm_extremal hτ δ P hv, mul_div_assoc, div_self hb.ne', mul_one, Real.log_exp]
  ring

/-- Between two nontrivial real normed spaces there is a norm-one continuous linear map that
attains its norm on some nonzero vector (a rank-one map built from a norming functional). -/
theorem exists_norm_attaining [Nontrivial V] [Nontrivial W] :
    ∃ (P : V →L[ℝ] W) (v : V), ‖P‖ = 1 ∧ v ≠ 0 ∧ ‖P v‖ = ‖v‖ := by
  obtain ⟨v, hv⟩ := exists_ne (0 : V)
  obtain ⟨g, hg1, hgv⟩ := exists_dual_vector ℝ v (norm_ne_zero_iff.mpr hv)
  obtain ⟨w, hw⟩ := exists_norm_eq W zero_le_one
  refine ⟨g.smulRight w, v, ?_, hv, ?_⟩
  · rw [ContinuousLinearMap.norm_smulRight_apply, hg1, hw, mul_one]
  · rw [ContinuousLinearMap.smulRight_apply, norm_smul, hw, mul_one, hgv]
    simp

/-- **T2b (sharpness, explicit pair).** In the situation of `regForm_extremal` with `v ≠ 0`
(box Jacobian `J = (e^{-t₀}/τ)·P`, Jacobian error `E = δ·P`, `t₀ = arsinh(δτ/2)`,
`‖P v‖ = ‖v‖`), the bound `E_F ≤ t` fails for every `t < arsinh(δ·τ/2)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem not_fisherErrLe_extremal {τ : ℝ} (hτ : 0 < τ) (δ : ℝ) (P : V →L[ℝ] W) {v : V}
    (hv0 : v ≠ 0) (hv : ‖P v‖ = ‖v‖) {t : ℝ} (ht : t < Real.arsinh (δ * τ / 2)) :
    ¬ FisherErrLe τ (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P + δ • P))
      (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P)) t := by
  intro h
  have h1 := h v hv0
  rw [half_log_ratio_extremal hτ δ P hv0 hv] at h1
  exact absurd ((le_abs_self _).trans h1) (not_le.mpr ht)

/-- **T2b (sharpness).** Let `τ > 0` and `δ ≥ 0`, and let `V`, `W` be nontrivial real normed
spaces. There are a box Jacobian `J` and a Jacobian error `E` with `‖E‖ = δ` exactly, such
that `E_F ≤ t` fails for every `t < arsinh(δ·τ/2)`. So the bound of `fisherErrLe_arsinh`
cannot be improved, whatever the dimensions.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."

Changed vs target: none in substance; the target asks for `V = W = ℝ` and `δ > 0`
(`sharp_one_dim`); this covers every pair of nontrivial normed spaces and `δ = 0`. -/
theorem sharp [Nontrivial V] [Nontrivial W] {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ) :
    ∃ J E : V →L[ℝ] W, ‖E‖ = δ ∧ ∀ t : ℝ, t < Real.arsinh (δ * τ / 2) →
      ¬ FisherErrLe τ (fisherForm (J + E)) (fisherForm J) t := by
  obtain ⟨P, v, hP, hv0, hv⟩ := exists_norm_attaining (V := V) (W := W)
  refine ⟨(Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • P, δ • P, ?_,
    fun t ht => not_fisherErrLe_extremal hτ δ P hv0 hv ht⟩
  rw [norm_smul, hP, mul_one, Real.norm_eq_abs, abs_of_nonneg hδ]

/-- **T2b (sharpness in one dimension, explicit).** On `ℝ`, for `τ > 0` and `δ ≥ 0`, take the
Jacobian error `E = δ` and the box Jacobian `J = e^{-t₀}/τ` with `t₀ = arsinh(δτ/2)` (for
`δ > 0` this is `J = δ/(κ − 1)` with `κ = exp(2 t₀)`, see `extremal_box_eq` and
`sharp_one_dim_explicit_of_pos`). Then `‖E‖ = δ` and `E_F ≤ t` fails for every
`t < arsinh(δ·τ/2)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem sharp_one_dim_explicit {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ) :
    ‖δ • ContinuousLinearMap.id ℝ ℝ‖ = δ ∧
      ∀ t : ℝ, t < Real.arsinh (δ * τ / 2) →
        ¬ FisherErrLe τ
          (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • ContinuousLinearMap.id ℝ ℝ +
            δ • ContinuousLinearMap.id ℝ ℝ))
          (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • ContinuousLinearMap.id ℝ ℝ))
          t := by
  refine ⟨?_, fun t ht =>
    not_fisherErrLe_extremal hτ δ (ContinuousLinearMap.id ℝ ℝ) (v := 1) one_ne_zero rfl ht⟩
  rw [norm_smul, ContinuousLinearMap.norm_id, mul_one, Real.norm_eq_abs, abs_of_nonneg hδ]

/-- **T2b (sharpness in one dimension, the pair of the hand derivation).** On `ℝ`, for `τ > 0`
and `δ > 0`, put `κ = exp(2·arsinh(δτ/2))` (then `κ > 1`, see `extremal_box_eq`) and take the
Jacobian error `E = δ` and the box Jacobian `J = δ/(κ − 1)`. Then `‖E‖ = δ` and `E_F ≤ t` fails
for every `t < arsinh(δ·τ/2)`. (For `δ = 0` the quotient `δ/(κ − 1)` would be `0/0`; that case
is covered by `sharp_one_dim_explicit`.)

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem sharp_one_dim_explicit_of_pos {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 < δ) :
    ‖δ • ContinuousLinearMap.id ℝ ℝ‖ = δ ∧
      ∀ t : ℝ, t < Real.arsinh (δ * τ / 2) →
        ¬ FisherErrLe τ
          (fisherForm ((δ / (Real.exp (2 * Real.arsinh (δ * τ / 2)) - 1)) •
              ContinuousLinearMap.id ℝ ℝ + δ • ContinuousLinearMap.id ℝ ℝ))
          (fisherForm ((δ / (Real.exp (2 * Real.arsinh (δ * τ / 2)) - 1)) •
              ContinuousLinearMap.id ℝ ℝ))
          t := by
  rw [(extremal_box_eq hτ hδ).2]
  exact sharp_one_dim_explicit hτ hδ.le

/-- For the pair of the hand derivation (`E = δ`, `J = δ/(κ − 1)`, `κ = exp(2·arsinh(δτ/2))`,
`δ > 0`), the Rayleigh quotient at `v = 1` equals `κ`. -/
example {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 < δ) :
    regForm τ
        (fisherForm ((δ / (Real.exp (2 * Real.arsinh (δ * τ / 2)) - 1)) •
            ContinuousLinearMap.id ℝ ℝ + δ • ContinuousLinearMap.id ℝ ℝ)) 1 =
      Real.exp (2 * Real.arsinh (δ * τ / 2)) *
        regForm τ
          (fisherForm ((δ / (Real.exp (2 * Real.arsinh (δ * τ / 2)) - 1)) •
            ContinuousLinearMap.id ℝ ℝ)) 1 := by
  rw [(extremal_box_eq hτ hδ).2]
  exact regForm_extremal hτ δ _ rfl

/-- **T2b (sharpness in one dimension).** For `τ > 0` and `δ ≥ 0` there are
`J E : ℝ →L[ℝ] ℝ` with `‖E‖ = δ` such that `E_F ≤ t` fails for every `t < arsinh(δ·τ/2)`.
The pair is the one of `sharp_one_dim_explicit`; at `v = 1` its Rayleigh quotient equals
`κ = exp(2·arsinh(δτ/2))` (`regForm_extremal`).

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."

Changed vs target: none in substance; `δ = 0` is allowed in addition to `δ > 0`. -/
theorem sharp_one_dim {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ) :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = δ ∧ ∀ t : ℝ, t < Real.arsinh (δ * τ / 2) →
      ¬ FisherErrLe τ (fisherForm (J + E)) (fisherForm J) t :=
  ⟨_, _, (sharp_one_dim_explicit hτ hδ).1, (sharp_one_dim_explicit hτ hδ).2⟩

/-- In one dimension, at `v = 1`, the Rayleigh quotient of the extremal pair equals
`κ = exp(2·arsinh(δτ/2))`. -/
example {τ : ℝ} (hτ : 0 < τ) (δ : ℝ) :
    regForm τ
        (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • ContinuousLinearMap.id ℝ ℝ +
          δ • ContinuousLinearMap.id ℝ ℝ)) 1 =
      Real.exp (2 * Real.arsinh (δ * τ / 2)) *
        regForm τ
          (fisherForm ((Real.exp (-Real.arsinh (δ * τ / 2)) / τ) • ContinuousLinearMap.id ℝ ℝ))
          1 :=
  regForm_extremal hτ δ _ rfl

/-- Non-vacuity of sharpness at the pre-registered `τ = ln 1.5` with `δ = 1`. -/
example : ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = 1 ∧ ∀ t : ℝ, t < Real.arsinh (1 * τPre / 2) →
    ¬ FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) t :=
  sharp_one_dim τPre_pos zero_le_one

/-- Sharpness in one dimension with the hypotheses of the target (`0 < τ`, `0 < δ`). -/
example {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 < δ) :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = δ ∧ ∀ t : ℝ, t < Real.arsinh (δ * τ / 2) →
      ¬ FisherErrLe τ (fisherForm (J + E)) (fisherForm J) t :=
  sharp_one_dim hτ hδ.le

/-- Non-vacuity of `sharp` beyond one dimension: Jacobians `ℝ² → ℝ³` (Euclidean norms),
pre-registered `τ = ln 1.5`, `δ = 1`. -/
example : ∃ J E : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 3), ‖E‖ = 1 ∧
    ∀ t : ℝ, t < Real.arsinh (1 * τPre / 2) →
      ¬ FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) t :=
  sharp τPre_pos zero_le_one

/-- **T2b (exactness).** For `τ > 0`, `δ ≥ 0` and nontrivial `V`, `W` there is a pair
`(J, E)` with `‖E‖ = δ` for which `E_F ≤ t` holds **if and only if** `arsinh(δ·τ/2) ≤ t`:
the Fisher error of that pair is exactly `arsinh(δ·τ/2)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem exists_fisherErrLe_iff [Nontrivial V] [Nontrivial W] {τ δ : ℝ} (hτ : 0 < τ)
    (hδ : 0 ≤ δ) :
    ∃ J E : V →L[ℝ] W, ‖E‖ = δ ∧ ∀ t : ℝ,
      (FisherErrLe τ (fisherForm (J + E)) (fisherForm J) t ↔ Real.arsinh (δ * τ / 2) ≤ t) := by
  obtain ⟨J, E, hE, h⟩ := sharp (V := V) (W := W) hτ hδ
  refine ⟨J, E, hE, fun t => ⟨fun ht => ?_, fun ht => ?_⟩⟩
  · by_contra hlt
    exact h t (not_le.mp hlt) ht
  · exact fisherErrLe_mono ht (fisherErrLe_arsinh hτ hE.le)

/-- **T2b (the hypothesis `δ·τ ≤ (κ − 1)/√κ` is necessary).** For `τ > 0`, `δ ≥ 0` and
nontrivial `V`, `W` there is a pair `(J, E)` with `‖E‖ = δ` for which, for every `κ ≥ 1`, the
two-sided bound with factor `κ` holds **if and only if** `δ·τ ≤ (κ − 1)/√κ`. So the condition
of `ratioLe_of_opNorm_le` cannot be weakened.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem exists_ratioLe_iff [Nontrivial V] [Nontrivial W] {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ) :
    ∃ J E : V →L[ℝ] W, ‖E‖ = δ ∧ ∀ κ : ℝ, 1 ≤ κ →
      (RatioLe τ κ (fisherForm (J + E)) (fisherForm J) ↔ δ * τ ≤ (κ - 1) / Real.sqrt κ) := by
  obtain ⟨J, E, hE, h⟩ := exists_fisherErrLe_iff (V := V) (W := W) hτ hδ
  refine ⟨J, E, hE, fun κ hκ => ?_⟩
  have hκ0 : 0 < κ := by linarith
  have e : Real.exp (2 * (1 / 2 * Real.log κ)) = κ := by
    rw [show 2 * (1 / 2 * Real.log κ) = Real.log κ by ring]
    exact Real.exp_log hκ0
  rw [le_div_sqrt_iff_arsinh_le hκ0, ← h, fisherErrLe_iff_ratioLe hτ (fisherForm_nonneg _)
    (fisherForm_nonneg _) (fisherForm_zero _) (fisherForm_zero _), e]

/-- **T2b (the closed form is the least uniform bound).** For `τ > 0`, `δ ≥ 0` and nontrivial
`V`, `W`: among all `t` such that `E_F ≤ t` for **every** box Jacobian `J` and every Jacobian
error with `‖E‖ ≤ δ`, the number `arsinh(δ·τ/2)` is the least one.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem isLeast_uniform_bound [Nontrivial V] [Nontrivial W] {τ δ : ℝ} (hτ : 0 < τ)
    (hδ : 0 ≤ δ) :
    IsLeast {t : ℝ | ∀ J E : V →L[ℝ] W, ‖E‖ ≤ δ →
      FisherErrLe τ (fisherForm (J + E)) (fisherForm J) t} (Real.arsinh (δ * τ / 2)) := by
  constructor
  · intro J E hE
    exact fisherErrLe_arsinh hτ hE
  · intro t ht
    obtain ⟨J, E, hE, h⟩ := exists_fisherErrLe_iff (V := V) (W := W) hτ hδ
    exact (h t).mp (ht J E hE.le)

/-- **T2b (the closed form is exact for Jacobians `ℝ^d → ℝ^m`).** For all dimensions
`d, m ≥ 1`, Euclidean norms on `ℝ^d` and `ℝ^m` (so `‖E‖` is the largest singular value of the
Jacobian error), `τ > 0` and `δ ≥ 0`: `arsinh(δ·τ/2)` is the least `t` such that `E_F ≤ t` for
every box Jacobian `J` and every Jacobian error with `‖E‖ ≤ δ`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem isLeast_uniform_bound_euclidean (d m : ℕ) [NeZero d] [NeZero m] {τ δ : ℝ}
    (hτ : 0 < τ) (hδ : 0 ≤ δ) :
    IsLeast {t : ℝ | ∀ J E : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m),
      ‖E‖ ≤ δ → FisherErrLe τ (fisherForm (J + E)) (fisherForm J) t}
      (Real.arsinh (δ * τ / 2)) :=
  isLeast_uniform_bound hτ hδ

/-- Non-vacuity: Jacobians `ℝ² → ℝ³` (Euclidean norms), pre-registered `τ = ln 1.5`,
`δ = 1`. -/
example : IsLeast {t : ℝ | ∀ J E : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 3),
    ‖E‖ ≤ 1 → FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) t}
    (Real.arsinh (1 * τPre / 2)) :=
  isLeast_uniform_bound_euclidean 2 3 τPre_pos zero_le_one

/-- Non-vacuity of `exists_ratioLe_iff`: Jacobians `ℝ^d → ℝ^m` with `d, m ≥ 1`. -/
example (d m : ℕ) [NeZero d] [NeZero m] {τ δ : ℝ} (hτ : 0 < τ) (hδ : 0 ≤ δ) :
    ∃ J E : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m), ‖E‖ = δ ∧
      ∀ κ : ℝ, 1 ≤ κ →
        (RatioLe τ κ (fisherForm (J + E)) (fisherForm J) ↔ δ * τ ≤ (κ - 1) / Real.sqrt κ) :=
  exists_ratioLe_iff hτ hδ

end Sharp

/-! ## 5. Remarks: `E_F` and the INVENTED / LOST rule

These remarks go beyond the T2b target; they record how the reported statistic relates to the
gated rule. `E_F` is reported and gates nothing; the gated structural rule is

> INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror
> image.

Below, "not flagged" means neither INVENTED nor LOST. For a structural factor `1/2 ≤ c ≤ 1`:

  `E_F ≤ ½ ln(1/c)  ⟹  not flagged  ⟹  E_F ≤ ½ ln 2`,

and neither threshold can be improved (`exists_invented_of_half_log_inv_lt`,
`exists_not_flagged_fisherErr_half_log_two`). Through `E_F`, a Jacobian-error budget
`δτ ≤ (1 − c)/√c` therefore certifies "not flagged"; it is never larger than the budget
`δτ ≤ √(1 − c)` of the direct certificate. -/

section Remarks

variable {V : Type*} [NormedAddCommGroup V]

/-- If the two-sided ratio bound holds with a factor `κ ≤ 1/c` and `κ ≤ 2`, then the pair is
neither INVENTED nor LOST at structural factor `c`. (`qe`, `qb` nonnegative forms. No
hypothesis on `τ` is needed: the proof only uses `‖v‖²/τ² ≥ 0`.) -/
theorem not_flagged_of_ratioLe {c τ κ : ℝ} (hc : 0 < c) {qe qb : V → ℝ}
    (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v) (hκc : κ * c ≤ 1) (hκ2 : κ ≤ 2)
    (h : RatioLe τ κ qe qb) : ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb := by
  have key : ∀ p q : V → ℝ, (∀ v, 0 ≤ q v) → (∀ v, regForm τ p v ≤ κ * regForm τ q v) →
      ∀ v, p v ≤ q v / c + ‖v‖ ^ 2 / τ ^ 2 := by
    intro p q hq hpq v
    have h1 := hpq v
    simp only [regForm] at h1
    have hn : 0 ≤ ‖v‖ ^ 2 / τ ^ 2 := by positivity
    have h2 : κ * q v ≤ q v / c := by
      rw [le_div_iff₀ hc]
      calc κ * q v * c = κ * c * q v := by ring
        _ ≤ 1 * q v := mul_le_mul_of_nonneg_right hκc (hq v)
        _ = q v := one_mul _
    have h3 : 0 ≤ (2 - κ) * (‖v‖ ^ 2 / τ ^ 2) := mul_nonneg (sub_nonneg.mpr hκ2) hn
    linarith
  exact ⟨not_invented_iff.mpr (key qe qb hqb fun v => (h v).1),
    not_lost_iff.mpr (key qb qe hqe fun v => (h v).2)⟩

/-- Conversely, a pair that is neither INVENTED nor LOST at structural factor `c` satisfies
the two-sided ratio bound with any factor `κ ≥ 1/c`, `κ ≥ 2`. (Again no hypothesis on `τ` is
needed.) -/
theorem ratioLe_of_not_flagged {c τ κ : ℝ} (hc : 0 < c) {qe qb : V → ℝ}
    (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v) (hκc : 1 ≤ κ * c) (hκ2 : 2 ≤ κ)
    (hI : ¬ Invented c τ qe qb) (hL : ¬ Lost c τ qe qb) : RatioLe τ κ qe qb := by
  have key : ∀ p q : V → ℝ, (∀ v, 0 ≤ q v) → (∀ v, p v ≤ q v / c + ‖v‖ ^ 2 / τ ^ 2) →
      ∀ v, regForm τ p v ≤ κ * regForm τ q v := by
    intro p q hq hpq v
    have h1 := hpq v
    simp only [regForm]
    have hn : 0 ≤ ‖v‖ ^ 2 / τ ^ 2 := by positivity
    have h2 : q v / c ≤ κ * q v := by
      rw [div_le_iff₀ hc]
      calc q v = 1 * q v := (one_mul _).symm
        _ ≤ κ * c * q v := mul_le_mul_of_nonneg_right hκc (hq v)
        _ = κ * q v * c := by ring
    have h3 : 0 ≤ (κ - 2) * (‖v‖ ^ 2 / τ ^ 2) := mul_nonneg (sub_nonneg.mpr hκ2) hn
    linarith
  exact fun v => ⟨key qe qb hqb (not_invented_iff.mp hI) v, key qb qe hqe (not_lost_iff.mp hL) v⟩

/-- **T2b (remark: a small reported `E_F` implies "not flagged").** Let `qe`, `qb` be
nonnegative forms vanishing at `0`, `τ > 0`, `c > 0`. If `E_F ≤ t` with `t ≤ ½ ln(1/c)` and
`t ≤ ½ ln 2`, then the pair is neither INVENTED nor LOST at structural factor `c`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if
F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem not_flagged_of_fisherErrLe {c τ t : ℝ} (hτ : 0 < τ) (hc : 0 < c) {qe qb : V → ℝ}
    (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0)
    (htc : t ≤ 1 / 2 * Real.log (1 / c)) (ht2 : t ≤ 1 / 2 * Real.log 2)
    (h : FisherErrLe τ qe qb t) : ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb := by
  have h1 : Real.exp (2 * t) ≤ 1 / c := by
    calc Real.exp (2 * t) ≤ Real.exp (Real.log (1 / c)) := Real.exp_le_exp.mpr (by linarith)
      _ = 1 / c := Real.exp_log (by positivity)
  have h2 : Real.exp (2 * t) ≤ 2 := by
    calc Real.exp (2 * t) ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr (by linarith)
      _ = 2 := Real.exp_log (by norm_num)
  refine not_flagged_of_ratioLe hc hqe hqb ?_ h2
    ((fisherErrLe_iff_ratioLe hτ hqe hqb hqe0 hqb0 t).mp h)
  rw [le_div_iff₀ hc] at h1
  exact h1

/-- **T2b (remark: `E_F ≤ ½ ln(1/c)` implies "not flagged", for `c ≥ 1/2`).** Let `qe`, `qb`
be nonnegative forms vanishing at `0`, `τ > 0` and `c ≥ 1/2`. If `E_F ≤ ½ ln(1/c)`, then the
pair is neither INVENTED nor LOST at structural factor `c`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if
F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem not_flagged_of_fisherErrLe_half_log_inv {c τ : ℝ} (hτ : 0 < τ) (hc : 1 / 2 ≤ c)
    {qe qb : V → ℝ} (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v) (hqe0 : qe 0 = 0)
    (hqb0 : qb 0 = 0) (h : FisherErrLe τ qe qb (1 / 2 * Real.log (1 / c))) :
    ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb := by
  have hc0 : 0 < c := by linarith
  refine not_flagged_of_fisherErrLe hτ hc0 hqe hqb hqe0 hqb0 le_rfl ?_ h
  have h1 : 1 / c ≤ 2 := by
    rw [div_le_iff₀ hc0]
    linarith
  have h2 : Real.log (1 / c) ≤ Real.log 2 := Real.log_le_log (by positivity) h1
  linarith

/-- **T2b (remark: "not flagged" bounds the reported `E_F`).** Let `qe`, `qb` be nonnegative
forms vanishing at `0`, `τ > 0` and `c ≥ 1/2`. If the pair is neither INVENTED nor LOST at
structural factor `c`, then `E_F ≤ ½ ln 2`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if
F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem fisherErrLe_of_not_flagged {c τ : ℝ} (hτ : 0 < τ) (hc : 1 / 2 ≤ c) {qe qb : V → ℝ}
    (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0)
    (hI : ¬ Invented c τ qe qb) (hL : ¬ Lost c τ qe qb) :
    FisherErrLe τ qe qb (1 / 2 * Real.log 2) := by
  rw [fisherErrLe_iff_ratioLe hτ hqe hqb hqe0 hqb0]
  have e : Real.exp (2 * (1 / 2 * Real.log 2)) = 2 := by
    rw [show 2 * (1 / 2 * Real.log 2) = Real.log 2 by ring]
    exact Real.exp_log (by norm_num)
  rw [e]
  exact ratioLe_of_not_flagged (by linarith) hqe hqb (by linarith) le_rfl hI hL

/-- Fisher form of a multiple of the identity on `ℝ`: `x ↦ s² x²`. -/
theorem fisherForm_smul_id (s x : ℝ) :
    fisherForm (s • ContinuousLinearMap.id ℝ ℝ) x = s ^ 2 * x ^ 2 := by
  simp only [fisherForm_apply, smul_apply, ContinuousLinearMap.id_apply, norm_smul,
    Real.norm_eq_abs, mul_pow, sq_abs]

/-- Regularised Fisher form of a multiple of the identity on `ℝ`: `x ↦ s² x² + x²/τ²`. -/
theorem regForm_smul_id (τ s x : ℝ) :
    regForm τ (fisherForm (s • ContinuousLinearMap.id ℝ ℝ)) x =
      s ^ 2 * x ^ 2 + x ^ 2 / τ ^ 2 := by
  simp only [regForm, fisherForm_smul_id, Real.norm_eq_abs, sq_abs]

/-- **T2b (remark: the threshold `½ ln(1/c)` cannot be raised).** Let `τ > 0`, `0 < c ≤ 1`
and `t > ½ ln(1/c)`. Then there are one-dimensional Jacobians `Je`, `Jb` with `E_F ≤ t` that
are INVENTED at structural factor `c`. So `E_F ≤ t` certifies "not flagged" only for
`t ≤ ½ ln(1/c)`. (The pair has a tightly constrained box direction, where the rule compares
the two Fisher informations with the factor `1/c` alone.)

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²." -/
theorem exists_invented_of_half_log_inv_lt {c τ t : ℝ} (hτ : 0 < τ) (hc : 0 < c)
    (hc1 : c ≤ 1) (ht : 1 / 2 * Real.log (1 / c) < t) :
    ∃ Je Jb : ℝ →L[ℝ] ℝ, FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ∧
      Invented c τ (fisherForm Je) (fisherForm Jb) := by
  have hN : 0 < 1 / τ ^ 2 := by positivity
  have hκc : 1 / c < Real.exp (2 * t) :=
    calc 1 / c = Real.exp (Real.log (1 / c)) := (Real.exp_log (by positivity)).symm
      _ < Real.exp (2 * t) := Real.exp_lt_exp.mpr (by linarith)
  have hε : 0 < Real.exp (2 * t) - 1 / c := sub_pos.mpr hκc
  have h1c : 1 ≤ 1 / c := by
    rw [le_div_iff₀ hc]
    linarith
  have h1κ : 1 ≤ Real.exp (2 * t) := h1c.trans hκc.le
  obtain ⟨B, hB0, hB⟩ : ∃ B : ℝ, 0 < B ∧ (Real.exp (2 * t) - 1 / c) * B = 3 * (1 / τ ^ 2) :=
    ⟨3 * (1 / τ ^ 2) / (Real.exp (2 * t) - 1 / c), by positivity, mul_div_cancel₀ _ hε.ne'⟩
  have hBc : B ≤ B / c := by
    rw [le_div_iff₀ hc]
    nlinarith
  have hA0 : 0 ≤ B / c + 2 * (1 / τ ^ 2) := by positivity
  refine ⟨Real.sqrt (B / c + 2 * (1 / τ ^ 2)) • ContinuousLinearMap.id ℝ ℝ,
    Real.sqrt B • ContinuousLinearMap.id ℝ ℝ, ?_, ⟨1, ?_⟩⟩
  · rw [fisherErrLe_iff_ratioLe hτ (fisherForm_nonneg _) (fisherForm_nonneg _)
      (fisherForm_zero _) (fisherForm_zero _)]
    intro x
    rw [regForm_smul_id, regForm_smul_id, Real.sq_sqrt hA0, Real.sq_sqrt hB0.le]
    have hx2 : 0 ≤ x ^ 2 := sq_nonneg x
    have e : x ^ 2 / τ ^ 2 = 1 / τ ^ 2 * x ^ 2 := by ring
    rw [e]
    have k1 : B / c + 2 * (1 / τ ^ 2) + 1 / τ ^ 2 ≤ Real.exp (2 * t) * (B + 1 / τ ^ 2) := by
      have h3 : Real.exp (2 * t) * (B + 1 / τ ^ 2) =
          B / c + (Real.exp (2 * t) - 1 / c) * B + Real.exp (2 * t) * (1 / τ ^ 2) := by ring
      have h4 : 1 / τ ^ 2 ≤ Real.exp (2 * t) * (1 / τ ^ 2) := by nlinarith
      rw [h3, hB]
      linarith
    have k2 : B + 1 / τ ^ 2 ≤ Real.exp (2 * t) * (B / c + 2 * (1 / τ ^ 2) + 1 / τ ^ 2) := by
      nlinarith
    constructor
    · nlinarith
    · nlinarith
  · rw [fisherForm_smul_id, fisherForm_smul_id, Real.sq_sqrt hA0, Real.sq_sqrt hB0.le]
    simp only [norm_one, one_pow, mul_one]
    linarith

/-- **T2b (remark: the bound `½ ln 2` is attained by a pair that is not flagged).** Let
`τ > 0` and `c > 0`. The one-dimensional pair `Jb = 0` (an exact null of the box) and
`Je = 1/τ` (emulator `σ_emu = σ_f = τ`, the largest emulator information the rule allows on
an exact null) is neither INVENTED nor LOST, and its Fisher error is exactly `½ ln 2`:
`E_F ≤ t` holds if and only if `½ ln 2 ≤ t`.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." -/
theorem exists_not_flagged_fisherErr_half_log_two {c τ : ℝ} (hτ : 0 < τ) (hc : 0 < c) :
    ∃ Je Jb : ℝ →L[ℝ] ℝ,
      ¬ Invented c τ (fisherForm Je) (fisherForm Jb) ∧
        ¬ Lost c τ (fisherForm Je) (fisherForm Jb) ∧
          ∀ t : ℝ, (FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ↔
            1 / 2 * Real.log 2 ≤ t) := by
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have h0 : ∀ x : ℝ, fisherForm (0 : ℝ →L[ℝ] ℝ) x = 0 := fun x => by simp [fisherForm]
  have hr : ∀ x : ℝ, x ≠ 0 →
      regForm τ (fisherForm ((1 / τ) • ContinuousLinearMap.id ℝ ℝ)) x /
        regForm τ (fisherForm (0 : ℝ →L[ℝ] ℝ)) x = 2 := by
    intro x hx
    have hx2 : 0 < x ^ 2 := by positivity
    rw [regForm_smul_id]
    simp only [regForm, h0, zero_add, Real.norm_eq_abs, sq_abs]
    field_simp
    ring
  refine ⟨(1 / τ) • ContinuousLinearMap.id ℝ ℝ, 0, ?_, ?_,
    fun t => ⟨fun h => ?_, fun h x hx => ?_⟩⟩
  · rw [not_invented_iff]
    intro x
    rw [fisherForm_smul_id, h0]
    simp only [Real.norm_eq_abs, sq_abs]
    have : (1 / τ) ^ 2 * x ^ 2 = x ^ 2 / τ ^ 2 := by ring
    rw [this]
    simp
  · rw [not_lost_iff]
    intro x
    rw [h0]
    have : 0 ≤ fisherForm ((1 / τ) • ContinuousLinearMap.id ℝ ℝ) x / c :=
      div_nonneg (fisherForm_nonneg _ _) hc.le
    positivity
  · have h1 := h 1 one_ne_zero
    rw [hr 1 one_ne_zero] at h1
    exact (le_abs_self _).trans h1
  · rw [hr x hx, abs_of_pos (by positivity)]
    exact h

/-- `(1/c − 1)/√(1/c) = (1 − c)/√c` for `c > 0`: the budget of T2b at the factor `κ = 1/c`. -/
theorem inv_sub_one_div_sqrt_inv {c : ℝ} (hc : 0 < c) :
    (1 / c - 1) / Real.sqrt (1 / c) = (1 - c) / Real.sqrt c := by
  have hs : 0 < Real.sqrt c := Real.sqrt_pos.mpr hc
  have h2 : Real.sqrt c ^ 2 = c := Real.sq_sqrt hc.le
  rw [one_div, Real.sqrt_inv, div_inv_eq_mul, eq_div_iff hs.ne']
  calc (c⁻¹ - 1) * Real.sqrt c * Real.sqrt c = (c⁻¹ - 1) * Real.sqrt c ^ 2 := by ring
    _ = (c⁻¹ - 1) * c := by rw [h2]
    _ = 1 - c := by rw [sub_mul, inv_mul_cancel₀ hc.ne', one_mul]

/-- **T2b (remark: comparison with the direct certificate).** For `1/2 ≤ c ≤ 1`,

  `(1 − c)/√c ≤ √(1 − c)`.

The left side is the Jacobian-error budget `δτ` that certifies "not flagged" through `E_F`
(`not_flagged_via_fisherErr`); the right side is the budget of the direct certificate
(`δτ ≤ √(1 − c)`, T2, not proved in this file). So the route through `E_F` is the more
conservative one. The range `1/2 ≤ c ≤ 1` contains the pre-registered `c = 0.64` and both
sensitivity rows.

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64 (sensitivity rows
0.72 and 0.5)".

Changed vs target: none in substance; the target has `c < 1`, the boundary `c = 1` (both
sides `0`) is included here. -/
theorem sub_div_sqrt_le_sqrt_sub {c : ℝ} (hc : 1 / 2 ≤ c) (hc1 : c ≤ 1) :
    (1 - c) / Real.sqrt c ≤ Real.sqrt (1 - c) := by
  have hc0 : 0 < c := by linarith
  have hs : 0 < Real.sqrt c := Real.sqrt_pos.mpr hc0
  rw [div_le_iff₀ hs]
  have h1 : Real.sqrt (1 - c) ≤ Real.sqrt c := Real.sqrt_le_sqrt (by linarith)
  have h2 : Real.sqrt (1 - c) ^ 2 = 1 - c := Real.sq_sqrt (by linarith)
  nlinarith [Real.sqrt_nonneg (1 - c)]

/-- The comparison is strict for `1/2 < c < 1` (and an equality at `c = 1/2`, see
`sub_div_sqrt_eq_sqrt_sub_half`). -/
theorem sub_div_sqrt_lt_sqrt_sub {c : ℝ} (hc : 1 / 2 < c) (hc1 : c < 1) :
    (1 - c) / Real.sqrt c < Real.sqrt (1 - c) := by
  have hc0 : 0 < c := by linarith
  have hs : 0 < Real.sqrt c := Real.sqrt_pos.mpr hc0
  rw [div_lt_iff₀ hs]
  have h1 : Real.sqrt (1 - c) < Real.sqrt c := Real.sqrt_lt_sqrt (by linarith) (by linarith)
  have h2 : Real.sqrt (1 - c) ^ 2 = 1 - c := Real.sq_sqrt (by linarith)
  have h3 : 0 < Real.sqrt (1 - c) := Real.sqrt_pos.mpr (by linarith)
  nlinarith

/-- At the sensitivity row `c = 1/2` the two budgets coincide. -/
theorem sub_div_sqrt_eq_sqrt_sub_half :
    (1 - (1 / 2 : ℝ)) / Real.sqrt (1 / 2) = Real.sqrt (1 - 1 / 2) := by
  have hs : 0 < Real.sqrt (1 / 2 : ℝ) := Real.sqrt_pos.mpr (by norm_num)
  have h2 : Real.sqrt (1 / 2 : ℝ) ^ 2 = 1 / 2 := Real.sq_sqrt (by norm_num)
  rw [show (1 : ℝ) - 1 / 2 = 1 / 2 by norm_num, div_eq_iff hs.ne', ← sq, h2]

/-- Non-vacuity of the comparison at the sensitivity row `c = 0.72`. -/
example : (1 - (18 / 25 : ℝ)) / Real.sqrt (18 / 25) < Real.sqrt (1 - 18 / 25) :=
  sub_div_sqrt_lt_sqrt_sub (by norm_num) (by norm_num)

/-- The comparison with the hypotheses of the target (`1/2 ≤ c < 1`). -/
example {c : ℝ} (hc : 1 / 2 ≤ c) (hc1 : c < 1) : (1 - c) / Real.sqrt c ≤ Real.sqrt (1 - c) :=
  sub_div_sqrt_le_sqrt_sub hc hc1.le

end Remarks

section RemarksMaps

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T2b (remark: the Jacobian-error budget for `E_F ≤ ½ ln(1/c)`).** If `‖E‖ ≤ δ`, `τ > 0`,
`c > 0` and `δ·τ ≤ (1 − c)/√c`, then `E_F ≤ ½ ln(1/c)`. (This is the closed form together with
`arsinh(δτ/2) ≤ ½ ln(1/c)`.)

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem fisherErrLe_half_log_inv {c τ δ : ℝ} (hτ : 0 < τ) (hc : 0 < c) {J E : V →L[ℝ] W}
    (hE : ‖E‖ ≤ δ) (hx : δ * τ ≤ (1 - c) / Real.sqrt c) :
    FisherErrLe τ (fisherForm (J + E)) (fisherForm J) (1 / 2 * Real.log (1 / c)) := by
  refine fisherErrLe_mono ?_ (fisherErrLe_arsinh hτ hE)
  rw [← le_div_sqrt_iff_arsinh_le (by positivity), inv_sub_one_div_sqrt_inv hc]
  exact hx

/-- **T2b (remark: "not flagged" through `E_F`).** If `‖E‖ ≤ δ`, `τ > 0`, `c ≥ 1/2` and
`δ·τ ≤ (1 − c)/√c`, then the emulator Fisher form `(J+E)ᵀ(J+E)` is neither INVENTED nor LOST
against the box Fisher form `JᵀJ` at structural factor `c`. By `sub_div_sqrt_le_sqrt_sub`
this budget is never larger than `√(1 − c)`, the budget of the direct certificate.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if
F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem not_flagged_via_fisherErr {c τ δ : ℝ} (hτ : 0 < τ) (hc : 1 / 2 ≤ c)
    {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ) (hx : δ * τ ≤ (1 - c) / Real.sqrt c) :
    ¬ Invented c τ (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost c τ (fisherForm (J + E)) (fisherForm J) :=
  not_flagged_of_fisherErrLe_half_log_inv hτ hc (fisherForm_nonneg _) (fisherForm_nonneg _)
    (fisherForm_zero _) (fisherForm_zero _)
    (fisherErrLe_half_log_inv hτ (by linarith) hE hx)

/-- **T2b (remark: the budget through `E_F` is exact).** For `τ > 0`, `δ ≥ 0`, `c > 0` and
nontrivial `V`, `W`: the bound `E_F ≤ ½ ln(1/c)` holds for **every** box Jacobian `J` and every
Jacobian error with `‖E‖ ≤ δ` if and only if `δ·τ ≤ (1 − c)/√c`. So `(1 − c)/√c` is exactly
the Jacobian-error budget that the level `E_F ≤ ½ ln(1/c)` stands for; it is the left side of
the comparison `sub_div_sqrt_le_sqrt_sub`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem forall_fisherErrLe_half_log_inv_iff [Nontrivial V] [Nontrivial W] {c τ δ : ℝ}
    (hτ : 0 < τ) (hδ : 0 ≤ δ) (hc : 0 < c) :
    (∀ J E : V →L[ℝ] W, ‖E‖ ≤ δ →
        FisherErrLe τ (fisherForm (J + E)) (fisherForm J) (1 / 2 * Real.log (1 / c))) ↔
      δ * τ ≤ (1 - c) / Real.sqrt c := by
  rw [← inv_sub_one_div_sqrt_inv hc, le_div_sqrt_iff_arsinh_le (by positivity)]
  exact ⟨fun h => (isLeast_uniform_bound (V := V) (W := W) hτ hδ).2 h,
    fun h J E hE => fisherErrLe_mono h (fisherErrLe_arsinh hτ hE)⟩

/-! ## 6. The pre-registered instances: `τ = τPre = ln 1.5`, `c = cPre = 0.64` -/

/-- **T2b (closed form, pre-registered `τ`).** With `τ = σ_f = ln 1.5`:
`E_F ≤ arsinh(δ·ln(1.5)/2)` whenever `‖E‖ ≤ δ`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." and "Thresholds: σ_f = τ = ln 1.5". -/
theorem fisherErrLe_arsinh_pre {δ : ℝ} {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ) :
    FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) (Real.arsinh (δ * τPre / 2)) :=
  fisherErrLe_arsinh τPre_pos hE

/-- The budget through `E_F` at `c = 0.64`: `(1 − 0.64)/√0.64 = 9/20`. -/
theorem one_sub_cPre_div_sqrt_cPre : (1 - cPre) / Real.sqrt cPre = 9 / 20 := by
  rw [sqrt_cPre]
  norm_num [cPre]

/-- **T2b (remark, pre-registered numbers).** At `c = 0.64` the budget through `E_F` is
`(1 − c)/√c = 9/20`, the budget of the direct certificate is `√(1 − c) = 3/5`, and
`9/20 < 3/5`.

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem cPre_budgets :
    (1 - cPre) / Real.sqrt cPre = 9 / 20 ∧ Real.sqrt (1 - cPre) = 3 / 5 ∧
      (1 - cPre) / Real.sqrt cPre < Real.sqrt (1 - cPre) := by
  refine ⟨one_sub_cPre_div_sqrt_cPre, sqrt_one_sub_cPre, ?_⟩
  rw [one_sub_cPre_div_sqrt_cPre, sqrt_one_sub_cPre]
  norm_num

/-- `½ ln(1/0.64) = ln(5/4)`. -/
theorem half_log_inv_cPre : 1 / 2 * Real.log (1 / cPre) = Real.log (5 / 4) := by
  have h : (1 : ℝ) / cPre = (5 / 4) ^ 2 := by norm_num [cPre]
  rw [h, Real.log_pow]
  push_cast
  ring

/-- `arsinh(9/40) = ln(5/4)`: the closed form evaluated at `δτ = 9/20`. -/
theorem arsinh_nine_fortieths : Real.arsinh (9 / 40) = Real.log (5 / 4) := by
  have h : Real.sqrt (1 + (9 / 40 : ℝ) ^ 2) = 41 / 40 := by
    rw [show (1 : ℝ) + (9 / 40) ^ 2 = (41 / 40) ^ 2 by norm_num]
    exact Real.sqrt_sq (by norm_num)
  rw [Real.arsinh, h]
  norm_num

/-- **T2b (two-sided bound, pre-registered instance).** With `τ = ln 1.5` and the factor
`κ = 1/0.64`: if `‖E‖ ≤ δ` and `δ·ln 1.5 ≤ 9/20`, then
`F_emu + I/τ² ⪯ (F_box + I/τ²)/0.64` and `F_box + I/τ² ⪯ (F_emu + I/τ²)/0.64`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." and "Thresholds: σ_f = τ = ln 1.5; structural
factor 0.64". -/
theorem ratioLe_pre {δ : ℝ} {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ) (hx : δ * τPre ≤ 9 / 20) :
    RatioLe τPre (1 / cPre) (fisherForm (J + E)) (fisherForm J) := by
  refine ratioLe_of_opNorm_le τPre_pos hE ?_ ?_
  · norm_num [cPre]
  · rw [inv_sub_one_div_sqrt_inv cPre_pos, one_sub_cPre_div_sqrt_cPre]
    exact hx

/-- **T2b (pre-registered instance).** With `τ = ln 1.5`: if `‖E‖ ≤ δ` and
`δ·ln 1.5 ≤ 9/20` then `E_F ≤ ln(5/4) = ½ ln(1/0.64)`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." and "Thresholds: σ_f = τ = ln 1.5; structural
factor 0.64". -/
theorem fisherErrLe_pre {δ : ℝ} {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ) (hx : δ * τPre ≤ 9 / 20) :
    FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) (Real.log (5 / 4)) := by
  rw [← half_log_inv_cPre]
  exact fisherErrLe_half_log_inv τPre_pos cPre_pos hE
    (by rw [one_sub_cPre_div_sqrt_cPre]; exact hx)

/-- **T2b (remark, pre-registered instance).** With `τ = ln 1.5` and `c = 0.64`: if
`‖E‖ ≤ δ` and `δ·ln 1.5 ≤ 9/20`, the emulator is neither INVENTED nor LOST. (The direct
certificate allows `δ·ln 1.5 ≤ 3/5`, see `cPre_budgets`.)

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if
F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem not_flagged_via_fisherErr_pre {δ : ℝ} {J E : V →L[ℝ] W} (hE : ‖E‖ ≤ δ)
    (hx : δ * τPre ≤ 9 / 20) :
    ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J) :=
  not_flagged_via_fisherErr τPre_pos half_le_cPre hE
    (by rw [one_sub_cPre_div_sqrt_cPre]; exact hx)

/-- Non-vacuity of the pre-registered instances: an exact emulator (`E = 0`, `δ = 0`) on
`ℝ^d → ℝ^m` satisfies every hypothesis. -/
example (d m : ℕ) (J : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m)) :
    FisherErrLe τPre (fisherForm (J + 0)) (fisherForm J) (Real.log (5 / 4)) ∧
      ¬ Invented cPre τPre (fisherForm (J + 0)) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm (J + 0)) (fisherForm J) :=
  ⟨fisherErrLe_pre (δ := 0) (by simp) (by norm_num),
    not_flagged_via_fisherErr_pre (δ := 0) (by simp) (by norm_num)⟩

/-- `ln 1.5 ≤ 9/20`, because `1.5 = (5/4)·(6/5)` and `ln y ≤ y − 1`. So at the pre-registered
`τ` every Jacobian error with `‖E‖ ≤ 1` is inside the budget `δ·τ ≤ 9/20`. -/
theorem τPre_le : τPre ≤ 9 / 20 := by
  have h : τPre = Real.log (5 / 4) + Real.log (6 / 5) := by
    rw [τPre, ← Real.log_mul (by norm_num) (by norm_num)]
    norm_num
  have h1 := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 5 / 4 by norm_num)
  have h2 := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 6 / 5 by norm_num)
  rw [h]
  linarith

/-- Non-vacuity with a nonzero Jacobian error: every pair of Jacobians `ℝ^d → ℝ^m` with
`‖E‖ ≤ 1` satisfies the hypotheses of the pre-registered instances (`δ = 1`,
`1·ln 1.5 ≤ 9/20`). -/
example (d m : ℕ) (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m))
    (hE : ‖E‖ ≤ 1) :
    FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) (Real.log (5 / 4)) ∧
      ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J) :=
  ⟨fisherErrLe_pre hE (by rw [one_mul]; exact τPre_le),
    not_flagged_via_fisherErr_pre hE (by rw [one_mul]; exact τPre_le)⟩

/-- **T2b (remark, pre-registered instance: the budget `9/20` is exact).** With `τ = ln 1.5`,
for `δ ≥ 0` and nontrivial `V`, `W`: `E_F ≤ ln(5/4) = ½ ln(1/0.64)` holds for every box
Jacobian and every Jacobian error with `‖E‖ ≤ δ` if and only if `δ·ln 1.5 ≤ 9/20`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." and "Thresholds: σ_f = τ = ln 1.5; structural
factor 0.64". -/
theorem forall_fisherErrLe_pre_iff [Nontrivial V] [Nontrivial W] {δ : ℝ} (hδ : 0 ≤ δ) :
    (∀ J E : V →L[ℝ] W, ‖E‖ ≤ δ →
        FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) (Real.log (5 / 4))) ↔
      δ * τPre ≤ 9 / 20 := by
  rw [← half_log_inv_cPre, forall_fisherErrLe_half_log_inv_iff τPre_pos hδ cPre_pos,
    one_sub_cPre_div_sqrt_cPre]

/-- Non-vacuity: Jacobians `ℝ² → ℝ³` (Euclidean norms) and `δ = 1`; both sides hold
(`1·ln 1.5 ≤ 9/20`). -/
example : ∀ J E : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 3), ‖E‖ ≤ 1 →
    FisherErrLe τPre (fisherForm (J + E)) (fisherForm J) (Real.log (5 / 4)) :=
  (forall_fisherErrLe_pre_iff zero_le_one).mpr (by rw [one_mul]; exact τPre_le)

end RemarksMaps

section RemarksPre

variable {V : Type*} [NormedAddCommGroup V]

/-- **T2b (remark, pre-registered instance of the sandwich).** With `τ = ln 1.5` and
`c = 0.64`, for nonnegative forms vanishing at `0`:
`E_F ≤ ln(5/4)` implies neither INVENTED nor LOST, which implies `E_F ≤ ½ ln 2`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². [...] LOST if
F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem sandwich_pre {qe qb : V → ℝ} (hqe : ∀ v, 0 ≤ qe v) (hqb : ∀ v, 0 ≤ qb v)
    (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0) :
    (FisherErrLe τPre qe qb (Real.log (5 / 4)) →
        ¬ Invented cPre τPre qe qb ∧ ¬ Lost cPre τPre qe qb) ∧
      (¬ Invented cPre τPre qe qb ∧ ¬ Lost cPre τPre qe qb →
        FisherErrLe τPre qe qb (1 / 2 * Real.log 2)) := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · rw [← half_log_inv_cPre] at h
    exact not_flagged_of_fisherErrLe_half_log_inv τPre_pos half_le_cPre hqe hqb hqe0 hqb0 h
  · exact fisherErrLe_of_not_flagged τPre_pos half_le_cPre hqe hqb hqe0 hqb0 h.1 h.2

/-- Non-vacuity of `sandwich_pre`: it applies to the Fisher forms of any emulator and box
Jacobians `ℝ^d → ℝ^m` (Euclidean norms); every hypothesis is discharged. -/
example (d m : ℕ) (Je Jb : EuclideanSpace ℝ (Fin d) →L[ℝ] EuclideanSpace ℝ (Fin m)) :
    (FisherErrLe τPre (fisherForm Je) (fisherForm Jb) (Real.log (5 / 4)) →
        ¬ Invented cPre τPre (fisherForm Je) (fisherForm Jb) ∧
          ¬ Lost cPre τPre (fisherForm Je) (fisherForm Jb)) ∧
      (¬ Invented cPre τPre (fisherForm Je) (fisherForm Jb) ∧
          ¬ Lost cPre τPre (fisherForm Je) (fisherForm Jb) →
        FisherErrLe τPre (fisherForm Je) (fisherForm Jb) (1 / 2 * Real.log 2)) :=
  sandwich_pre (fisherForm_nonneg _) (fisherForm_nonneg _) (fisherForm_zero _)
    (fisherForm_zero _)

/-- Non-vacuity of the two tightness remarks at the pre-registered constants: some
one-dimensional pair with `E_F ≤ ln(5/4) + 1/100` is INVENTED, and some pair that is not
flagged has Fisher error exactly `½ ln 2`. -/
example :
    (∃ Je Jb : ℝ →L[ℝ] ℝ, FisherErrLe τPre (fisherForm Je) (fisherForm Jb)
        (Real.log (5 / 4) + 1 / 100) ∧ Invented cPre τPre (fisherForm Je) (fisherForm Jb)) ∧
      (∃ Je Jb : ℝ →L[ℝ] ℝ, ¬ Invented cPre τPre (fisherForm Je) (fisherForm Jb) ∧
        ¬ Lost cPre τPre (fisherForm Je) (fisherForm Jb) ∧
          ∀ t : ℝ, (FisherErrLe τPre (fisherForm Je) (fisherForm Jb) t ↔
            1 / 2 * Real.log 2 ≤ t)) :=
  ⟨exists_invented_of_half_log_inv_lt τPre_pos cPre_pos cPre_lt_one.le
      (by rw [half_log_inv_cPre]; linarith),
    exists_not_flagged_fisherErr_half_log_two τPre_pos cPre_pos⟩

end RemarksPre

end EmuGates.FisherError
