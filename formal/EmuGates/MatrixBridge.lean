/-
# EmuGates.MatrixBridge — the quadratic-form rule is the matrix rule

`Basic.lean` states the structural comparison INVENTED / LOST with quadratic forms:
`Invented c τ qe qb` says that some `x` has `qe x > qb x / c + ‖x‖² / τ²`. The pre-registration
states it with matrices:

* "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²",
* "LOST if F_box ⋠ F_emu/0.64 + I/τ²",
* "Each is one eigenvalue test on the free subspace",
* "the Fisher matrix is F = JᵀJ".

This file proves that the two readings are the same statement.

* Bridge (1): for real symmetric `Fe`, `Fb`,
  `Invented c τ (matForm Fe) (matForm Fb) ↔ ¬ ((1/c) • Fb + (1/τ²) • 1 - Fe).PosSemidef`
  (`invented_iff_not_posSemidef`); the mirror for `Lost`; both in Mathlib's Loewner order;
  the pre-registered instance; a counterexample showing that symmetry cannot be dropped.
* Bridge (2): `matForm 1 x = ‖x‖²` (Euclidean norm), and `matForm` is linear in the matrix.
* Bridge (3): the Fisher form of the linear map `x ↦ A x` is `matForm (Aᵀ * A)`; so the rule
  for Fisher forms is the matrix rule for `JᵀJ`, with no symmetry hypothesis left.
* Bridge (4): `Invented ↔` some eigenvalue of `(1/c) • Fb + (1/τ²) • 1 - Fe` is negative
  (eigenvalues of the spectral theorem; smallest eigenvalue; elementary eigenpair). A second
  form, at the end of the file: `Invented ↔` the largest generalised eigenvalue of the pencil
  `(F_emu, F_box/c + I/τ²)` exceeds `1`.
* Bridge (5): the rule on the free subspace (coordinates not at a bound) is the rule for the
  principal submatrices, hence one eigenvalue test on a principal submatrix; the structural
  part of P3 is two such tests.
* Bridge (6), an addition beyond the four sentences above: the reported Fisher error.
  `FisherErrLe` of `Basic.lean` (a bound on generalised Rayleigh quotients) holds iff every
  generalised eigenvalue `λ` of the pencil `(F_emu + I/τ², F_box + I/τ²)` has `|½ ln λ| ≤ t`,
  and the maximum is attained. This is the pre-registered "E_F(θ) = max |½ ln λ| over the
  generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)", which `Basic.lean` uses as a
  definition without proving it.

Nothing here says that any emulator passes the rule. The file only identifies two ways of
writing the same rule. A running `2 × 2` example (`JeEx`, `JbEx`) shows that every theorem
applies to concrete data with all hypotheses discharged.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.MatrixBridge

open Matrix

variable {n m : Type*} [Fintype n] [Fintype m]

/-! ## Bridge (2): algebra of `matForm` -/

/-- `matForm F x` written out: `∑ i, ∑ j, x i * F i j * x j`. -/
theorem matForm_eq_sum (A : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm A x = ∑ i, ∑ j, x i * A i j * x j := by
  simp [matForm, dotProduct, Matrix.mulVec, Finset.mul_sum, mul_assoc]

theorem matForm_zero (x : EuclideanSpace ℝ n) : matForm (0 : Matrix n n ℝ) x = 0 := by
  simp [matForm]

theorem matForm_add (A B : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (A + B) x = matForm A x + matForm B x := by
  simp [matForm, Matrix.add_mulVec, dotProduct_add]

theorem matForm_sub (A B : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (A - B) x = matForm A x - matForm B x := by
  simp [matForm, Matrix.sub_mulVec, dotProduct_sub]

theorem matForm_neg (A : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (-A) x = -matForm A x := by
  simp [matForm, Matrix.neg_mulVec, dotProduct_neg]

theorem matForm_smul (a : ℝ) (A : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (a • A) x = a * matForm A x := by
  simp [matForm, Matrix.smul_mulVec, dotProduct_smul]

/-- `matForm` is linear in the matrix. -/
theorem matForm_smul_add (a : ℝ) (A B : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (a • A + B) x = a * matForm A x + matForm B x := by
  rw [matForm_add, matForm_smul]

/-- A matrix and its transpose have the same quadratic form. -/
theorem matForm_transpose (A : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm Aᵀ x = matForm A x := by
  simp only [matForm]
  rw [Matrix.dotProduct_mulVec, Matrix.vecMul_transpose, dotProduct_comm]

/-- `xᵀ x = ‖x‖²` on Euclidean space. -/
theorem dotProduct_self_eq_norm_sq (x : EuclideanSpace ℝ n) : x.ofLp ⬝ᵥ x.ofLp = ‖x‖ ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [dotProduct, sq]

/-- **Bridge (2) (the identity form is the squared Euclidean norm).** The quadratic form of
the identity matrix is `‖x‖²`, the norm being the Euclidean norm of `EuclideanSpace ℝ n`.
So the term `‖x‖² / τ²` of `Invented` is the quadratic form of the matrix `I / τ²` in the
pre-registered rule "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²". -/
theorem matForm_one [DecidableEq n] (x : EuclideanSpace ℝ n) :
    matForm (1 : Matrix n n ℝ) x = ‖x‖ ^ 2 := by
  rw [matForm_apply, Matrix.one_mulVec, dotProduct_self_eq_norm_sq]

/-- Non-vacuity of Bridge (2): at `x = (3, 4)` the identity form is `25 = ‖x‖²`. -/
example : matForm (1 : Matrix (Fin 2) (Fin 2) ℝ) !₂[3, 4] = 25 := by
  rw [matForm_one, EuclideanSpace.real_norm_sq_eq]
  norm_num [Fin.sum_univ_two]

/-- The quadratic form of `I / τ²` is `‖x‖² / τ²`. -/
theorem matForm_smul_one [DecidableEq n] (τ : ℝ) (x : EuclideanSpace ℝ n) :
    matForm ((1 / τ ^ 2) • (1 : Matrix n n ℝ)) x = ‖x‖ ^ 2 / τ ^ 2 := by
  rw [matForm_smul, matForm_one]
  ring

/-- The quadratic form of a `2 × 2` matrix, written out. -/
theorem matForm_fin_two (a b c d : ℝ) (x : EuclideanSpace ℝ (Fin 2)) :
    matForm !![a, b; c, d] x = a * x 0 ^ 2 + (b + c) * (x 0 * x 1) + d * x 1 ^ 2 := by
  simp only [matForm, dotProduct, Matrix.mulVec, Fin.sum_univ_two, Matrix.of_apply,
    Matrix.cons_val_zero, Matrix.cons_val_one]
  ring

/-! ## A running example

Two parameters, two observations. The box responds to the first parameter only, so the second
coordinate is an exact null of the box. The emulator agrees with the box on the first
parameter and has a spurious sensitivity `4` to the second one, that is
`σ_emu(e₂) = 1/4 < σ_f = ln 1.5 ≈ 0.405`: the situation the rule is designed to flag
("On an exact null (σ_box infinite) it is σ_emu ≥ σ_f"). -/

/-- Example box Jacobian. -/
def JbEx : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 0, 0]

/-- Example emulator Jacobian. -/
def JeEx : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 0, 4]

/-- Fisher matrix of the example box, `JbExᵀ * JbEx` (see `JbEx_transpose_mul_self`). -/
def FbEx : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 0, 0]

/-- Fisher matrix of the example emulator, `JeExᵀ * JeEx` (see `JeEx_transpose_mul_self`). -/
def FeEx : Matrix (Fin 2) (Fin 2) ℝ := !![1, 0; 0, 16]

theorem JbEx_transpose_mul_self : JbExᵀ * JbEx = FbEx := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [JbEx, FbEx, Matrix.mul_apply, Fin.sum_univ_two]

theorem JeEx_transpose_mul_self : JeExᵀ * JeEx = FeEx := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [JeEx, FeEx, Matrix.mul_apply, Fin.sum_univ_two]

theorem isSymm_FbEx : FbEx.IsSymm := by
  rw [← JbEx_transpose_mul_self]
  exact Matrix.isSymm_transpose_mul_self _

theorem isSymm_FeEx : FeEx.IsSymm := by
  rw [← JeEx_transpose_mul_self]
  exact Matrix.isSymm_transpose_mul_self _

/-- `ln 1.5 ≥ 1/3`. -/
theorem one_third_le_τPre : 1 / 3 ≤ τPre := by
  have h := Real.one_sub_inv_le_log_of_pos (show (0 : ℝ) < 3 / 2 by norm_num)
  have h' : (1 : ℝ) - (3 / 2)⁻¹ = 1 / 3 := by norm_num
  rw [h'] at h
  exact h

/-- `1 / (ln 1.5)² ≤ 9` (the value is about `6.08`). -/
theorem one_div_τPre_sq_le : 1 / τPre ^ 2 ≤ 9 := by
  have h := one_third_le_τPre
  have hpos : (0 : ℝ) < τPre ^ 2 := by
    have := τPre_pos
    positivity
  rw [div_le_iff₀ hpos]
  nlinarith

/-- `‖e₂‖² = 1` for `e₂ = (0, 1)`. -/
theorem norm_sq_e₂ : ‖(!₂[0, 1] : EuclideanSpace ℝ (Fin 2))‖ ^ 2 = 1 := by
  rw [EuclideanSpace.real_norm_sq_eq]
  norm_num [Fin.sum_univ_two]

/-- The example emulator invents information along the exact null of the box, for every
structural factor `c` (in particular `0.64` and the sensitivity rows `0.72`, `0.5`) and
`τ = ln 1.5`. Checked directly on the quadratic forms with the witness `x = e₂ = (0, 1)`:
`16 > 0 / c + 1 / (ln 1.5)²`. -/
theorem invented_ex (c : ℝ) : Invented c τPre (matForm FeEx) (matForm FbEx) := by
  refine ⟨!₂[0, 1], ?_⟩
  have hτ := one_div_τPre_sq_le
  have hb : matForm FbEx !₂[0, 1] = 0 := by
    rw [FbEx, matForm_fin_two]
    norm_num
  have he : matForm FeEx !₂[0, 1] = 16 := by
    rw [FeEx, matForm_fin_two]
    norm_num
  rw [norm_sq_e₂, hb, he, zero_div]
  linarith

/-! ## Positive semidefinite matrices and nonnegative forms -/

/-- For a real square matrix, Mathlib's `Matrix.PosSemidef` means: symmetric, and the quadratic
form `matForm A` is nonnegative on Euclidean space. -/
theorem posSemidef_iff_isSymm_and_matForm_nonneg (A : Matrix n n ℝ) :
    A.PosSemidef ↔ A.IsSymm ∧ ∀ x : EuclideanSpace ℝ n, 0 ≤ matForm A x := by
  rw [Matrix.posSemidef_iff_dotProduct_mulVec, Matrix.isHermitian_iff_isSymm]
  refine and_congr_right fun _ => ⟨fun h x => ?_, fun h x => ?_⟩
  · simpa using h x.ofLp
  · simpa using h (WithLp.toLp 2 x)

/-- A real symmetric matrix is positive semidefinite iff its quadratic form is nonnegative. -/
theorem posSemidef_iff_matForm_nonneg {A : Matrix n n ℝ} (hA : A.IsSymm) :
    A.PosSemidef ↔ ∀ x : EuclideanSpace ℝ n, 0 ≤ matForm A x := by
  rw [posSemidef_iff_isSymm_and_matForm_nonneg]
  exact and_iff_right hA

/-- **Loewner order as an order of quadratic forms.** For real symmetric `A`, `B`: the matrix
`B - A` is positive semidefinite (that is `A ⪯ B`) iff `xᵀ A x ≤ xᵀ B x` for every `x`.
This is the design choice of `Basic.lean`: "the Loewner order `A ⪯ B` reads
`∀ x, qA x ≤ qB x`". -/
theorem sub_posSemidef_iff_matForm_le {A B : Matrix n n ℝ} (hA : A.IsSymm) (hB : B.IsSymm) :
    (B - A).PosSemidef ↔ ∀ x : EuclideanSpace ℝ n, matForm A x ≤ matForm B x := by
  rw [posSemidef_iff_matForm_nonneg (hB.sub hA)]
  simp only [matForm_sub, sub_nonneg]

/-- Non-vacuity: `F_box ⪯ F_emu` for the running example, because
`x₁² ≤ x₁² + 16 x₂²` for every `x`. -/
example : (FeEx - FbEx).PosSemidef := by
  refine (sub_posSemidef_iff_matForm_le isSymm_FbEx isSymm_FeEx).mpr fun x => ?_
  rw [FeEx, FbEx, matForm_fin_two, matForm_fin_two]
  nlinarith [sq_nonneg (x 1)]

/-! ## Bridge (1): INVENTED / LOST as failed Loewner inequalities -/

/-- The quadratic form of the rule matrix `F_box / c + I / τ² − F_emu`. -/
theorem matForm_ruleMatrix [DecidableEq n] (Fe Fb : Matrix n n ℝ) (c τ : ℝ)
    (x : EuclideanSpace ℝ n) :
    matForm ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe) x
      = matForm Fb x / c + ‖x‖ ^ 2 / τ ^ 2 - matForm Fe x := by
  rw [matForm_sub, matForm_add, matForm_smul, matForm_smul, matForm_one]
  ring

omit [Fintype n] in
/-- The rule matrix of two symmetric matrices is symmetric. -/
theorem isSymm_ruleMatrix [DecidableEq n] {Fe Fb : Matrix n n ℝ} (hFe : Fe.IsSymm)
    (hFb : Fb.IsSymm) (c τ : ℝ) :
    ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).IsSymm :=
  ((hFb.smul _).add (Matrix.isSymm_one.smul _)).sub hFe

/-- One direction of Bridge (1) needs no symmetry: if the rule fires, the rule matrix is not
positive semidefinite. -/
theorem not_posSemidef_of_invented [DecidableEq n] {Fe Fb : Matrix n n ℝ} {c τ : ℝ}
    (h : Invented c τ (matForm Fe) (matForm Fb)) :
    ¬ ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).PosSemidef := by
  obtain ⟨x, hx⟩ := h
  intro hD
  have h0 := ((posSemidef_iff_isSymm_and_matForm_nonneg _).mp hD).2 x
  rw [matForm_ruleMatrix] at h0
  linarith

/-- Bridge (1) under the weakest symmetry hypothesis: only the rule matrix
`(1/c) • Fb + (1/τ²) • 1 - Fe` has to be symmetric. -/
theorem invented_iff_not_posSemidef_of_isSymm [DecidableEq n] {Fe Fb : Matrix n n ℝ} {c τ : ℝ}
    (hD : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).IsSymm) :
    Invented c τ (matForm Fe) (matForm Fb) ↔
      ¬ ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).PosSemidef := by
  rw [posSemidef_iff_matForm_nonneg hD]
  simp only [matForm_ruleMatrix, sub_nonneg, not_forall, not_le, Invented, gt_iff_lt]

