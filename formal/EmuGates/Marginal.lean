/-
# EmuGates.Marginal — T4(c), second half: a marginal-σ check is weaker than the matrix rule

Setting (see `EmuGates.Basic`). `F = JᵀJ` is a Fisher matrix on the log-parameter space and `e`
is a unit direction. Two different "σ along `e`" can be read off `F`
("Conditional σ along a unit direction e is 1/sqrt(eᵀFe); marginal σ is sqrt(eᵀF⁻¹e)."):

* the conditional σ, `1 / √(eᵀ F e)` (every orthogonal direction held fixed);
* the marginal σ, `√(eᵀ F⁻¹ e)` (every other direction left free).

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." and
"Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f."

The matrix rule INVENTED (`EmuGates.Invented`), tested in the single direction of a unit exact
null `e` of the box (`eᵀ F_box e = 0`), is the *conditional* test `1 / √(eᵀ F_emu e) < τ`
(`rule_at_null_iff_condSigma_lt`). This file settles what happens when the individual check is
run with the *marginal* σ of the emulator instead.

What is proved (`F`, `Fe`, `Fb` real square matrices, `matForm F x = xᵀ F x` on Euclidean space):

1. `one_div_matForm_le_matForm_inv` — for positive-definite `F` and unit `e`,
   `1 / (eᵀ F e) ≤ eᵀ F⁻¹ e`; in σ form `condSigma_le_margSigma`:
   `1 / √(eᵀ F e) ≤ √(eᵀ F⁻¹ e)`. Equality holds exactly when `e` is an eigenvector of `F`
   (`matForm_inv_eq_iff_eigen`), so the inequality is sharp.
2. `invented_of_margSigma_lt` — on a unit exact null `e` of the box, a marginal σ of the
   emulator below `τ` forces a conditional σ below `τ` (`condSigma_lt_of_margSigma_lt`) and
   therefore INVENTED, for every structural factor `c`. Pass form `sigma_ge_of_not_invented`:
   an emulator that is not INVENTED has `τ ≤ conditional σ ≤ marginal σ` on every exact null.
3. `converse_fails` — not conversely: for every `τ > 0` there is a 2×2 positive-definite
   emulator Fisher matrix and a positive-semidefinite box Fisher matrix with a unit exact null
   `e` such that the matrix rule flags INVENTED (already along `e`: conditional σ is `τ/2`)
   while the marginal σ is `≥ τ` at every unit exact null of the box.
   `marginal_check_arbitrarily_blind`: the same with marginal σ `≥ K τ` for any `K`.
   `converse_fails_fin`, `converse_fails_dim`, `marginal_check_arbitrarily_blind_dim`: the same
   in every dimension `d ≥ 2`; `not_forall_invented_imp_margSigma_lt` is the literal negation of
   the converse implication.
4. `invented_iff_margSigma_lt_of_unique`, `converse_fails_fin_iff` — the dimension bound is
   sharp: in dimension 1 the marginal-σ check is equivalent to the matrix rule on an exact null,
   and a configuration as in 3 exists if and only if `d ≥ 2`.
5. The same results read off the diagonals, for a parameter `i` (basis vector `eᵢ`), where the
   conditional σ is `1 / √(F i i)` and the marginal σ is `√(F⁻¹ i i)`:
   `one_div_diag_le_inv_diag`, `invented_of_margSigma_diag_lt`, `converse_fails_diag`.

Headline (`marginal_check_imp_matrix_rule_not_conversely`): the marginal-σ check implies the
matrix rule on an exact null (every dimension), and not conversely (every dimension `d ≥ 2`).

Reading. An individual exact-null check run with the marginal σ of the emulator (the diagonal
of `F_emu⁻¹`) never raises a false flag relative to the matrix rule, but it can miss an
INVENTED emulator. The two σ's differ exactly when the null direction is not an eigenvector of
`F_emu`, i.e. when `F_emu` has cross-information between the null direction and the other
directions (`condSigma_lt_margSigma_iff_not_eigen`), and the ratio marginal/conditional can be
arbitrarily large. The quantity the matrix rule tests along the null direction is the
conditional σ (the diagonal of `F_emu` itself).

Scope. Nothing here concerns a real emulator or real data: these are statements about the rule
only. The counterexamples are explicit matrices (2×2 in section 4, `d × d` for every `d ≥ 2` in
section 5); in dimension 1 the two σ's coincide (`margSigma_eq_condSigma_of_unique`) and there
is no counterexample (section 6).
-/
import EmuGates.Basic

namespace EmuGates.Marginal

open Matrix

noncomputable section

/-! ## 0. Preliminaries -/

section Prelim

variable {n : Type*} [Fintype n]

/-- The squared Euclidean norm is the dot product of the coordinate vector with itself. -/
theorem norm_sq_eq_dotProduct (x : EuclideanSpace ℝ n) : ‖x‖ ^ 2 = x.ofLp ⬝ᵥ x.ofLp := by
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [dotProduct, sq]

/-- A unit vector of Euclidean space has `eᵀ e = 1`. -/
theorem dotProduct_self_of_norm_eq_one {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) :
    e.ofLp ⬝ᵥ e.ofLp = 1 := by
  rw [← norm_sq_eq_dotProduct, he, one_pow]

/-- A unit vector is nonzero. -/
theorem ne_zero_of_norm_eq_one {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) : e ≠ 0 := by
  intro h
  rw [h, norm_zero] at he
  exact zero_ne_one he

/-- `eᵀ F e > 0` for a positive-definite `F` and `e ≠ 0`. In particular the conditional σ
`1 / √(eᵀ F e)` of a positive-definite `F` never divides by zero. -/
theorem matForm_pos {F : Matrix n n ℝ} (hF : F.PosDef) {e : EuclideanSpace ℝ n} (he : e ≠ 0) :
    0 < matForm F e := by
  have h : e.ofLp ≠ 0 := fun h0 => he ((WithLp.ofLp_eq_zero 2).mp h0)
  simpa using hF.dotProduct_mulVec_pos h

variable [DecidableEq n]

/-- For a positive-definite `F` the Lean expression `F⁻¹` is the true inverse (it is the junk
value `0` only for singular matrices, which `F.PosDef` excludes). -/
theorem mul_inv_of_posDef {F : Matrix n n ℝ} (hF : F.PosDef) : F * F⁻¹ = 1 :=
  Matrix.mul_nonsing_inv _ ((Matrix.isUnit_iff_isUnit_det _).mp hF.isUnit)

/-- `F⁻¹ * F = 1` for a positive-definite `F`. -/
theorem inv_mul_of_posDef {F : Matrix n n ℝ} (hF : F.PosDef) : F⁻¹ * F = 1 :=
  Matrix.nonsing_inv_mul _ ((Matrix.isUnit_iff_isUnit_det _).mp hF.isUnit)

/-- `eᵀ F⁻¹ e > 0` for a positive-definite `F` and `e ≠ 0`: the marginal variance is positive,
so the marginal σ `√(eᵀ F⁻¹ e)` is the square root of a positive number. -/
theorem matForm_inv_pos {F : Matrix n n ℝ} (hF : F.PosDef) {e : EuclideanSpace ℝ n}
    (he : e ≠ 0) : 0 < matForm F⁻¹ e :=
  matForm_pos hF.inv he

end Prelim

/-! ## 1. A 2×2 family

It is used for the non-vacuity examples below and for the counterexample of section 4. -/

section Family

