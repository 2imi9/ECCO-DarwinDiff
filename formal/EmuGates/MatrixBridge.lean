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
  (eigenvalues of the spectral theorem; smallest eigenvalue; elementary eigenpair).
* Bridge (5): the rule on the free subspace (coordinates not at a bound) is the rule for the
  principal submatrices, hence one eigenvalue test on a principal submatrix.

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

/-- Non-vacuity of Bridge (1″): the running example fails the structural part of P3, so the
two rule matrices are not both positive semidefinite. -/
example :
    ¬ (((1 / cPre) • FbEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FeEx).PosSemidef ∧
      ((1 / cPre) • FeEx + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ) - FbEx).PosSemidef) :=
  fun h => ((not_invented_and_not_lost_iff isSymm_FeEx isSymm_FbEx cPre τPre).mpr h).1
    (invented_ex cPre)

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

/-- **Bridge (3″), pre-registered instance**: LOST holds for the Fisher forms iff
`(25/16) • JeᵀJe + (1 / (ln 1.5)²) • 1 - JbᵀJb` is not positive semidefinite. -/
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

/-- **Bridge (5′)**: the mirror statement for LOST on the free subspace. -/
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

end EmuGates.MatrixBridge
