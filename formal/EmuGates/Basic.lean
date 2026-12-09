/-
# EmuGates.Basic — shared definitions

The deductive core of the emulator gate design (pre-registration of the 0-D "geo1" box test).

Setting. `u ∈ ℝ^d` is the log-parameter vector relative to the reference (each `|u_j| ≤ τ`);
`r(u) ∈ ℝ^m` is the whitened residual `(ρ(u) − y)/s`; `J = Dr`; the Fisher matrix is `F = JᵀJ`;
`χ²(u) = ‖r(u)‖²`. The emulator has its own `r̃`, `J̃ = J + E`, `F_emu = J̃ᵀJ̃`, with the same
`y` and `s`.

Design choice. A symmetric matrix `F` is represented by its quadratic form `x ↦ xᵀ F x`,
a plain function `V → ℝ`, so the Loewner order `A ⪯ B` reads `∀ x, qA x ≤ qB x`.
The norm on `V` is the norm of the type: use `ℝ`, an inner-product space, or
`EuclideanSpace ℝ (Fin d)` for the Euclidean norm (`Fin d → ℝ` and `ℝ × ℝ` carry the
sup norm in Mathlib and are the wrong spaces for the pre-registered rule).
-/
import Mathlib

noncomputable section

namespace EmuGates

/-! ## The structural comparison: INVENTED / LOST -/

section Rule

variable {V : Type*} [NormedAddCommGroup V]

/-- **INVENTED**: `F_emu ⋠ F_box / c + I / τ²`.
Some direction `x` holds more emulator information than `1/c` times the box's plus one
range-width's worth. `qe`, `qb` are the quadratic forms of `F_emu`, `F_box`.
Pre-registered instance: `c = 0.64`, `τ = σ_f = ln 1.5`. -/
def Invented (c τ : ℝ) (qe qb : V → ℝ) : Prop :=
  ∃ x : V, qe x > qb x / c + ‖x‖ ^ 2 / τ ^ 2

/-- **LOST**: `F_box ⋠ F_emu / c + I / τ²`, the mirror image of `Invented`. -/
def Lost (c τ : ℝ) (qe qb : V → ℝ) : Prop :=
  Invented c τ qb qe

theorem not_invented_iff {c τ : ℝ} {qe qb : V → ℝ} :
    ¬ Invented c τ qe qb ↔ ∀ x : V, qe x ≤ qb x / c + ‖x‖ ^ 2 / τ ^ 2 := by
  simp [Invented]

theorem not_lost_iff {c τ : ℝ} {qe qb : V → ℝ} :
    ¬ Lost c τ qe qb ↔ ∀ x : V, qb x ≤ qe x / c + ‖x‖ ^ 2 / τ ^ 2 :=
  not_invented_iff

theorem lost_iff_invented_swap {c τ : ℝ} {qe qb : V → ℝ} :
    Lost c τ qe qb ↔ Invented c τ qb qe :=
  Iff.rfl

end Rule

/-! ## Fisher form of a Jacobian -/

section Fisher

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- The Fisher form of a Jacobian `J`: `x ↦ ‖J x‖²`, i.e. the quadratic form `xᵀ (JᵀJ) x`
of the Fisher matrix `F = JᵀJ` (with `W` Euclidean). -/
def fisherForm (J : V →L[ℝ] W) : V → ℝ :=
  fun x => ‖J x‖ ^ 2

@[simp] theorem fisherForm_apply (J : V →L[ℝ] W) (x : V) : fisherForm J x = ‖J x‖ ^ 2 :=
  rfl

theorem fisherForm_nonneg (J : V →L[ℝ] W) (x : V) : 0 ≤ fisherForm J x :=
  sq_nonneg _

theorem fisherForm_zero (J : V →L[ℝ] W) : fisherForm J 0 = 0 := by
  simp [fisherForm]

end Fisher

/-! ## Misfit and the P1 excess -/

section Misfit

variable {U W : Type*} [NormedAddCommGroup W]

/-- `χ²(u) = ‖r(u)‖²` for a whitened residual map `r`. -/
def chiSq (r : U → W) (u : U) : ℝ :=
  ‖r u‖ ^ 2

/-- The P1 excess `χ²_box(û_emu) − χ²_box(û_box)`: the box misfit of the emulator's answer
minus the box misfit of the box's own answer. P1 passes iff this is `≤ 1/4` (pre-registered
`0.25`); it is evaluated in the box, so `r` is the box residual. -/
def p1Excess (r : U → W) (uEmu uBox : U) : ℝ :=
  chiSq r uEmu - chiSq r uBox

end Misfit

/-! ## The reported Fisher error `E_F`

`E_F = max |½ ln λ|` over the generalised eigenvalues `λ` of the pencil
`(F_emu + I/τ², F_box + I/τ²)`. The extreme generalised eigenvalues are the extreme values
of the generalised Rayleigh quotient, so `E_F ≤ t` is stated here as a bound on
`|½ ln (Rayleigh quotient)|` for every nonzero direction. (That identification is the
classical Courant–Fischer fact; it is used as the definition and is not itself proved here.) -/

section FisherError

variable {V : Type*} [NormedAddCommGroup V]

/-- The quadratic form of `F + I/τ²`. -/
def regForm (τ : ℝ) (q : V → ℝ) : V → ℝ :=
  fun x => q x + ‖x‖ ^ 2 / τ ^ 2

/-- `E_F ≤ t`: for every nonzero `x`, `|½ ln (xᵀ(F_emu + I/τ²)x / xᵀ(F_box + I/τ²)x)| ≤ t`. -/
def FisherErrLe (τ : ℝ) (qe qb : V → ℝ) (t : ℝ) : Prop :=
  ∀ x : V, x ≠ 0 → |1 / 2 * Real.log (regForm τ qe x / regForm τ qb x)| ≤ t