/-- **Bridge (1) (INVENTED is a failed Loewner inequality).** For real symmetric matrices
`Fe = F_emu` and `Fb = F_box` and any real `c`, `τ`: the quadratic-form rule
`Invented c τ (matForm Fe) (matForm Fb)` of `Basic.lean` (some `x` has
`xᵀ Fe x > xᵀ Fb x / c + ‖x‖² / τ²`, Euclidean norm) holds if and only if the matrix
`(1/c) • Fb + (1/τ²) • 1 - Fe` is NOT positive semidefinite (`Matrix.PosSemidef`), that is
`F_emu ⋠ F_box / c + I / τ²`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². Some direction holds more emulator
information than 1.56× the box's plus one range-width's worth."

Hypotheses. Symmetry is used only for the direction "not positive semidefinite ⟹ INVENTED",
because `Matrix.PosSemidef` includes symmetry (`not_posSemidef_of_invented` is the other
direction, `symmetry_needed` is a counterexample without symmetry). No hypothesis on `c` or
`τ` is needed: `q / c = (1/c) * q` and `‖x‖² / τ² = (1/τ²) * ‖x‖²` are identities of real
division. At `c = 0` or `τ = 0` both sides are read with the same convention `a / 0 = 0`, so
the equivalence carries no information about the pre-registered rule there; the rule is
meant for `0 < c` and `τ ≠ 0`, as in the instance `invented_pre_iff`. -/
theorem invented_iff_not_posSemidef [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) :
    Invented c τ (matForm Fe) (matForm Fb) ↔
      ¬ ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).PosSemidef :=
  invented_iff_not_posSemidef_of_isSymm (isSymm_ruleMatrix hFe hFb c τ)

/-- Non-vacuity of Bridge (1) at a sensitivity row (`c = 1/2`, `τ = ln 1.5`), from forms to
matrices: the rule fires for the running example, so its rule matrix is not positive
semidefinite. -/
example :
    ¬ ((1 / (1 / 2 : ℝ)) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)
        - FeEx).PosSemidef :=
  (invented_iff_not_posSemidef isSymm_FeEx isSymm_FbEx (1 / 2) τPre).mp (invented_ex (1 / 2))

/-- **Bridge (1′) (LOST is the mirror image).** For real symmetric `Fe = F_emu`, `Fb = F_box`
and any real `c`, `τ`: `Lost c τ (matForm Fe) (matForm Fb)` holds iff
`(1/c) • Fe + (1/τ²) • 1 - Fb` is not positive semidefinite, that is
`F_box ⋠ F_emu / c + I / τ²`.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem lost_iff_not_posSemidef [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) :
    Lost c τ (matForm Fe) (matForm Fb) ↔
      ¬ ((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).PosSemidef :=
  invented_iff_not_posSemidef hFb hFe c τ

/-- **Bridge (1″) (the structural part of P3 as two Loewner inequalities).** For real
symmetric `Fe`, `Fb`: neither INVENTED nor LOST iff both `F_box / c + I / τ² − F_emu` and
`F_emu / c + I / τ² − F_box` are positive semidefinite.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST". -/
theorem not_invented_and_not_lost_iff [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) :
    (¬ Invented c τ (matForm Fe) (matForm Fb) ∧ ¬ Lost c τ (matForm Fe) (matForm Fb)) ↔
      ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).PosSemidef ∧
      ((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).PosSemidef := by
  rw [invented_iff_not_posSemidef hFe hFb, lost_iff_not_posSemidef hFe hFb, not_not, not_not]

open scoped MatrixOrder in
/-- **Bridge (1) in Mathlib's Loewner order.** With `≤` the Loewner order on real matrices
(`Matrix.le_iff : A ≤ B ↔ (B - A).PosSemidef`, scope `MatrixOrder`), the rule of `Basic.lean`
is literally the pre-registered sentence
"INVENTED if F_emu ⋠ F_box/0.64 + I/τ²". -/
theorem invented_iff_not_le [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) :
    Invented c τ (matForm Fe) (matForm Fb) ↔
      ¬ (Fe ≤ (1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) := by
  rw [Matrix.le_iff]
  exact invented_iff_not_posSemidef hFe hFb c τ

open scoped MatrixOrder in
/-- **Bridge (1′) in Mathlib's Loewner order.** The rule `Lost` of `Basic.lean` is literally
"LOST if F_box ⋠ F_emu/0.64 + I/τ²". -/
theorem lost_iff_not_le [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) :
    Lost c τ (matForm Fe) (matForm Fb) ↔
      ¬ (Fb ≤ (1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) :=
  invented_iff_not_le hFb hFe c τ

open scoped MatrixOrder in
/-- Non-vacuity of the Loewner-order form at the pre-registered constants:
`F_emu ⋠ F_box / 0.64 + I / (ln 1.5)²` for the running example. -/
example : ¬ (FeEx ≤ (1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) :=
  (invented_iff_not_le isSymm_FeEx isSymm_FbEx cPre τPre).mp (invented_ex cPre)

/-- **Bridge (1), pre-registered instance** `c = cPre = 16/25 = 0.64`, `τ = τPre = ln 1.5`:
for real symmetric `Fe`, `Fb`, INVENTED holds iff
`(25/16) • F_box + (1 / (ln 1.5)²) • 1 - F_emu` is not positive semidefinite
(`25/16 = 1.5625` is the "1.56×" of the pre-registration).

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²"; "Thresholds: σ_f = τ = ln 1.5;
structural factor 0.64". -/
theorem invented_pre_iff [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) :
    Invented cPre τPre (matForm Fe) (matForm Fb) ↔
      ¬ ((25 / 16 : ℝ) • Fb + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
          - Fe).PosSemidef := by
  rw [invented_iff_not_posSemidef hFe hFb, show (1 : ℝ) / cPre = 25 / 16 by norm_num [cPre],
    show τPre = Real.log (3 / 2) from rfl]

/-- **Bridge (1′), pre-registered instance**: for real symmetric `Fe`, `Fb`, LOST holds iff
`(25/16) • F_emu + (1 / (ln 1.5)²) • 1 - F_box` is not positive semidefinite.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem lost_pre_iff [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) :
    Lost cPre τPre (matForm Fe) (matForm Fb) ↔
      ¬ ((25 / 16 : ℝ) • Fe + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
          - Fb).PosSemidef :=
  invented_pre_iff hFb hFe

open scoped MatrixOrder in
/-- **Bridge (1), the pre-registered sentence with its decimal constants.** For real symmetric
`Fe = F_emu`, `Fb = F_box`: the rule `Invented` of `Basic.lean` at the pre-registered
constants holds iff `F_emu ⋠ F_box / 0.64 + I / (ln 1.5)²` in the Loewner order. Here `0.64`
and `1.5` are the decimal numbers of the pre-registration (`cPre = 16/25` and
`τPre = ln (3/2)` in `Basic.lean`).

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²"; "Thresholds: σ_f = τ = ln 1.5;
structural factor 0.64". -/
theorem invented_pre_iff_not_le [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) :
    Invented cPre τPre (matForm Fe) (matForm Fb) ↔
      ¬ (Fe ≤ (1 / (0.64 : ℝ)) • Fb + (1 / Real.log 1.5 ^ 2) • (1 : Matrix n n ℝ)) := by
  have hc : (1 : ℝ) / cPre = 1 / 0.64 := by norm_num [cPre]
  have hτ : τPre = Real.log 1.5 := by
    rw [τPre]
    norm_num
  rw [invented_iff_not_le hFe hFb, hc, hτ]

open scoped MatrixOrder in
/-- **Bridge (1′), the pre-registered sentence with its decimal constants.** For real
symmetric `Fe = F_emu`, `Fb = F_box`: the rule `Lost` of `Basic.lean` at the pre-registered
constants holds iff `F_box ⋠ F_emu / 0.64 + I / (ln 1.5)²` in the Loewner order.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image."; "Thresholds:
σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem lost_pre_iff_not_le [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) :
    Lost cPre τPre (matForm Fe) (matForm Fb) ↔
      ¬ (Fb ≤ (1 / (0.64 : ℝ)) • Fe + (1 / Real.log 1.5 ^ 2) • (1 : Matrix n n ℝ)) :=
  invented_pre_iff_not_le hFb hFe

open scoped MatrixOrder in
/-- Non-vacuity of the decimal form: `F_emu ⋠ F_box / 0.64 + I / (ln 1.5)²` for the running
example. -/
example :
    ¬ (FeEx ≤ (1 / (0.64 : ℝ)) • FbEx
        + (1 / Real.log 1.5 ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) :=
  (invented_pre_iff_not_le isSymm_FeEx isSymm_FbEx).mp (invented_ex cPre)

/-- Non-vacuity of Bridge (1) at the pre-registered constants, from forms to matrices: the
rule fires for the running example (`invented_ex`), so the rule matrix
`(25/16) • F_box + (1 / (ln 1.5)²) • 1 - F_emu` is not positive semidefinite. -/
example :
    ¬ ((25 / 16 : ℝ) • FbEx + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)
        - FeEx).PosSemidef :=
  (invented_pre_iff isSymm_FeEx isSymm_FbEx).mp (invented_ex cPre)

/-- Non-vacuity of Bridge (1) at the pre-registered constants, from matrices to forms: the
`(2,2)` entry of the rule matrix of the running example is `1 / (ln 1.5)² - 16 < 0`, so the
matrix is not positive semidefinite, hence the rule fires. -/
example : Invented cPre τPre (matForm FeEx) (matForm FbEx) := by
  rw [invented_pre_iff isSymm_FeEx isSymm_FbEx]
  intro h
  have h11 := h.diag_nonneg (i := 1)
  have hτ : (Real.log (3 / 2) ^ 2)⁻¹ ≤ 9 := by
    have h9 := one_div_τPre_sq_le
    rwa [one_div] at h9
  norm_num [FeEx, FbEx] at h11
  linarith

/-- Non-vacuity of Bridge (1′) at the pre-registered constants: the running example is not
LOST. The matrix `(25/16) • F_emu + (1 / (ln 1.5)²) • 1 - F_box` is diagonal with entries
`9/16 + 1/(ln 1.5)²` and `25 + 1/(ln 1.5)²`, hence positive semidefinite. -/
theorem not_lost_ex : ¬ Lost cPre τPre (matForm FeEx) (matForm FbEx) := by
  rw [lost_pre_iff isSymm_FeEx isSymm_FbEx, not_not]
  have hd : (25 / 16 : ℝ) • FeEx + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)
      - FbEx = Matrix.diagonal ![9 / 16 + 1 / Real.log (3 / 2) ^ 2,
        25 + 1 / Real.log (3 / 2) ^ 2] := by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [FeEx, FbEx]
    ring
  rw [hd]
  refine Matrix.PosSemidef.diagonal fun i => ?_
  have ht : (0 : ℝ) ≤ 1 / Real.log (3 / 2) ^ 2 := by positivity
  fin_cases i
  · show (0 : ℝ) ≤ 9 / 16 + 1 / Real.log (3 / 2) ^ 2
    linarith
  · show (0 : ℝ) ≤ 25 + 1 / Real.log (3 / 2) ^ 2
    linarith

/-- Non-vacuity of Bridge (1′), general statement: the running example is not LOST, so
`(1/c) • F_emu + (1/τ²) • 1 - F_box` is positive semidefinite at the pre-registered
constants. -/
example :
    ((1 / cPre) • FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FbEx).PosSemidef :=
  not_not.mp ((lost_iff_not_posSemidef isSymm_FeEx isSymm_FbEx cPre τPre).not.mp not_lost_ex)

open scoped MatrixOrder in
/-- Non-vacuity of Bridge (1′) in the Loewner order: `F_box ⪯ F_emu / 0.64 + I / (ln 1.5)²`
for the running example. -/
example : FbEx ≤ (1 / cPre) • FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) :=
  not_not.mp ((lost_iff_not_le isSymm_FeEx isSymm_FbEx cPre τPre).not.mp not_lost_ex)

open scoped MatrixOrder in
/-- Non-vacuity of the decimal form of Bridge (1′): `F_box ⪯ F_emu / 0.64 + I / (ln 1.5)²`
for the running example. -/
example :
    FbEx ≤ (1 / (0.64 : ℝ)) • FeEx + (1 / Real.log 1.5 ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) :=
  not_not.mp ((lost_pre_iff_not_le isSymm_FeEx isSymm_FbEx).not.mp not_lost_ex)

/-- Non-vacuity of Bridge (1″): the running example fails the structural part of P3, so the
two rule matrices are not both positive semidefinite. -/
example :
    ¬ (((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FeEx).PosSemidef ∧
      ((1 / cPre) • FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FbEx).PosSemidef) :=
  fun h => ((not_invented_and_not_lost_iff isSymm_FeEx isSymm_FbEx cPre τPre).mpr h).1
    (invented_ex cPre)

/-- Non-vacuity of Bridge (1″), passing case: an emulator identical to the box passes the
structural part of P3 at the pre-registered constants. Both rule matrices are then
`(9/16) • F_box + (1/(ln 1.5)²) • 1`, the diagonal matrix with entries `9/16 + 1/(ln 1.5)²`
and `1/(ln 1.5)²`, which is positive semidefinite. -/
example :
    ¬ Invented cPre τPre (matForm FbEx) (matForm FbEx) ∧
      ¬ Lost cPre τPre (matForm FbEx) (matForm FbEx) := by
  have hd : (1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FbEx
      = Matrix.diagonal ![9 / 16 + 1 / τPre ^ 2, 1 / τPre ^ 2] := by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [FbEx, cPre]
    ring
  have hpsd :
      ((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FbEx).PosSemidef := by
    rw [hd]
    refine Matrix.PosSemidef.diagonal fun i => ?_
    have ht : (0 : ℝ) ≤ 1 / τPre ^ 2 := by positivity
    fin_cases i
    · show (0 : ℝ) ≤ 9 / 16 + 1 / τPre ^ 2
      linarith
    · show (0 : ℝ) ≤ 1 / τPre ^ 2
      exact ht
  exact (not_invented_and_not_lost_iff isSymm_FbEx isSymm_FbEx cPre τPre).mpr ⟨hpsd, hpsd⟩

/-- **Symmetry cannot be dropped in Bridge (1).** For the antisymmetric
`Fe = !![0, 1; -1, 0]` (whose quadratic form is zero), `Fb = 0` and `c = τ = 1`, the rule does
not fire, and yet `(1/c) • Fb + (1/τ²) • 1 - Fe` is not positive semidefinite, because it is
not symmetric. So the equivalence of `invented_iff_not_posSemidef` fails for this
non-symmetric `Fe`. -/
theorem symmetry_needed :
    ¬ Invented 1 1 (matForm !![0, 1; -1, 0]) (matForm (0 : Matrix (Fin 2) (Fin 2) ℝ)) ∧
      ¬ ((1 / (1 : ℝ)) • (0 : Matrix (Fin 2) (Fin 2) ℝ)
          + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - !![0, 1; -1, 0]).PosSemidef := by
  constructor
  · rintro ⟨x, hx⟩
    rw [matForm_fin_two, matForm_zero] at hx
    have h2 : 0 ≤ ‖x‖ ^ 2 := sq_nonneg _
    norm_num at hx
    linarith
  · intro h
    have h01 := congrFun (congrFun (Matrix.isHermitian_iff_isSymm.mp h.isHermitian) 0) 1
    norm_num [Matrix.transpose_apply] at h01

/-! ## Bridge (3): the Fisher form is the quadratic form of `JᵀJ` -/

/-- The continuous linear map `x ↦ A x` between Euclidean spaces given by a real `m × n`
matrix `A`: Mathlib's `Matrix.toEuclideanLin A`, made continuous. -/
abbrev toCLM [DecidableEq n] (A : Matrix m n ℝ) :
    EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m :=
  LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin A)

/-- `toCLM A` is matrix-times-vector on coordinates. -/
theorem toCLM_apply [DecidableEq n] (A : Matrix m n ℝ) (x : EuclideanSpace ℝ n) :
    (toCLM A x).ofLp = A *ᵥ x.ofLp :=
  rfl

/-- **Bridge (3) (the Fisher matrix is `F = JᵀJ`).** For a real `m × n` matrix `A` (a
Jacobian), the Fisher form `x ↦ ‖A x‖²` of `Basic.lean`, taken for the linear map `x ↦ A x`
between Euclidean spaces, equals the quadratic form `x ↦ xᵀ (AᵀA) x` of the matrix `Aᵀ * A`.

Pre-registration (setting): "J = Dr; the Fisher matrix is F = JᵀJ". -/
theorem fisherForm_toCLM [DecidableEq n] (A : Matrix m n ℝ) :
    fisherForm (toCLM A) = matForm (Aᵀ * A) := by
  funext x
  rw [fisherForm_apply, ← dotProduct_self_eq_norm_sq, toCLM_apply, matForm_apply,
    ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec x.ofLp Aᵀ, Matrix.vecMul_transpose]

/-- Non-vacuity of Bridge (3): the Fisher form of the example emulator Jacobian
`!![1, 0; 0, 4]` is the quadratic form of `!![1, 0; 0, 16]`. -/
example : fisherForm (toCLM JeEx) = matForm FeEx := by
  rw [fisherForm_toCLM, JeEx_transpose_mul_self]

/-- The Jacobian matrix of a continuous linear map between Euclidean spaces: entry `(i, j)` is
the `i`-th coordinate of the image of the `j`-th basis vector. -/
def jacobianMatrix [DecidableEq n] (J : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m) :
    Matrix m n ℝ :=
  Matrix.of fun i j => (J (EuclideanSpace.single j 1)).ofLp i

omit [Fintype n] [Fintype m] in
theorem jacobianMatrix_apply [DecidableEq n] (J : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m)
    (i : m) (j : n) : jacobianMatrix J i j = (J (EuclideanSpace.single j 1)).ofLp i :=
  rfl

/-- The Jacobian matrix of `x ↦ A x` is `A`. -/
theorem jacobianMatrix_toCLM [DecidableEq n] (A : Matrix m n ℝ) :
    jacobianMatrix (toCLM A) = A := by
  ext i j
  simp [jacobianMatrix_apply]

/-- Every continuous linear map between Euclidean spaces is `x ↦ M x` for its Jacobian
matrix `M`. -/
theorem toCLM_jacobianMatrix [DecidableEq n] (J : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m) :
    toCLM (jacobianMatrix J) = J := by
  apply ContinuousLinearMap.coe_injective
  refine (EuclideanSpace.basisFun n ℝ).toBasis.ext fun j => ?_
  ext i
  simp [jacobianMatrix_apply]

/-- **Bridge (3), for an arbitrary Jacobian.** For every continuous linear map `J` between
Euclidean spaces (the derivative `J = Dr` of the whitened residual), the Fisher form
`x ↦ ‖J x‖²` of `Basic.lean` is the quadratic form of `MᵀM`, where `M = jacobianMatrix J` is
the Jacobian matrix of `J`.

Pre-registration (setting): "J = Dr; the Fisher matrix is F = JᵀJ". -/
theorem fisherForm_eq_matForm_jacobianMatrix [DecidableEq n]
    (J : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m) :
    fisherForm J = matForm ((jacobianMatrix J)ᵀ * jacobianMatrix J) := by
  rw [← fisherForm_toCLM, toCLM_jacobianMatrix]

/-- Non-vacuity: the general statement applied to the map of the example emulator Jacobian
gives back the example Fisher matrix. -/
example : fisherForm (toCLM JeEx) = matForm FeEx := by
  rw [fisherForm_eq_matForm_jacobianMatrix, jacobianMatrix_toCLM, JeEx_transpose_mul_self]

/-- **Bridge (3′) (the rule for Fisher forms is the matrix rule for `JᵀJ`).** For real
`m × n` Jacobian matrices `Je` (emulator) and `Jb` (box), with Fisher matrices
`F_emu = JeᵀJe` and `F_box = JbᵀJb`, and any real `c`, `τ`: the rule `Invented` of `Basic.lean`
applied to the two Fisher forms holds iff `(1/c) • JbᵀJb + (1/τ²) • 1 - JeᵀJe` is not positive
semidefinite. No symmetry hypothesis is left, because `JᵀJ` is symmetric.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²", with "the Fisher matrix is
F = JᵀJ" and "F_emu = J̃ᵀJ̃". -/
theorem invented_fisherForm_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) (c τ : ℝ) :
    Invented c τ (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) ↔
      ¬ ((1 / c) • (Jbᵀ * Jb) + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Jeᵀ * Je).PosSemidef := by
  rw [fisherForm_toCLM, fisherForm_toCLM]
  exact invented_iff_not_posSemidef (Matrix.isSymm_transpose_mul_self Je)
    (Matrix.isSymm_transpose_mul_self Jb) c τ

/-- **Bridge (3″)**: the mirror statement for LOST and Fisher matrices `JᵀJ`.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem lost_fisherForm_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) (c τ : ℝ) :
    Lost c τ (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) ↔
      ¬ ((1 / c) • (Jeᵀ * Je) + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Jbᵀ * Jb).PosSemidef :=
  invented_fisherForm_iff Jb Je c τ

/-- **Bridge (3′), pre-registered instance** (`c = 0.64`, `τ = ln 1.5`): for Jacobian matrices
`Je`, `Jb`, INVENTED holds for the Fisher forms iff
`(25/16) • JbᵀJb + (1 / (ln 1.5)²) • 1 - JeᵀJe` is not positive semidefinite.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²"; "the Fisher matrix is F = JᵀJ";
"Thresholds: σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem invented_fisherForm_pre_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) :
    Invented cPre τPre (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) ↔
      ¬ ((25 / 16 : ℝ) • (Jbᵀ * Jb) + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
          - Jeᵀ * Je).PosSemidef := by
  rw [invented_fisherForm_iff, show (1 : ℝ) / cPre = 25 / 16 by norm_num [cPre],
    show τPre = Real.log (3 / 2) from rfl]

/-- **Bridge (3″), pre-registered instance** (`c = 0.64`, `τ = ln 1.5`): for Jacobian matrices
`Je`, `Jb`, LOST holds for the Fisher forms iff
`(25/16) • JeᵀJe + (1 / (ln 1.5)²) • 1 - JbᵀJb` is not positive semidefinite.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image."; "the Fisher matrix
is F = JᵀJ"; "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem lost_fisherForm_pre_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) :
    Lost cPre τPre (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) ↔
      ¬ ((25 / 16 : ℝ) • (Jeᵀ * Je) + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
          - Jbᵀ * Jb).PosSemidef :=
  invented_fisherForm_pre_iff Jb Je

/-- The rule fires for the Fisher forms of the two example Jacobians (pre-registered
constants). -/
theorem invented_fisherForm_ex :
    Invented cPre τPre (fisherForm (toCLM JeEx)) (fisherForm (toCLM JbEx)) := by
  rw [fisherForm_toCLM, fisherForm_toCLM, JeEx_transpose_mul_self, JbEx_transpose_mul_self]
  exact invented_ex cPre

/-- Non-vacuity of Bridge (3′) at the pre-registered constants: for the two example
Jacobians, `(25/16) • JbᵀJb + (1 / (ln 1.5)²) • 1 - JeᵀJe` is not positive semidefinite. -/
example :
    ¬ ((25 / 16 : ℝ) • (JbExᵀ * JbEx)
        + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)
        - JeExᵀ * JeEx).PosSemidef :=
  (invented_fisherForm_pre_iff JeEx JbEx).mp invented_fisherForm_ex