/-- The emulator Fisher matrix of the worked family, `(4/τ²) · [[1, ρ], [ρ, 1]]`: each
coordinate alone carries the information `4/τ²` (conditional σ `= τ/2`), and `ρ` is the
normalised off-diagonal entry of the Fisher matrix (in the covariance `F⁻¹` the two coordinates
have correlation `−ρ`). -/
def exEmu (τ ρ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  (4 / τ ^ 2) • !![1, ρ; ρ, 1]

/-- The box Fisher matrix of the worked family, `diag(0, b)`: coordinate 0 is an exact null of
the box, coordinate 1 is constrained when `b > 0`. -/
def exBox (b : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![0, 0; 0, b]

/-- The first basis vector `(1, 0)` of `ℝ²` (Euclidean norm). -/
def e₀ : EuclideanSpace ℝ (Fin 2) := !₂[1, 0]

/-- `e₀` is a unit vector. -/
theorem norm_e₀ : ‖e₀‖ = 1 := by
  simp [e₀, EuclideanSpace.norm_eq, Fin.sum_univ_two]

/-- The squared Euclidean norm on `ℝ²`. -/
theorem norm_sq_fin_two (x : EuclideanSpace ℝ (Fin 2)) : ‖x‖ ^ 2 = x 0 ^ 2 + x 1 ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two]

/-- `exBox 0` is the zero matrix (a box with no information at all). -/
theorem exBox_zero : exBox 0 = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [exBox]

/-- The quadratic form of `exBox b` is `x ↦ b · x₁²`. -/
theorem matForm_exBox (b : ℝ) (x : EuclideanSpace ℝ (Fin 2)) :
    matForm (exBox b) x = b * x 1 ^ 2 := by
  simp [matForm, exBox, dotProduct, mulVec, Fin.sum_univ_two]
  ring

/-- `e₀` is an exact null of the box `exBox b`. -/
theorem matForm_exBox_e₀ (b : ℝ) : matForm (exBox b) e₀ = 0 := by
  rw [matForm_exBox]
  simp [e₀]

/-- For `b ≠ 0` the exact nulls of `exBox b` are exactly the vectors with `x₁ = 0`. -/
theorem matForm_exBox_eq_zero_iff {b : ℝ} (hb : b ≠ 0) (x : EuclideanSpace ℝ (Fin 2)) :
    matForm (exBox b) x = 0 ↔ x 1 = 0 := by
  rw [matForm_exBox]
  constructor
  · intro h
    rcases mul_eq_zero.mp h with h | h
    · exact absurd h hb
    · exact (pow_eq_zero_iff two_ne_zero).mp h
  · intro h
    rw [h]
    ring

/-- `exBox b` is a legitimate Fisher matrix (symmetric positive semidefinite) for `b ≥ 0`. -/
theorem exBox_posSemidef {b : ℝ} (hb : 0 ≤ b) : (exBox b).PosSemidef := by
  refine Matrix.PosSemidef.of_dotProduct_mulVec_nonneg ?_ ?_
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [exBox]
  · intro x
    have h : star x ⬝ᵥ exBox b *ᵥ x = b * x 1 ^ 2 := by
      simp [exBox, dotProduct, mulVec, Fin.sum_univ_two]
      ring
    rw [h]
    positivity

/-- `exEmu τ ρ` is symmetric. -/
theorem exEmu_isHermitian (τ ρ : ℝ) : (exEmu τ ρ).IsHermitian := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [exEmu]

/-- The quadratic form of `exEmu τ ρ` on raw coordinate vectors. -/
theorem exEmu_form (τ ρ : ℝ) (x : Fin 2 → ℝ) :
    x ⬝ᵥ exEmu τ ρ *ᵥ x = 4 / τ ^ 2 * (x 0 ^ 2 + 2 * ρ * x 0 * x 1 + x 1 ^ 2) := by
  simp [exEmu, dotProduct, mulVec, Fin.sum_univ_two]
  ring

/-- The quadratic form of `exEmu τ ρ` is `x ↦ (4/τ²)(x₀² + 2ρ x₀x₁ + x₁²)`. -/
theorem matForm_exEmu (τ ρ : ℝ) (x : EuclideanSpace ℝ (Fin 2)) :
    matForm (exEmu τ ρ) x = 4 / τ ^ 2 * (x 0 ^ 2 + 2 * ρ * x 0 * x 1 + x 1 ^ 2) :=
  exEmu_form τ ρ x.ofLp

/-- `exEmu τ ρ` is a legitimate nonsingular Fisher matrix (symmetric positive definite) for
`τ ≠ 0` and `|ρ| < 1`. -/
theorem exEmu_posDef {τ ρ : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1) : (exEmu τ ρ).PosDef := by
  refine Matrix.PosDef.of_dotProduct_mulVec_pos (exEmu_isHermitian τ ρ) ?_
  intro x hx
  have hx' : x 0 ≠ 0 ∨ x 1 ≠ 0 := by
    by_contra h
    rw [not_or, not_not, not_not] at h
    apply hx
    ext i
    fin_cases i
    · simpa using h.1
    · simpa using h.2
  rw [star_trivial, exEmu_form]
  have h1 : 0 < 4 / τ ^ 2 := by positivity
  have h2 : 0 < x 0 ^ 2 + 2 * ρ * x 0 * x 1 + x 1 ^ 2 := by
    have h3 : x 0 ^ 2 + 2 * ρ * x 0 * x 1 + x 1 ^ 2
        = (x 0 + ρ * x 1) ^ 2 + (1 - ρ ^ 2) * x 1 ^ 2 := by ring
    rw [h3]
    rcases eq_or_ne (x 1) 0 with h | h
    · have h0 : x 0 ≠ 0 := by tauto
      have : 0 < x 0 ^ 2 := by positivity
      simpa [h] using this
    · have h4 : 0 < x 1 ^ 2 := by positivity
      have h5 : 0 < (1 - ρ ^ 2) * x 1 ^ 2 := mul_pos (by linarith) h4
      nlinarith [sq_nonneg (x 0 + ρ * x 1)]
  exact mul_pos h1 h2

/-- The inverse of `exEmu τ ρ`, in closed form: `(τ² / (4(1 − ρ²))) · [[1, −ρ], [−ρ, 1]]`. -/
theorem exEmu_inv {τ ρ : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1) :
    (exEmu τ ρ)⁻¹ = (τ ^ 2 / (4 * (1 - ρ ^ 2))) • !![1, -ρ; -ρ, 1] := by
  apply Matrix.inv_eq_right_inv
  have h1 : (1 : ℝ) - ρ ^ 2 ≠ 0 := by linarith
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [exEmu, Matrix.mul_apply, Fin.sum_univ_two] <;> field_simp <;> ring

/-- The quadratic form of `(exEmu τ ρ)⁻¹` is `x ↦ (τ² / (4(1 − ρ²)))(x₀² − 2ρ x₀x₁ + x₁²)`. -/
theorem matForm_exEmu_inv {τ ρ : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1)
    (x : EuclideanSpace ℝ (Fin 2)) :
    matForm (exEmu τ ρ)⁻¹ x
      = τ ^ 2 / (4 * (1 - ρ ^ 2)) * (x 0 ^ 2 - 2 * ρ * x 0 * x 1 + x 1 ^ 2) := by
  rw [exEmu_inv hτ hρ]
  simp [matForm, dotProduct, mulVec, Fin.sum_univ_two]
  ring

/-- `e₀ᵀ F e₀ = 4/τ²` for `F = exEmu τ ρ`: the conditional variance along `e₀` is `τ²/4`. -/
theorem matForm_exEmu_e₀ (τ ρ : ℝ) : matForm (exEmu τ ρ) e₀ = 4 / τ ^ 2 := by
  rw [matForm_exEmu]
  simp [e₀]

/-- `e₀ᵀ F⁻¹ e₀ = τ² / (4(1 − ρ²))` for `F = exEmu τ ρ`: the marginal variance along `e₀`. -/
theorem matForm_exEmu_inv_e₀ {τ ρ : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1) :
    matForm (exEmu τ ρ)⁻¹ e₀ = τ ^ 2 / (4 * (1 - ρ ^ 2)) := by
  rw [matForm_exEmu_inv hτ hρ]
  simp [e₀]

/-- The marginal variance of `exEmu τ ρ` is the same number `τ² / (4(1 − ρ²))` at every unit
exact null of the box `exBox b`, `b ≠ 0` (those are `±e₀`). -/
theorem matForm_exEmu_inv_of_null {τ ρ b : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1) (hb : b ≠ 0)
    {x : EuclideanSpace ℝ (Fin 2)} (hx : ‖x‖ = 1) (hnull : matForm (exBox b) x = 0) :
    matForm (exEmu τ ρ)⁻¹ x = τ ^ 2 / (4 * (1 - ρ ^ 2)) := by
  have h1 : x 1 = 0 := (matForm_exBox_eq_zero_iff hb x).mp hnull
  have h0 : x 0 ^ 2 = 1 := by
    have h := norm_sq_fin_two x
    rw [hx, h1] at h
    linarith
  rw [matForm_exEmu_inv hτ hρ, h1,
    show x 0 ^ 2 - 2 * ρ * x 0 * 0 + 0 ^ 2 = x 0 ^ 2 by ring, h0, mul_one]

/-- The conditional σ of `exEmu τ ρ` along `e₀` is `τ/2`, whatever `ρ` is. -/
theorem condSigma_exEmu {τ : ℝ} (hτ : 0 < τ) (ρ : ℝ) :
    1 / Real.sqrt (matForm (exEmu τ ρ) e₀) = τ / 2 := by
  have h : (4 : ℝ) / τ ^ 2 = (2 / τ) ^ 2 := by ring
  rw [matForm_exEmu_e₀, h, Real.sqrt_sq (by positivity)]
  field_simp

/-- The marginal σ of `exEmu τ ρ` along `e₀` is below `τ` exactly when `ρ² < 3/4`. -/
theorem margSigma_exEmu_lt_iff {τ ρ : ℝ} (hτ : 0 < τ) (hρ : ρ ^ 2 < 1) :
    Real.sqrt (matForm (exEmu τ ρ)⁻¹ e₀) < τ ↔ ρ ^ 2 < 3 / 4 := by
  have h4 : 0 < 4 * (1 - ρ ^ 2) := by linarith
  have hτ2 : 0 < τ ^ 2 := by positivity
  rw [matForm_exEmu_inv_e₀ hτ.ne' hρ, Real.sqrt_lt' hτ, div_lt_iff₀ h4]
  constructor
  · intro h
    nlinarith
  · intro h
    nlinarith

end Family

/-! ## 2. Marginal variance ≥ conditional variance -/

section Inequality

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Cauchy–Schwarz for a positive-definite `F`, written with `F⁻¹`:
`(xᵀ y)² ≤ (xᵀ F x) (yᵀ F⁻¹ y)`.
Read with `y = e`: the marginal variance `eᵀ F⁻¹ e` dominates `(eᵀ x)² / (xᵀ F x)` for every
direction `x`; the conditional variance is the single choice `x = e`. -/
theorem sq_dotProduct_le {F : Matrix n n ℝ} (hF : F.PosDef) (x y : n → ℝ) :
    (x ⬝ᵥ y) ^ 2 ≤ (x ⬝ᵥ F *ᵥ x) * (y ⬝ᵥ F⁻¹ *ᵥ y) := by
  set g : n → ℝ := F⁻¹ *ᵥ y with hg
  have hFg : F *ᵥ g = y := by
    rw [hg, Matrix.mulVec_mulVec, mul_inv_of_posDef hF, Matrix.one_mulVec]
  have h := hF.star_dotProduct_mulVec_mul_le x g
  simp only [star_trivial, hFg] at h
  rw [dotProduct_comm g y] at h
  nlinarith [h]

/-- `(eᵀ e)² ≤ (eᵀ F e) (eᵀ F⁻¹ e)` for a positive-definite `F` and any vector `e`. -/
theorem sq_dotProduct_self_le {F : Matrix n n ℝ} (hF : F.PosDef) (e : n → ℝ) :
    (e ⬝ᵥ e) ^ 2 ≤ (e ⬝ᵥ F *ᵥ e) * (e ⬝ᵥ F⁻¹ *ᵥ e) :=
  sq_dotProduct_le hF e e

/-- The inequality of T4(c) for a raw coordinate vector `e : n → ℝ` with `eᵀ e = 1`:
`1 / (eᵀ F e) ≤ eᵀ F⁻¹ e`. -/
theorem one_div_dotProduct_le {F : Matrix n n ℝ} (hF : F.PosDef) {e : n → ℝ}
    (he : e ⬝ᵥ e = 1) : 1 / (e ⬝ᵥ F *ᵥ e) ≤ e ⬝ᵥ F⁻¹ *ᵥ e := by
  have he0 : e ≠ 0 := by
    intro h
    rw [h, dotProduct_zero] at he
    exact zero_ne_one he
  have ha : 0 < e ⬝ᵥ F *ᵥ e := by simpa using hF.dotProduct_mulVec_pos he0
  have h := sq_dotProduct_self_le hF e
  rw [he, one_pow] at h
  rw [div_le_iff₀ ha]
  linarith

/-- The same inequality without normalising `e`: `‖e‖⁴ ≤ (eᵀ F e) (eᵀ F⁻¹ e)`. -/
theorem norm_pow_four_le {F : Matrix n n ℝ} (hF : F.PosDef) (e : EuclideanSpace ℝ n) :
    ‖e‖ ^ 4 ≤ matForm F e * matForm F⁻¹ e := by
  have h := sq_dotProduct_self_le hF e.ofLp
  rw [← norm_sq_eq_dotProduct] at h
  calc ‖e‖ ^ 4 = (‖e‖ ^ 2) ^ 2 := by ring
    _ ≤ matForm F e * matForm F⁻¹ e := h

/-- **T4(c), second half — the inequality.** For a positive-definite matrix `F` and a unit
vector `e` (Euclidean norm), `1 / (eᵀ F e) ≤ eᵀ F⁻¹ e`: the conditional variance along `e` never
exceeds the marginal variance.

Target: "for a positive-definite matrix F and unit e, eᵀF⁻¹e ≥ 1/(eᵀFe)". Setting sentence:
"Conditional σ along a unit direction e is 1/sqrt(eᵀFe); marginal σ is sqrt(eᵀF⁻¹e)."

`F.PosDef` is Mathlib's notion: `F` symmetric with `xᵀ F x > 0` for every `x ≠ 0`, which is
what a nonsingular Fisher matrix `JᵀJ` is. No junk value is involved: `F.PosDef` makes `F⁻¹`
the true inverse (`mul_inv_of_posDef`) and `eᵀ F e > 0` (`matForm_pos`), so the division is a
real division. Changed vs target: nothing. -/
theorem one_div_matForm_le_matForm_inv {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) : 1 / matForm F e ≤ matForm F⁻¹ e :=
  one_div_dotProduct_le hF (dotProduct_self_of_norm_eq_one he)

/-- Non-vacuity of `one_div_matForm_le_matForm_inv`, at `F = [[1, 1/2], [1/2, 1]]`
(`= exEmu 2 (1/2)`) and `e = e₀`, every hypothesis discharged. -/
example : 1 / matForm (exEmu 2 (1 / 2)) e₀ ≤ matForm (exEmu 2 (1 / 2))⁻¹ e₀ :=
  one_div_matForm_le_matForm_inv (exEmu_posDef (by norm_num) (by norm_num)) norm_e₀

/-- In that example the two sides are `1` and `4/3`: the inequality can be strict. -/
example : 1 / matForm (exEmu 2 (1 / 2)) e₀ = 1 ∧ matForm (exEmu 2 (1 / 2))⁻¹ e₀ = 4 / 3 := by
  rw [matForm_exEmu_e₀, matForm_exEmu_inv_e₀ (by norm_num) (by norm_num)]
  norm_num

/-- **T4(c), second half — σ reading.** For a positive-definite `F` and a unit `e`, the
conditional σ is at most the marginal σ: `1 / √(eᵀ F e) ≤ √(eᵀ F⁻¹ e)`.

Setting sentence: "Conditional σ along a unit direction e is 1/sqrt(eᵀFe); marginal σ is
sqrt(eᵀF⁻¹e)." Both square roots are of positive numbers (`matForm_pos`, `matForm_inv_pos`). -/
theorem condSigma_le_margSigma {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) :
    1 / Real.sqrt (matForm F e) ≤ Real.sqrt (matForm F⁻¹ e) := by
  have ha : 0 < matForm F e := matForm_pos hF (ne_zero_of_norm_eq_one he)
  calc 1 / Real.sqrt (matForm F e) = Real.sqrt (1 / matForm F e) := by
        rw [Real.sqrt_div' 1 ha.le, Real.sqrt_one]
    _ ≤ Real.sqrt (matForm F⁻¹ e) := Real.sqrt_le_sqrt (one_div_matForm_le_matForm_inv hF he)

/-- Non-vacuity of `condSigma_le_margSigma` at the pre-registered `τ = τPre`, off-diagonal
`9/10`, direction `e₀`. -/
example : 1 / Real.sqrt (matForm (exEmu τPre (9 / 10)) e₀)
    ≤ Real.sqrt (matForm (exEmu τPre (9 / 10))⁻¹ e₀) :=
  condSigma_le_margSigma (exEmu_posDef τPre_pos.ne' (by norm_num)) norm_e₀

/-- **T4(c), second half — a marginal σ below `τ` forces a conditional σ below `τ`.**
For a positive-definite `F` and a unit `e`: `√(eᵀ F⁻¹ e) < τ → 1 / √(eᵀ F e) < τ`.

Target: "so a marginal σ below τ forces a conditional σ below τ". Setting sentence:
"Conditional σ along a unit direction e is 1/sqrt(eᵀFe); marginal σ is sqrt(eᵀF⁻¹e)." -/
theorem condSigma_lt_of_margSigma_lt {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {τ : ℝ} (h : Real.sqrt (matForm F⁻¹ e) < τ) :
    1 / Real.sqrt (matForm F e) < τ :=
  lt_of_le_of_lt (condSigma_le_margSigma hF he) h

/-- Non-vacuity of `condSigma_lt_of_margSigma_lt` at `τ = τPre`, off-diagonal `1/2`, direction
`e₀` (marginal σ `= τ/√3 < τ`), every hypothesis discharged. -/
example : 1 / Real.sqrt (matForm (exEmu τPre (1 / 2)) e₀) < τPre :=
  condSigma_lt_of_margSigma_lt (exEmu_posDef τPre_pos.ne' (by norm_num)) norm_e₀
    ((margSigma_exEmu_lt_iff τPre_pos (by norm_num)).mpr (by norm_num))

/-- Sharpness of the inequality, one direction: if the unit vector `e` is an eigenvector of the
positive-definite `F` (for instance `F` diagonal and `e` a coordinate direction), then the
marginal variance equals the conditional variance, `eᵀ F⁻¹ e = 1 / (eᵀ F e)`. -/
theorem matForm_inv_eq_of_eigen {F : Matrix n n ℝ} (hF : F.PosDef) {e : EuclideanSpace ℝ n}
    (he : ‖e‖ = 1) {lam : ℝ} (heig : F *ᵥ e.ofLp = lam • e.ofLp) :
    matForm F⁻¹ e = 1 / matForm F e := by
  have hee := dotProduct_self_of_norm_eq_one he
  have ha : matForm F e = lam := by
    rw [matForm_apply, heig, dotProduct_smul, hee, smul_eq_mul, mul_one]
  have hpos : 0 < lam := ha ▸ matForm_pos hF (ne_zero_of_norm_eq_one he)
  have h1 : lam • F⁻¹ *ᵥ e.ofLp = e.ofLp := by
    rw [← Matrix.mulVec_smul, ← heig, Matrix.mulVec_mulVec, inv_mul_of_posDef hF,
      Matrix.one_mulVec]
  have hinv : F⁻¹ *ᵥ e.ofLp = lam⁻¹ • e.ofLp := by
    calc F⁻¹ *ᵥ e.ofLp = lam⁻¹ • lam • F⁻¹ *ᵥ e.ofLp := by
          rw [smul_smul, inv_mul_cancel₀ hpos.ne', one_smul]
      _ = lam⁻¹ • e.ofLp := by rw [h1]
  rw [matForm_apply, hinv, dotProduct_smul, hee, ha, smul_eq_mul, mul_one, one_div]

/-- Sharpness of the inequality, other direction: if the marginal variance equals the
conditional variance along the unit vector `e`, then `e` is an eigenvector of `F`, with
eigenvalue `eᵀ F e`. -/
theorem eigen_of_matForm_inv_eq {F : Matrix n n ℝ} (hF : F.PosDef) {e : EuclideanSpace ℝ n}
    (he : ‖e‖ = 1) (h : matForm F⁻¹ e = 1 / matForm F e) :
    F *ᵥ e.ofLp = matForm F e • e.ofLp := by
  have hee := dotProduct_self_of_norm_eq_one he
  have ha : 0 < matForm F e := matForm_pos hF (ne_zero_of_norm_eq_one he)
  set a : ℝ := matForm F e with ha_def
  set g : n → ℝ := F⁻¹ *ᵥ e.ofLp with hg
  have hFg : F *ᵥ g = e.ofLp := by
    rw [hg, Matrix.mulVec_mulVec, mul_inv_of_posDef hF, Matrix.one_mulVec]
  have h1 : e.ofLp ⬝ᵥ F *ᵥ e.ofLp = a := rfl
  have h2 : e.ofLp ⬝ᵥ g = 1 / a := h
  have h3 : g ⬝ᵥ F *ᵥ e.ofLp = 1 := by
    rw [hF.isHermitian.isSymm.dotProduct_mulVec_comm, hFg, hee]
  have h4 : g ⬝ᵥ e.ofLp = 1 / a := by rw [dotProduct_comm, h2]
  have hv : (e.ofLp - a • g) ⬝ᵥ F *ᵥ (e.ofLp - a • g) = 0 := by
    have hFv : F *ᵥ (e.ofLp - a • g) = F *ᵥ e.ofLp - a • e.ofLp := by
      rw [Matrix.mulVec_sub, Matrix.mulVec_smul, hFg]
    rw [hFv]
    simp only [sub_dotProduct, dotProduct_sub, smul_dotProduct, dotProduct_smul, smul_eq_mul,
      h1, hee, h3, h4]
    field_simp
    ring
  have hv0 : e.ofLp - a • g = 0 := by
    by_contra hne
    have hpos := hF.dotProduct_mulVec_pos hne
    rw [star_trivial, hv] at hpos
    exact lt_irrefl 0 hpos
  have hea : e.ofLp = a • g := sub_eq_zero.mp hv0
  calc F *ᵥ e.ofLp = F *ᵥ (a • g) := congrArg (F *ᵥ ·) hea
    _ = a • F *ᵥ g := Matrix.mulVec_smul _ _ _
    _ = a • e.ofLp := by rw [hFg]

/-- When do the two σ's agree? For a positive-definite `F` and a unit `e`, the marginal variance
equals the conditional variance exactly when `e` is an eigenvector of `F`. So the marginal-σ
check is as strong as the conditional one along `e` only when `F` has no cross-information
between `e` and the directions orthogonal to it. -/
theorem matForm_inv_eq_iff_eigen {F : Matrix n n ℝ} (hF : F.PosDef) {e : EuclideanSpace ℝ n}
    (he : ‖e‖ = 1) :
    matForm F⁻¹ e = 1 / matForm F e ↔ ∃ lam : ℝ, F *ᵥ e.ofLp = lam • e.ofLp :=
  ⟨fun h => ⟨_, eigen_of_matForm_inv_eq hF he h⟩, fun ⟨_, h⟩ => matForm_inv_eq_of_eigen hF he h⟩

/-- σ form of `matForm_inv_eq_of_eigen`: along a unit eigenvector `e` of the positive-definite
`F` the marginal σ equals the conditional σ, so there the two individual checks coincide. -/
theorem margSigma_eq_condSigma_of_eigen {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {lam : ℝ} (heig : F *ᵥ e.ofLp = lam • e.ofLp) :
    Real.sqrt (matForm F⁻¹ e) = 1 / Real.sqrt (matForm F e) := by
  have ha : 0 < matForm F e := matForm_pos hF (ne_zero_of_norm_eq_one he)
  rw [matForm_inv_eq_of_eigen hF he heig, Real.sqrt_div' 1 ha.le, Real.sqrt_one]

/-- The gap is generic: for a positive-definite `F` and a unit `e`, the conditional σ is
*strictly* below the marginal σ exactly when `e` is not an eigenvector of `F`. -/
theorem condSigma_lt_margSigma_iff_not_eigen {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) :
    1 / Real.sqrt (matForm F e) < Real.sqrt (matForm F⁻¹ e) ↔
      ¬ ∃ lam : ℝ, F *ᵥ e.ofLp = lam • e.ofLp := by
  have ha : 0 < matForm F e := matForm_pos hF (ne_zero_of_norm_eq_one he)
  have hle := one_div_matForm_le_matForm_inv hF he
  have h1 : 1 / Real.sqrt (matForm F e) = Real.sqrt (1 / matForm F e) := by
    rw [Real.sqrt_div' 1 ha.le, Real.sqrt_one]
  rw [h1, ← matForm_inv_eq_iff_eigen hF he]
  constructor
  · intro hlt heq
    rw [heq] at hlt
    exact lt_irrefl _ hlt
  · intro hne
    exact Real.sqrt_lt_sqrt (one_div_pos.mpr ha).le (lt_of_le_of_ne hle (Ne.symm hne))

/-- In dimension one every vector is an eigenvector, so the marginal variance equals the
conditional variance: a gap between the two σ's needs at least two dimensions. -/
theorem matForm_inv_eq_of_unique [Unique n] {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) : matForm F⁻¹ e = 1 / matForm F e := by
  refine matForm_inv_eq_of_eigen hF he (lam := F default default) ?_
  ext i
  rw [Unique.eq_default i]
  simp [Matrix.mulVec, dotProduct]

/-- σ form of `matForm_inv_eq_of_unique`: in dimension one the marginal σ equals the conditional
σ, so there the marginal-σ check and the conditional-σ check are the same check. -/
theorem margSigma_eq_condSigma_of_unique [Unique n] {F : Matrix n n ℝ} (hF : F.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) :
    Real.sqrt (matForm F⁻¹ e) = 1 / Real.sqrt (matForm F e) := by
  have ha : 0 < matForm F e := matForm_pos hF (ne_zero_of_norm_eq_one he)
  rw [matForm_inv_eq_of_unique hF he, Real.sqrt_div' 1 ha.le, Real.sqrt_one]

/-! ### Coordinate directions

Along the `i`-th basis vector the two σ's are read off the diagonals: the conditional σ of
parameter `i` is `1 / √(F i i)` and its marginal σ is `√(F⁻¹ i i)`. -/

/-- The `i`-th basis vector of Euclidean space. -/
def eDir (i : n) : EuclideanSpace ℝ n := EuclideanSpace.single i 1

/-- `eDir i` is a unit vector. -/
theorem norm_eDir (i : n) : ‖eDir i‖ = 1 := by
  simp [eDir]

/-- For `n = Fin 2`, `i = 0` the basis vector is `e₀`. -/
theorem eDir_fin_two : eDir (0 : Fin 2) = e₀ := by
  ext a
  fin_cases a <;> simp [eDir, e₀]

/-- `eᵢᵀ F eᵢ = F i i`: the quadratic form along a coordinate direction is the diagonal entry. -/
theorem matForm_eDir (F : Matrix n n ℝ) (i : n) : matForm F (eDir i) = F i i := by
  simp [eDir]

/-- The diagonal of a positive-definite matrix is positive, so the conditional σ of a
parameter, `1 / √(F i i)`, never divides by zero. -/
theorem diag_pos {F : Matrix n n ℝ} (hF : F.PosDef) (i : n) : 0 < F i i := by
  have h := matForm_pos hF (ne_zero_of_norm_eq_one (norm_eDir i))
  rwa [matForm_eDir] at h

/-- **T4(c), second half — the inequality on the diagonals.** For a positive-definite `F` and
every parameter `i`, `1 / F i i ≤ F⁻¹ i i`: the diagonal of the inverse Fisher matrix (marginal
variance of parameter `i`) is at least the reciprocal of the diagonal of the Fisher matrix
(conditional variance of parameter `i`).

Target: "for a positive-definite matrix F and unit e, eᵀF⁻¹e ≥ 1/(eᵀFe)", at `e = eᵢ`. -/
theorem one_div_diag_le_inv_diag {F : Matrix n n ℝ} (hF : F.PosDef) (i : n) :
    1 / F i i ≤ F⁻¹ i i := by
  have h := one_div_matForm_le_matForm_inv hF (norm_eDir i)
  rwa [matForm_eDir, matForm_eDir] at h

/-- σ form on the diagonals: for a positive-definite `F`, the conditional σ of parameter `i`
is at most its marginal σ, `1 / √(F i i) ≤ √(F⁻¹ i i)`. -/
theorem condSigma_diag_le_margSigma_diag {F : Matrix n n ℝ} (hF : F.PosDef) (i : n) :
    1 / Real.sqrt (F i i) ≤ Real.sqrt (F⁻¹ i i) := by
  have h := condSigma_le_margSigma hF (norm_eDir i)
  rwa [matForm_eDir, matForm_eDir] at h

/-- Non-vacuity of `one_div_diag_le_inv_diag` at `F = [[1, 1/2], [1/2, 1]]`, parameter `0`. -/
example : 1 / (exEmu 2 (1 / 2)) 0 0 ≤ (exEmu 2 (1 / 2))⁻¹ 0 0 :=
  one_div_diag_le_inv_diag (exEmu_posDef (by norm_num) (by norm_num)) 0

end Inequality

/-! ## 3. On an exact null: the marginal-σ check implies INVENTED -/

section ExactNull

section Forms

variable {V : Type*} [NormedAddCommGroup V]

/-- On a unit exact null `e` of the box (`qb e = 0`), the INVENTED inequality tested in the
single direction `x = e` is exactly "conditional σ of the emulator along `e` is below `τ`".

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f."
The hypothesis `0 < qe e` keeps `1 / √(qe e)` away from the junk value `1 / 0 = 0`. -/
theorem rule_at_null_iff_condSigma_lt {c τ : ℝ} (hτ : 0 < τ) {qe qb : V → ℝ} {e : V}
    (he : ‖e‖ = 1) (hnull : qb e = 0) (hpos : 0 < qe e) :
    qe e > qb e / c + ‖e‖ ^ 2 / τ ^ 2 ↔ 1 / Real.sqrt (qe e) < τ := by
  have hs : 0 < Real.sqrt (qe e) := Real.sqrt_pos.mpr hpos
  rw [hnull, he, zero_div, zero_add, one_pow, gt_iff_lt, div_lt_comm₀ hs hτ,
    Real.lt_sqrt (by positivity), _root_.one_div_pow]

/-- On a unit exact null `e` of the box, emulator information above `1/τ²` along `e` is
INVENTED (the witness direction is `e` itself). -/
theorem invented_of_lt_form {c τ : ℝ} {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hnull : qb e = 0) (h : 1 / τ ^ 2 < qe e) : Invented c τ qe qb := by
  refine ⟨e, ?_⟩
  rw [hnull, he, zero_div, zero_add, one_pow]
  exact h

/-- On a unit exact null `e` of the box, a conditional σ of the emulator below `τ` is INVENTED.
(`0 < qe e` keeps `1 / √(qe e)` away from the junk value `1 / 0 = 0`.) -/
theorem invented_of_condSigma_lt {c τ : ℝ} {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hnull : qb e = 0) (hpos : 0 < qe e) (h : 1 / Real.sqrt (qe e) < τ) :
    Invented c τ qe qb := by
  have hs : 0 < Real.sqrt (qe e) := Real.sqrt_pos.mpr hpos
  have hτ : 0 < τ := lt_trans (one_div_pos.mpr hs) h
  exact ⟨e, (rule_at_null_iff_condSigma_lt hτ he hnull hpos).mpr h⟩

end Forms

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Variance form of `invented_of_margSigma_lt`: on a unit exact null `e` of the box, a marginal
variance `eᵀ F_emu⁻¹ e` below `τ²` is INVENTED. (`τ` enters only through `τ²`; for `τ > 0` the
hypothesis is the same as "marginal σ below `τ`".) -/
theorem invented_of_margVar_lt {Fe : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb e = 0)
    {c τ : ℝ} (h : matForm Fe⁻¹ e < τ ^ 2) : Invented c τ (matForm Fe) qb := by
  have ha : 0 < matForm Fe e := matForm_pos hFe (ne_zero_of_norm_eq_one he)
  have h1 : 1 / matForm Fe e < τ ^ 2 :=
    lt_of_le_of_lt (one_div_matForm_le_matForm_inv hFe he) h
  have hτ2 : 0 < τ ^ 2 := lt_trans (one_div_pos.mpr ha) h1
  have h2 : 1 < τ ^ 2 * matForm Fe e := (div_lt_iff₀ ha).mp h1
  refine invented_of_lt_form he hnull ?_
  rw [div_lt_iff₀ hτ2]
  linarith

/-- **T4(c), second half — the marginal-σ check implies the matrix rule on an exact null.**
Let `Fe` be a positive-definite emulator Fisher matrix and `e` a unit vector that is an exact
null of the box (`qb e = 0`, i.e. `eᵀ F_box e = 0`, "σ_box infinite"). If the marginal σ of the
emulator along `e`, `√(eᵀ Fe⁻¹ e)`, is below `τ`, then the matrix rule flags INVENTED:
`F_emu ⋠ F_box / c + I / τ²`.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." and "Exact nulls,
checked individually: INVENTED if σ_emu(e_R) < σ_f." Target: "a marginal σ below τ forces a
conditional σ below τ and therefore Invented [on an exact null of the box]".

Hypotheses. `c` is arbitrary, because on an exact null the box term `qb e / c` is `0 / c = 0`
whatever the structural factor is (the pre-registered reading on a null does not mention 0.64).
The meaningful range is `c > 0`, where no division convention is involved; for `c = 0` the rule
itself is degenerate (Lean reads `qb x / 0` as `0`) and the statement carries no content.
`0 < τ` is not assumed because it follows from `√(…) < τ`. `qb` is any box form with
`qb e = 0`; see `invented_of_margSigma_lt_of_mulVec` for a box Fisher matrix with
`F_box e = 0` and `invented_of_margSigma_lt_of_jacobian` for a box Jacobian with `J e = 0`.
`Fe.PosDef` is the target's "positive-definite matrix F"; it also keeps `Fe⁻¹` and both σ's
away from junk values. Changed vs target: nothing. -/
theorem invented_of_margSigma_lt {Fe : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb e = 0)
    {c τ : ℝ} (h : Real.sqrt (matForm Fe⁻¹ e) < τ) : Invented c τ (matForm Fe) qb :=
  invented_of_margVar_lt hFe he hnull (Real.lt_sq_of_sqrt_lt h)

/-- The pre-registered instance `c = 0.64`, `τ = σ_f = ln 1.5` of `invented_of_margSigma_lt`. -/
theorem invented_of_margSigma_lt_pre {Fe : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb e = 0)
    (h : Real.sqrt (matForm Fe⁻¹ e) < τPre) : Invented cPre τPre (matForm Fe) qb :=
  invented_of_margSigma_lt hFe he hnull h

/-- `invented_of_margSigma_lt` with the box given by its Fisher matrix `Fb` and the exact null
given as a null vector, `F_box e = 0`. -/
theorem invented_of_margSigma_lt_of_mulVec {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) (hnull : Fb *ᵥ e.ofLp = 0)
    {c τ : ℝ} (h : Real.sqrt (matForm Fe⁻¹ e) < τ) :
    Invented c τ (matForm Fe) (matForm Fb) :=
  invented_of_margSigma_lt hFe he (by rw [matForm_apply, hnull, dotProduct_zero]) h

/-- `invented_of_margSigma_lt` with the box given by its Jacobian `J` (so `F_box = JᵀJ`) and
the exact null given as `J e = 0`. -/
theorem invented_of_margSigma_lt_of_jacobian {W : Type*} [NormedAddCommGroup W]
    [NormedSpace ℝ W] {Fe : Matrix n n ℝ} (hFe : Fe.PosDef) {e : EuclideanSpace ℝ n}
    (he : ‖e‖ = 1) {J : EuclideanSpace ℝ n →L[ℝ] W} (hnull : J e = 0)
    {c τ : ℝ} (h : Real.sqrt (matForm Fe⁻¹ e) < τ) :
    Invented c τ (matForm Fe) (fisherForm J) := by
  have hJ : fisherForm J e = 0 := by
    rw [fisherForm_apply, hnull, norm_zero, zero_pow two_ne_zero]
  exact invented_of_margSigma_lt hFe he hJ h

/-- Non-vacuity of `invented_of_margSigma_lt` at the pre-registered constants: emulator Fisher
matrix `(4/τ²) · [[1, 1/2], [1/2, 1]]`, box Fisher matrix `diag(0, 1)`, exact null `e₀`. The
marginal σ along `e₀` is `τ/√3 < τ`. Every hypothesis is discharged. -/
example : Invented cPre τPre (matForm (exEmu τPre (1 / 2))) (matForm (exBox 1)) :=
  invented_of_margSigma_lt_pre (exEmu_posDef τPre_pos.ne' (by norm_num)) norm_e₀
    (matForm_exBox_e₀ 1) ((margSigma_exEmu_lt_iff τPre_pos (by norm_num)).mpr (by norm_num))

/-- The same with the box given by a Jacobian: `J` is the projection on coordinate 1, so that
`J e₀ = 0` and `fisherForm J e₀ = 0`. -/
example : Invented cPre τPre (matForm (exEmu τPre (1 / 2)))
    (fisherForm (EuclideanSpace.proj (1 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)) :=
  invented_of_margSigma_lt_pre (exEmu_posDef τPre_pos.ne' (by norm_num)) norm_e₀
    (by simp [fisherForm, e₀]) ((margSigma_exEmu_lt_iff τPre_pos (by norm_num)).mpr (by norm_num))

/-- **T4(c), second half — the individual check on a parameter, marginal σ.** If parameter `i`
is an exact null of the box (`qb eᵢ = 0`; for a box Fisher matrix `Fb` this is `Fb i i = 0`,
see `matForm_eDir`) and the marginal σ of the emulator for parameter `i`, the square root of
the `i`-th diagonal entry of `Fe⁻¹`, is below `τ`, then the matrix rule flags INVENTED.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." This is
that check with `σ_emu(e_R)` read as the marginal σ of the parameter `R`; it is sound. -/
theorem invented_of_margSigma_diag_lt {Fe : Matrix n n ℝ} (hFe : Fe.PosDef) (i : n)
    {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb (eDir i) = 0) {c τ : ℝ}
    (h : Real.sqrt (Fe⁻¹ i i) < τ) : Invented c τ (matForm Fe) qb := by
  refine invented_of_margSigma_lt hFe (norm_eDir i) hnull ?_
  rwa [matForm_eDir]

/-- The individual check on a parameter, conditional σ: if parameter `i` is an exact null of
the box and the conditional σ of the emulator for parameter `i`, `1 / √(Fe i i)`, is below `τ`,
then the matrix rule flags INVENTED. Only `0 < Fe i i` is needed (it keeps `1 / √(Fe i i)` away
from the junk value `1 / 0 = 0`).

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." This is
that check with `σ_emu(e_R)` read as the conditional σ; by `rule_at_null_iff_condSigma_lt` it
is exactly the matrix rule tested in the direction `e_R`. -/
theorem invented_of_condSigma_diag_lt {Fe : Matrix n n ℝ} {i : n} (hpos : 0 < Fe i i)
    {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb (eDir i) = 0) {c τ : ℝ}
    (h : 1 / Real.sqrt (Fe i i) < τ) : Invented c τ (matForm Fe) qb := by
  refine invented_of_condSigma_lt (norm_eDir i) hnull ?_ ?_
  · rwa [matForm_eDir]
  · rwa [matForm_eDir]

/-- Non-vacuity of `invented_of_margSigma_diag_lt` at the pre-registered constants: emulator
`(4/τ²) · [[1, 1/2], [1/2, 1]]`, box `diag(0, 1)`, parameter `0`. Every hypothesis is
discharged. -/
example : Invented cPre τPre (matForm (exEmu τPre (1 / 2))) (matForm (exBox 1)) := by
  refine invented_of_margSigma_diag_lt (exEmu_posDef τPre_pos.ne' (by norm_num)) 0 ?_ ?_
  · rw [eDir_fin_two]
    exact matForm_exBox_e₀ 1
  · rw [← matForm_eDir (exEmu τPre (1 / 2))⁻¹ 0, eDir_fin_two]
    exact (margSigma_exEmu_lt_iff τPre_pos (by norm_num)).mpr (by norm_num)

/-- **T4(c), second half — pass form.** If the emulator is not INVENTED, then at every unit
exact null `e` of the box `τ ≤ conditional σ ≤ marginal σ`: the pre-registered reading
"On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." holds for both readings of `σ_emu`, and
the conditional one is the binding one. (`Fe` positive definite, so neither σ is a junk
value.) -/
theorem sigma_ge_of_not_invented {Fe : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb e = 0)
    {c τ : ℝ} (h : ¬ Invented c τ (matForm Fe) qb) :
    τ ≤ 1 / Real.sqrt (matForm Fe e) ∧
      1 / Real.sqrt (matForm Fe e) ≤ Real.sqrt (matForm Fe⁻¹ e) :=
  ⟨not_lt.mp fun hlt =>
      h (invented_of_condSigma_lt he hnull (matForm_pos hFe (ne_zero_of_norm_eq_one he)) hlt),
    condSigma_le_margSigma hFe he⟩

/-- Non-vacuity of `sigma_ge_of_not_invented` at the pre-registered constants: the emulator
Fisher matrix `(1/τ²) · I` (`= exEmu (2τ) 0`) against the box `diag(0, 1)` is not INVENTED, and
its σ along the exact null `e₀` is exactly `τ` in both readings. -/
example : τPre ≤ 1 / Real.sqrt (matForm (exEmu (2 * τPre) 0) e₀) ∧
    1 / Real.sqrt (matForm (exEmu (2 * τPre) 0) e₀)
      ≤ Real.sqrt (matForm (exEmu (2 * τPre) 0)⁻¹ e₀) := by
  have hτ := τPre_pos
  refine sigma_ge_of_not_invented (c := cPre) (qb := matForm (exBox 1))
    (exEmu_posDef (by positivity) (by norm_num)) norm_e₀ (matForm_exBox_e₀ 1) ?_
  rw [not_invented_iff]
  intro x
  rw [matForm_exEmu, matForm_exBox, norm_sq_fin_two]
  have h1 : 4 / (2 * τPre) ^ 2 * (x 0 ^ 2 + 2 * 0 * x 0 * x 1 + x 1 ^ 2)
      = (x 0 ^ 2 + x 1 ^ 2) / τPre ^ 2 := by
    field_simp
    ring
  have h2 : 0 ≤ 1 * x 1 ^ 2 / cPre := by
    have := cPre_pos
    positivity
  linarith

/-- The mirror image: if `e` is a unit exact null of the *emulator* (`qe e = 0`) and the
marginal σ of a positive-definite *box* Fisher matrix along `e` is below `τ`, then LOST. -/
theorem lost_of_margSigma_lt {Fb : Matrix n n ℝ} (hFb : Fb.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {qe : EuclideanSpace ℝ n → ℝ} (hnull : qe e = 0)
    {c τ : ℝ} (h : Real.sqrt (matForm Fb⁻¹ e) < τ) : Lost c τ qe (matForm Fb) :=
  invented_of_margSigma_lt hFb he hnull h

/-- The marginal-σ check misses generically. Let `Fe` be a positive-definite emulator Fisher
matrix and `e` a unit exact null of the box that is *not* an eigenvector of `Fe` (the emulator
has cross-information between `e` and the other directions). Then there is a threshold `τ > 0`
(namely the marginal σ itself) at which the matrix rule flags INVENTED while the marginal-σ
check at `e` does not. Sections 4 and 5 give such configurations at any prescribed `τ`. -/
theorem exists_tau_invented_not_margSigma_lt {Fe : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) {qb : EuclideanSpace ℝ n → ℝ} (hnull : qb e = 0)
    (hne : ¬ ∃ lam : ℝ, Fe *ᵥ e.ofLp = lam • e.ofLp) (c : ℝ) :
    ∃ τ : ℝ, 0 < τ ∧ Invented c τ (matForm Fe) qb ∧ ¬ Real.sqrt (matForm Fe⁻¹ e) < τ :=
  ⟨Real.sqrt (matForm Fe⁻¹ e),
    Real.sqrt_pos.mpr (matForm_inv_pos hFe (ne_zero_of_norm_eq_one he)),
    invented_of_condSigma_lt he hnull (matForm_pos hFe (ne_zero_of_norm_eq_one he))
      ((condSigma_lt_margSigma_iff_not_eigen hFe he).mpr hne),
    lt_irrefl _⟩

/-- Non-vacuity of `exists_tau_invented_not_margSigma_lt`: `e₀` is not an eigenvector of
`[[1, 1/2], [1/2, 1]]` (`= exEmu 2 (1/2)`), box `diag(0, 1)`, `c = 0.64`. -/
example : ∃ τ : ℝ, 0 < τ ∧ Invented cPre τ (matForm (exEmu 2 (1 / 2))) (matForm (exBox 1)) ∧
    ¬ Real.sqrt (matForm (exEmu 2 (1 / 2))⁻¹ e₀) < τ := by
  refine exists_tau_invented_not_margSigma_lt (exEmu_posDef (by norm_num) (by norm_num)) norm_e₀
    (matForm_exBox_e₀ 1) ?_ cPre
  rintro ⟨lam, h⟩
  have h1 := congrFun h 1
  norm_num [exEmu, e₀, Matrix.mulVec, dotProduct, Fin.sum_univ_two] at h1

end ExactNull

/-! ## 4. The converse fails -/

section Converse

/-- Every member of the family is flagged by the matrix rule against any box for which `e₀` is
an exact null: the witness is `e₀`, where the emulator information is `4/τ² > 1/τ²`.
(For `ρ² < 1` the member is a legitimate Fisher matrix, `exEmu_posDef`.) -/
theorem invented_exEmu {τ : ℝ} (hτ : 0 < τ) (ρ c : ℝ) {qb : EuclideanSpace ℝ (Fin 2) → ℝ}
    (hnull : qb e₀ = 0) : Invented c τ (matForm (exEmu τ ρ)) qb := by
  refine invented_of_lt_form norm_e₀ hnull ?_
  rw [matForm_exEmu_e₀]
  have h : 0 < τ ^ 2 := by positivity
  rw [div_lt_div_iff_of_pos_right h]
  norm_num

/-- With off-diagonal `9/10` the marginal variance along `e₀` is `(25/19) τ² ≥ τ²`. -/
theorem matForm_exEmu_inv_e₀_nine_tenths {τ : ℝ} (hτ : τ ≠ 0) :
    matForm (exEmu τ (9 / 10))⁻¹ e₀ = 25 / 19 * τ ^ 2 := by
  rw [matForm_exEmu_inv_e₀ hτ (by norm_num)]
  ring

/-- The explicit counterexample, for every `τ > 0`, every `c` and every `b ≥ 0`:
emulator Fisher matrix `Fe = (4/τ²) · [[1, 9/10], [9/10, 1]]` (positive definite), box Fisher
matrix `diag(0, b)` (positive semidefinite; `b = 0` is the zero box), exact null `e₀ = (1, 0)`.
The conditional σ of the emulator along `e₀` is `τ/2 < τ`, so the matrix rule flags INVENTED,
but the marginal variance along `e₀` is `(25/19) τ²`, so the marginal σ is `≥ τ` and a
marginal-σ check at `e₀` does not flag. -/
theorem counterexample_explicit {τ : ℝ} (hτ : 0 < τ) (c : ℝ) {b : ℝ} (hb : 0 ≤ b) :
    (exEmu τ (9 / 10)).PosDef ∧ (exBox b).PosSemidef ∧ ‖e₀‖ = 1 ∧ matForm (exBox b) e₀ = 0 ∧
      1 / Real.sqrt (matForm (exEmu τ (9 / 10)) e₀) = τ / 2 ∧
      Invented c τ (matForm (exEmu τ (9 / 10))) (matForm (exBox b)) ∧
      matForm (exEmu τ (9 / 10))⁻¹ e₀ = 25 / 19 * τ ^ 2 ∧
      τ ≤ Real.sqrt (matForm (exEmu τ (9 / 10))⁻¹ e₀) := by
  refine ⟨exEmu_posDef hτ.ne' (by norm_num), exBox_posSemidef hb, norm_e₀,
    matForm_exBox_e₀ b, condSigma_exEmu hτ _, invented_exEmu hτ _ c (matForm_exBox_e₀ b),
    matForm_exEmu_inv_e₀_nine_tenths hτ.ne', ?_⟩
  rw [Real.le_sqrt' hτ, matForm_exEmu_inv_e₀_nine_tenths hτ.ne']
  nlinarith [sq_nonneg τ]

/-- **T4(c), second half — not conversely.** For every `τ > 0` and every `c` there are a
positive-definite emulator Fisher matrix `Fe`, a positive-semidefinite box Fisher matrix `Fb`
and a unit exact null `e` of the box such that

* the conditional σ of the emulator along `e` is below `τ`, so the matrix rule flags INVENTED;
* at *every* unit exact null `e'` of the box the marginal σ of the emulator is `≥ τ`, so a
  marginal-σ check on the exact nulls flags nothing.

Hence a marginal-σ check alone is strictly weaker than the matrix rule. Pre-registration:
"Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." (justified by the matrix rule
when σ_emu is the conditional σ; incomplete when it is the marginal σ). Target: "and the
converse fails, i.e. a marginal-σ check alone is weaker than the matrix rule".

Witness: `Fe = (4/τ²) · [[1, 9/10], [9/10, 1]]`, `Fb = diag(0, 1)`, `e = (1, 0)`
(`counterexample_explicit`). The box is `diag(0, 1)` and not the zero matrix so that `±e` are
its only unit exact nulls. `0 < τ` is needed (for `τ ≤ 0` no conditional σ is below `τ`). -/
theorem converse_fails {τ : ℝ} (hτ : 0 < τ) (c : ℝ) :
    ∃ (Fe Fb : Matrix (Fin 2) (Fin 2) ℝ) (e : EuclideanSpace ℝ (Fin 2)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) < τ ∧
      Invented c τ (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 2), ‖e'‖ = 1 → matForm Fb e' = 0 →
        τ ≤ Real.sqrt (matForm Fe⁻¹ e') := by
  refine ⟨exEmu τ (9 / 10), exBox 1, e₀, exEmu_posDef hτ.ne' (by norm_num),
    exBox_posSemidef zero_le_one, norm_e₀, matForm_exBox_e₀ 1, ?_,
    invented_exEmu hτ _ c (matForm_exBox_e₀ 1), ?_⟩
  · rw [condSigma_exEmu hτ]
    linarith
  · intro e' he' hnull
    have h4 : (0 : ℝ) < 4 * (1 - (9 / 10) ^ 2) := by norm_num
    rw [matForm_exEmu_inv_of_null hτ.ne' (by norm_num) one_ne_zero he' hnull,
      Real.le_sqrt' hτ, le_div_iff₀ h4]
    nlinarith [sq_nonneg τ]

/-- The pre-registered instance `c = 0.64`, `τ = σ_f = ln 1.5` of `converse_fails`. -/
theorem converse_fails_pre :
    ∃ (Fe Fb : Matrix (Fin 2) (Fin 2) ℝ) (e : EuclideanSpace ℝ (Fin 2)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) < τPre ∧
      Invented cPre τPre (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 2), ‖e'‖ = 1 → matForm Fb e' = 0 →
        τPre ≤ Real.sqrt (matForm Fe⁻¹ e') :=
  converse_fails τPre_pos cPre

/-- For every `K` there is an off-diagonal `ρ` with `3/4 ≤ ρ² < 1` and `K² · 4(1 − ρ²) ≤ 1`. -/
theorem exists_rho (K : ℝ) :
    ∃ ρ : ℝ, 3 / 4 ≤ ρ ^ 2 ∧ ρ ^ 2 < 1 ∧ K ^ 2 * (4 * (1 - ρ ^ 2)) ≤ 1 := by
  set M : ℝ := max |K| 1 with hM
  have hM1 : 1 ≤ M := le_max_right _ _
  have hMK : |K| ≤ M := le_max_left _ _
  have hK2 : K ^ 2 ≤ M ^ 2 := by
    rw [← sq_abs K]
    exact pow_le_pow_left₀ (abs_nonneg K) hMK 2
  have hM2 : 1 ≤ M ^ 2 := by nlinarith
  set δ : ℝ := 1 / (8 * M ^ 2) with hδ
  have hδM : 8 * M ^ 2 * δ = 1 := by
    rw [hδ]
    field_simp
  have hδpos : 0 < δ := by
    rw [hδ]
    positivity
  have hδle : δ ≤ 1 / 8 := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hM2) hδpos.le]
  have h2 : 0 ≤ 4 * (1 - (1 - δ) ^ 2) := by nlinarith
  have h1 : M ^ 2 * (4 * (1 - (1 - δ) ^ 2)) ≤ 1 := by nlinarith [sq_nonneg (M * δ)]
  refine ⟨1 - δ, by nlinarith, by nlinarith, ?_⟩
  calc K ^ 2 * (4 * (1 - (1 - δ) ^ 2)) ≤ M ^ 2 * (4 * (1 - (1 - δ) ^ 2)) := by gcongr
    _ ≤ 1 := h1

/-- **T4(c), second half — the marginal-σ check is arbitrarily blind.** No safety factor
repairs the marginal check: for every `τ > 0`, every `c` and every `K` there are a
positive-definite emulator Fisher matrix `Fe`, a positive-semidefinite box Fisher matrix `Fb`
and a unit exact null `e` of the box such that the conditional σ of the emulator along `e` is
exactly `τ/2` (so the matrix rule flags INVENTED), while at every unit exact null `e'` of the
box the marginal σ is at least `K τ`.

`τ/2` is the level of the positive control of the pre-registration, S7 (iii), when its
`σ_emu(e_R)` is read as the conditional σ: "A planted leak, box DFe × (R_PICPOC/R0)^ε, is
flagged by every gated G-c statistic at the ε giving σ_emu(e_R) = σ_f/2". Witness:
`Fe = (4/τ²) · [[1, ρ], [ρ, 1]]` with `ρ` close to 1, `Fb = diag(0, 1)`, `e = (1, 0)`. -/
theorem marginal_check_arbitrarily_blind {τ : ℝ} (hτ : 0 < τ) (K c : ℝ) :
    ∃ (Fe Fb : Matrix (Fin 2) (Fin 2) ℝ) (e : EuclideanSpace ℝ (Fin 2)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) = τ / 2 ∧
      Invented c τ (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 2), ‖e'‖ = 1 → matForm Fb e' = 0 →
        K * τ ≤ Real.sqrt (matForm Fe⁻¹ e') := by
  obtain ⟨ρ, -, hρ, hK⟩ := exists_rho K
  refine ⟨exEmu τ ρ, exBox 1, e₀, exEmu_posDef hτ.ne' hρ, exBox_posSemidef zero_le_one, norm_e₀,
    matForm_exBox_e₀ 1, condSigma_exEmu hτ ρ, invented_exEmu hτ ρ c (matForm_exBox_e₀ 1), ?_⟩
  intro e' he' hnull
  have h4 : 0 < 4 * (1 - ρ ^ 2) := by linarith
  rw [matForm_exEmu_inv_of_null hτ.ne' hρ one_ne_zero he' hnull]
  apply Real.le_sqrt_of_sq_le
  rw [le_div_iff₀ h4]
  calc (K * τ) ^ 2 * (4 * (1 - ρ ^ 2)) = τ ^ 2 * (K ^ 2 * (4 * (1 - ρ ^ 2))) := by ring
    _ ≤ τ ^ 2 * 1 := by gcongr
    _ = τ ^ 2 := mul_one _

/-- Non-vacuity of `marginal_check_arbitrarily_blind` at the pre-registered constants and
`K = 10`: the marginal σ is at least ten range widths although the matrix rule flags. -/
example :
    ∃ (Fe Fb : Matrix (Fin 2) (Fin 2) ℝ) (e : EuclideanSpace ℝ (Fin 2)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) = τPre / 2 ∧
      Invented cPre τPre (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 2), ‖e'‖ = 1 → matForm Fb e' = 0 →
        10 * τPre ≤ Real.sqrt (matForm Fe⁻¹ e') :=
  marginal_check_arbitrarily_blind τPre_pos 10 cPre

end Converse

/-! ## 5. The converse fails in every dimension ≥ 2

The same counterexample on any finite index type `n` with two distinct coordinates `i ≠ j`.
No inverse is computed: the marginal variance is bounded from below by the Cauchy–Schwarz
inequality `sq_dotProduct_le` with a well-chosen test direction. -/

section GeneralDim

section Raw

variable {n : Type*} [Fintype n]

/-- One squared coordinate is at most the squared length. -/
theorem sq_le_dotProduct_self (i : n) (x : n → ℝ) : x i ^ 2 ≤ x ⬝ᵥ x := by
  have h : x i * x i ≤ ∑ k, x k * x k :=
    Finset.single_le_sum (f := fun k => x k * x k) (fun k _ => mul_self_nonneg (x k))
      (Finset.mem_univ i)
  rw [sq]
  exact h

/-- Two distinct squared coordinates are together at most the squared length. -/
theorem sq_add_sq_le_dotProduct_self [DecidableEq n] {i j : n} (hij : i ≠ j) (x : n → ℝ) :
    x i ^ 2 + x j ^ 2 ≤ x ⬝ᵥ x := by
  have h : ∑ k ∈ ({i, j} : Finset n), x k * x k ≤ ∑ k, x k * x k :=
    Finset.sum_le_univ_sum_of_nonneg (fun k => mul_self_nonneg (x k))
  rw [Finset.sum_pair hij] at h
  rw [sq, sq]
  exact h

/-- A nonzero real vector has positive squared length. -/
theorem dotProduct_self_pos_of_ne_zero {x : n → ℝ} (hx : x ≠ 0) : 0 < x ⬝ᵥ x := by
  have h := dotProduct_self_star_pos_iff.mpr hx
  rwa [star_trivial] at h

end Raw

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- The emulator Fisher matrix of the general-dimension family,
`(4/τ²) · (I + ρ (E_ij + E_ji))`. For `i ≠ j` (the only case used): every coordinate alone
carries the information `4/τ²`, and the coordinates `i` and `j` are coupled by the off-diagonal
entry `(4/τ²) ρ`. For `n = Fin 2`, `i = 0`, `j = 1` it is `exEmu τ ρ` (`dimEmu_fin_two`). -/
def dimEmu (i j : n) (τ ρ : ℝ) : Matrix n n ℝ :=
  (4 / τ ^ 2) • (1 + ρ • (Matrix.single i j 1 + Matrix.single j i 1))

/-- The box Fisher matrix of the general-dimension family, `I − E_ii`: coordinate `i` is an
exact null of the box and every other coordinate carries the information `1`. For `n = Fin 2`,
`i = 0` it is `exBox 1` (`dimBox_fin_two`). -/
def dimBox (i : n) : Matrix n n ℝ :=
  1 - Matrix.single i i 1

/-- The quadratic form of `dimEmu i j τ ρ` is `x ↦ (4/τ²)(xᵀx + 2ρ xᵢ xⱼ)`. -/
theorem dimEmu_form (i j : n) (τ ρ : ℝ) (x : n → ℝ) :
    x ⬝ᵥ dimEmu i j τ ρ *ᵥ x = 4 / τ ^ 2 * (x ⬝ᵥ x + 2 * ρ * x i * x j) := by
  simp only [dimEmu, Matrix.smul_mulVec, Matrix.add_mulVec, Matrix.one_mulVec,
    Matrix.single_mulVec_eq, dotProduct_smul, dotProduct_add, dotProduct_single, smul_eq_mul,
    one_mul, mul_one]
  ring

/-- The quadratic form of `dimBox i` is `x ↦ xᵀx − xᵢ²`. -/
theorem dimBox_form (i : n) (x : n → ℝ) : x ⬝ᵥ dimBox i *ᵥ x = x ⬝ᵥ x - x i ^ 2 := by
  simp only [dimBox, Matrix.sub_mulVec, Matrix.one_mulVec, Matrix.single_mulVec_eq,
    dotProduct_sub, dotProduct_smul, dotProduct_single, smul_eq_mul, one_mul, mul_one]
  ring

omit [Fintype n] in
/-- `dimEmu i j τ ρ` is symmetric. -/
theorem dimEmu_isHermitian (i j : n) (τ ρ : ℝ) : (dimEmu i j τ ρ).IsHermitian := by
  rw [Matrix.isHermitian_iff_isSymm]
  refine Matrix.IsSymm.smul (Matrix.IsSymm.add Matrix.isSymm_one (Matrix.IsSymm.smul ?_ ρ)) _
  unfold Matrix.IsSymm
  rw [Matrix.transpose_add, Matrix.transpose_single, Matrix.transpose_single, add_comm]

omit [Fintype n] in
/-- `dimBox i` is symmetric. -/
theorem dimBox_isHermitian (i : n) : (dimBox i).IsHermitian := by
  rw [Matrix.isHermitian_iff_isSymm]
  refine Matrix.IsSymm.sub Matrix.isSymm_one ?_
  unfold Matrix.IsSymm
  rw [Matrix.transpose_single]

/-- `dimEmu i j τ ρ` is a legitimate nonsingular Fisher matrix (symmetric positive definite)
for `i ≠ j`, `τ ≠ 0` and `|ρ| < 1`. -/
theorem dimEmu_posDef {i j : n} (hij : i ≠ j) {τ ρ : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1) :
    (dimEmu i j τ ρ).PosDef := by
  refine Matrix.PosDef.of_dotProduct_mulVec_pos (dimEmu_isHermitian i j τ ρ) ?_
  intro x hx
  rw [star_trivial, dimEmu_form]
  have hxx : 0 < x ⬝ᵥ x := dotProduct_self_pos_of_ne_zero hx
  have h1 := sq_add_sq_le_dotProduct_self hij x
  have h0 : 0 < 4 / τ ^ 2 := by positivity
  have h2 : 0 < x ⬝ᵥ x + 2 * ρ * x i * x j := by
    rcases eq_or_ne (x j) 0 with h | h
    · rw [h, mul_zero, add_zero]
      exact hxx
    · have h3 : 0 < x j ^ 2 := by positivity
      have h4 : 0 < (1 - ρ ^ 2) * x j ^ 2 := mul_pos (by linarith) h3
      nlinarith [sq_nonneg (x i + ρ * x j)]
  exact mul_pos h0 h2

/-- `dimBox i` is a legitimate Fisher matrix (symmetric positive semidefinite). -/
theorem dimBox_posSemidef (i : n) : (dimBox i).PosSemidef := by
  refine Matrix.PosSemidef.of_dotProduct_mulVec_nonneg (dimBox_isHermitian i) ?_
  intro x
  rw [star_trivial, dimBox_form]
  have := sq_le_dotProduct_self i x
  linarith

/-- The emulator information along `eDir i` is `4/τ²` (conditional variance `τ²/4`). -/
theorem matForm_dimEmu_eDir {i j : n} (hij : i ≠ j) (τ ρ : ℝ) :
    matForm (dimEmu i j τ ρ) (eDir i) = 4 / τ ^ 2 := by
  rw [matForm_apply, dimEmu_form]
  simp [eDir, hij.symm]

/-- `eDir i` is an exact null of the box `dimBox i`. -/
theorem matForm_dimBox_eDir (i : n) : matForm (dimBox i) (eDir i) = 0 := by
  rw [matForm_apply, dimBox_form]
  simp [eDir]

/-- A unit exact null `e'` of the box `dimBox i` has `e'ᵢ² = 1` and `e'ⱼ = 0` for `j ≠ i`
(so `e' = ± eDir i`). -/
theorem dimBox_null {i j : n} (hij : i ≠ j) {e' : EuclideanSpace ℝ n} (he' : ‖e'‖ = 1)
    (hnull : matForm (dimBox i) e' = 0) : e'.ofLp i ^ 2 = 1 ∧ e'.ofLp j = 0 := by
  have hee := dotProduct_self_of_norm_eq_one he'
  rw [matForm_apply, dimBox_form, hee] at hnull
  have hi : e'.ofLp i ^ 2 = 1 := by linarith
  refine ⟨hi, ?_⟩
  have h := sq_add_sq_le_dotProduct_self hij e'.ofLp
  rw [hee, hi] at h
  have h2 : e'.ofLp j ^ 2 ≤ 0 := by linarith
  exact (pow_eq_zero_iff two_ne_zero).mp (le_antisymm h2 (sq_nonneg _))

/-- The test direction `x = v − ρ vᵢ eⱼ` for a vector `v` with `vᵀv = 1`, `vᵢ² = 1`, `vⱼ = 0`:
`xᵀ v = 1` and `xᵀ F x = (4/τ²)(1 − ρ²)` for `F = dimEmu i j τ ρ`. -/
theorem dimEmu_test {i j : n} (hij : i ≠ j) (τ ρ : ℝ) {v : n → ℝ} (hvv : v ⬝ᵥ v = 1)
    (hi : v i ^ 2 = 1) (hj : v j = 0) :
    (v - (ρ * v i) • Pi.single j (1 : ℝ)) ⬝ᵥ v = 1 ∧
      (v - (ρ * v i) • Pi.single j (1 : ℝ)) ⬝ᵥ
          dimEmu i j τ ρ *ᵥ (v - (ρ * v i) • Pi.single j (1 : ℝ))
        = 4 / τ ^ 2 * (1 - ρ ^ 2) := by
  constructor
  · rw [sub_dotProduct, smul_dotProduct, single_dotProduct, hvv, hj]
    simp
  · have hxi : (v - (ρ * v i) • (Pi.single j (1 : ℝ) : n → ℝ)) i = v i := by
      simp [hij]
    have hxj : (v - (ρ * v i) • (Pi.single j (1 : ℝ) : n → ℝ)) j = -(ρ * v i) := by
      simp [hj]
    have hxx : (v - (ρ * v i) • Pi.single j (1 : ℝ)) ⬝ᵥ (v - (ρ * v i) • Pi.single j (1 : ℝ))
        = 1 + ρ ^ 2 := by
      rw [sub_dotProduct, dotProduct_sub, dotProduct_sub, smul_dotProduct, dotProduct_smul,
        smul_dotProduct, dotProduct_smul, single_dotProduct, dotProduct_single,
        single_dotProduct, hvv, hj]
      simp only [Pi.single_eq_same, smul_eq_mul]
      linear_combination ρ ^ 2 * hi
    rw [dimEmu_form, hxx, hxi, hxj]
    linear_combination (-(8 * ρ ^ 2) / τ ^ 2) * hi

/-- At every unit exact null `e'` of the box `dimBox i`, the marginal variance of
`dimEmu i j τ ρ` is at least `τ² / (4(1 − ρ²))`. -/
theorem le_matForm_dimEmu_inv {i j : n} (hij : i ≠ j) {τ ρ : ℝ} (hτ : τ ≠ 0) (hρ : ρ ^ 2 < 1)
    {e' : EuclideanSpace ℝ n} (he' : ‖e'‖ = 1) (hnull : matForm (dimBox i) e' = 0) :
    τ ^ 2 / (4 * (1 - ρ ^ 2)) ≤ matForm (dimEmu i j τ ρ)⁻¹ e' := by
  have hee := dotProduct_self_of_norm_eq_one he'
  obtain ⟨hi, hj⟩ := dimBox_null hij he' hnull
  obtain ⟨hxe, hxF⟩ := dimEmu_test hij τ ρ hee hi hj
  have hcs := sq_dotProduct_le (dimEmu_posDef hij hτ hρ)
    (e'.ofLp - (ρ * e'.ofLp i) • Pi.single j (1 : ℝ)) e'.ofLp
  rw [hxe, hxF, one_pow] at hcs
  have h4 : 0 < 4 * (1 - ρ ^ 2) := by linarith
  have hτ2 : 0 < τ ^ 2 := by positivity
  rw [matForm_apply, div_le_iff₀ h4]
  have h5 : 4 / τ ^ 2 * (1 - ρ ^ 2) * (e'.ofLp ⬝ᵥ (dimEmu i j τ ρ)⁻¹ *ᵥ e'.ofLp) * τ ^ 2
      = e'.ofLp ⬝ᵥ (dimEmu i j τ ρ)⁻¹ *ᵥ e'.ofLp * (4 * (1 - ρ ^ 2)) := by
    field_simp
  have h6 := mul_le_mul_of_nonneg_right hcs hτ2.le
  rw [h5] at h6
  linarith

/-- The general-dimension family in one statement, for `i ≠ j`, `τ > 0`, `ρ² < 1` and any `c`:
`dimEmu i j τ ρ` is positive definite, `dimBox i` positive semidefinite, `eDir i` is a unit
exact null of the box, the conditional σ of the emulator along it is `τ/2`, the matrix rule
flags INVENTED, and the marginal variance is at least `τ² / (4(1 − ρ²))` at every unit exact
null of the box. -/
theorem dimFamily_spec {i j : n} (hij : i ≠ j) {τ : ℝ} (hτ : 0 < τ) {ρ : ℝ} (hρ : ρ ^ 2 < 1)
    (c : ℝ) :
    (dimEmu i j τ ρ).PosDef ∧ (dimBox i).PosSemidef ∧ ‖eDir i‖ = 1 ∧
      matForm (dimBox i) (eDir i) = 0 ∧
      1 / Real.sqrt (matForm (dimEmu i j τ ρ) (eDir i)) = τ / 2 ∧
      Invented c τ (matForm (dimEmu i j τ ρ)) (matForm (dimBox i)) ∧
      ∀ e' : EuclideanSpace ℝ n, ‖e'‖ = 1 → matForm (dimBox i) e' = 0 →
        τ ^ 2 / (4 * (1 - ρ ^ 2)) ≤ matForm (dimEmu i j τ ρ)⁻¹ e' := by
  refine ⟨dimEmu_posDef hij hτ.ne' hρ, dimBox_posSemidef i, norm_eDir i, matForm_dimBox_eDir i,
    ?_, ?_, fun e' he' hnull => le_matForm_dimEmu_inv hij hτ.ne' hρ he' hnull⟩
  · have h : (4 : ℝ) / τ ^ 2 = (2 / τ) ^ 2 := by ring
    rw [matForm_dimEmu_eDir hij, h, Real.sqrt_sq (by positivity)]
    field_simp
  · refine invented_of_lt_form (norm_eDir i) (matForm_dimBox_eDir i) ?_
    rw [matForm_dimEmu_eDir hij]
    have h : 0 < τ ^ 2 := by positivity
    rw [div_lt_div_iff_of_pos_right h]
    norm_num

/-- **T4(c), second half — not conversely, in every dimension ≥ 2.** On any finite index type
with two distinct coordinates `i ≠ j`, for every `τ > 0` and every `c`, there are a
positive-definite emulator Fisher matrix `Fe`, a positive-semidefinite box Fisher matrix `Fb`
and a unit exact null `e` of the box such that the conditional σ of the emulator along `e` is
below `τ` (so the matrix rule flags INVENTED) while the marginal σ of the emulator is `≥ τ` at
every unit exact null `e'` of the box.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." Target:
"and the converse fails, i.e. a marginal-σ check alone is weaker than the matrix rule".
Witness: `Fe = (4/τ²)(I + (9/10)(E_ij + E_ji))`, `Fb = I − E_ii`, `e = eᵢ`. -/
theorem converse_fails_dim {i j : n} (hij : i ≠ j) {τ : ℝ} (hτ : 0 < τ) (c : ℝ) :
    ∃ (Fe Fb : Matrix n n ℝ) (e : EuclideanSpace ℝ n),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) < τ ∧
      Invented c τ (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ n, ‖e'‖ = 1 → matForm Fb e' = 0 →
        τ ≤ Real.sqrt (matForm Fe⁻¹ e') := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ :=
    dimFamily_spec hij hτ (ρ := 9 / 10) (by norm_num) c
  refine ⟨_, _, _, h1, h2, h3, h4, ?_, h6, ?_⟩
  · rw [h5]
    linarith
  · intro e' he' hnull
    have h8 := h7 e' he' hnull
    have h9 : τ ^ 2 ≤ τ ^ 2 / (4 * (1 - (9 / 10 : ℝ) ^ 2)) := by
      rw [le_div_iff₀ (by norm_num)]
      nlinarith [sq_nonneg τ]
    exact Real.le_sqrt_of_sq_le (h9.trans h8)

/-- **T4(c), second half — not conversely, read off the diagonals.** On any finite index type
with two distinct parameters `i ≠ j`, for every `τ > 0` and every `c`, there are a
positive-definite emulator Fisher matrix `Fe` and a positive-semidefinite box Fisher matrix `Fb`
such that

* parameter `i` is an exact null of the box, `Fb i i = 0`;
* the conditional σ of the emulator for parameter `i`, `1 / √(Fe i i)`, is below `τ`, and the
  matrix rule flags INVENTED;
* the marginal σ of the emulator for parameter `i`, `√(Fe⁻¹ i i)`, is `≥ τ`.

So an individual check that compares the square root of the diagonal of the inverse emulator
Fisher matrix with `σ_f` lets this emulator through. Pre-registration: "Exact nulls, checked
individually: INVENTED if σ_emu(e_R) < σ_f." Target: "and the converse fails, i.e. a marginal-σ
check alone is weaker than the matrix rule".
Witness: `Fe = (4/τ²)(I + (9/10)(E_ij + E_ji))`, `Fb = I − E_ii`. -/
theorem converse_fails_diag {i j : n} (hij : i ≠ j) {τ : ℝ} (hτ : 0 < τ) (c : ℝ) :
    ∃ (Fe Fb : Matrix n n ℝ), Fe.PosDef ∧ Fb.PosSemidef ∧ Fb i i = 0 ∧
      1 / Real.sqrt (Fe i i) < τ ∧ Invented c τ (matForm Fe) (matForm Fb) ∧
      τ ≤ Real.sqrt (Fe⁻¹ i i) := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := dimFamily_spec hij hτ (ρ := 9 / 10) (by norm_num) c
  have h8 := h7 (eDir i) h3 h4
  rw [matForm_eDir] at h4 h5 h8
  refine ⟨_, _, h1, h2, h4, ?_, h6, ?_⟩
  · rw [h5]
    linarith
  · have h9 : τ ^ 2 ≤ τ ^ 2 / (4 * (1 - (9 / 10 : ℝ) ^ 2)) := by
      rw [le_div_iff₀ (by norm_num)]
      nlinarith [sq_nonneg τ]
    exact Real.le_sqrt_of_sq_le (h9.trans h8)

/-- Non-vacuity of `converse_fails_diag`: six parameters, the pre-registered constants, the
exact null is parameter 3 and it is coupled to parameter 0. -/
example :
    ∃ (Fe Fb : Matrix (Fin 6) (Fin 6) ℝ), Fe.PosDef ∧ Fb.PosSemidef ∧ Fb 3 3 = 0 ∧
      1 / Real.sqrt (Fe 3 3) < τPre ∧ Invented cPre τPre (matForm Fe) (matForm Fb) ∧
      τPre ≤ Real.sqrt (Fe⁻¹ 3 3) :=
  converse_fails_diag (j := 0) (by decide) τPre_pos cPre

/-- `marginal_check_arbitrarily_blind` in every dimension ≥ 2: on any finite index type with two
distinct coordinates, for every `τ > 0`, `c` and `K` there is a configuration whose conditional
σ along a unit exact null of the box is exactly `τ/2` (INVENTED) while the marginal σ is at
least `K τ` at every unit exact null of the box. -/
theorem marginal_check_arbitrarily_blind_dim {i j : n} (hij : i ≠ j) {τ : ℝ} (hτ : 0 < τ)
    (K c : ℝ) :
    ∃ (Fe Fb : Matrix n n ℝ) (e : EuclideanSpace ℝ n),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) = τ / 2 ∧
      Invented c τ (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ n, ‖e'‖ = 1 → matForm Fb e' = 0 →
        K * τ ≤ Real.sqrt (matForm Fe⁻¹ e') := by
  obtain ⟨ρ, -, hρ, hK⟩ := exists_rho K
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := dimFamily_spec hij hτ hρ c
  refine ⟨_, _, _, h1, h2, h3, h4, h5, h6, ?_⟩
  intro e' he' hnull
  have h8 := h7 e' he' hnull
  have h4' : 0 < 4 * (1 - ρ ^ 2) := by linarith
  have h9 : (K * τ) ^ 2 ≤ τ ^ 2 / (4 * (1 - ρ ^ 2)) := by
    rw [le_div_iff₀ h4']
    calc (K * τ) ^ 2 * (4 * (1 - ρ ^ 2)) = τ ^ 2 * (K ^ 2 * (4 * (1 - ρ ^ 2))) := by ring
      _ ≤ τ ^ 2 * 1 := by gcongr
      _ = τ ^ 2 := mul_one _
  exact Real.le_sqrt_of_sq_le (h9.trans h8)

/-- `converse_fails_dim` for `ℝ^d`, `d ≥ 2` (coordinates 0 and 1). -/
theorem converse_fails_fin {d : ℕ} (hd : 2 ≤ d) {τ : ℝ} (hτ : 0 < τ) (c : ℝ) :
    ∃ (Fe Fb : Matrix (Fin d) (Fin d) ℝ) (e : EuclideanSpace ℝ (Fin d)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) < τ ∧
      Invented c τ (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin d), ‖e'‖ = 1 → matForm Fb e' = 0 →
        τ ≤ Real.sqrt (matForm Fe⁻¹ e') :=
  converse_fails_dim (i := ⟨0, by omega⟩) (j := ⟨1, by omega⟩) (by simp [Fin.ext_iff]) hτ c

/-- Non-vacuity of `converse_fails_fin`: dimension 6 at the pre-registered constants. -/
example :
    ∃ (Fe Fb : Matrix (Fin 6) (Fin 6) ℝ) (e : EuclideanSpace ℝ (Fin 6)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      1 / Real.sqrt (matForm Fe e) < τPre ∧
      Invented cPre τPre (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 6), ‖e'‖ = 1 → matForm Fb e' = 0 →
        τPre ≤ Real.sqrt (matForm Fe⁻¹ e') :=
  converse_fails_fin (by norm_num) τPre_pos cPre

/-- **T4(c), second half — the converse, negated literally.** In every dimension `d ≥ 2`, for
every `τ > 0` and every `c`, it is false that "INVENTED implies marginal σ below `τ` on a unit
exact null of the box": the converse of `invented_of_margSigma_lt` does not hold, even for
positive-definite `Fe` and a positive-semidefinite box Fisher matrix `Fb`.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." Target:
"and the converse fails, i.e. a marginal-σ check alone is weaker than the matrix rule". -/
theorem not_forall_invented_imp_margSigma_lt {d : ℕ} (hd : 2 ≤ d) {τ : ℝ} (hτ : 0 < τ) (c : ℝ) :
    ¬ ∀ (Fe Fb : Matrix (Fin d) (Fin d) ℝ) (e : EuclideanSpace ℝ (Fin d)),
        Fe.PosDef → Fb.PosSemidef → ‖e‖ = 1 → matForm Fb e = 0 →
        Invented c τ (matForm Fe) (matForm Fb) → Real.sqrt (matForm Fe⁻¹ e) < τ := by
  intro h
  obtain ⟨Fe, Fb, e, h1, h2, h3, h4, -, h6, h7⟩ := converse_fails_fin hd hτ c
  exact absurd (h Fe Fb e h1 h2 h3 h4 h6) (not_lt.mpr (h7 e h3 h4))

/-- Non-vacuity of `not_forall_invented_imp_margSigma_lt`: dimension 2 at the pre-registered
constants. -/
example :
    ¬ ∀ (Fe Fb : Matrix (Fin 2) (Fin 2) ℝ) (e : EuclideanSpace ℝ (Fin 2)),
        Fe.PosDef → Fb.PosSemidef → ‖e‖ = 1 → matForm Fb e = 0 →
        Invented cPre τPre (matForm Fe) (matForm Fb) → Real.sqrt (matForm Fe⁻¹ e) < τPre :=
  not_forall_invented_imp_margSigma_lt le_rfl τPre_pos cPre

/-- For `n = Fin 2`, `i = 0`, `j = 1` the general family is the 2×2 family of section 1. -/
theorem dimEmu_fin_two (τ ρ : ℝ) : dimEmu (0 : Fin 2) 1 τ ρ = exEmu τ ρ := by
  ext a b
  fin_cases a <;> fin_cases b <;> simp [dimEmu, exEmu]

/-- For `n = Fin 2`, `i = 0` the general box is `exBox 1 = diag(0, 1)`. -/
theorem dimBox_fin_two : dimBox (0 : Fin 2) = exBox 1 := by
  ext a b
  fin_cases a <;> fin_cases b <;> simp [dimBox, exBox]

end GeneralDim

/-! ## 6. Dimension one: there the marginal-σ check is the matrix rule

So the bound `d ≥ 2` of section 5 is sharp. -/

section DimOne

section RawOne

variable {n : Type*} [Fintype n] [Unique n]

/-- In dimension one, `vᵀ v = v₀²`. -/
theorem dotProduct_self_of_unique (v : n → ℝ) : v ⬝ᵥ v = v default ^ 2 := by
  simp only [dotProduct, Fintype.sum_unique]
  ring

/-- In dimension one, `vᵀ M v = M₀₀ v₀²`. -/
theorem dotProduct_mulVec_of_unique (M : Matrix n n ℝ) (v : n → ℝ) :
    v ⬝ᵥ M *ᵥ v = M default default * v default ^ 2 := by
  simp only [dotProduct, Matrix.mulVec, Fintype.sum_unique]
  ring

end RawOne

variable {n : Type*} [Fintype n] [DecidableEq n] [Unique n]

/-- Dimension one, the converse holds: if the index type has exactly one element, `Fe` is
positive definite, `e` is a unit exact null of the box matrix `Fb` and `τ > 0`, then the matrix
rule flags INVENTED only if the marginal σ of the emulator along `e` is below `τ`. -/
theorem margSigma_lt_of_invented_of_unique {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) (hnull : matForm Fb e = 0) {c τ : ℝ} (hτ : 0 < τ)
    (h : Invented c τ (matForm Fe) (matForm Fb)) : Real.sqrt (matForm Fe⁻¹ e) < τ := by
  obtain ⟨x, hx⟩ := h
  have hee := dotProduct_self_of_norm_eq_one he
  have he0 : e.ofLp default ^ 2 = 1 := by rw [← dotProduct_self_of_unique, hee]
  have hFb : Fb default default = 0 := by
    rw [matForm_apply, dotProduct_mulVec_of_unique, he0, mul_one] at hnull
    exact hnull
  have hFe_e : matForm Fe e = Fe default default := by
    rw [matForm_apply, dotProduct_mulVec_of_unique, he0, mul_one]
  have hτ2 : 0 < τ ^ 2 := by positivity
  rw [matForm_apply, matForm_apply, dotProduct_mulVec_of_unique, dotProduct_mulVec_of_unique,
    hFb, zero_mul, zero_div, zero_add, norm_sq_eq_dotProduct, dotProduct_self_of_unique,
    gt_iff_lt, div_lt_iff₀ hτ2] at hx
  have hx0 : 0 ≤ x.ofLp default ^ 2 := sq_nonneg _
  have hlt : 1 / τ ^ 2 < matForm Fe e := by
    rw [hFe_e, div_lt_iff₀ hτ2]
    have e1 : x.ofLp default ^ 2 * (Fe default default * τ ^ 2)
        = Fe default default * x.ofLp default ^ 2 * τ ^ 2 := by ring
    have h2 : x.ofLp default ^ 2 * 1 < x.ofLp default ^ 2 * (Fe default default * τ ^ 2) := by
      rw [mul_one, e1]
      exact hx
    exact lt_of_mul_lt_mul_left h2 hx0
  have hpos : 0 < matForm Fe e := matForm_pos hFe (ne_zero_of_norm_eq_one he)
  rw [Real.sqrt_lt' hτ, matForm_inv_eq_of_unique hFe he]
  exact (one_div_lt hpos hτ2).mpr hlt

/-- **T4(c), second half — dimension one: the marginal-σ check is the matrix rule on an exact
null.** If the index type has exactly one element, `Fe` is positive definite, `e` is a unit
exact null of the box matrix `Fb` and `τ > 0`, then `Invented c τ (matForm Fe) (matForm Fb)`
holds exactly when the marginal σ of the emulator along `e` is below `τ`. The failure of the
converse is a genuinely multi-parameter effect.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." -/
theorem invented_iff_margSigma_lt_of_unique {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosDef)
    {e : EuclideanSpace ℝ n} (he : ‖e‖ = 1) (hnull : matForm Fb e = 0) {c τ : ℝ} (hτ : 0 < τ) :
    Invented c τ (matForm Fe) (matForm Fb) ↔ Real.sqrt (matForm Fe⁻¹ e) < τ :=
  ⟨margSigma_lt_of_invented_of_unique hFe he hnull hτ, invented_of_margSigma_lt hFe he hnull⟩

/-- Non-vacuity of `invented_iff_margSigma_lt_of_unique` at the pre-registered constants: on
`ℝ¹` with emulator Fisher matrix `(4/τ²)`, box `0` and `e = 1`, the marginal σ is `τ/2 < τ` and
the matrix rule flags INVENTED. Every hypothesis is discharged. -/
example : Invented cPre τPre (matForm ((4 / τPre ^ 2) • (1 : Matrix (Fin 1) (Fin 1) ℝ)))
    (matForm (0 : Matrix (Fin 1) (Fin 1) ℝ)) := by
  have hF : ((4 / τPre ^ 2) • (1 : Matrix (Fin 1) (Fin 1) ℝ)).PosDef :=
    Matrix.PosDef.one.smul (by have := τPre_pos; positivity)
  have he : ‖(EuclideanSpace.single 0 1 : EuclideanSpace ℝ (Fin 1))‖ = 1 := by simp
  refine (invented_iff_margSigma_lt_of_unique hF he (by simp) τPre_pos).mpr ?_
  rw [Real.sqrt_lt' τPre_pos, matForm_inv_eq_of_unique hF he]
  have h : matForm ((4 / τPre ^ 2) • (1 : Matrix (Fin 1) (Fin 1) ℝ))
      (EuclideanSpace.single 0 1) = 4 / τPre ^ 2 := by
    simp [dotProduct]
  rw [h]
  have := τPre_pos
  have h2 : 0 < τPre ^ 2 := by positivity
  rw [one_div_div]
  linarith

end DimOne

/-- **T4(c), second half — the converse fails exactly in dimension ≥ 2.** For `τ > 0` and any
`c`: a configuration on `ℝ^d` (positive-definite emulator Fisher matrix `Fe`,
positive-semidefinite box Fisher matrix `Fb` with a unit exact null) that the matrix rule flags
INVENTED although no unit exact null of the box has marginal σ below `τ` exists if and only if
`d ≥ 2`.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." Target:
"and the converse fails, i.e. a marginal-σ check alone is weaker than the matrix rule".
Changed vs target: nothing; this adds the exact range of dimensions. -/
theorem converse_fails_fin_iff {d : ℕ} {τ : ℝ} (hτ : 0 < τ) (c : ℝ) :
    (∃ (Fe Fb : Matrix (Fin d) (Fin d) ℝ) (e : EuclideanSpace ℝ (Fin d)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      Invented c τ (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin d), ‖e'‖ = 1 → matForm Fb e' = 0 →
        ¬ Real.sqrt (matForm Fe⁻¹ e') < τ) ↔ 2 ≤ d := by
  constructor
  · rintro ⟨Fe, Fb, e, hFe, -, he, hnull, hinv, hall⟩
    by_contra hd
    have hd' : d = 0 ∨ d = 1 := by omega
    rcases hd' with rfl | rfl
    · have hee := dotProduct_self_of_norm_eq_one he
      rw [dotProduct, Finset.univ_eq_empty, Finset.sum_empty] at hee
      exact zero_ne_one hee
    · exact hall e he hnull (margSigma_lt_of_invented_of_unique hFe he hnull hτ hinv)
  · intro hd
    obtain ⟨Fe, Fb, e, h1, h2, h3, h4, -, h6, h7⟩ := converse_fails_fin hd hτ c
    exact ⟨Fe, Fb, e, h1, h2, h3, h4, h6, fun e' he' hn => not_lt.mpr (h7 e' he' hn)⟩

/-- Non-vacuity of `converse_fails_fin_iff`, negative side: with one parameter and the
pre-registered constants there is no configuration that is INVENTED while the marginal-σ check
passes on every unit exact null. -/
example :
    ¬ ∃ (Fe Fb : Matrix (Fin 1) (Fin 1) ℝ) (e : EuclideanSpace ℝ (Fin 1)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      Invented cPre τPre (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 1), ‖e'‖ = 1 → matForm Fb e' = 0 →
        ¬ Real.sqrt (matForm Fe⁻¹ e') < τPre :=
  fun h => absurd ((converse_fails_fin_iff τPre_pos cPre).mp h) (by norm_num)

/-! ## 7. Headline -/

section Headline

/-- **T4(c), second half (headline): the marginal-σ check implies the matrix rule on an exact
null, and not conversely.**

(i) In every dimension `d`: if `Fe` is a positive-definite emulator Fisher matrix, `e` a unit
exact null of the box form `qb` and the marginal σ `√(eᵀ Fe⁻¹ e)` is below `τ`, then
`Invented c τ (matForm Fe) qb`.

(ii) Not conversely, in every dimension `d ≥ 2`: for every `c` and every `τ > 0` there are
`d × d` Fisher matrices `Fe` (positive definite) and `Fb` (positive semidefinite) with a unit
exact null `e` of the box such that `Invented c τ (matForm Fe) (matForm Fb)` holds although no
unit exact null `e'` of the box has marginal σ below `τ`. (`d ≥ 2` is necessary and sufficient
for such a configuration, `converse_fails_fin_iff`: in dimension 1 the marginal-σ check is
equivalent to the matrix rule on an exact null, `invented_iff_margSigma_lt_of_unique`.)

In terms of flags: whatever the marginal-σ check flags on an exact null, the matrix rule flags;
the matrix rule also flags configurations that the marginal-σ check lets through.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." and "Exact nulls,
checked individually: INVENTED if σ_emu(e_R) < σ_f." Target: "for a positive-definite matrix F
and unit e, eᵀF⁻¹e ≥ 1/(eᵀFe), so a marginal σ below τ forces a conditional σ below τ and
therefore Invented [on an exact null of the box]; and the converse fails, i.e. a marginal-σ
check alone is weaker than the matrix rule." Changed vs target: nothing. -/
theorem marginal_check_imp_matrix_rule_not_conversely :
    (∀ (d : ℕ) (Fe : Matrix (Fin d) (Fin d) ℝ) (qb : EuclideanSpace ℝ (Fin d) → ℝ)
        (e : EuclideanSpace ℝ (Fin d)) (c τ : ℝ),
        Fe.PosDef → ‖e‖ = 1 → qb e = 0 → Real.sqrt (matForm Fe⁻¹ e) < τ →
          Invented c τ (matForm Fe) qb) ∧
    (∀ (d : ℕ), 2 ≤ d → ∀ c τ : ℝ, 0 < τ →
      ∃ (Fe Fb : Matrix (Fin d) (Fin d) ℝ) (e : EuclideanSpace ℝ (Fin d)),
        Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
        Invented c τ (matForm Fe) (matForm Fb) ∧
        ∀ e' : EuclideanSpace ℝ (Fin d), ‖e'‖ = 1 → matForm Fb e' = 0 →
          ¬ Real.sqrt (matForm Fe⁻¹ e') < τ) := by
  refine ⟨fun _ _ _ _ _ _ hFe he hnull h => invented_of_margSigma_lt hFe he hnull h, ?_⟩
  intro d hd c τ hτ
  obtain ⟨Fe, Fb, e, h1, h2, h3, h4, -, h6, h7⟩ := converse_fails_fin hd hτ c
  exact ⟨Fe, Fb, e, h1, h2, h3, h4, h6, fun e' he' hn => not_lt.mpr (h7 e' he' hn)⟩

/-- The headline at the pre-registered constants `c = 0.64`, `τ = σ_f = ln 1.5`: (i) a marginal
σ below `ln 1.5` on a unit exact null of the box is INVENTED; (ii) in every dimension `d ≥ 2`
there is a configuration that is INVENTED although no unit exact null of the box has marginal σ
below `ln 1.5`. -/
theorem marginal_check_imp_matrix_rule_not_conversely_pre :
    (∀ (d : ℕ) (Fe : Matrix (Fin d) (Fin d) ℝ) (qb : EuclideanSpace ℝ (Fin d) → ℝ)
        (e : EuclideanSpace ℝ (Fin d)),
        Fe.PosDef → ‖e‖ = 1 → qb e = 0 → Real.sqrt (matForm Fe⁻¹ e) < τPre →
          Invented cPre τPre (matForm Fe) qb) ∧
    (∀ (d : ℕ), 2 ≤ d →
      ∃ (Fe Fb : Matrix (Fin d) (Fin d) ℝ) (e : EuclideanSpace ℝ (Fin d)),
        Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
        Invented cPre τPre (matForm Fe) (matForm Fb) ∧
        ∀ e' : EuclideanSpace ℝ (Fin d), ‖e'‖ = 1 → matForm Fb e' = 0 →
          ¬ Real.sqrt (matForm Fe⁻¹ e') < τPre) :=
  ⟨fun d Fe qb e => marginal_check_imp_matrix_rule_not_conversely.1 d Fe qb e cPre τPre,
    fun d hd => marginal_check_imp_matrix_rule_not_conversely.2 d hd cPre τPre τPre_pos⟩

/-- Non-vacuity of part (i) of the headline at concrete values: dimension 2, the pre-registered
constants, emulator `(4/τ²) · [[1, 1/2], [1/2, 1]]`, box `diag(0, 1)`, exact null `e₀`. -/
example : Invented cPre τPre (matForm (exEmu τPre (1 / 2))) (matForm (exBox 1)) :=
  marginal_check_imp_matrix_rule_not_conversely_pre.1 2 (exEmu τPre (1 / 2)) (matForm (exBox 1)) e₀
    (exEmu_posDef τPre_pos.ne' (by norm_num)) norm_e₀ (matForm_exBox_e₀ 1)
    ((margSigma_exEmu_lt_iff τPre_pos (by norm_num)).mpr (by norm_num))

/-- Non-vacuity of part (ii) of the headline at concrete values: dimension 6 and the
pre-registered constants. -/
example :
    ∃ (Fe Fb : Matrix (Fin 6) (Fin 6) ℝ) (e : EuclideanSpace ℝ (Fin 6)),
      Fe.PosDef ∧ Fb.PosSemidef ∧ ‖e‖ = 1 ∧ matForm Fb e = 0 ∧
      Invented cPre τPre (matForm Fe) (matForm Fb) ∧
      ∀ e' : EuclideanSpace ℝ (Fin 6), ‖e'‖ = 1 → matForm Fb e' = 0 →
        ¬ Real.sqrt (matForm Fe⁻¹ e') < τPre :=
  marginal_check_imp_matrix_rule_not_conversely_pre.2 6 (by norm_num)

end Headline

end

end EmuGates.Marginal