/-- All generalised Rayleigh quotients of the regularised forms lie in `[1/κ, κ]`:
`F_emu + I/τ² ⪯ κ (F_box + I/τ²)` and `F_box + I/τ² ⪯ κ (F_emu + I/τ²)`. -/
def RatioLe (τ κ : ℝ) (qe qb : V → ℝ) : Prop :=
  ∀ x : V, regForm τ qe x ≤ κ * regForm τ qb x ∧ regForm τ qb x ≤ κ * regForm τ qe x

theorem regForm_pos {τ : ℝ} (hτ : 0 < τ) {q : V → ℝ} (hq : ∀ x, 0 ≤ q x) {x : V}
    (hx : x ≠ 0) : 0 < regForm τ q x := by
  have h1 : 0 < ‖x‖ ^ 2 / τ ^ 2 := by
    have : 0 < ‖x‖ := norm_pos_iff.mpr hx
    positivity
  have h2 := hq x
  simp only [regForm]
  linarith

/-- `E_F ≤ t` is the same as the two-sided ratio bound with `κ = exp (2t)`. -/
theorem fisherErrLe_iff_ratioLe {τ : ℝ} (hτ : 0 < τ) {qe qb : V → ℝ}
    (hqe : ∀ x, 0 ≤ qe x) (hqb : ∀ x, 0 ≤ qb x) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0) (t : ℝ) :
    FisherErrLe τ qe qb t ↔ RatioLe τ (Real.exp (2 * t)) qe qb := by
  constructor
  · intro h x
    by_cases hx : x = 0
    · subst hx
      simp [regForm, hqe0, hqb0]
    · have ha := regForm_pos hτ hqe hx
      have hb := regForm_pos hτ hqb hx
      have h1 := abs_le.mp (h x hx)
      have hlog := Real.log_div ha.ne' hb.ne'
      constructor
      · have : Real.log (regForm τ qe x) ≤ 2 * t + Real.log (regForm τ qb x) := by linarith
        calc regForm τ qe x = Real.exp (Real.log (regForm τ qe x)) := (Real.exp_log ha).symm
          _ ≤ Real.exp (2 * t + Real.log (regForm τ qb x)) := Real.exp_le_exp.mpr this
          _ = Real.exp (2 * t) * regForm τ qb x := by rw [Real.exp_add, Real.exp_log hb]
      · have : Real.log (regForm τ qb x) ≤ 2 * t + Real.log (regForm τ qe x) := by linarith
        calc regForm τ qb x = Real.exp (Real.log (regForm τ qb x)) := (Real.exp_log hb).symm
          _ ≤ Real.exp (2 * t + Real.log (regForm τ qe x)) := Real.exp_le_exp.mpr this
          _ = Real.exp (2 * t) * regForm τ qe x := by rw [Real.exp_add, Real.exp_log ha]
  · intro h x hx
    obtain ⟨h1, h2⟩ := h x
    have ha := regForm_pos hτ hqe hx
    have hb := regForm_pos hτ hqb hx
    have hlog := Real.log_div ha.ne' hb.ne'
    have l1 : Real.log (regForm τ qe x) ≤ 2 * t + Real.log (regForm τ qb x) := by
      have := Real.log_le_log ha h1
      rwa [Real.log_mul (Real.exp_pos _).ne' hb.ne', Real.log_exp] at this
    have l2 : Real.log (regForm τ qb x) ≤ 2 * t + Real.log (regForm τ qe x) := by
      have := Real.log_le_log hb h2
      rwa [Real.log_mul (Real.exp_pos _).ne' ha.ne', Real.log_exp] at this
    rw [abs_le]
    constructor <;> linarith

end FisherError

/-! ## Quadratic form of a matrix -/

section MatrixForm

open Matrix

/-- The quadratic form `x ↦ xᵀ F x` of a real square matrix `F`, as a function on Euclidean
space (so that `‖x‖` in `Invented`/`Lost` is the Euclidean norm). -/
def matForm {n : Type*} [Fintype n] (F : Matrix n n ℝ) : EuclideanSpace ℝ n → ℝ :=
  fun x => x.ofLp ⬝ᵥ F *ᵥ x.ofLp

@[simp] theorem matForm_apply {n : Type*} [Fintype n] (F : Matrix n n ℝ)
    (x : EuclideanSpace ℝ n) : matForm F x = x.ofLp ⬝ᵥ F *ᵥ x.ofLp :=
  rfl

end MatrixForm

/-! ## The pre-registered constants -/

section Constants

/-- The pre-registered structural factor `c = 0.64`. -/
def cPre : ℝ := 16 / 25

/-- The pre-registered range width `τ = σ_f = ln 1.5`. -/
def τPre : ℝ := Real.log (3 / 2)

theorem cPre_pos : 0 < cPre := by norm_num [cPre]

theorem cPre_lt_one : cPre < 1 := by norm_num [cPre]

theorem half_le_cPre : 1 / 2 ≤ cPre := by norm_num [cPre]

theorem τPre_pos : 0 < τPre :=
  Real.log_pos (by norm_num)

/-- `√(1 − 0.64) = 0.6`. -/
theorem sqrt_one_sub_cPre : Real.sqrt (1 - cPre) = 3 / 5 := by
  rw [show (1 : ℝ) - cPre = (3 / 5) ^ 2 by norm_num [cPre]]
  exact Real.sqrt_sq (by norm_num)

/-- `√0.64 = 0.8`. -/
theorem sqrt_cPre : Real.sqrt cPre = 4 / 5 := by
  rw [show cPre = (4 / 5 : ℝ) ^ 2 by norm_num [cPre]]
  exact Real.sqrt_sq (by norm_num)

end Constants

end EmuGates