/-- Non-vacuity of Bridge (3″): the example emulator is not LOST, so
`(25/16) • JeᵀJe + (1 / (ln 1.5)²) • 1 - JbᵀJb` is positive semidefinite. -/
example :
    ((25 / 16 : ℝ) • (JeExᵀ * JeEx)
        + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)
        - JbExᵀ * JbEx).PosSemidef := by
  refine not_not.mp ((lost_fisherForm_pre_iff JeEx JbEx).not.mp ?_)
  rw [fisherForm_toCLM, fisherForm_toCLM, JeEx_transpose_mul_self, JbEx_transpose_mul_self]
  exact not_lost_ex

/-! ## Bridge (4): one eigenvalue test -/

/-- **Bridge (4) (one eigenvalue test).** Let the rule matrix
`D = (1/c) • Fb + (1/τ²) • 1 - Fe` be symmetric (for real matrices `IsHermitian` is `IsSymm`;
it holds when `Fe`, `Fb` are symmetric, see `isSymm_ruleMatrix`). Then INVENTED holds iff
some eigenvalue of `D` is negative. The eigenvalues are those of Mathlib's spectral theorem,
`Matrix.IsHermitian.eigenvalues`, listed with multiplicity.

Pre-registration: "Each is one eigenvalue test on the free subspace." (For the restriction to
the free subspace see `invented_freeSubspace_iff_exists_eigenvalue_neg`.) -/
theorem invented_iff_exists_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ} {c τ : ℝ}
    (hD : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).IsHermitian) :
    Invented c τ (matForm Fe) (matForm Fb) ↔ ∃ i, hD.eigenvalues i < 0 := by
  rw [invented_iff_not_posSemidef_of_isSymm (Matrix.isHermitian_iff_isSymm.mp hD),
    hD.posSemidef_iff_eigenvalues_nonneg]
  simp [Pi.le_def]

/-- Non-vacuity of Bridge (4) at the pre-registered constants: the symmetric rule matrix of
the running example has a negative eigenvalue. -/
example :
    ∃ i, (Matrix.isHermitian_iff_isSymm.mpr
      (isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre)).eigenvalues i < 0 :=
  (invented_iff_exists_eigenvalue_neg _).mp (invented_ex cPre)

/-- **Bridge (4), pre-registered instance** (`c = 0.64`, `τ = ln 1.5`): with the matrix
`D = (25/16) • F_box + (1/(ln 1.5)²) • 1 - F_emu` symmetric, INVENTED holds iff some
eigenvalue of `D` is negative.

Pre-registration: "Each is one eigenvalue test on the free subspace."; "Thresholds:
σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem invented_pre_iff_exists_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hD : ((25 / 16 : ℝ) • Fb + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
      - Fe).IsHermitian) :
    Invented cPre τPre (matForm Fe) (matForm Fb) ↔ ∃ i, hD.eigenvalues i < 0 := by
  have hc : (1 : ℝ) / cPre = 25 / 16 := by norm_num [cPre]
  have hτ : τPre = Real.log (3 / 2) := rfl
  have hS : ((1 / cPre) • Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ) - Fe).IsSymm := by
    rw [hc, hτ]
    exact Matrix.isHermitian_iff_isSymm.mp hD
  rw [invented_iff_not_posSemidef_of_isSymm hS, hc, hτ, hD.posSemidef_iff_eigenvalues_nonneg]
  simp [Pi.le_def]

/-- Non-vacuity of the pre-registered instance of Bridge (4) for the running example. -/
example :
    ∃ i, (Matrix.isHermitian_iff_isSymm.mpr
      (((isSymm_FbEx.smul (25 / 16 : ℝ)).add
        (Matrix.isSymm_one.smul (1 / Real.log (3 / 2) ^ 2))).sub isSymm_FeEx)).eigenvalues i
        < 0 :=
  (invented_pre_iff_exists_eigenvalue_neg _).mp (invented_ex cPre)

/-- **Bridge (4′)**: the mirror eigenvalue test for LOST, on the symmetric matrix
`(1/c) • Fe + (1/τ²) • 1 - Fb`.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem lost_iff_exists_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ} {c τ : ℝ}
    (hD : ((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).IsHermitian) :
    Lost c τ (matForm Fe) (matForm Fb) ↔ ∃ i, hD.eigenvalues i < 0 :=
  invented_iff_exists_eigenvalue_neg hD

/-- Non-vacuity of Bridge (4′): the running example is not LOST, so no eigenvalue of
`(1/c) • F_emu + (1/τ²) • 1 - F_box` is negative. -/
example :
    ¬ ∃ i, (Matrix.isHermitian_iff_isSymm.mpr
      (isSymm_ruleMatrix isSymm_FbEx isSymm_FeEx cPre τPre)).eigenvalues i < 0 :=
  fun h => not_lost_ex ((lost_iff_exists_eigenvalue_neg _).mpr h)

/-- **Bridge (4), smallest-eigenvalue form.** In dimension at least one, with the rule matrix
`D = (1/c) • Fb + (1/τ²) • 1 - Fe` symmetric, INVENTED holds iff the smallest eigenvalue of
`D` is negative: a single number is tested.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem invented_iff_min_eigenvalue_neg [DecidableEq n] [Nonempty n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} (hD : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).IsHermitian) :
    Invented c τ (matForm Fe) (matForm Fb) ↔
      Finset.univ.inf' Finset.univ_nonempty hD.eigenvalues < 0 := by
  rw [invented_iff_exists_eigenvalue_neg hD, Finset.inf'_lt_iff]
  simp

/-- Non-vacuity of the smallest-eigenvalue form for the running example. -/
example :
    Finset.univ.inf' Finset.univ_nonempty (Matrix.isHermitian_iff_isSymm.mpr
      (isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre)).eigenvalues < 0 :=
  (invented_iff_min_eigenvalue_neg _).mp (invented_ex cPre)

/-- **Bridge (4′), smallest-eigenvalue form**: in dimension at least one, with
`(1/c) • Fe + (1/τ²) • 1 - Fb` symmetric, LOST holds iff the smallest eigenvalue of that
matrix is negative.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem lost_iff_min_eigenvalue_neg [DecidableEq n] [Nonempty n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} (hD : ((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).IsHermitian) :
    Lost c τ (matForm Fe) (matForm Fb) ↔
      Finset.univ.inf' Finset.univ_nonempty hD.eigenvalues < 0 :=
  invented_iff_min_eigenvalue_neg hD

/-- Non-vacuity of Bridge (4′), smallest-eigenvalue form: the running example is not LOST, so
the smallest eigenvalue of `(1/c) • F_emu + (1/τ²) • 1 - F_box` is nonnegative. -/
example :
    0 ≤ Finset.univ.inf' Finset.univ_nonempty (Matrix.isHermitian_iff_isSymm.mpr
      (isSymm_ruleMatrix isSymm_FbEx isSymm_FeEx cPre τPre)).eigenvalues :=
  not_lt.mp fun h => not_lost_ex ((lost_iff_min_eigenvalue_neg _).mpr h)

/-- A negative eigenpair of the rule matrix is an invented direction: if `D v = μ v` with
`v ≠ 0` and `μ < 0`, where `D = (1/c) • Fb + (1/τ²) • 1 - Fe`, then INVENTED holds, with
witness `v`. No symmetry is needed. -/
theorem invented_of_neg_eigenpair [DecidableEq n] {Fe Fb : Matrix n n ℝ} {c τ μ : ℝ}
    {v : n → ℝ} (hμ : μ < 0) (hv : v ≠ 0)
    (hDv : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe) *ᵥ v = μ • v) :
    Invented c τ (matForm Fe) (matForm Fb) := by
  refine ⟨WithLp.toLp 2 v, ?_⟩
  have h1 := matForm_ruleMatrix Fe Fb c τ (WithLp.toLp 2 v)
  have h2 : matForm ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe) (WithLp.toLp 2 v)
      = μ * ‖WithLp.toLp 2 v‖ ^ 2 := by
    rw [← dotProduct_self_eq_norm_sq, matForm_apply]
    simp only [hDv, dotProduct_smul, smul_eq_mul]
  have h3 : 0 < ‖WithLp.toLp 2 v‖ := norm_pos_iff.mpr (by simpa using hv)
  have h4 : μ * ‖WithLp.toLp 2 v‖ ^ 2 < 0 := mul_neg_of_neg_of_pos hμ (by positivity)
  linarith

/-- **Bridge (4), eigenpair form.** Let the rule matrix `D = (1/c) • Fb + (1/τ²) • 1 - Fe` be
symmetric. Then INVENTED holds iff `D` has a negative eigenvalue in the elementary sense:
there are `μ < 0` and a nonzero vector `v` with `D v = μ v`. Such a `v` is an invented
direction (`invented_of_neg_eigenpair`).

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem invented_iff_exists_neg_eigenpair [DecidableEq n] {Fe Fb : Matrix n n ℝ} {c τ : ℝ}
    (hD : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).IsSymm) :
    Invented c τ (matForm Fe) (matForm Fb) ↔
      ∃ μ : ℝ, μ < 0 ∧ ∃ v : n → ℝ, v ≠ 0 ∧
        ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe) *ᵥ v = μ • v := by
  constructor
  · intro h
    have hH := Matrix.isHermitian_iff_isSymm.mpr hD
    obtain ⟨i, hi⟩ := (invented_iff_exists_eigenvalue_neg hH).mp h
    refine ⟨hH.eigenvalues i, hi, (hH.eigenvectorBasis i).ofLp, ?_,
      hH.mulVec_eigenvectorBasis i⟩
    have h0 := hH.eigenvectorBasis.orthonormal.ne_zero i
    simpa using h0
  · rintro ⟨μ, hμ, v, hv, hDv⟩
    exact invented_of_neg_eigenpair hμ hv hDv

/-- Non-vacuity of the eigenpair form: for the running example, `v = e₂ = (0, 1)` is an
eigenvector of the rule matrix for the negative eigenvalue `μ = 1 / (ln 1.5)² - 16`. -/
example :
    ∃ μ : ℝ, μ < 0 ∧ ∃ v : Fin 2 → ℝ, v ≠ 0 ∧
      ((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FeEx) *ᵥ v
        = μ • v := by
  refine ⟨1 / τPre ^ 2 - 16, ?_, ![0, 1], ?_, ?_⟩
  · have := one_div_τPre_sq_le
    linarith
  · intro h
    have := congrFun h 1
    simp at this
  · ext i
    fin_cases i <;> simp [FeEx, FbEx, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

/-- Non-vacuity of the eigenpair form, the other way: the theorem yields a negative eigenpair
for the running example from the fact that the rule fires. -/
example :
    ∃ μ : ℝ, μ < 0 ∧ ∃ v : Fin 2 → ℝ, v ≠ 0 ∧
      ((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FeEx) *ᵥ v
        = μ • v :=
  (invented_iff_exists_neg_eigenpair (isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre)).mp
    (invented_ex cPre)

/-! ## Bridge (5): the rule on the free subspace -/

omit [Fintype n] in
/-- The free subspace for a set `S` of free coordinates (the coordinates not at a bound): all
vectors whose coordinates outside `S` vanish. -/
def freeSubspace (S : Finset n) : Submodule ℝ (EuclideanSpace ℝ n) where
  carrier := {x | ∀ i, i ∉ S → x.ofLp i = 0}
  add_mem' := fun {x y} hx hy i hi => by simp [hx i hi, hy i hi]
  zero_mem' := fun i _ => rfl
  smul_mem' := fun a x hx i hi => by simp [hx i hi]

omit [Fintype n] in
theorem mem_freeSubspace {S : Finset n} {x : EuclideanSpace ℝ n} :
    x ∈ freeSubspace S ↔ ∀ i, i ∉ S → x.ofLp i = 0 :=
  Iff.rfl

/-- The rule of `Basic.lean` on the free subspace (that is `Invented` with
`V := freeSubspace S`, the restricted forms and the restricted Euclidean norm), written out:
some direction supported on the free coordinates violates the inequality. -/
theorem invented_freeSubspace_iff_exists (S : Finset n) (c τ : ℝ)
    (qe qb : EuclideanSpace ℝ n → ℝ) :
    Invented c τ (fun x : freeSubspace S => qe x) (fun x : freeSubspace S => qb x) ↔
      ∃ x : EuclideanSpace ℝ n, (∀ i, i ∉ S → x.ofLp i = 0) ∧
        qe x > qb x / c + ‖x‖ ^ 2 / τ ^ 2 := by
  constructor
  · rintro ⟨⟨x, hx⟩, h⟩
    exact ⟨x, hx, h⟩
  · rintro ⟨x, hx, h⟩
    exact ⟨⟨x, hx⟩, h⟩

/-- With every coordinate free, the rule on the free subspace is the unrestricted rule. -/
theorem invented_freeSubspace_univ_iff (c τ : ℝ) (qe qb : EuclideanSpace ℝ n → ℝ) :
    Invented c τ (fun x : freeSubspace (Finset.univ : Finset n) => qe x)
        (fun x : freeSubspace (Finset.univ : Finset n) => qb x) ↔
      Invented c τ qe qb := by
  rw [invented_freeSubspace_iff_exists]
  simp [Invented]

/-- Zero-extension of a vector on the free coordinates to the whole space. -/
def extendZero [DecidableEq n] (S : Finset n) (y : EuclideanSpace ℝ S) : EuclideanSpace ℝ n :=
  WithLp.toLp 2 fun i => if h : i ∈ S then y.ofLp ⟨i, h⟩ else 0

omit [Fintype n] in
theorem extendZero_apply_of_not_mem [DecidableEq n] (S : Finset n) (y : EuclideanSpace ℝ S)
    {i : n} (hi : i ∉ S) : (extendZero S y).ofLp i = 0 := by
  simp [extendZero, hi]

omit [Fintype n] in
theorem extendZero_apply_coe [DecidableEq n] (S : Finset n) (y : EuclideanSpace ℝ S) (i : S) :
    (extendZero S y).ofLp i = y.ofLp i := by
  simp [extendZero]

omit [Fintype n] in
theorem extendZero_mem [DecidableEq n] (S : Finset n) (y : EuclideanSpace ℝ S) :
    extendZero S y ∈ freeSubspace S :=
  fun _ hi => extendZero_apply_of_not_mem S y hi

/-- A sum over all coordinates of a function vanishing outside `S` is the sum over `S`. -/
theorem sum_eq_sum_coe (S : Finset n) (g : n → ℝ) (hg : ∀ i, i ∉ S → g i = 0) :
    ∑ i, g i = ∑ i : S, g i := by
  rw [Finset.sum_coe_sort S g]
  exact (Finset.sum_subset (Finset.subset_univ S) (fun i _ hi => hg i hi)).symm

/-- Zero-extension preserves the Euclidean norm. -/
theorem norm_extendZero [DecidableEq n] (S : Finset n) (y : EuclideanSpace ℝ S) :
    ‖extendZero S y‖ = ‖y‖ := by
  have h : ‖extendZero S y‖ ^ 2 = ‖y‖ ^ 2 := by
    rw [EuclideanSpace.real_norm_sq_eq, EuclideanSpace.real_norm_sq_eq,
      sum_eq_sum_coe S _ (fun i hi => by rw [extendZero_apply_of_not_mem S y hi]; simp)]
    exact Finset.sum_congr rfl fun i _ => by rw [extendZero_apply_coe]
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp h

/-- The quadratic form of a principal submatrix is the quadratic form of the matrix on the
zero-extended vector. -/
theorem matForm_extendZero [DecidableEq n] (F : Matrix n n ℝ) (S : Finset n)
    (y : EuclideanSpace ℝ S) :
    matForm F (extendZero S y)
      = matForm (F.submatrix (fun i : S => (i : n)) (fun i : S => (i : n))) y := by
  rw [matForm_eq_sum, matForm_eq_sum,
    sum_eq_sum_coe S _ (fun i hi => by simp [extendZero_apply_of_not_mem S y hi])]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [sum_eq_sum_coe S _ (fun j hj => by simp [extendZero_apply_of_not_mem S y hj])]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [extendZero_apply_coe, extendZero_apply_coe, Matrix.submatrix_apply]

/-- **Bridge (5) (the rule on the free subspace is the rule for the principal submatrices).**
For any real square matrices `Fe`, `Fb`, any real `c`, `τ` and a set `S` of free coordinates:
INVENTED on the free subspace (the rule of `Basic.lean` with `V := freeSubspace S`, the
restricted forms and the restricted Euclidean norm) holds iff INVENTED holds for the
principal submatrices `Fe[S,S]`, `Fb[S,S]` on `EuclideanSpace ℝ S`.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem invented_freeSubspace_iff_submatrix [DecidableEq n] (Fe Fb : Matrix n n ℝ) (c τ : ℝ)
    (S : Finset n) :
    Invented c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      Invented c τ (matForm (Fe.submatrix (fun i : S => (i : n)) (fun i : S => (i : n))))
        (matForm (Fb.submatrix (fun i : S => (i : n)) (fun i : S => (i : n)))) := by
  rw [invented_freeSubspace_iff_exists]
  constructor
  · rintro ⟨x, hx, h⟩
    have hxy : x = extendZero S (WithLp.toLp 2 fun i : S => x.ofLp i) := by
      ext i
      by_cases hi : i ∈ S
      · simp [extendZero, hi]
      · simp [extendZero, hi, hx i hi]
    refine ⟨WithLp.toLp 2 fun i : S => x.ofLp i, ?_⟩
    rw [← matForm_extendZero, ← matForm_extendZero, ← norm_extendZero, ← hxy]
    exact h
  · rintro ⟨y, h⟩
    refine ⟨extendZero S y, extendZero_mem S y, ?_⟩
    rw [matForm_extendZero, matForm_extendZero, norm_extendZero]
    exact h

omit [Fintype n] in
/-- The principal submatrix of the rule matrix is the rule matrix of the principal
submatrices. -/
theorem submatrix_ruleMatrix [DecidableEq n] (Fe Fb : Matrix n n ℝ) (c τ : ℝ) (S : Finset n) :
    ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).submatrix
        (fun i : S => (i : n)) (fun i : S => (i : n))
      = (1 / c) • Fb.submatrix (fun i : S => (i : n)) (fun i : S => (i : n))
        + (1 / τ ^ 2) • (1 : Matrix S S ℝ)
        - Fe.submatrix (fun i : S => (i : n)) (fun i : S => (i : n)) := by
  rw [Matrix.submatrix_sub, Matrix.submatrix_add, Matrix.submatrix_smul, Matrix.submatrix_smul]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply]
  rw [Matrix.submatrix_one _ Subtype.val_injective]

/-- **Bridge (5), matrix form.** For real symmetric `Fe`, `Fb`, any real `c`, `τ` and a set
`S` of free coordinates: INVENTED on the free subspace holds iff the principal submatrix on
`S` of the rule matrix `(1/c) • Fb + (1/τ²) • 1 - Fe` is not positive semidefinite.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem invented_freeSubspace_iff_not_posSemidef [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) (S : Finset n) :
    Invented c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      ¬ (((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).submatrix
          (fun i : S => (i : n)) (fun i : S => (i : n))).PosSemidef := by
  rw [invented_freeSubspace_iff_submatrix, submatrix_ruleMatrix,
    invented_iff_not_posSemidef (hFe.submatrix _) (hFb.submatrix _)]

/-- **Bridge (5′)**: the mirror statement for LOST on the free subspace. For real symmetric
`Fe`, `Fb`, any real `c`, `τ` and a set `S` of free coordinates: LOST on the free subspace
holds iff the principal submatrix on `S` of `(1/c) • Fe + (1/τ²) • 1 - Fb` is not positive
semidefinite.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image."; "P3, same structure
at û_emu: neither INVENTED nor LOST, on the subspace of coordinates not at a bound." -/
theorem lost_freeSubspace_iff_not_posSemidef [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.IsSymm) (c τ : ℝ) (S : Finset n) :
    Lost c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      ¬ (((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).submatrix
          (fun i : S => (i : n)) (fun i : S => (i : n))).PosSemidef :=
  invented_freeSubspace_iff_not_posSemidef hFb hFe c τ S

/-- **Bridge (5) + (4) (one eigenvalue test on the free subspace).** Let `S` be the set of
free coordinates and let the principal submatrix `D_S` on `S` of the rule matrix
`(1/c) • Fb + (1/τ²) • 1 - Fe` be symmetric (for instance `Fe`, `Fb` symmetric). Then INVENTED
on the free subspace holds iff some eigenvalue of the `|S| × |S|` matrix `D_S` is negative.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem invented_freeSubspace_iff_exists_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} (S : Finset n)
    (hD : (((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).submatrix
      (fun i : S => (i : n)) (fun i : S => (i : n))).IsHermitian) :
    Invented c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      ∃ i, hD.eigenvalues i < 0 := by
  have hS : ((1 / c) • Fb.submatrix (fun i : S => (i : n)) (fun i : S => (i : n))
        + (1 / τ ^ 2) • (1 : Matrix S S ℝ)
        - Fe.submatrix (fun i : S => (i : n)) (fun i : S => (i : n))).IsSymm := by
    rw [← submatrix_ruleMatrix]
    exact Matrix.isHermitian_iff_isSymm.mp hD
  rw [invented_freeSubspace_iff_submatrix, invented_iff_not_posSemidef_of_isSymm hS,
    ← submatrix_ruleMatrix, hD.posSemidef_iff_eigenvalues_nonneg]
  simp [Pi.le_def]

/-- **Bridge (5′) + (4′)**: the mirror eigenvalue test for LOST on the free subspace, on the
principal submatrix on `S` of `(1/c) • Fe + (1/τ²) • 1 - Fb`.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem lost_freeSubspace_iff_exists_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} (S : Finset n)
    (hD : (((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).submatrix
      (fun i : S => (i : n)) (fun i : S => (i : n))).IsHermitian) :
    Lost c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      ∃ i, hD.eigenvalues i < 0 :=
  invented_freeSubspace_iff_exists_eigenvalue_neg S hD

/-- **Bridge (5) + (4), smallest-eigenvalue form (one number is tested on the free
subspace).** Let the set `S` of free coordinates be nonempty and let the principal submatrix
`D_S` on `S` of the rule matrix `(1/c) • Fb + (1/τ²) • 1 - Fe` be symmetric (for instance
`Fe`, `Fb` symmetric). Then INVENTED on the free subspace holds iff the smallest eigenvalue of
`D_S` is negative.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem invented_freeSubspace_iff_min_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} {S : Finset n} (hS : S.Nonempty)
    (hD : (((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).submatrix
      (fun i : S => (i : n)) (fun i : S => (i : n))).IsHermitian) :
    Invented c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      Finset.univ.inf' (Finset.univ_nonempty_iff.mpr hS.to_subtype) hD.eigenvalues < 0 := by
  rw [invented_freeSubspace_iff_exists_eigenvalue_neg S hD, Finset.inf'_lt_iff]
  simp

/-- **Bridge (5′) + (4′), smallest-eigenvalue form**: the mirror test for LOST on the free
subspace, on the principal submatrix on `S` of `(1/c) • Fe + (1/τ²) • 1 - Fb`.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image."; "Each is one
eigenvalue test on the free subspace." -/
theorem lost_freeSubspace_iff_min_eigenvalue_neg [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} {S : Finset n} (hS : S.Nonempty)
    (hD : (((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).submatrix
      (fun i : S => (i : n)) (fun i : S => (i : n))).IsHermitian) :
    Lost c τ (fun x : freeSubspace S => matForm Fe x)
        (fun x : freeSubspace S => matForm Fb x) ↔
      Finset.univ.inf' (Finset.univ_nonempty_iff.mpr hS.to_subtype) hD.eigenvalues < 0 :=
  invented_freeSubspace_iff_min_eigenvalue_neg hS hD

/-- **Bridge (P3) as two eigenvalue tests.** Let the set `S` of free coordinates be nonempty
and let the principal submatrices on `S` of the two rule matrices
`(1/c) • Fb + (1/τ²) • 1 - Fe` and `(1/c) • Fe + (1/τ²) • 1 - Fb` be symmetric. Then: neither
INVENTED nor LOST on the free subspace iff the smallest eigenvalue of each of the two
submatrices is nonnegative.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound."; "Each is one eigenvalue test on the free subspace." -/
theorem p3_freeSubspace_iff_min_eigenvalues_nonneg [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    {c τ : ℝ} {S : Finset n} (hS : S.Nonempty)
    (hD : (((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fe).submatrix
      (fun i : S => (i : n)) (fun i : S => (i : n))).IsHermitian)
    (hD' : (((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Fb).submatrix
      (fun i : S => (i : n)) (fun i : S => (i : n))).IsHermitian) :
    (¬ Invented c τ (fun x : freeSubspace S => matForm Fe x)
          (fun x : freeSubspace S => matForm Fb x) ∧
      ¬ Lost c τ (fun x : freeSubspace S => matForm Fe x)
          (fun x : freeSubspace S => matForm Fb x)) ↔
      0 ≤ Finset.univ.inf' (Finset.univ_nonempty_iff.mpr hS.to_subtype) hD.eigenvalues ∧
      0 ≤ Finset.univ.inf' (Finset.univ_nonempty_iff.mpr hS.to_subtype) hD'.eigenvalues := by
  rw [invented_freeSubspace_iff_min_eigenvalue_neg hS hD,
    lost_freeSubspace_iff_min_eigenvalue_neg hS hD', not_lt, not_lt]

/-- **Bridge (P3) (the structural part of P3 in matrix form).** For Jacobian matrices `Je`
(emulator), `Jb` (box), any real `c`, `τ` and the set `S` of coordinates not at a bound:
neither INVENTED nor LOST on the free subspace, for the Fisher forms, iff the principal
submatrices on `S` of `(1/c) • JbᵀJb + (1/τ²) • 1 - JeᵀJe` and of
`(1/c) • JeᵀJe + (1/τ²) • 1 - JbᵀJb` are both positive semidefinite.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound."; "the Fisher matrix is F = JᵀJ". -/
theorem p3_fisherForm_freeSubspace_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) (c τ : ℝ)
    (S : Finset n) :
    (¬ Invented c τ (fun x : freeSubspace S => fisherForm (toCLM Je) x)
          (fun x : freeSubspace S => fisherForm (toCLM Jb) x) ∧
      ¬ Lost c τ (fun x : freeSubspace S => fisherForm (toCLM Je) x)
          (fun x : freeSubspace S => fisherForm (toCLM Jb) x)) ↔
      (((1 / c) • (Jbᵀ * Jb) + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Jeᵀ * Je).submatrix
          (fun i : S => (i : n)) (fun i : S => (i : n))).PosSemidef ∧
      (((1 / c) • (Jeᵀ * Je) + (1 / τ ^ 2) • (1 : Matrix n n ℝ) - Jbᵀ * Jb).submatrix
          (fun i : S => (i : n)) (fun i : S => (i : n))).PosSemidef := by
  have he := Matrix.isSymm_transpose_mul_self Je
  have hb := Matrix.isSymm_transpose_mul_self Jb
  rw [fisherForm_toCLM, fisherForm_toCLM, invented_freeSubspace_iff_not_posSemidef he hb,
    lost_freeSubspace_iff_not_posSemidef he hb, not_not, not_not]

/-- **Bridge (P3), pre-registered instance** (`c = 0.64`, `τ = ln 1.5`): neither INVENTED nor
LOST on the free subspace iff the principal submatrices on `S` of
`(25/16) • JbᵀJb + (1/(ln 1.5)²) • 1 - JeᵀJe` and of
`(25/16) • JeᵀJe + (1/(ln 1.5)²) • 1 - JbᵀJb` are both positive semidefinite.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound."; "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem p3_fisherForm_freeSubspace_pre_iff [DecidableEq n] (Je Jb : Matrix m n ℝ)
    (S : Finset n) :
    (¬ Invented cPre τPre (fun x : freeSubspace S => fisherForm (toCLM Je) x)
          (fun x : freeSubspace S => fisherForm (toCLM Jb) x) ∧
      ¬ Lost cPre τPre (fun x : freeSubspace S => fisherForm (toCLM Je) x)
          (fun x : freeSubspace S => fisherForm (toCLM Jb) x)) ↔
      (((25 / 16 : ℝ) • (Jbᵀ * Jb) + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
          - Jeᵀ * Je).submatrix (fun i : S => (i : n)) (fun i : S => (i : n))).PosSemidef ∧
      (((25 / 16 : ℝ) • (Jeᵀ * Je) + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)
          - Jbᵀ * Jb).submatrix (fun i : S => (i : n)) (fun i : S => (i : n))).PosSemidef := by
  rw [p3_fisherForm_freeSubspace_iff, show (1 : ℝ) / cPre = 25 / 16 by norm_num [cPre],
    show τPre = Real.log (3 / 2) from rfl]

/-- The running example is INVENTED on the free subspace when the second coordinate is free
(`S = {1}`): the witness `e₂` lies in the free subspace. -/
theorem invented_freeSubspace_ex :
    Invented cPre τPre (fun x : freeSubspace ({1} : Finset (Fin 2)) => matForm FeEx x)
      (fun x : freeSubspace ({1} : Finset (Fin 2)) => matForm FbEx x) := by
  rw [invented_freeSubspace_iff_exists]
  refine ⟨!₂[0, 1], ?_, ?_⟩
  · intro i hi
    fin_cases i
    · rfl
    · simp at hi
  · have hτ := one_div_τPre_sq_le
    rw [norm_sq_e₂, FeEx, FbEx, matForm_fin_two, matForm_fin_two]
    norm_num
    rw [one_div] at hτ
    linarith

/-- The running example is NOT INVENTED on the free subspace when only the first coordinate is
free (`S = {0}`, the null coordinate of the box being at a bound), although it is INVENTED on
the whole space (`invented_ex`): on that subspace emulator and box agree. -/
theorem not_invented_freeSubspace_ex :
    ¬ Invented cPre τPre (fun x : freeSubspace ({0} : Finset (Fin 2)) => matForm FeEx x)
      (fun x : freeSubspace ({0} : Finset (Fin 2)) => matForm FbEx x) := by
  rw [invented_freeSubspace_iff_exists]
  rintro ⟨x, hx, h⟩
  have hx1 : x.ofLp 1 = 0 := hx 1 (by simp)
  have hn : 0 ≤ ‖x‖ ^ 2 / τPre ^ 2 := by positivity
  rw [FeEx, FbEx, matForm_fin_two, matForm_fin_two, hx1] at h
  have hc : (1 * x.ofLp 0 ^ 2 + (0 + 0) * (x.ofLp 0 * 0) + 0 * (0 : ℝ) ^ 2) / cPre
      = 25 / 16 * x.ofLp 0 ^ 2 := by
    norm_num [cPre]
    ring
  rw [hc] at h
  nlinarith [sq_nonneg (x.ofLp 0)]

/-- Non-vacuity of Bridge (5): with `S = {1}` the `1 × 1` principal submatrix of the rule
matrix of the running example is not positive semidefinite. -/
example :
    ¬ (((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FeEx).submatrix
        (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2))
        (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2))).PosSemidef :=
  (invented_freeSubspace_iff_not_posSemidef isSymm_FeEx isSymm_FbEx cPre τPre {1}).mp
    invented_freeSubspace_ex

/-- Non-vacuity of Bridge (5), the other way: with `S = {0}` the `1 × 1` principal submatrix
of the rule matrix of the running example is positive semidefinite. -/
example :
    (((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FeEx).submatrix
        (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2))
        (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2))).PosSemidef :=
  not_not.mp
    ((invented_freeSubspace_iff_not_posSemidef isSymm_FeEx isSymm_FbEx cPre τPre {0}).not.mp
      not_invented_freeSubspace_ex)

/-- Non-vacuity of Bridge (5) + (4): with `S = {1}` the principal submatrix of the rule matrix
of the running example has a negative eigenvalue. -/
example :
    ∃ i, (Matrix.isHermitian_iff_isSymm.mpr
      ((isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre).submatrix
        (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues i < 0 :=
  (invented_freeSubspace_iff_exists_eigenvalue_neg {1} _).mp invented_freeSubspace_ex

/-- The running example is not LOST on the free subspace for `S = {1}`: there the box form
vanishes. -/
theorem not_lost_freeSubspace_ex :
    ¬ Lost cPre τPre (fun x : freeSubspace ({1} : Finset (Fin 2)) => matForm FeEx x)
      (fun x : freeSubspace ({1} : Finset (Fin 2)) => matForm FbEx x) := by
  rw [lost_iff_invented_swap, invented_freeSubspace_iff_exists]
  rintro ⟨x, hx, h⟩
  have hx0 : x.ofLp 0 = 0 := hx 0 (by simp)
  have hn : 0 ≤ ‖x‖ ^ 2 / τPre ^ 2 := by positivity
  rw [FeEx, FbEx, matForm_fin_two, matForm_fin_two, hx0] at h
  have hc : (1 * (0 : ℝ) ^ 2 + (0 + 0) * (0 * x.ofLp 1) + 16 * x.ofLp 1 ^ 2) / cPre
      = 25 * x.ofLp 1 ^ 2 := by
    norm_num [cPre]
    ring
  rw [hc] at h
  nlinarith [sq_nonneg (x.ofLp 1)]

/-- Non-vacuity of Bridge (5′): with `S = {1}` the `1 × 1` principal submatrix of
`(1/c) • F_emu + (1/τ²) • 1 - F_box` is positive semidefinite for the running example. -/
example :
    (((1 / cPre) • FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FbEx).submatrix
        (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2))
        (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2))).PosSemidef :=
  not_not.mp
    ((lost_freeSubspace_iff_not_posSemidef isSymm_FeEx isSymm_FbEx cPre τPre {1}).not.mp
      not_lost_freeSubspace_ex)

/-- Non-vacuity of Bridge (5′) + (4′): with `S = {1}` that principal submatrix has no negative
eigenvalue. -/
example :
    ¬ ∃ i, (Matrix.isHermitian_iff_isSymm.mpr
      ((isSymm_ruleMatrix isSymm_FbEx isSymm_FeEx cPre τPre).submatrix
        (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues i < 0 :=
  fun h => not_lost_freeSubspace_ex ((lost_freeSubspace_iff_exists_eigenvalue_neg {1} _).mpr h)

/-- Non-vacuity of the smallest-eigenvalue form on the free subspace: with `S = {1}` the
smallest eigenvalue of the principal submatrix of the rule matrix of the running example is
negative. -/
example :
    Finset.univ.inf'
      (Finset.univ_nonempty_iff.mpr (Finset.singleton_nonempty (1 : Fin 2)).to_subtype)
      (Matrix.isHermitian_iff_isSymm.mpr
        ((isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre).submatrix
          (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues < 0 :=
  (invented_freeSubspace_iff_min_eigenvalue_neg (Finset.singleton_nonempty 1) _).mp
    invented_freeSubspace_ex

/-- The running example is not LOST on the free subspace for `S = {0}`: there emulator and
box agree. -/
theorem not_lost_freeSubspace_ex_zero :
    ¬ Lost cPre τPre (fun x : freeSubspace ({0} : Finset (Fin 2)) => matForm FeEx x)
      (fun x : freeSubspace ({0} : Finset (Fin 2)) => matForm FbEx x) := by
  rw [lost_iff_invented_swap, invented_freeSubspace_iff_exists]
  rintro ⟨x, hx, h⟩
  have hx1 : x.ofLp 1 = 0 := hx 1 (by simp)
  have hn : 0 ≤ ‖x‖ ^ 2 / τPre ^ 2 := by positivity
  rw [FeEx, FbEx, matForm_fin_two, matForm_fin_two, hx1] at h
  have hc : (1 * x.ofLp 0 ^ 2 + (0 + 0) * (x.ofLp 0 * 0) + 16 * (0 : ℝ) ^ 2) / cPre
      = 25 / 16 * x.ofLp 0 ^ 2 := by
    norm_num [cPre]
    ring
  rw [hc] at h
  nlinarith [sq_nonneg (x.ofLp 0)]

/-- Non-vacuity of Bridge (P3) as two eigenvalue tests, failing case: with `S = {1}` the
running example is INVENTED on the free subspace, so the two smallest eigenvalues are not both
nonnegative. -/
example :
    ¬ (0 ≤ Finset.univ.inf'
        (Finset.univ_nonempty_iff.mpr (Finset.singleton_nonempty (1 : Fin 2)).to_subtype)
        (Matrix.isHermitian_iff_isSymm.mpr
          ((isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre).submatrix
            (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues ∧
      0 ≤ Finset.univ.inf'
        (Finset.univ_nonempty_iff.mpr (Finset.singleton_nonempty (1 : Fin 2)).to_subtype)
        (Matrix.isHermitian_iff_isSymm.mpr
          ((isSymm_ruleMatrix isSymm_FbEx isSymm_FeEx cPre τPre).submatrix
            (fun i : ({1} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues) :=
  fun h =>
    ((p3_freeSubspace_iff_min_eigenvalues_nonneg (Finset.singleton_nonempty 1) _ _).mpr h).1
      invented_freeSubspace_ex

/-- Non-vacuity of Bridge (P3) as two eigenvalue tests, passing case: with only the first
coordinate free (`S = {0}`, the null coordinate of the box being at a bound) the running
example is neither INVENTED nor LOST on the free subspace, so both smallest eigenvalues are
nonnegative, although the example is INVENTED on the whole space. -/
example :
    0 ≤ Finset.univ.inf'
        (Finset.univ_nonempty_iff.mpr (Finset.singleton_nonempty (0 : Fin 2)).to_subtype)
        (Matrix.isHermitian_iff_isSymm.mpr
          ((isSymm_ruleMatrix isSymm_FeEx isSymm_FbEx cPre τPre).submatrix
            (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues ∧
      0 ≤ Finset.univ.inf'
        (Finset.univ_nonempty_iff.mpr (Finset.singleton_nonempty (0 : Fin 2)).to_subtype)
        (Matrix.isHermitian_iff_isSymm.mpr
          ((isSymm_ruleMatrix isSymm_FbEx isSymm_FeEx cPre τPre).submatrix
            (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2)))).eigenvalues :=
  (p3_freeSubspace_iff_min_eigenvalues_nonneg (Finset.singleton_nonempty 0) _ _).mp
    ⟨not_invented_freeSubspace_ex, not_lost_freeSubspace_ex_zero⟩

/-- Non-vacuity of Bridge (P3), passing case: with only the first coordinate free (`S = {0}`)
the two example Jacobians pass the structural part of P3 at the pre-registered constants, so
both principal submatrices are positive semidefinite. -/
example :
    (((25 / 16 : ℝ) • (JbExᵀ * JbEx)
          + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - JeExᵀ * JeEx).submatrix
          (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2))
          (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2))).PosSemidef ∧
      (((25 / 16 : ℝ) • (JeExᵀ * JeEx)
          + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - JbExᵀ * JbEx).submatrix
          (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2))
          (fun i : ({0} : Finset (Fin 2)) => (i : Fin 2))).PosSemidef := by
  refine (p3_fisherForm_freeSubspace_pre_iff JeEx JbEx {0}).mp ?_
  rw [fisherForm_toCLM, fisherForm_toCLM, JeEx_transpose_mul_self, JbEx_transpose_mul_self]
  exact ⟨not_invented_freeSubspace_ex, not_lost_freeSubspace_ex_zero⟩

/-- Non-vacuity of Bridge (P3): with every coordinate free, the two example Jacobians fail the
structural part of P3, so the two matrices are not both positive semidefinite. -/
example :
    ¬ ((((25 / 16 : ℝ) • (JbExᵀ * JbEx)
          + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - JeExᵀ * JeEx).submatrix
          (fun i : (Finset.univ : Finset (Fin 2)) => (i : Fin 2))
          (fun i : (Finset.univ : Finset (Fin 2)) => (i : Fin 2))).PosSemidef ∧
      (((25 / 16 : ℝ) • (JeExᵀ * JeEx)
          + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - JbExᵀ * JbEx).submatrix
          (fun i : (Finset.univ : Finset (Fin 2)) => (i : Fin 2))
          (fun i : (Finset.univ : Finset (Fin 2)) => (i : Fin 2))).PosSemidef) := by
  intro h
  have h1 := ((p3_fisherForm_freeSubspace_pre_iff JeEx JbEx Finset.univ).mpr h).1
  rw [invented_freeSubspace_univ_iff] at h1
  exact h1 invented_fisherForm_ex

/-! ## Bridge (6): the reported Fisher error and generalised eigenvalues

This section goes beyond the four sentences quoted in the header. `Basic.lean` defines
`E_F ≤ t` (`FisherErrLe`) through generalised Rayleigh quotients and says that the
identification with generalised eigenvalues "is used as the definition and is not itself
proved here". It is proved here, for matrices. -/

/-- `regForm τ (matForm F)` of `Basic.lean` is the quadratic form of the matrix `F + I/τ²`. -/
theorem regForm_matForm [DecidableEq n] (τ : ℝ) (F : Matrix n n ℝ) :
    regForm τ (matForm F) = matForm (F + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) := by
  funext x
  rw [matForm_add, matForm_smul_one]
  rfl

omit [Fintype n] in
/-- `F + I/τ²` is symmetric when `F` is. -/
theorem isSymm_reg [DecidableEq n] {F : Matrix n n ℝ} (hF : F.IsSymm) (τ : ℝ) :
    (F + (1 / τ ^ 2) • (1 : Matrix n n ℝ)).IsSymm :=
  hF.add (Matrix.isSymm_one.smul _)

/-- **`RatioLe` as two Loewner inequalities.** For real symmetric `Fe`, `Fb`: `RatioLe τ κ` of
`Basic.lean` holds iff `κ (F_box + I/τ²) − (F_emu + I/τ²)` and
`κ (F_emu + I/τ²) − (F_box + I/τ²)` are both positive semidefinite, as its docstring says:
"`F_emu + I/τ² ⪯ κ (F_box + I/τ²)` and `F_box + I/τ² ⪯ κ (F_emu + I/τ²)`". -/
theorem ratioLe_iff_posSemidef [DecidableEq n] {Fe Fb : Matrix n n ℝ} (hFe : Fe.IsSymm)
    (hFb : Fb.IsSymm) (τ κ : ℝ) :
    RatioLe τ κ (matForm Fe) (matForm Fb) ↔
      (κ • (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          - (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))).PosSemidef ∧
      (κ • (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          - (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ))).PosSemidef := by
  have he := isSymm_reg hFe τ
  have hb := isSymm_reg hFb τ
  rw [sub_posSemidef_iff_matForm_le he (hb.smul κ), sub_posSemidef_iff_matForm_le hb (he.smul κ)]
  simp only [RatioLe, regForm_matForm, matForm_smul, forall_and]

/-- `matForm` is homogeneous of degree two in the vector. -/
theorem matForm_smul_vec (A : Matrix n n ℝ) (a : ℝ) (x : EuclideanSpace ℝ n) :
    matForm A (a • x) = a ^ 2 * matForm A x := by
  simp only [matForm, WithLp.ofLp_smul, Matrix.mulVec_smul, dotProduct_smul, smul_dotProduct,
    smul_eq_mul]
  ring

/-- `matForm A` is continuous. -/
theorem continuous_matForm (A : Matrix n n ℝ) : Continuous (matForm A) := by
  have h : matForm A = fun x : EuclideanSpace ℝ n => ∑ i, ∑ j, x i * A i j * x j :=
    funext (matForm_eq_sum A)
  rw [h]
  fun_prop

/-- `lam` is a generalised eigenvalue of the pencil `(A, B)`: `A v = lam • B v` for some
nonzero vector `v`. -/
def IsGenEigenvalue (A B : Matrix n n ℝ) (lam : ℝ) : Prop :=
  ∃ v : n → ℝ, v ≠ 0 ∧ A *ᵥ v = lam • (B *ᵥ v)

/-- The textbook form: `lam` is a generalised eigenvalue of `(A, B)` iff
`det (A - lam • B) = 0`. -/
theorem isGenEigenvalue_iff_det [DecidableEq n] (A B : Matrix n n ℝ) (lam : ℝ) :
    IsGenEigenvalue A B lam ↔ (A - lam • B).det = 0 := by
  rw [← Matrix.exists_mulVec_eq_zero_iff]
  simp only [IsGenEigenvalue, Matrix.sub_mulVec, Matrix.smul_mulVec, sub_eq_zero]

/-- At a generalised eigenvector the two quadratic forms are proportional. -/
theorem matForm_eq_of_genEigenvector {A B : Matrix n n ℝ} {lam : ℝ} {v : n → ℝ}
    (h : A *ᵥ v = lam • (B *ᵥ v)) :
    matForm A (WithLp.toLp 2 v) = lam * matForm B (WithLp.toLp 2 v) := by
  simp only [matForm_apply, h, dotProduct_smul, smul_eq_mul]

/-- A generalised eigenvalue of a pencil of two positive definite matrices is positive. -/
theorem IsGenEigenvalue.pos {A B : Matrix n n ℝ}
    (hApos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → 0 < matForm A x)
    (hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → 0 < matForm B x) {lam : ℝ}
    (h : IsGenEigenvalue A B lam) : 0 < lam := by
  obtain ⟨v, hv, hlv⟩ := h
  have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
  have h1 := matForm_eq_of_genEigenvector hlv
  have hA := hApos _ hx
  have hB := hBpos _ hx
  rw [h1] at hA
  rcases lt_or_ge 0 lam with hpos | hneg
  · exact hpos
  · nlinarith

/-- The only generalised eigenvalue of the pencil `(A, A)`, `A` positive definite, is `1`. -/
theorem IsGenEigenvalue.eq_one_of_self {A : Matrix n n ℝ}
    (hApos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → 0 < matForm A x) {lam : ℝ}
    (h : IsGenEigenvalue A A lam) : lam = 1 := by
  obtain ⟨v, hv, hlv⟩ := h
  have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
  have h1 := matForm_eq_of_genEigenvector hlv
  have hA := hApos _ hx
  have h2 : (1 - lam) * matForm A (WithLp.toLp 2 v) = 0 := by linarith
  rcases mul_eq_zero.mp h2 with h3 | h3
  · linarith
  · exact absurd h3 hA.ne'

/-- **Generalised Rayleigh principle (largest value).** For real symmetric `A`, `B` with `B`
positive definite, in dimension at least one: the largest value of the generalised Rayleigh
quotient `xᵀ A x / xᵀ B x` is a generalised eigenvalue of the pencil `(A, B)`. (Classical;
proved by maximising the quotient over the compact unit sphere.) -/
theorem exists_genEigenvalue_forall_le [Nonempty n] {A B : Matrix n n ℝ} (hA : A.IsSymm)
    (hB : B.IsSymm) (hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → 0 < matForm B x) :
    ∃ lam : ℝ, IsGenEigenvalue A B lam ∧
      ∀ x : EuclideanSpace ℝ n, matForm A x ≤ lam * matForm B x := by
  classical
  obtain ⟨i₀⟩ := ‹Nonempty n›
  have hcomp : IsCompact (Metric.sphere (0 : EuclideanSpace ℝ n) 1) := isCompact_sphere 0 1
  have hne : (Metric.sphere (0 : EuclideanSpace ℝ n) 1).Nonempty :=
    ⟨EuclideanSpace.single i₀ 1, by simp⟩
  have hsphere : ∀ y ∈ Metric.sphere (0 : EuclideanSpace ℝ n) 1, y ≠ 0 := by
    intro y hy h0
    rw [h0] at hy
    simp at hy
  have hcont : ContinuousOn (fun y => matForm A y / matForm B y)
      (Metric.sphere (0 : EuclideanSpace ℝ n) 1) :=
    (continuous_matForm A).continuousOn.div (continuous_matForm B).continuousOn
      (fun y hy => (hBpos y (hsphere y hy)).ne')
  obtain ⟨x₀, hx₀, hmax⟩ := hcomp.exists_isMaxOn hne hcont
  rw [isMaxOn_iff] at hmax
  have hx₀0 : x₀ ≠ 0 := hsphere x₀ hx₀
  have hB₀ : 0 < matForm B x₀ := hBpos x₀ hx₀0
  -- `lam` is the largest generalised Rayleigh quotient, attained at `x₀`
  obtain ⟨lam, hlam⟩ : ∃ lam, lam = matForm A x₀ / matForm B x₀ := ⟨_, rfl⟩
  have key : ∀ y : EuclideanSpace ℝ n, matForm A y ≤ lam * matForm B y := by
    intro y
    by_cases hy : y = 0
    · subst hy
      simp [matForm]
    · have hny : 0 < ‖y‖ := norm_pos_iff.mpr hy
      have hmem : ‖y‖⁻¹ • y ∈ Metric.sphere (0 : EuclideanSpace ℝ n) 1 := by
        simp [norm_smul, hny.ne']
      have h1 := hmax _ hmem
      have hBy : 0 < matForm B y := hBpos y hy
      have hpos : (0 : ℝ) < (‖y‖⁻¹) ^ 2 := by positivity
      simp only [matForm_smul_vec] at h1
      rw [mul_div_mul_left _ _ hpos.ne', ← hlam, div_le_iff₀ hBy] at h1
      exact h1
  -- `lam • B - A` is positive semidefinite and its form vanishes at `x₀`, so it kills `x₀`
  have hMsymm : (lam • B - A).IsSymm := (hB.smul lam).sub hA
  have hM : (lam • B - A).PosSemidef := by
    refine (posSemidef_iff_matForm_nonneg hMsymm).mpr fun y => ?_
    rw [matForm_sub, matForm_smul]
    linarith [key y]
  have hM0 : star x₀.ofLp ⬝ᵥ (lam • B - A) *ᵥ x₀.ofLp = 0 := by
    have h2 : matForm (lam • B - A) x₀ = 0 := by
      rw [matForm_sub, matForm_smul, hlam, div_mul_cancel₀ _ hB₀.ne', sub_self]
    simpa using h2
  have hMx : (lam • B - A) *ᵥ x₀.ofLp = 0 := hM.dotProduct_mulVec_zero_iff.mp hM0
  refine ⟨lam, ⟨x₀.ofLp, by simpa using hx₀0, ?_⟩, key⟩
  rw [Matrix.sub_mulVec, Matrix.smul_mulVec, sub_eq_zero] at hMx
  exact hMx.symm

/-- **Generalised Rayleigh principle (smallest value).** Under the hypotheses of
`exists_genEigenvalue_forall_le`, the smallest value of the generalised Rayleigh quotient
`xᵀ A x / xᵀ B x` is a generalised eigenvalue of the pencil `(A, B)`. -/
theorem exists_genEigenvalue_forall_ge [Nonempty n] {A B : Matrix n n ℝ} (hA : A.IsSymm)
    (hB : B.IsSymm) (hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → 0 < matForm B x) :
    ∃ lam : ℝ, IsGenEigenvalue A B lam ∧
      ∀ x : EuclideanSpace ℝ n, lam * matForm B x ≤ matForm A x := by
  obtain ⟨μ, ⟨v, hv, hμv⟩, hμ⟩ := exists_genEigenvalue_forall_le (A := -A) hA.neg hB hBpos
  refine ⟨-μ, ⟨v, hv, ?_⟩, fun x => ?_⟩
  · rw [Matrix.neg_mulVec] at hμv
    rw [neg_smul, ← hμv, neg_neg]
  · have h := hμ x
    rw [matForm_neg] at h
    linarith

/-- For `F` positive semidefinite and `τ ≠ 0`, the matrix `F + I/τ²` is positive definite. -/
theorem matForm_reg_pos [DecidableEq n] {F : Matrix n n ℝ} (hF : F.PosSemidef) {τ : ℝ}
    (hτ : τ ≠ 0) {x : EuclideanSpace ℝ n} (hx : x ≠ 0) :
    0 < matForm (F + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x := by
  rw [matForm_add, matForm_smul_one]
  have h1 : 0 ≤ matForm F x := ((posSemidef_iff_isSymm_and_matForm_nonneg F).mp hF).2 x
  have h2 : 0 < ‖x‖ ^ 2 / τ ^ 2 := by
    have : 0 < ‖x‖ := norm_pos_iff.mpr hx
    positivity
  linarith

/-- If all generalised Rayleigh quotients lie in `[lmin, lmax]` with `0 < lmin`, then
`|½ ln (xᵀ A x / xᵀ B x)|` is bounded by any common bound of `|½ ln lmin|` and
`|½ ln lmax|`. -/
theorem abs_half_log_div_le {A B : Matrix n n ℝ}
    (hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → 0 < matForm B x) {lmin lmax t : ℝ}
    (hlmin : 0 < lmin) (hmin : ∀ x : EuclideanSpace ℝ n, lmin * matForm B x ≤ matForm A x)
    (hmax : ∀ x : EuclideanSpace ℝ n, matForm A x ≤ lmax * matForm B x)
    (h1 : |1 / 2 * Real.log lmax| ≤ t) (h2 : |1 / 2 * Real.log lmin| ≤ t)
    {x : EuclideanSpace ℝ n} (hx : x ≠ 0) :
    |1 / 2 * Real.log (matForm A x / matForm B x)| ≤ t := by
  have hB := hBpos x hx
  have hR1 : lmin ≤ matForm A x / matForm B x := by
    rw [le_div_iff₀ hB]
    exact hmin x
  have hR2 : matForm A x / matForm B x ≤ lmax := by
    rw [div_le_iff₀ hB]
    exact hmax x
  have hl1 := Real.log_le_log hlmin hR1
  have hl2 := Real.log_le_log (lt_of_lt_of_le hlmin hR1) hR2
  have h1' := abs_le.mp h1
  have h2' := abs_le.mp h2
  rw [abs_le]
  constructor <;> linarith

/-- **Bridge (6) (the reported Fisher error is the largest `|½ ln λ|` over the generalised
eigenvalues).** For real positive semidefinite `Fe = F_emu`, `Fb = F_box` (Fisher matrices
are) and `τ ≠ 0`: the statement `E_F ≤ t` of `Basic.lean` (`FisherErrLe`: for every nonzero
`x`, `|½ ln (xᵀ(F_emu + I/τ²)x / xᵀ(F_box + I/τ²)x)| ≤ t`) holds iff every generalised
eigenvalue `λ` of the pencil `(F_emu + I/τ², F_box + I/τ²)` satisfies `|½ ln λ| ≤ t`.
(Such a `λ` is positive, see `IsGenEigenvalue.pos`, so the logarithm is meaningful.)

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem fisherErrLe_iff_forall_genEigenvalue [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) {τ : ℝ} (hτ : τ ≠ 0) (t : ℝ) :
    FisherErrLe τ (matForm Fe) (matForm Fb) t ↔
      ∀ lam : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam → |1 / 2 * Real.log lam| ≤ t := by
  have hApos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
      0 < matForm (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x :=
    fun x hx => matForm_reg_pos hFe hτ hx
  have hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
      0 < matForm (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x :=
    fun x hx => matForm_reg_pos hFb hτ hx
  simp only [FisherErrLe, regForm_matForm]
  constructor
  · rintro h lam ⟨v, hv, hlv⟩
    have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
    have h1 := h _ hx
    rw [matForm_eq_of_genEigenvector hlv, mul_div_assoc, div_self (hBpos _ hx).ne',
      mul_one] at h1
    exact h1
  · intro h x hx
    have hn : Nonempty n := by
      by_contra hne
      rw [not_nonempty_iff] at hne
      exact hx (by ext i; exact isEmptyElim i)
    have hAs := isSymm_reg (Matrix.isHermitian_iff_isSymm.mp hFe.isHermitian) τ
    have hBs := isSymm_reg (Matrix.isHermitian_iff_isSymm.mp hFb.isHermitian) τ
    obtain ⟨lmax, hmaxE, hmax⟩ := exists_genEigenvalue_forall_le hAs hBs hBpos
    obtain ⟨lmin, hminE, hmin⟩ := exists_genEigenvalue_forall_ge hAs hBs hBpos
    exact abs_half_log_div_le hBpos (hminE.pos hApos hBpos) hmin hmax (h lmax hmaxE)
      (h lmin hminE) hx

/-- **Bridge (6), the maximum is attained.** In dimension at least one, under the hypotheses
of `fisherErrLe_iff_forall_genEigenvalue`, there is a generalised eigenvalue `λ*` of the pencil
`(F_emu + I/τ², F_box + I/τ²)` such that `E_F ≤ t` holds exactly when `|½ ln λ*| ≤ t`. So
`E_F = |½ ln λ*|`, and by `fisherErrLe_iff_forall_genEigenvalue` (at `t = |½ ln λ*|`) this
`λ*` maximises `|½ ln λ|` over the generalised eigenvalues.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem exists_genEigenvalue_fisherErrLe_iff [DecidableEq n] [Nonempty n]
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) {τ : ℝ} (hτ : τ ≠ 0) :
    ∃ lam : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam ∧
      ∀ t : ℝ, FisherErrLe τ (matForm Fe) (matForm Fb) t ↔ |1 / 2 * Real.log lam| ≤ t := by
  have hApos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
      0 < matForm (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x :=
    fun x hx => matForm_reg_pos hFe hτ hx
  have hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
      0 < matForm (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x :=
    fun x hx => matForm_reg_pos hFb hτ hx
  have hAs := isSymm_reg (Matrix.isHermitian_iff_isSymm.mp hFe.isHermitian) τ
  have hBs := isSymm_reg (Matrix.isHermitian_iff_isSymm.mp hFb.isHermitian) τ
  obtain ⟨lmax, hmaxE, hmax⟩ := exists_genEigenvalue_forall_le hAs hBs hBpos
  obtain ⟨lmin, hminE, hmin⟩ := exists_genEigenvalue_forall_ge hAs hBs hBpos
  have hlmin : 0 < lmin := hminE.pos hApos hBpos
  have hback : ∀ t : ℝ, |1 / 2 * Real.log lmax| ≤ t → |1 / 2 * Real.log lmin| ≤ t →
      FisherErrLe τ (matForm Fe) (matForm Fb) t := by
    intro t h1 h2 x hx
    simp only [regForm_matForm]
    exact abs_half_log_div_le hBpos hlmin hmin hmax h1 h2 hx
  rcases le_total |1 / 2 * Real.log lmin| |1 / 2 * Real.log lmax| with hle | hle
  · exact ⟨lmax, hmaxE, fun t =>
      ⟨fun h => (fisherErrLe_iff_forall_genEigenvalue hFe hFb hτ t).mp h lmax hmaxE,
        fun h => hback t h (hle.trans h)⟩⟩
  · exact ⟨lmin, hminE, fun t =>
      ⟨fun h => (fisherErrLe_iff_forall_genEigenvalue hFe hFb hτ t).mp h lmin hminE,
        fun h => hback t (hle.trans h) h⟩⟩

/-- **Bridge (6), `E_F` is the maximum of `|½ ln λ|` over the generalised eigenvalues.** In
dimension at least one, for real positive semidefinite `Fe = F_emu`, `Fb = F_box` and `τ ≠ 0`,
there is a generalised eigenvalue `λ*` of the pencil `(F_emu + I/τ², F_box + I/τ²)` such that
(a) every generalised eigenvalue `μ` of the pencil has `|½ ln μ| ≤ |½ ln λ*|`, and
(b) `E_F ≤ t` (`FisherErrLe` of `Basic.lean`) holds exactly when `|½ ln λ*| ≤ t`.
So the least `t` with `E_F ≤ t` is `|½ ln λ*|`, the maximum of `|½ ln λ|` over the
generalised eigenvalues.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem exists_max_genEigenvalue_fisherErrLe_iff [DecidableEq n] [Nonempty n]
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) {τ : ℝ} (hτ : τ ≠ 0) :
    ∃ lam : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam ∧
      (∀ mu : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) mu →
        |1 / 2 * Real.log mu| ≤ |1 / 2 * Real.log lam|) ∧
      ∀ t : ℝ, FisherErrLe τ (matForm Fe) (matForm Fb) t ↔ |1 / 2 * Real.log lam| ≤ t := by
  obtain ⟨lam, hlam, hiff⟩ := exists_genEigenvalue_fisherErrLe_iff hFe hFb hτ
  exact ⟨lam, hlam,
    (fisherErrLe_iff_forall_genEigenvalue hFe hFb hτ _).mp ((hiff _).mpr le_rfl), hiff⟩

/-- The quadratic form of a matrix vanishes at the zero vector. -/
theorem matForm_zero_vec (F : Matrix n n ℝ) : matForm F 0 = 0 := by
  simp [matForm]

/-- **`E_F ≤ t` as two Loewner inequalities.** For real positive semidefinite `Fe = F_emu`,
`Fb = F_box` and `0 < τ`: `E_F ≤ t` (`FisherErrLe` of `Basic.lean`) holds iff both
`e^{2t} (F_box + I/τ²) − (F_emu + I/τ²)` and `e^{2t} (F_emu + I/τ²) − (F_box + I/τ²)` are
positive semidefinite, that is
`e^{-2t} (F_box + I/τ²) ⪯ F_emu + I/τ² ⪯ e^{2t} (F_box + I/τ²)`. (Combines
`fisherErrLe_iff_ratioLe` of `Basic.lean`, which asks for `0 < τ`, with
`ratioLe_iff_posSemidef`.) -/
theorem fisherErrLe_iff_posSemidef [DecidableEq n] {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef)
    (hFb : Fb.PosSemidef) {τ : ℝ} (hτ : 0 < τ) (t : ℝ) :
    FisherErrLe τ (matForm Fe) (matForm Fb) t ↔
      (Real.exp (2 * t) • (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          - (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))).PosSemidef ∧
      (Real.exp (2 * t) • (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          - (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ))).PosSemidef := by
  have he := (posSemidef_iff_isSymm_and_matForm_nonneg Fe).mp hFe
  have hb := (posSemidef_iff_isSymm_and_matForm_nonneg Fb).mp hFb
  rw [fisherErrLe_iff_ratioLe hτ he.2 hb.2 (matForm_zero_vec Fe) (matForm_zero_vec Fb) t,
    ratioLe_iff_posSemidef he.1 hb.1]

/-- A Fisher matrix `JᵀJ` is positive semidefinite. -/
theorem posSemidef_transpose_mul_self (A : Matrix m n ℝ) : (Aᵀ * A).PosSemidef := by
  classical
  refine (posSemidef_iff_matForm_nonneg (Matrix.isSymm_transpose_mul_self A)).mpr fun x => ?_
  rw [← fisherForm_toCLM]
  exact fisherForm_nonneg _ x

/-- **Bridge (6) for Fisher forms.** For Jacobian matrices `Je`, `Jb` and `τ ≠ 0`: `E_F ≤ t`
for the two Fisher forms iff every generalised eigenvalue `λ` of the pencil
`(JeᵀJe + I/τ², JbᵀJb + I/τ²)` satisfies `|½ ln λ| ≤ t`. No further hypothesis is left.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."; "the Fisher matrix is F = JᵀJ". -/
theorem fisherErrLe_fisherForm_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) {τ : ℝ} (hτ : τ ≠ 0)
    (t : ℝ) :
    FisherErrLe τ (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) t ↔
      ∀ lam : ℝ, IsGenEigenvalue (Jeᵀ * Je + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Jbᵀ * Jb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam → |1 / 2 * Real.log lam| ≤ t := by
  rw [fisherForm_toCLM, fisherForm_toCLM]
  exact fisherErrLe_iff_forall_genEigenvalue (posSemidef_transpose_mul_self Je)
    (posSemidef_transpose_mul_self Jb) hτ t

/-- **Bridge (6), pre-registered instance** `τ = τPre = ln 1.5`, for Jacobian matrices `Je`,
`Jb`: `E_F ≤ t` for the two Fisher forms iff every generalised eigenvalue `λ` of the pencil
`(JeᵀJe + I/(ln 1.5)², JbᵀJb + I/(ln 1.5)²)` satisfies `|½ ln λ| ≤ t`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."; "Thresholds: σ_f = τ = ln 1.5". -/
theorem fisherErrLe_fisherForm_pre_iff [DecidableEq n] (Je Jb : Matrix m n ℝ) (t : ℝ) :
    FisherErrLe τPre (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) t ↔
      ∀ lam : ℝ, IsGenEigenvalue (Jeᵀ * Je + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ))
          (Jbᵀ * Jb + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)) lam →
        |1 / 2 * Real.log lam| ≤ t :=
  fisherErrLe_fisherForm_iff Je Jb τPre_pos.ne' t

/-- **Bridge (6) for Fisher forms, the maximum.** For Jacobian matrices `Je`, `Jb` with at
least one parameter and `τ ≠ 0`, there is a generalised eigenvalue `λ*` of the pencil
`(JeᵀJe + I/τ², JbᵀJb + I/τ²)` that maximises `|½ ln λ|` over the generalised eigenvalues and
such that `E_F ≤ t` for the two Fisher forms holds exactly when `|½ ln λ*| ≤ t`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)."; "the Fisher matrix is F = JᵀJ". -/
theorem exists_max_genEigenvalue_fisherErrLe_fisherForm_iff [DecidableEq n] [Nonempty n]
    (Je Jb : Matrix m n ℝ) {τ : ℝ} (hτ : τ ≠ 0) :
    ∃ lam : ℝ, IsGenEigenvalue (Jeᵀ * Je + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Jbᵀ * Jb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam ∧
      (∀ mu : ℝ, IsGenEigenvalue (Jeᵀ * Je + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Jbᵀ * Jb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) mu →
        |1 / 2 * Real.log mu| ≤ |1 / 2 * Real.log lam|) ∧
      ∀ t : ℝ, FisherErrLe τ (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) t ↔
        |1 / 2 * Real.log lam| ≤ t := by
  rw [fisherForm_toCLM, fisherForm_toCLM]
  exact exists_max_genEigenvalue_fisherErrLe_iff (posSemidef_transpose_mul_self Je)
    (posSemidef_transpose_mul_self Jb) hτ

theorem posSemidef_FbEx : FbEx.PosSemidef := by
  rw [← JbEx_transpose_mul_self]
  exact posSemidef_transpose_mul_self _

theorem posSemidef_FeEx : FeEx.PosSemidef := by
  rw [← JeEx_transpose_mul_self]
  exact posSemidef_transpose_mul_self _

/-- For the running example, `1 + 16 (ln 1.5)²` is a generalised eigenvalue of the pencil
`(F_emu + I/τ², F_box + I/τ²)`, with eigenvector `e₂ = (0, 1)`. -/
theorem isGenEigenvalue_ex :
    IsGenEigenvalue (FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
      (FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) (1 + 16 * τPre ^ 2) := by
  have hτ : τPre ≠ 0 := τPre_pos.ne'
  refine ⟨![0, 1], ?_, ?_⟩
  · intro h
    have := congrFun h 1
    simp at this
  · ext i
    fin_cases i
    · simp [FeEx, FbEx, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
    · simp [FeEx, FbEx, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
      field_simp
      ring

/-- Non-vacuity of Bridge (6), from forms to eigenvalues: for the running example, any bound
`E_F ≤ t` forces `|½ ln (1 + 16 (ln 1.5)²)| ≤ t`. -/
example (t : ℝ) (h : FisherErrLe τPre (matForm FeEx) (matForm FbEx) t) :
    |1 / 2 * Real.log (1 + 16 * τPre ^ 2)| ≤ t :=
  (fisherErrLe_iff_forall_genEigenvalue posSemidef_FeEx posSemidef_FbEx τPre_pos.ne' t).mp h _
    isGenEigenvalue_ex

/-- Non-vacuity of Bridge (6), from eigenvalues to forms: an emulator identical to the box has
`E_F ≤ 0`, because the only generalised eigenvalue of the pencil `(B, B)` is `1`. -/
example : FisherErrLe τPre (matForm FbEx) (matForm FbEx) 0 := by
  refine (fisherErrLe_iff_forall_genEigenvalue posSemidef_FbEx posSemidef_FbEx τPre_pos.ne'
    0).mpr fun lam hlam => ?_
  have h1 : lam = 1 :=
    hlam.eq_one_of_self fun x hx => matForm_reg_pos posSemidef_FbEx τPre_pos.ne' hx
  rw [h1]
  simp

/-- Non-vacuity of the attained maximum for the running example. -/
example :
    ∃ lam : ℝ, IsGenEigenvalue (FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) lam ∧
      ∀ t : ℝ, FisherErrLe τPre (matForm FeEx) (matForm FbEx) t ↔ |1 / 2 * Real.log lam| ≤ t :=
  exists_genEigenvalue_fisherErrLe_iff posSemidef_FeEx posSemidef_FbEx τPre_pos.ne'

/-- Non-vacuity of `ratioLe_iff_posSemidef`: an emulator identical to the box satisfies
`RatioLe` with `κ = 1`. -/
example : RatioLe τPre 1 (matForm FbEx) (matForm FbEx) := by
  refine (ratioLe_iff_posSemidef isSymm_FbEx isSymm_FbEx τPre 1).mpr ?_
  rw [one_smul, sub_self]
  exact ⟨Matrix.PosSemidef.zero, Matrix.PosSemidef.zero⟩

/-- Non-vacuity of `exists_max_genEigenvalue_fisherErrLe_iff` for the running example. -/
example :
    ∃ lam : ℝ, IsGenEigenvalue (FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) lam ∧
      (∀ mu : ℝ, IsGenEigenvalue (FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) mu →
        |1 / 2 * Real.log mu| ≤ |1 / 2 * Real.log lam|) ∧
      ∀ t : ℝ, FisherErrLe τPre (matForm FeEx) (matForm FbEx) t ↔ |1 / 2 * Real.log lam| ≤ t :=
  exists_max_genEigenvalue_fisherErrLe_iff posSemidef_FeEx posSemidef_FbEx τPre_pos.ne'

/-- Non-vacuity of `fisherErrLe_iff_posSemidef`: an emulator identical to the box has
`E_F ≤ 0`; both matrices are then zero. -/
example : FisherErrLe τPre (matForm FbEx) (matForm FbEx) 0 := by
  refine (fisherErrLe_iff_posSemidef posSemidef_FbEx posSemidef_FbEx τPre_pos 0).mpr ?_
  rw [mul_zero, Real.exp_zero, one_smul, sub_self]
  exact ⟨Matrix.PosSemidef.zero, Matrix.PosSemidef.zero⟩

/-! ## Bridge (4) again: the rule as a generalised eigenvalue test

A second reading of "Each is one eigenvalue test": the largest generalised eigenvalue of the
pencil `(F_emu, F_box/c + I/τ²)` is compared with `1`. -/

/-- The quadratic form of `F_box/c + I/τ²`. -/
theorem matForm_boxSide [DecidableEq n] (Fb : Matrix n n ℝ) (c τ : ℝ)
    (x : EuclideanSpace ℝ n) :
    matForm ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x
      = matForm Fb x / c + ‖x‖ ^ 2 / τ ^ 2 := by
  rw [matForm_add, matForm_smul, matForm_smul_one]
  ring

/-- For `Fb` positive semidefinite, `0 < c` and `τ ≠ 0`, the matrix `F_box/c + I/τ²` is
positive definite. -/
theorem matForm_boxSide_pos [DecidableEq n] {Fb : Matrix n n ℝ} (hFb : Fb.PosSemidef)
    {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) {x : EuclideanSpace ℝ n} (hx : x ≠ 0) :
    0 < matForm ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x := by
  rw [matForm_boxSide]
  have h1 : 0 ≤ matForm Fb x := ((posSemidef_iff_isSymm_and_matForm_nonneg Fb).mp hFb).2 x
  have h2 : 0 < ‖x‖ ^ 2 / τ ^ 2 := by
    have : 0 < ‖x‖ := norm_pos_iff.mpr hx
    positivity
  have h3 : 0 ≤ matForm Fb x / c := div_nonneg h1 hc.le
  linarith

/-- **Bridge (4), generalised-eigenvalue form.** For a real symmetric `Fe = F_emu`, a positive
semidefinite `Fb = F_box` (a Fisher matrix is), `0 < c` and `τ ≠ 0`: INVENTED holds iff the
pencil `(F_emu, F_box/c + I/τ²)` has a generalised eigenvalue larger than `1`, that is
`F_emu v = λ (F_box/c + I/τ²) v` for some `v ≠ 0` and some `λ > 1`. The hypotheses on `Fb`,
`c`, `τ` make `F_box/c + I/τ²` positive definite, which this form of the test needs; the
forms `invented_iff_exists_eigenvalue_neg` and `invented_iff_min_eigenvalue_neg` need none.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²"; "Each is one eigenvalue test on
the free subspace." -/
theorem invented_iff_exists_genEigenvalue_gt_one [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.IsSymm) (hFb : Fb.PosSemidef) {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) :
    Invented c τ (matForm Fe) (matForm Fb) ↔
      ∃ lam : ℝ, 1 < lam ∧
        IsGenEigenvalue Fe ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam := by
  have hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
      0 < matForm ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x :=
    fun x hx => matForm_boxSide_pos hFb hc hτ hx
  constructor
  · rintro ⟨x, hx⟩
    have hx0 : x ≠ 0 := by
      rintro rfl
      simp [matForm] at hx
    have hn : Nonempty n := by
      by_contra hne
      rw [not_nonempty_iff] at hne
      exact hx0 (by ext i; exact isEmptyElim i)
    have hBs : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)).IsSymm :=
      ((Matrix.isHermitian_iff_isSymm.mp hFb.isHermitian).smul _).add (Matrix.isSymm_one.smul _)
    obtain ⟨lam, hE, hle⟩ := exists_genEigenvalue_forall_le hFe hBs hBpos
    refine ⟨lam, ?_, hE⟩
    have h1 := hle x
    have h2 := hBpos x hx0
    rw [← matForm_boxSide] at hx
    by_contra hlam
    rw [not_lt] at hlam
    have h3 := mul_le_mul_of_nonneg_right hlam h2.le
    linarith
  · rintro ⟨lam, hlam, v, hv, hlv⟩
    refine ⟨WithLp.toLp 2 v, ?_⟩
    have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
    have h1 := matForm_eq_of_genEigenvector hlv
    have h2 := hBpos _ hx
    have h3 := mul_lt_mul_of_pos_right hlam h2
    rw [← matForm_boxSide, h1]
    linarith

/-- **Bridge (4′), generalised-eigenvalue form**: the mirror for LOST. For a positive
semidefinite `Fe = F_emu`, a symmetric `Fb = F_box`, `0 < c` and `τ ≠ 0`: LOST holds iff the
pencil `(F_box, F_emu/c + I/τ²)` has a generalised eigenvalue larger than `1`.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image."; "Each is one
eigenvalue test on the free subspace." -/
theorem lost_iff_exists_genEigenvalue_gt_one [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.PosSemidef) (hFb : Fb.IsSymm) {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) :
    Lost c τ (matForm Fe) (matForm Fb) ↔
      ∃ lam : ℝ, 1 < lam ∧
        IsGenEigenvalue Fb ((1 / c) • Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam :=
  invented_iff_exists_genEigenvalue_gt_one hFb hFe hc hτ

/-- **Bridge (4), largest generalised eigenvalue (one number is tested).** In dimension at
least one, for a symmetric `Fe = F_emu`, a positive semidefinite `Fb = F_box`, `0 < c` and
`τ ≠ 0`: the pencil `(F_emu, F_box/c + I/τ²)` has a largest generalised eigenvalue `λ_max`,
and INVENTED holds iff `λ_max > 1`.

Pre-registration: "Each is one eigenvalue test on the free subspace." -/
theorem exists_max_genEigenvalue_invented_iff [DecidableEq n] [Nonempty n]
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.IsSymm) (hFb : Fb.PosSemidef) {c τ : ℝ} (hc : 0 < c)
    (hτ : τ ≠ 0) :
    ∃ lam : ℝ, IsGenEigenvalue Fe ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) lam ∧
      (∀ mu : ℝ, IsGenEigenvalue Fe ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) mu →
        mu ≤ lam) ∧
      (Invented c τ (matForm Fe) (matForm Fb) ↔ 1 < lam) := by
  have hBpos : ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
      0 < matForm ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x :=
    fun x hx => matForm_boxSide_pos hFb hc hτ hx
  have hBs : ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)).IsSymm :=
    ((Matrix.isHermitian_iff_isSymm.mp hFb.isHermitian).smul _).add (Matrix.isSymm_one.smul _)
  obtain ⟨lam, hE, hle⟩ := exists_genEigenvalue_forall_le hFe hBs hBpos
  have hmax : ∀ mu : ℝ,
      IsGenEigenvalue Fe ((1 / c) • Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) mu → mu ≤ lam := by
    rintro mu ⟨v, hv, hmv⟩
    have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
    have h1 := matForm_eq_of_genEigenvector hmv
    have h2 := hBpos _ hx
    have h3 := hle (WithLp.toLp 2 v)
    rw [h1] at h3
    exact le_of_mul_le_mul_right h3 h2
  refine ⟨lam, hE, hmax, ?_⟩
  rw [invented_iff_exists_genEigenvalue_gt_one hFe hFb hc hτ]
  constructor
  · rintro ⟨mu, hmu, hmuE⟩
    exact lt_of_lt_of_le hmu (hmax mu hmuE)
  · intro h
    exact ⟨lam, h, hE⟩

/-- **Bridge (4), generalised-eigenvalue form, pre-registered instance for Jacobians**
(`c = 0.64`, `τ = ln 1.5`). For Jacobian matrices `Je`, `Jb`, with no further hypothesis:
INVENTED holds for the Fisher forms iff the pencil
`(JeᵀJe, (25/16) • JbᵀJb + (1/(ln 1.5)²) • 1)` has a generalised eigenvalue larger than `1`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²"; "Each is one eigenvalue test on
the free subspace."; "the Fisher matrix is F = JᵀJ". -/
theorem invented_fisherForm_pre_iff_exists_genEigenvalue_gt_one [DecidableEq n]
    (Je Jb : Matrix m n ℝ) :
    Invented cPre τPre (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) ↔
      ∃ lam : ℝ, 1 < lam ∧
        IsGenEigenvalue (Jeᵀ * Je)
          ((25 / 16 : ℝ) • (Jbᵀ * Jb)
            + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)) lam := by
  rw [fisherForm_toCLM, fisherForm_toCLM,
    invented_iff_exists_genEigenvalue_gt_one (Matrix.isSymm_transpose_mul_self Je)
      (posSemidef_transpose_mul_self Jb) cPre_pos τPre_pos.ne',
    show (1 : ℝ) / cPre = 25 / 16 by norm_num [cPre], show τPre = Real.log (3 / 2) from rfl]

/-- **Bridge (4′), generalised-eigenvalue form, pre-registered instance for Jacobians**: LOST
holds for the Fisher forms iff the pencil `(JbᵀJb, (25/16) • JeᵀJe + (1/(ln 1.5)²) • 1)` has
a generalised eigenvalue larger than `1`.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image."; "Each is one
eigenvalue test on the free subspace."; "the Fisher matrix is F = JᵀJ". -/
theorem lost_fisherForm_pre_iff_exists_genEigenvalue_gt_one [DecidableEq n]
    (Je Jb : Matrix m n ℝ) :
    Lost cPre τPre (fisherForm (toCLM Je)) (fisherForm (toCLM Jb)) ↔
      ∃ lam : ℝ, 1 < lam ∧
        IsGenEigenvalue (Jbᵀ * Jb)
          ((25 / 16 : ℝ) • (Jeᵀ * Je)
            + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix n n ℝ)) lam :=
  invented_fisherForm_pre_iff_exists_genEigenvalue_gt_one Jb Je

/-- Non-vacuity of the generalised-eigenvalue form, from eigenvalues to the rule: for the
running example, `λ = 16 (ln 1.5)² > 1` is a generalised eigenvalue of the pencil
`(F_emu, F_box/0.64 + I/(ln 1.5)²)` with eigenvector `e₂ = (0, 1)`, hence the rule fires. -/
example : Invented cPre τPre (matForm FeEx) (matForm FbEx) := by
  refine (invented_iff_exists_genEigenvalue_gt_one isSymm_FeEx posSemidef_FbEx cPre_pos
    τPre_pos.ne').mpr ⟨16 * τPre ^ 2, ?_, ![0, 1], ?_, ?_⟩
  · have h := one_third_le_τPre
    nlinarith
  · intro h
    have := congrFun h 1
    simp at this
  · have hτ : τPre ≠ 0 := τPre_pos.ne'
    ext i
    fin_cases i
    · simp [FeEx, FbEx, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
    · simp [FeEx, FbEx, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
      field_simp

/-- Non-vacuity of the generalised-eigenvalue form, from the rule to eigenvalues: the rule
fires for the running example, so the pencil has a generalised eigenvalue larger than `1`. -/
example :
    ∃ lam : ℝ, 1 < lam ∧ IsGenEigenvalue FeEx
      ((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) lam :=
  (invented_iff_exists_genEigenvalue_gt_one isSymm_FeEx posSemidef_FbEx cPre_pos
    τPre_pos.ne').mp (invented_ex cPre)

/-- Non-vacuity of the mirror: the running example is not LOST, so the pencil
`(F_box, F_emu/0.64 + I/(ln 1.5)²)` has no generalised eigenvalue larger than `1`. -/
example :
    ¬ ∃ lam : ℝ, 1 < lam ∧ IsGenEigenvalue FbEx
      ((1 / cPre) • FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) lam :=
  fun h => not_lost_ex
    ((lost_iff_exists_genEigenvalue_gt_one posSemidef_FeEx isSymm_FbEx cPre_pos
      τPre_pos.ne').mpr h)

/-- Non-vacuity of the largest-generalised-eigenvalue form for the running example. -/
example :
    ∃ lam : ℝ, IsGenEigenvalue FeEx
        ((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) lam ∧
      (∀ mu : ℝ, IsGenEigenvalue FeEx
          ((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) mu →
        mu ≤ lam) ∧
      (Invented cPre τPre (matForm FeEx) (matForm FbEx) ↔ 1 < lam) :=
  exists_max_genEigenvalue_invented_iff isSymm_FeEx posSemidef_FbEx cPre_pos τPre_pos.ne'

/-- Non-vacuity of the pre-registered instance for Jacobians: the two example Jacobians give
a generalised eigenvalue larger than `1`. -/
example :
    ∃ lam : ℝ, 1 < lam ∧ IsGenEigenvalue (JeExᵀ * JeEx)
      ((25 / 16 : ℝ) • (JbExᵀ * JbEx)
        + (1 / Real.log (3 / 2) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) lam :=
  (invented_fisherForm_pre_iff_exists_genEigenvalue_gt_one JeEx JbEx).mp invented_fisherForm_ex

end EmuGates.MatrixBridge
