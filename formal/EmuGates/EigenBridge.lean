/-
# EmuGates.EigenBridge — the reported Fisher error is an eigenvalue statistic

The pre-registration reports

> Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
> (F_emu + I/τ², F_box + I/τ²).

`EmuGates.Basic` states "`E_F ≤ t`" in another way, through the generalised Rayleigh quotient:
the predicate `FisherErrLe τ qe qb t` says that
`|½ ln (xᵀ(F_emu + I/τ²)x / xᵀ(F_box + I/τ²)x)| ≤ t` for every nonzero `x`. `Basic` takes the
classical Courant–Fischer identification of the two as a definition and does not prove it.
This file proves it, so that the predicate of `Basic` (and every theorem stated with it) is a
statement about the eigenvalue statistic that the pre-registration reports.

Conventions.

* Matrices are real, indexed by a finite type `n` (the parameters, or the free ones).
* Quadratic forms `matForm F x = xᵀ F x` live on `EuclideanSpace ℝ n`, so `‖x‖` is the Euclidean
  norm. The eigen-equation is stated for coordinate vectors `v : n → ℝ`, the type on which
  `Matrix.mulVec` (`*ᵥ`) acts.
* A generalised eigenvalue of a pencil `(A, B)` is a real `μ` for which some nonzero `v` has
  `A v = μ B v` (`IsGenEigenvalue`). `μ` is the `λ` of the pre-registration (`λ` is a reserved
  word in Lean).
* "Positive semidefinite" is Mathlib's `Matrix.PosSemidef`; for a real matrix it says: symmetric,
  with a nonnegative quadratic form (`posSemidef_iff_isSymm_and_matForm_nonneg`).

Main results. Throughout, `Fe`, `Fb` are positive semidefinite, `0 < τ`, and the pencil is
`(A, B) = (Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)`.

* **EB1** `fisherErrLe_iff_forall_isGenEigenvalue` (headline): `FisherErrLe τ (matForm Fe)
  (matForm Fb) t` holds iff every generalised eigenvalue `μ` of `(A, B)` has `|½ ln μ| ≤ t`.
  Pre-registered instance `τ = τPre`: `fisherErrLe_iff_forall_isGenEigenvalue_pre`. Without
  logarithms (`exp (−2t) ≤ μ ≤ exp (2t)`): `fisherErrLe_iff_forall_isGenEigenvalue_exp`. For the
  ratio predicate `RatioLe τ κ` of `Basic` (`1/κ ≤ μ ≤ κ`): `ratioLe_iff_forall_isGenEigenvalue`.
  Every such `μ` is positive: `isGenEigenvalue_reg_pos`.
* **EB2** `forall_abs_half_log_rayleigh_le_iff`: the same equivalence for an arbitrary pair of
  positive definite matrices. One-sided, without logarithms: `forall_matForm_le_iff`.
* **EB3** `exists_extreme_genEigenvalues`, `exists_isLeast_isGreatest_genEigenvalue`,
  `exists_extreme_genEigenvalues_reg` (Courant–Fischer for the two extremes): for a nonempty
  index type the Rayleigh quotient attains its minimum and its maximum over nonzero vectors, and
  these are the smallest and the largest generalised eigenvalue.
* **EB4** `isGreatest_fisherErr`: the number `fisherErr τ Fe Fb` (the supremum of `|½ ln μ|` over
  the generalised eigenvalues) is attained, so `E_F` really is a maximum over a nonempty set.
  **EB5** `isGreatest_fisherErr_rayleigh`: the same number is the maximum of `|½ ln R(x)|` over
  nonzero `x` (`fisherErr_eq_sSup_rayleigh`: the two suprema are equal). Hence
  `fisherErrLe_iff_fisherErr_le`: `FisherErrLe τ … t ↔ fisherErr τ Fe Fb ≤ t`;
  `isLeast_fisherErrLe`: `E_F` is the least admissible threshold; and `fisherErr_eq_max`:
  `E_F = max (½ ln μ_max, −½ ln μ_min)`. Pre-registered instance: `fisherErr_pre`.
* **EB6** `finite_genEigenvalues_reg`: there are finitely many generalised eigenvalues, at most
  as many as parameters. Pre-registered instance: `finite_genEigenvalues_reg_pre`. For a general
  pencil with invertible `B`: `finite_setOf_isGenEigenvalue`, `ncard_setOf_isGenEigenvalue_le`.
* **EB7** `fisherErrLe_diagonal_iff` and the 2×2 example `isGenEigenvalue_ex_iff`,
  `fisherErrLe_ex_iff`, `fisherErr_ex`, `ratioLe_ex_iff`: for diagonal Fisher matrices the
  generalised eigenvalues can be read off, `(a i + 1/τ²) / (b i + 1/τ²)`.
* **EB8** `fisherErrLe_fisherForm_iff_forall_isGenEigenvalue`: the headline for Fisher matrices
  `F = JᵀJ` given by Jacobians (no positivity hypothesis is left).
* **EB9** `isGenEigenvalue_of_complex`, `isGenEigenvalue_reg_of_complex`: a complex eigenpair of
  a real symmetric / positive definite pencil has a real eigenvalue, which is a generalised
  eigenvalue in the real sense used here. So nothing is lost by taking `μ` and `v` real.
* **EB10** `fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_basis`: the headline for Jacobians
  `Je`, `Jb : V →L[ℝ] W` on any real inner product space `V` with an orthonormal basis `b` (for
  instance the free subspace), with the Fisher matrices `F i j = ⟪J (b i), J (b j)⟫`
  (`fisherMatrix`); this is the form `FisherErrLe τ (fisherForm Je) (fisherForm Jb) t` used in
  the other files of the project. `fisherErrLe_fisherForm_iff_fisherErr_le`: the same as a bound
  on the number `E_F`; `fisherErr_fisherMatrix_basis_indep`: that number does not depend on the
  orthonormal basis; `fisherErrLe_fisherForm_real_iff`: the formula for one parameter.
* `symmetry_needed`: the hypothesis "symmetric" (part of `Matrix.PosSemidef`) cannot be dropped
  from EB1; a nonnegative quadratic form is not enough.

Two further descriptions of the generalised eigenvalues, for readers who know them in another
form: they are the roots of `det (A − μ B) = 0` (`isGenEigenvalue_iff_det`), and, for invertible
`B`, the eigenvalues of `B⁻¹ A` (`isGenEigenvalue_iff_hasEigenvalue`).

What this file does not prove: that any emulator has a small `E_F`. It only identifies two ways
of writing the same reported statistic.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.EigenBridge

open Matrix

variable {n : Type*} [Fintype n]

/-! ## Generalised eigenvalues of a matrix pencil -/

/-- `μ` is a **generalised eigenvalue** of the pencil `(A, B)`: a real number for which some
nonzero vector `v` has `A v = μ B v`. The eigen-equation is stated for coordinate vectors
`v : n → ℝ`, the type on which `Matrix.mulVec` (`*ᵥ`) acts. -/
def IsGenEigenvalue (A B : Matrix n n ℝ) (μ : ℝ) : Prop :=
  ∃ v : n → ℝ, v ≠ 0 ∧ A *ᵥ v = μ • (B *ᵥ v)

/-- The same definition with the eigenvector taken in Euclidean space: `μ` is a generalised
eigenvalue of `(A, B)` iff some nonzero `x : EuclideanSpace ℝ n` has `A x = μ B x`. (Whether a
vector is zero does not depend on the norm, so nothing changes.) -/
theorem isGenEigenvalue_iff_exists_euclidean (A B : Matrix n n ℝ) (μ : ℝ) :
    IsGenEigenvalue A B μ ↔
      ∃ x : EuclideanSpace ℝ n, x ≠ 0 ∧ A *ᵥ x.ofLp = μ • (B *ᵥ x.ofLp) := by
  constructor
  · rintro ⟨v, hv, h⟩
    exact ⟨WithLp.toLp 2 v, by simpa using hv, h⟩
  · rintro ⟨x, hx, h⟩
    exact ⟨x.ofLp, by simpa using hx, h⟩

/-- The characteristic equation of a pencil: `μ` is a generalised eigenvalue of `(A, B)` iff
`det (A − μ B) = 0`. -/
theorem isGenEigenvalue_iff_det [DecidableEq n] (A B : Matrix n n ℝ) (μ : ℝ) :
    IsGenEigenvalue A B μ ↔ (A - μ • B).det = 0 := by
  rw [← Matrix.exists_mulVec_eq_zero_iff]
  simp only [IsGenEigenvalue, Matrix.sub_mulVec, Matrix.smul_mulVec, sub_eq_zero]

/-- With no coordinates there is no nonzero vector, hence no generalised eigenvalue. -/
theorem not_isGenEigenvalue_of_isEmpty [IsEmpty n] (A B : Matrix n n ℝ) (μ : ℝ) :
    ¬ IsGenEigenvalue A B μ := by
  rintro ⟨v, hv, -⟩
  exact hv (Subsingleton.elim v 0)

/-- When `B` is invertible, the generalised eigenvalues of `(A, B)` are exactly the eigenvalues
(in the sense of Mathlib's `Module.End.HasEigenvalue`) of the matrix `B⁻¹ A`. -/
theorem isGenEigenvalue_iff_hasEigenvalue [DecidableEq n] (A : Matrix n n ℝ) {B : Matrix n n ℝ}
    (hB : IsUnit B.det) (μ : ℝ) :
    IsGenEigenvalue A B μ ↔ Module.End.HasEigenvalue (Matrix.toLin' (B⁻¹ * A)) μ := by
  constructor
  · rintro ⟨v, hv, h⟩
    refine Module.End.hasEigenvalue_of_hasEigenvector
      (Module.End.hasEigenvector_iff.mpr ⟨Module.End.mem_eigenspace_iff.mpr ?_, hv⟩)
    rw [Matrix.toLin'_apply, ← Matrix.mulVec_mulVec, h, Matrix.mulVec_smul, Matrix.mulVec_mulVec,
      Matrix.nonsing_inv_mul B hB, Matrix.one_mulVec]
  · intro h
    obtain ⟨v, hv⟩ := h.exists_hasEigenvector
    obtain ⟨hmem, hv0⟩ := Module.End.hasEigenvector_iff.mp hv
    rw [Module.End.mem_eigenspace_iff, Matrix.toLin'_apply] at hmem
    refine ⟨v, hv0, ?_⟩
    have h1 := congrArg (fun w => B *ᵥ w) hmem
    simp only [Matrix.mulVec_mulVec, Matrix.mulVec_smul] at h1
    rwa [← Matrix.mul_assoc, Matrix.mul_nonsing_inv B hB, Matrix.one_mul] at h1

/-- A pencil `(A, B)` with `B` invertible has finitely many generalised eigenvalues. -/
theorem finite_setOf_isGenEigenvalue [DecidableEq n] (A : Matrix n n ℝ) {B : Matrix n n ℝ}
    (hB : IsUnit B.det) : {μ : ℝ | IsGenEigenvalue A B μ}.Finite :=
  (Module.End.finite_hasEigenvalue (Matrix.toLin' (B⁻¹ * A))).subset
    fun μ hμ => (isGenEigenvalue_iff_hasEigenvalue A hB μ).mp hμ

/-- A pencil `(A, B)` with `B` invertible has at most `card n` generalised eigenvalues
(eigenvectors for distinct eigenvalues are linearly independent). The set is finite by
`finite_setOf_isGenEigenvalue`, so `Set.ncard` is its number of elements. -/
theorem ncard_setOf_isGenEigenvalue_le [DecidableEq n] (A : Matrix n n ℝ) {B : Matrix n n ℝ}
    (hB : IsUnit B.det) : {μ : ℝ | IsGenEigenvalue A B μ}.ncard ≤ Fintype.card n := by
  set f : Module.End ℝ (n → ℝ) := Matrix.toLin' (B⁻¹ * A) with hf
  have hS : {μ : ℝ | IsGenEigenvalue A B μ} = {μ | f.HasEigenvalue μ} := by
    ext μ
    exact isGenEigenvalue_iff_hasEigenvalue A hB μ
  rw [hS]
  have hfin : {μ | f.HasEigenvalue μ}.Finite := Module.End.finite_hasEigenvalue f
  have : Fintype {μ | f.HasEigenvalue μ} := hfin.fintype
  choose xs hxs using fun μ : {μ | f.HasEigenvalue μ} => μ.2.exists_hasEigenvector
  have hli := Module.End.eigenvectors_linearIndependent f {μ | f.HasEigenvalue μ} xs hxs
  have hcard := hli.fintype_card_le_finrank
  rw [Module.finrank_fintype_fun_eq_card] at hcard
  rwa [← Nat.card_coe_set_eq, Nat.card_eq_fintype_card]

/-! ## Quadratic forms of matrices -/

/-- `xᵀ x = ‖x‖²` for the Euclidean norm. -/
theorem ofLp_dotProduct_self (x : EuclideanSpace ℝ n) : x.ofLp ⬝ᵥ x.ofLp = ‖x‖ ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [dotProduct, sq]

/-- The quadratic form of the matrix `F + (1/τ²) • 1` is `regForm τ (matForm F)`, the quadratic
form "of `F + I/τ²`" of `EmuGates.Basic`: `xᵀ F x + ‖x‖² / τ²`. -/
theorem matForm_add_smul_one [DecidableEq n] (τ : ℝ) (F : Matrix n n ℝ)
    (x : EuclideanSpace ℝ n) :
    matForm (F + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) x = regForm τ (matForm F) x := by
  simp only [matForm, regForm, Matrix.add_mulVec, dotProduct_add, Matrix.smul_mulVec,
    Matrix.one_mulVec, dotProduct_smul, ofLp_dotProduct_self, smul_eq_mul]
  ring

theorem continuous_matForm (M : Matrix n n ℝ) : Continuous (matForm M) := by
  unfold matForm
  fun_prop

/-- A quadratic form is homogeneous of degree two. -/
theorem matForm_smul (M : Matrix n n ℝ) (c : ℝ) (x : EuclideanSpace ℝ n) :
    matForm M (c • x) = c ^ 2 * matForm M x := by
  simp only [matForm, WithLp.ofLp_smul, Matrix.mulVec_smul, dotProduct_smul, smul_dotProduct,
    smul_eq_mul]
  ring

theorem matForm_neg (M : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (-M) x = -matForm M x := by
  simp only [matForm, Matrix.neg_mulVec, dotProduct_neg]

/-- The quadratic form of a positive definite matrix is positive at every nonzero vector. -/
theorem matForm_pos {B : Matrix n n ℝ} (hB : B.PosDef) {x : EuclideanSpace ℝ n} (hx : x ≠ 0) :
    0 < matForm B x := by
  have h := hB.dotProduct_mulVec_pos (x := x.ofLp) (by simpa using hx)
  rwa [star_trivial] at h

/-- What the hypothesis `F.PosSemidef` says for a real matrix: `F` is symmetric and its
quadratic form is nonnegative. -/
theorem posSemidef_iff_isSymm_and_matForm_nonneg (F : Matrix n n ℝ) :
    F.PosSemidef ↔ F.IsSymm ∧ ∀ x : EuclideanSpace ℝ n, 0 ≤ matForm F x := by
  rw [posSemidef_iff_dotProduct_mulVec, isHermitian_iff_isSymm]
  refine and_congr_right fun _ => ⟨fun h x => ?_, fun h v => ?_⟩
  · have h1 := h x.ofLp
    rwa [star_trivial] at h1
  · have h1 := h (WithLp.toLp 2 v)
    rwa [star_trivial]

omit [Fintype n] in
/-- For positive semidefinite `F` and `τ > 0` the regularised matrix `F + (1/τ²) • 1` is positive
definite. -/
theorem posDef_add_smul_one [DecidableEq n] {τ : ℝ} (hτ : 0 < τ) {F : Matrix n n ℝ}
    (hF : F.PosSemidef) : (F + (1 / τ ^ 2) • (1 : Matrix n n ℝ)).PosDef :=
  PosDef.posSemidef_add hF (PosDef.one.smul (by positivity))

/-! ## Concrete data for the non-vacuity examples

Box: `F_box = diag(1/τ², 0)`. The first parameter is constrained to exactly one range width
(`σ_box = τ`), the second is an exact null. Emulator: `F_emu = diag(3/τ², 0)`, three times the
information on the first parameter and none on the null. The regularised pencil is
`(diag(4/τ², 1/τ²), diag(2/τ², 1/τ²))`, with generalised eigenvalues `2` and `1`
(`isGenEigenvalue_ex_iff`), so `E_F = ½ ln 2` (`fisherErr_ex`). -/

/-- Example box Fisher matrix `diag(1/τ², 0)`. -/
def exBox (τ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := diagonal ![1 / τ ^ 2, 0]

/-- Example emulator Fisher matrix `diag(3/τ², 0)`. -/
def exEmu (τ : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := diagonal ![3 / τ ^ 2, 0]

theorem exBox_nonneg (τ : ℝ) (i : Fin 2) : 0 ≤ (![1 / τ ^ 2, 0] : Fin 2 → ℝ) i := by
  fin_cases i
  · show (0 : ℝ) ≤ 1 / τ ^ 2
    positivity
  · exact le_rfl

theorem exEmu_nonneg (τ : ℝ) (i : Fin 2) : 0 ≤ (![3 / τ ^ 2, 0] : Fin 2 → ℝ) i := by
  fin_cases i
  · show (0 : ℝ) ≤ 3 / τ ^ 2
    positivity
  · exact le_rfl

theorem exBox_posSemidef (τ : ℝ) : (exBox τ).PosSemidef :=
  PosSemidef.diagonal (exBox_nonneg τ)

theorem exEmu_posSemidef (τ : ℝ) : (exEmu τ).PosSemidef :=
  PosSemidef.diagonal (exEmu_nonneg τ)

/-! ## The generalised Rayleigh quotient

For a pencil `(A, B)` with `B` positive definite the generalised Rayleigh quotient of a nonzero
`x` is `R(x) = xᵀ A x / xᵀ B x`, written `matForm A x / matForm B x`. -/

/-- The Rayleigh quotient does not change when the vector is rescaled. -/
theorem rayleigh_smul (A B : Matrix n n ℝ) {c : ℝ} (hc : c ≠ 0) (x : EuclideanSpace ℝ n) :
    matForm A (c • x) / matForm B (c • x) = matForm A x / matForm B x := by
  rw [matForm_smul, matForm_smul]
  exact mul_div_mul_left _ _ (pow_ne_zero 2 hc)

/-- At a generalised eigenvector the Rayleigh quotient equals the eigenvalue. -/
theorem rayleigh_eq_of_eigen {A B : Matrix n n ℝ} (hB : B.PosDef) {μ : ℝ} {v : n → ℝ}
    (hv : v ≠ 0) (h : A *ᵥ v = μ • (B *ᵥ v)) :
    matForm A (WithLp.toLp 2 v) / matForm B (WithLp.toLp 2 v) = μ := by
  have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
  rw [div_eq_iff (matForm_pos hB hx).ne']
  simp only [matForm, h, dotProduct_smul, smul_eq_mul]

/-- Every generalised eigenvalue of `(A, B)`, `B` positive definite, is a value of the Rayleigh
quotient at a nonzero vector. -/
theorem IsGenEigenvalue.exists_rayleigh_eq {A B : Matrix n n ℝ} {μ : ℝ}
    (h : IsGenEigenvalue A B μ) (hB : B.PosDef) :
    ∃ x : EuclideanSpace ℝ n, x ≠ 0 ∧ matForm A x / matForm B x = μ := by
  obtain ⟨v, hv, hv'⟩ := h
  exact ⟨WithLp.toLp 2 v, by simpa using hv, rayleigh_eq_of_eigen hB hv hv'⟩

/-- Every generalised eigenvalue of a pencil of two positive definite matrices is positive. -/
theorem IsGenEigenvalue.pos {A B : Matrix n n ℝ} {μ : ℝ} (h : IsGenEigenvalue A B μ)
    (hA : A.PosDef) (hB : B.PosDef) : 0 < μ := by
  obtain ⟨x, hx, rfl⟩ := h.exists_rayleigh_eq hB
  exact div_pos (matForm_pos hA hx) (matForm_pos hB hx)

/-! ## Courant–Fischer for the two extreme generalised eigenvalues -/

/-- Lemma for EB3 (Courant–Fischer, top end). For a real symmetric `A` and a positive definite
`B` on a nonempty index type, the pencil `(A, B)` has a generalised eigenvalue `μ` with
`xᵀAx / xᵀBx ≤ μ` for every nonzero `x`. (The bound is attained, at an eigenvector of `μ`, by
`IsGenEigenvalue.exists_rayleigh_eq`; so `μ` is the maximum of the generalised Rayleigh quotient
over nonzero `x`, as `exists_isLeast_isGreatest_genEigenvalue` states.)

Proof. The quotient is continuous on the unit sphere, which is compact, so it attains a maximum
`M` there at some `x₀`; by homogeneity `M` bounds the quotient at every nonzero vector. Then
`N = M • B − A` is positive semidefinite and `x₀ᵀ N x₀ = 0`, which forces `N x₀ = 0`, that is
`A x₀ = M B x₀`. -/
theorem exists_isGenEigenvalue_forall_rayleigh_le [Nonempty n] {A B : Matrix n n ℝ}
    (hA : A.IsSymm) (hB : B.PosDef) :
    ∃ μ, IsGenEigenvalue A B μ ∧
      ∀ x : EuclideanSpace ℝ n, x ≠ 0 → matForm A x / matForm B x ≤ μ := by
  -- the Rayleigh quotient attains its maximum on the (compact, nonempty) unit sphere
  have hne : ∀ x ∈ Metric.sphere (0 : EuclideanSpace ℝ n) 1, x ≠ 0 := by
    intro x hx h0
    simp [h0] at hx
  obtain ⟨x₀, hx₀, hmax⟩ := (isCompact_sphere (0 : EuclideanSpace ℝ n) 1).exists_isMaxOn
    (NormedSpace.sphere_nonempty.mpr zero_le_one)
    (f := fun x => matForm A x / matForm B x)
    ((continuous_matForm A).continuousOn.div (continuous_matForm B).continuousOn
      (fun x hx => (matForm_pos hB (hne x hx)).ne'))
  have hx₀0 : x₀ ≠ 0 := hne x₀ hx₀
  set M : ℝ := matForm A x₀ / matForm B x₀ with hM
  -- by homogeneity, the maximum over the sphere is the maximum over all nonzero vectors
  have hle : ∀ x : EuclideanSpace ℝ n, x ≠ 0 → matForm A x / matForm B x ≤ M := by
    intro x hx
    have hnx : ‖x‖ ≠ 0 := norm_ne_zero_iff.mpr hx
    have hmem : (‖x‖⁻¹ • x) ∈ Metric.sphere (0 : EuclideanSpace ℝ n) 1 := by
      simp [norm_smul, hnx]
    have h : matForm A (‖x‖⁻¹ • x) / matForm B (‖x‖⁻¹ • x) ≤ M := hmax hmem
    rwa [rayleigh_smul A B (inv_ne_zero hnx)] at h
  refine ⟨M, ?_, hle⟩
  -- `N = M • B - A` is positive semidefinite and its form vanishes at `x₀`, hence `N x₀ = 0`
  have hform : ∀ v : n → ℝ, v ⬝ᵥ (M • B - A) *ᵥ v
      = M * matForm B (WithLp.toLp 2 v) - matForm A (WithLp.toLp 2 v) := by
    intro v
    simp only [matForm, Matrix.sub_mulVec, Matrix.smul_mulVec, dotProduct_sub, dotProduct_smul,
      smul_eq_mul]
  have hN : (M • B - A).PosSemidef := by
    refine PosSemidef.of_dotProduct_mulVec_nonneg ?_ ?_
    · rw [Matrix.IsHermitian, Matrix.conjTranspose_sub, Matrix.conjTranspose_smul,
        hB.isHermitian.eq, star_trivial, Matrix.conjTranspose_eq_transpose_of_trivial, hA.eq]
    · intro v
      rw [star_trivial, hform]
      by_cases hv : v = 0
      · subst hv
        simp [matForm]
      · have hx : (WithLp.toLp 2 v : EuclideanSpace ℝ n) ≠ 0 := by simpa using hv
        have h1 := hle _ hx
        rw [div_le_iff₀ (matForm_pos hB hx)] at h1
        linarith
  have hzero : star x₀.ofLp ⬝ᵥ (M • B - A) *ᵥ x₀.ofLp = 0 := by
    rw [star_trivial, hform, WithLp.toLp_ofLp, hM, div_mul_cancel₀ _ (matForm_pos hB hx₀0).ne',
      sub_self]
  have hker := hN.dotProduct_mulVec_zero_iff.mp hzero
  refine ⟨x₀.ofLp, by simpa using hx₀0, ?_⟩
  rw [Matrix.sub_mulVec, Matrix.smul_mulVec, sub_eq_zero] at hker
  exact hker.symm

/-- Lemma for EB3 (Courant–Fischer, bottom end). For a real symmetric `A` and a positive definite
`B` on a nonempty index type, the pencil `(A, B)` has a generalised eigenvalue `μ` with
`μ ≤ xᵀAx / xᵀBx` for every nonzero `x`. (The bound is attained at an eigenvector of `μ`, so `μ`
is the minimum of the generalised Rayleigh quotient over nonzero `x`. Proof: apply the top end
to `−A`.) -/
theorem exists_isGenEigenvalue_forall_le_rayleigh [Nonempty n] {A B : Matrix n n ℝ}
    (hA : A.IsSymm) (hB : B.PosDef) :
    ∃ μ, IsGenEigenvalue A B μ ∧
      ∀ x : EuclideanSpace ℝ n, x ≠ 0 → μ ≤ matForm A x / matForm B x := by
  obtain ⟨μ, ⟨v, hv, hv'⟩, hle⟩ := exists_isGenEigenvalue_forall_rayleigh_le (A := -A) hA.neg hB
  refine ⟨-μ, ⟨v, hv, ?_⟩, fun x hx => ?_⟩
  · rw [Matrix.neg_mulVec] at hv'
    rw [neg_smul, ← hv', neg_neg]
  · have h := hle x hx
    rw [matForm_neg, neg_div] at h
    linarith

/-- **EB3 (the extreme values are attained).** For a real symmetric `A` and a positive definite
`B` on a nonempty index type there are generalised eigenvalues `μmin ≤ μmax` of the pencil
`(A, B)` such that `μmin ≤ xᵀAx / xᵀBx ≤ μmax` for every nonzero `x`.

This is the Courant–Fischer fact that `EmuGates.Basic` uses when it replaces the pre-registered
"E_F(θ) = max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)" by a
bound on Rayleigh quotients. -/
theorem exists_extreme_genEigenvalues [Nonempty n] {A B : Matrix n n ℝ} (hA : A.IsSymm)
    (hB : B.PosDef) :
    ∃ μmin μmax : ℝ, IsGenEigenvalue A B μmin ∧ IsGenEigenvalue A B μmax ∧ μmin ≤ μmax ∧
      ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
        μmin ≤ matForm A x / matForm B x ∧ matForm A x / matForm B x ≤ μmax := by
  obtain ⟨μmax, hmax, hle⟩ := exists_isGenEigenvalue_forall_rayleigh_le hA hB
  obtain ⟨μmin, hmin, hge⟩ := exists_isGenEigenvalue_forall_le_rayleigh hA hB
  refine ⟨μmin, μmax, hmin, hmax, ?_, fun x hx => ⟨hge x hx, hle x hx⟩⟩
  obtain ⟨x, hx, hxe⟩ := hmin.exists_rayleigh_eq hB
  exact hxe ▸ hle x hx

/-- **EB3, sharp form.** For a real symmetric `A` and a positive definite `B` on a nonempty index
type, the pencil `(A, B)` has a smallest and a largest generalised eigenvalue, and these are the
minimum and the maximum of the Rayleigh quotient `xᵀAx / xᵀBx` over nonzero `x`.

Pre-registration: "E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)"; this is why a maximum over the generalised eigenvalues can be
replaced by a bound on Rayleigh quotients, and conversely. -/
theorem exists_isLeast_isGreatest_genEigenvalue [Nonempty n] {A B : Matrix n n ℝ}
    (hA : A.IsSymm) (hB : B.PosDef) :
    ∃ μmin μmax : ℝ,
      IsLeast {μ | IsGenEigenvalue A B μ} μmin ∧ IsGreatest {μ | IsGenEigenvalue A B μ} μmax ∧
      IsLeast ((fun x : EuclideanSpace ℝ n => matForm A x / matForm B x) '' {x | x ≠ 0}) μmin ∧
      IsGreatest ((fun x : EuclideanSpace ℝ n => matForm A x / matForm B x) '' {x | x ≠ 0})
        μmax := by
  obtain ⟨μmin, μmax, hmin, hmax, -, hbd⟩ := exists_extreme_genEigenvalues hA hB
  refine ⟨μmin, μmax, ⟨hmin, ?_⟩, ⟨hmax, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · intro μ hμ
    obtain ⟨x, hx, rfl⟩ := IsGenEigenvalue.exists_rayleigh_eq hμ hB
    exact (hbd x hx).1
  · intro μ hμ
    obtain ⟨x, hx, rfl⟩ := IsGenEigenvalue.exists_rayleigh_eq hμ hB
    exact (hbd x hx).2
  · obtain ⟨x, hx, hxe⟩ := hmin.exists_rayleigh_eq hB
    exact ⟨x, hx, hxe⟩
  · rintro _ ⟨x, hx, rfl⟩
    exact (hbd x hx).1
  · obtain ⟨x, hx, hxe⟩ := hmax.exists_rayleigh_eq hB
    exact ⟨x, hx, hxe⟩
  · rintro _ ⟨x, hx, rfl⟩
    exact (hbd x hx).2

/-! ## The bridge for a pencil of two positive definite matrices -/

/-- `|½ ln ·|` on an interval `[a, b]` of positive reals is largest at an endpoint. -/
theorem abs_half_log_le_max {a r b : ℝ} (ha : 0 < a) (har : a ≤ r) (hrb : r ≤ b) :
    |1 / 2 * Real.log r| ≤ max |1 / 2 * Real.log a| |1 / 2 * Real.log b| := by
  have h1 : Real.log a ≤ Real.log r := Real.log_le_log ha har
  have h2 : Real.log r ≤ Real.log b := Real.log_le_log (ha.trans_le har) hrb
  exact abs_le_max_abs_abs (by linarith) (by linarith)

/-- For positive definite `A`, `B` on a nonempty index type, the maximum of `|½ ln μ|` over the
generalised eigenvalues `μ` of `(A, B)` exists, the maximum of `|½ ln (xᵀAx / xᵀBx)|` over
nonzero `x` exists, and the two maxima are the same number `E`. -/
theorem exists_isGreatest_abs_half_log [Nonempty n] {A B : Matrix n n ℝ} (hA : A.PosDef)
    (hB : B.PosDef) :
    ∃ E : ℝ,
      IsGreatest ((fun μ : ℝ => |1 / 2 * Real.log μ|) '' {μ | IsGenEigenvalue A B μ}) E ∧
      IsGreatest ((fun x : EuclideanSpace ℝ n =>
        |1 / 2 * Real.log (matForm A x / matForm B x)|) '' {x | x ≠ 0}) E := by
  obtain ⟨μmin, μmax, hmin, hmax, -, hbd⟩ :=
    exists_extreme_genEigenvalues hA.isHermitian.isSymm hB
  have hmin0 : 0 < μmin := hmin.pos hA hB
  have hmem : ∀ μ, IsGenEigenvalue A B μ → μmin ≤ μ ∧ μ ≤ μmax := by
    intro μ hμ
    obtain ⟨x, hx, rfl⟩ := hμ.exists_rayleigh_eq hB
    exact hbd x hx
  obtain ⟨μ₀, hμ₀, hE⟩ : ∃ μ₀, IsGenEigenvalue A B μ₀ ∧
      |1 / 2 * Real.log μ₀| = max |1 / 2 * Real.log μmin| |1 / 2 * Real.log μmax| := by
    rcases max_choice |1 / 2 * Real.log μmin| |1 / 2 * Real.log μmax| with h | h
    · exact ⟨μmin, hmin, h.symm⟩
    · exact ⟨μmax, hmax, h.symm⟩
  refine ⟨max |1 / 2 * Real.log μmin| |1 / 2 * Real.log μmax|, ⟨⟨μ₀, hμ₀, hE⟩, ?_⟩, ⟨?_, ?_⟩⟩
  · rintro _ ⟨μ, hμ, rfl⟩
    exact abs_half_log_le_max hmin0 (hmem μ hμ).1 (hmem μ hμ).2
  · obtain ⟨x, hx, hxe⟩ := hμ₀.exists_rayleigh_eq hB
    exact ⟨x, hx, by simp only [hxe, hE]⟩
  · rintro _ ⟨x, hx, rfl⟩
    exact abs_half_log_le_max hmin0 (hbd x hx).1 (hbd x hx).2

/-- **EB2 (the bridge for a positive definite pencil).** For positive definite `A` and `B`:
`|½ ln (xᵀAx / xᵀBx)| ≤ t` holds for every nonzero `x` if and only if `|½ ln μ| ≤ t` holds for
every generalised eigenvalue `μ` of the pencil `(A, B)`. (For an empty index type both sides
hold vacuously. Every Rayleigh quotient and every generalised eigenvalue of such a pencil is
positive, `matForm_pos` and `IsGenEigenvalue.pos`, so each logarithm is of a positive number.)

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)"; EB1 is this statement for the pencil named
there. -/
theorem forall_abs_half_log_rayleigh_le_iff {A B : Matrix n n ℝ} (hA : A.PosDef)
    (hB : B.PosDef) (t : ℝ) :
    (∀ x : EuclideanSpace ℝ n, x ≠ 0 → |1 / 2 * Real.log (matForm A x / matForm B x)| ≤ t) ↔
      ∀ μ : ℝ, IsGenEigenvalue A B μ → |1 / 2 * Real.log μ| ≤ t := by
  constructor
  · intro h μ hμ
    obtain ⟨x, hx, rfl⟩ := hμ.exists_rayleigh_eq hB
    exact h x hx
  · intro h x hx
    rcases isEmpty_or_nonempty n with hn | hn
    · exact absurd (Subsingleton.elim x 0) hx
    · obtain ⟨E, hE, hE'⟩ := exists_isGreatest_abs_half_log hA hB
      obtain ⟨μ, hμ, hμE⟩ := hE.1
      calc |1 / 2 * Real.log (matForm A x / matForm B x)| ≤ E := hE'.2 ⟨x, hx, rfl⟩
        _ = |1 / 2 * Real.log μ| := hμE.symm
        _ ≤ t := h μ hμ

/-- EB2, one-sided and without logarithms (a lemma, not part of the claim). For a real symmetric
`A` and a positive definite `B`: `xᵀAx ≤ κ · xᵀBx` holds for every `x` (the Loewner inequality
`A ⪯ κ B`) if and only if every generalised eigenvalue of the pencil `(A, B)` is at most `κ`. -/
theorem forall_matForm_le_iff {A B : Matrix n n ℝ} (hA : A.IsSymm) (hB : B.PosDef) (κ : ℝ) :
    (∀ x : EuclideanSpace ℝ n, matForm A x ≤ κ * matForm B x) ↔
      ∀ μ : ℝ, IsGenEigenvalue A B μ → μ ≤ κ := by
  constructor
  · intro h μ hμ
    obtain ⟨x, hx, rfl⟩ := hμ.exists_rayleigh_eq hB
    exact (div_le_iff₀ (matForm_pos hB hx)).mpr (h x)
  · intro h x
    by_cases hx : x = 0
    · subst hx
      simp [matForm]
    · rcases isEmpty_or_nonempty n with hn | hn
      · exact absurd (Subsingleton.elim x 0) hx
      · obtain ⟨μ, hμ, hle⟩ := exists_isGenEigenvalue_forall_rayleigh_le hA hB
        exact (div_le_iff₀ (matForm_pos hB hx)).mp ((hle x hx).trans (h μ hμ))

/-- Non-vacuity of EB2 and EB3 for a concrete pencil of positive definite 2×2 matrices
(`diag(4, 1)` and `diag(2, 1)`, written as the regularised example matrices at `τ = 1`). -/
example (t : ℝ) :
    ((∀ x : EuclideanSpace ℝ (Fin 2), x ≠ 0 →
        |1 / 2 * Real.log
          (matForm (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x /
            matForm (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x)| ≤ t) ↔
      ∀ μ : ℝ, IsGenEigenvalue (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
          |1 / 2 * Real.log μ| ≤ t) ∧
    ∃ μmin μmax : ℝ,
      IsGenEigenvalue (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μmin ∧
      IsGenEigenvalue (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μmax ∧ μmin ≤ μmax ∧
      ∀ x : EuclideanSpace ℝ (Fin 2), x ≠ 0 →
        μmin ≤ matForm (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x /
            matForm (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x ∧
          matForm (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x /
            matForm (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x ≤ μmax :=
  ⟨forall_abs_half_log_rayleigh_le_iff (posDef_add_smul_one one_pos (exEmu_posSemidef 1))
      (posDef_add_smul_one one_pos (exBox_posSemidef 1)) t,
    exists_extreme_genEigenvalues
      (posDef_add_smul_one one_pos (exEmu_posSemidef 1)).isHermitian.isSymm
      (posDef_add_smul_one one_pos (exBox_posSemidef 1))⟩

/-- Non-vacuity of `forall_matForm_le_iff` for the same concrete pencil. -/
example (κ : ℝ) :
    (∀ x : EuclideanSpace ℝ (Fin 2),
        matForm (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x ≤
          κ * matForm (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) x) ↔
      ∀ μ : ℝ, IsGenEigenvalue (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ → μ ≤ κ :=
  forall_matForm_le_iff (posDef_add_smul_one one_pos (exEmu_posSemidef 1)).isHermitian.isSymm
    (posDef_add_smul_one one_pos (exBox_posSemidef 1)) κ

/-! ## The bridge for the reported Fisher error -/

/-- **EB1 (eigenvalue bridge, headline).** Let `Fe` (emulator) and `Fb` (box) be real symmetric
positive semidefinite Fisher matrices and `τ > 0`. Then the predicate `FisherErrLe` of
`EmuGates.Basic` (for every nonzero `x`,
`|½ ln (xᵀ(Fe + I/τ²)x / xᵀ(Fb + I/τ²)x)| ≤ t`) holds if and only if every generalised
eigenvalue `μ` of the pencil `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` satisfies `|½ ln μ| ≤ t`.

So "`E_F ≤ t`" as stated in `Basic` through the Rayleigh quotient is the same statement as
"`E_F ≤ t`" for the statistic of the pre-registration:

> Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
> (F_emu + I/τ², F_box + I/τ²).

Every such `μ` is positive (`isGenEigenvalue_reg_pos`), so `Real.log μ` is a logarithm of a
positive number, and every quotient inside `FisherErrLe` is a quotient of positive numbers. For
an empty index type both sides hold vacuously. The symmetry contained in `Matrix.PosSemidef`
cannot be dropped (`symmetry_needed`).

Changed vs target: nothing. The hypothesis `0 < τ` is the standing assumption on the range width
(as in `EmuGates.Basic`; the pre-registered value is `τ = ln 1.5`); at `τ = 0` the expression
`I/τ²` has no meaning. -/
theorem fisherErrLe_iff_forall_isGenEigenvalue [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) (t : ℝ) :
    FisherErrLe τ (matForm Fe) (matForm Fb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ → |1 / 2 * Real.log μ| ≤ t := by
  rw [← forall_abs_half_log_rayleigh_le_iff (posDef_add_smul_one hτ hFe)
    (posDef_add_smul_one hτ hFb)]
  simp only [FisherErrLe, matForm_add_smul_one]

/-- Non-vacuity of EB1: the theorem applied to the concrete 2×2 Fisher matrices
`exEmu 1 = diag(3, 0)`, `exBox 1 = diag(1, 0)` at `τ = 1`, every hypothesis discharged. -/
example (t : ℝ) :
    FisherErrLe 1 (matForm (exEmu 1)) (matForm (exBox 1)) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (exEmu 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (exBox 1 + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
        |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_iff_forall_isGenEigenvalue one_pos (exEmu_posSemidef 1) (exBox_posSemidef 1) t

/-- **EB1, pre-registered instance** `τ = τPre = ln 1.5`: for positive semidefinite `Fe`, `Fb`,
`FisherErrLe τPre (matForm Fe) (matForm Fb) t` holds iff every generalised eigenvalue `μ` of
`(Fe + (1/τPre²) • 1, Fb + (1/τPre²) • 1)` satisfies `|½ ln μ| ≤ t`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)" with "Thresholds: σ_f = τ = ln 1.5". -/
theorem fisherErrLe_iff_forall_isGenEigenvalue_pre [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) (t : ℝ) :
    FisherErrLe τPre (matForm Fe) (matForm Fb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (Fe + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μ → |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_iff_forall_isGenEigenvalue τPre_pos hFe hFb t

/-- Non-vacuity of the pre-registered instance on the concrete 2×2 example. -/
example (t : ℝ) :
    FisherErrLe τPre (matForm (exEmu τPre)) (matForm (exBox τPre)) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
        |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_iff_forall_isGenEigenvalue_pre (exEmu_posSemidef τPre) (exBox_posSemidef τPre) t

/-- Every generalised eigenvalue of the regularised pencil `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)`
is positive. So the logarithm in "`|½ ln λ|`" is always taken of a positive number. -/
theorem isGenEigenvalue_reg_pos [DecidableEq n] {τ : ℝ} (hτ : 0 < τ) {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) {μ : ℝ}
    (h : IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ) : 0 < μ :=
  h.pos (posDef_add_smul_one hτ hFe) (posDef_add_smul_one hτ hFb)

/-- For positive `μ`: `|½ ln μ| ≤ t` iff `exp (−2t) ≤ μ ≤ exp (2t)`. -/
theorem abs_half_log_le_iff {μ : ℝ} (hμ : 0 < μ) (t : ℝ) :
    |1 / 2 * Real.log μ| ≤ t ↔ Real.exp (-(2 * t)) ≤ μ ∧ μ ≤ Real.exp (2 * t) := by
  rw [abs_le, ← Real.le_log_iff_exp_le hμ, ← Real.log_le_iff_le_exp hμ]
  constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith

/-- **EB1 without logarithms.** For positive semidefinite `Fe`, `Fb` and `τ > 0`:
`FisherErrLe τ (matForm Fe) (matForm Fb) t` holds iff every generalised eigenvalue of
`(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` lies in `[exp (−2t), exp (2t)]`. This form of the headline
contains no logarithm of the eigenvalue, hence no convention about logarithms of nonpositive
numbers. Pre-registration: "E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)". -/
theorem fisherErrLe_iff_forall_isGenEigenvalue_exp [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) (t : ℝ) :
    FisherErrLe τ (matForm Fe) (matForm Fb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ →
        Real.exp (-(2 * t)) ≤ μ ∧ μ ≤ Real.exp (2 * t) := by
  rw [fisherErrLe_iff_forall_isGenEigenvalue hτ hFe hFb]
  exact forall₂_congr fun μ hμ => abs_half_log_le_iff (isGenEigenvalue_reg_pos hτ hFe hFb hμ) t

/-- **EB1 in ratio form.** For positive semidefinite `Fe`, `Fb` and `τ > 0`, the two-sided ratio
bound `RatioLe τ κ` of `EmuGates.Basic` (`Fe + I/τ² ⪯ κ (Fb + I/τ²)` and
`Fb + I/τ² ⪯ κ (Fe + I/τ²)`) holds if and only if every generalised eigenvalue of
`(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` lies in `[1/κ, κ]`. No logarithm or exponential occurs;
with `κ = exp (2t)` this is EB1 (`fisherErrLe_iff_ratioLe` of `Basic`). Pre-registration:
"E_F(θ) = max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)".

No hypothesis on `κ` is needed, and the value Lean gives to `1/κ` at `κ = 0` plays no role: for
`κ ≤ 0` and a nonempty index type both sides are false (the side `μ ≤ κ` fails, every `μ` being
positive), and for an empty index type both sides hold, for every `κ`. -/
theorem ratioLe_iff_forall_isGenEigenvalue [DecidableEq n] {τ : ℝ} (hτ : 0 < τ) (κ : ℝ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    RatioLe τ κ (matForm Fe) (matForm Fb) ↔
      ∀ μ : ℝ, IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ → 1 / κ ≤ μ ∧ μ ≤ κ := by
  have hA := posDef_add_smul_one hτ hFe
  have hB := posDef_add_smul_one hτ hFb
  constructor
  · intro h μ hμ
    obtain ⟨x, hx, rfl⟩ := hμ.exists_rayleigh_eq hB
    obtain ⟨h1, h2⟩ := h x
    rw [← matForm_add_smul_one, ← matForm_add_smul_one] at h1 h2
    have hBx := matForm_pos hB hx
    have hAx := matForm_pos hA hx
    have hκ : 0 < κ := by
      by_contra hcon
      rw [not_lt] at hcon
      nlinarith
    constructor
    · rw [div_le_div_iff₀ hκ hBx]
      linarith
    · exact (div_le_iff₀ hBx).mpr h1
  · intro h x
    rw [← matForm_add_smul_one, ← matForm_add_smul_one]
    by_cases hx : x = 0
    · subst hx
      simp [matForm]
    · rcases isEmpty_or_nonempty n with hn | hn
      · exact absurd (Subsingleton.elim x 0) hx
      · obtain ⟨μmin, μmax, hmin, hmax, -, hbd⟩ :=
          exists_extreme_genEigenvalues hA.isHermitian.isSymm hB
        have hBx := matForm_pos hB hx
        have hmin0 : 0 < μmin := hmin.pos hA hB
        obtain ⟨l1, u1⟩ := h μmin hmin
        obtain ⟨-, u2⟩ := h μmax hmax
        have hκ : 0 < κ := hmin0.trans_le u1
        constructor
        · exact (div_le_iff₀ hBx).mp ((hbd x hx).2.trans u2)
        · have h3 := l1.trans (hbd x hx).1
          rw [div_le_div_iff₀ hκ hBx] at h3
          linarith

/-- Non-vacuity of the two logarithm-free forms of EB1 on the concrete 2×2 example at the
pre-registered `τ`. -/
example (t κ : ℝ) :
    (FisherErrLe τPre (matForm (exEmu τPre)) (matForm (exBox τPre)) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
        Real.exp (-(2 * t)) ≤ μ ∧ μ ≤ Real.exp (2 * t)) ∧
    (RatioLe τPre κ (matForm (exEmu τPre)) (matForm (exBox τPre)) ↔
      ∀ μ : ℝ, IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
        1 / κ ≤ μ ∧ μ ≤ κ) :=
  ⟨fisherErrLe_iff_forall_isGenEigenvalue_exp τPre_pos (exEmu_posSemidef τPre)
      (exBox_posSemidef τPre) t,
    ratioLe_iff_forall_isGenEigenvalue τPre_pos κ (exEmu_posSemidef τPre)
      (exBox_posSemidef τPre)⟩

/-- **EB3 for the regularised pencil.** For positive semidefinite `Fe`, `Fb`, `τ > 0` and a
nonempty index type, the pencil `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` has generalised
eigenvalues `0 < μmin ≤ μmax` such that every regularised Rayleigh quotient
`xᵀ(Fe + I/τ²)x / xᵀ(Fb + I/τ²)x`, `x ≠ 0`, lies in `[μmin, μmax]`.

Pre-registration: "E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)". -/
theorem exists_extreme_genEigenvalues_reg [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    ∃ μmin μmax : ℝ,
      IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μmin ∧
      IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μmax ∧
      0 < μmin ∧ μmin ≤ μmax ∧
      ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
        μmin ≤ regForm τ (matForm Fe) x / regForm τ (matForm Fb) x ∧
          regForm τ (matForm Fe) x / regForm τ (matForm Fb) x ≤ μmax := by
  have hA := posDef_add_smul_one hτ hFe
  have hB := posDef_add_smul_one hτ hFb
  obtain ⟨μmin, μmax, hmin, hmax, hle, hbd⟩ :=
    exists_extreme_genEigenvalues hA.isHermitian.isSymm hB
  refine ⟨μmin, μmax, hmin, hmax, hmin.pos hA hB, hle, fun x hx => ?_⟩
  simpa only [matForm_add_smul_one] using hbd x hx

/-- **EB3 for the regularised pencil, pre-registered instance** `τ = τPre = ln 1.5`: for positive
semidefinite `Fe`, `Fb` on a nonempty index type there are generalised eigenvalues
`0 < μmin ≤ μmax` of `(Fe + (1/τPre²) • 1, Fb + (1/τPre²) • 1)` between which every regularised
Rayleigh quotient lies. Pre-registration: "E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)"; "Thresholds: σ_f = τ = ln 1.5". -/
theorem exists_extreme_genEigenvalues_reg_pre [Nonempty n] [DecidableEq n]
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    ∃ μmin μmax : ℝ,
      IsGenEigenvalue (Fe + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μmin ∧
      IsGenEigenvalue (Fe + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μmax ∧
      0 < μmin ∧ μmin ≤ μmax ∧
      ∀ x : EuclideanSpace ℝ n, x ≠ 0 →
        μmin ≤ regForm τPre (matForm Fe) x / regForm τPre (matForm Fb) x ∧
          regForm τPre (matForm Fe) x / regForm τPre (matForm Fb) x ≤ μmax :=
  exists_extreme_genEigenvalues_reg τPre_pos hFe hFb

/-- Non-vacuity of EB3 at the pre-registered `τ` on the concrete 2×2 example. -/
example :
    ∃ μmin μmax : ℝ,
      IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μmin ∧
      IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μmax ∧
      0 < μmin ∧ μmin ≤ μmax ∧
      ∀ x : EuclideanSpace ℝ (Fin 2), x ≠ 0 →
        μmin ≤ regForm τPre (matForm (exEmu τPre)) x / regForm τPre (matForm (exBox τPre)) x ∧
          regForm τPre (matForm (exEmu τPre)) x / regForm τPre (matForm (exBox τPre)) x
            ≤ μmax :=
  exists_extreme_genEigenvalues_reg_pre (exEmu_posSemidef τPre) (exBox_posSemidef τPre)

/-! ## `E_F` as a number -/

/-- The reported Fisher error as a real number: the supremum of `|½ ln μ|` over the generalised
eigenvalues `μ` of the pencil `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)`.

`isGreatest_fisherErr` shows that for positive semidefinite `Fe`, `Fb`, `τ > 0` and a nonempty
index type this supremum is attained, so it is the pre-registered
"E_F(θ) = max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)".
Outside these hypotheses (for instance for an empty index type, where there is no generalised
eigenvalue and Lean's `sSup ∅` is `0`) the value carries no meaning; every theorem about
`fisherErr` below assumes them. -/
def fisherErr [DecidableEq n] (τ : ℝ) (Fe Fb : Matrix n n ℝ) : ℝ :=
  sSup ((fun μ : ℝ => |1 / 2 * Real.log μ|) ''
    {μ | IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ})

/-- **EB4 (`E_F` is a maximum).** For positive semidefinite `Fe`, `Fb`, `τ > 0` and a nonempty
index type, `fisherErr τ Fe Fb` is the greatest element of the set of values `|½ ln μ|`, `μ` a
generalised eigenvalue of `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)`: the set is nonempty and the
maximum is attained at some generalised eigenvalue.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)". -/
theorem isGreatest_fisherErr [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    IsGreatest ((fun μ : ℝ => |1 / 2 * Real.log μ|) ''
      {μ | IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ}) (fisherErr τ Fe Fb) := by
  obtain ⟨E, hE, -⟩ := exists_isGreatest_abs_half_log (posDef_add_smul_one hτ hFe)
    (posDef_add_smul_one hτ hFb)
  rw [fisherErr, hE.csSup_eq]
  exact hE

/-- **EB5 (`E_F` is the maximum of `|½ ln R|`).** For positive semidefinite `Fe`, `Fb`, `τ > 0`
and a nonempty index type, `fisherErr τ Fe Fb` (the maximum of `|½ ln μ|` over the generalised
eigenvalues) is also the greatest element of the set of values
`|½ ln (xᵀ(Fe + I/τ²)x / xᵀ(Fb + I/τ²)x)|`, `x ≠ 0`. In particular it is the supremum of
`|½ ln R|` over all nonzero directions, and that supremum is attained.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)". -/
theorem isGreatest_fisherErr_rayleigh [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    IsGreatest ((fun x : EuclideanSpace ℝ n =>
      |1 / 2 * Real.log (regForm τ (matForm Fe) x / regForm τ (matForm Fb) x)|) '' {x | x ≠ 0})
      (fisherErr τ Fe Fb) := by
  obtain ⟨E, hE, hE'⟩ := exists_isGreatest_abs_half_log (posDef_add_smul_one hτ hFe)
    (posDef_add_smul_one hτ hFb)
  rw [fisherErr, hE.csSup_eq]
  simpa only [matForm_add_smul_one] using hE'

/-- **EB5, as a threshold statement.** For positive semidefinite `Fe`, `Fb`, `τ > 0` and a
nonempty index type: the predicate `FisherErrLe τ (matForm Fe) (matForm Fb) t` of
`EmuGates.Basic` holds if and only if the number `fisherErr τ Fe Fb`, the pre-registered
"max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)", is at most `t`.
(The index type must be nonempty: with no parameters `FisherErrLe` holds for every `t`, also for
negative `t`.) -/
theorem fisherErrLe_iff_fisherErr_le [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) (t : ℝ) :
    FisherErrLe τ (matForm Fe) (matForm Fb) t ↔ fisherErr τ Fe Fb ≤ t := by
  have h := isGreatest_fisherErr_rayleigh hτ hFe hFb
  constructor
  · intro hF
    obtain ⟨x, hx, hxE⟩ := h.1
    rw [← hxE]
    exact hF x hx
  · intro hE x hx
    exact (h.2 ⟨x, hx, rfl⟩).trans hE

/-- Why `fisherErrLe_iff_fisherErr_le` needs a nonempty index type: with no parameters there is no
nonzero direction, so `FisherErrLe` holds for every threshold `t`, negative ones included. -/
theorem fisherErrLe_of_isEmpty [IsEmpty n] (τ : ℝ) (qe qb : EuclideanSpace ℝ n → ℝ) (t : ℝ) :
    FisherErrLe τ qe qb t :=
  fun x hx => absurd (Subsingleton.elim x 0) hx

/-- **EB5, as an equation of suprema.** `fisherErr τ Fe Fb`, defined as the supremum of
`|½ ln μ|` over the generalised eigenvalues, equals the supremum of
`|½ ln (xᵀ(Fe + I/τ²)x / xᵀ(Fb + I/τ²)x)|` over nonzero `x` (positive semidefinite `Fe`, `Fb`,
`τ > 0`, nonempty index type; both suprema are attained, by EB4 and EB5, so neither is the value
Lean gives to the supremum of an empty or unbounded set). Pre-registration: "E_F(θ) =
max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)". -/
theorem fisherErr_eq_sSup_rayleigh [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    fisherErr τ Fe Fb = sSup ((fun x : EuclideanSpace ℝ n =>
      |1 / 2 * Real.log (regForm τ (matForm Fe) x / regForm τ (matForm Fb) x)|) ''
        {x | x ≠ 0}) :=
  (isGreatest_fisherErr_rayleigh hτ hFe hFb).csSup_eq.symm

/-- `fisherErr τ Fe Fb` is the least threshold `t` for which `FisherErrLe τ (matForm Fe)
(matForm Fb) t` holds (positive semidefinite `Fe`, `Fb`, `τ > 0`, nonempty index type). -/
theorem isLeast_fisherErrLe [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    IsLeast {t : ℝ | FisherErrLe τ (matForm Fe) (matForm Fb) t} (fisherErr τ Fe Fb) :=
  ⟨(fisherErrLe_iff_fisherErr_le hτ hFe hFb _).mpr le_rfl,
    fun _ ht => (fisherErrLe_iff_fisherErr_le hτ hFe hFb _).mp ht⟩

/-- `E_F ≥ 0` (positive semidefinite `Fe`, `Fb`, `τ > 0`, nonempty index type). -/
theorem fisherErr_nonneg [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    0 ≤ fisherErr τ Fe Fb := by
  obtain ⟨μ, -, hμ⟩ := (isGreatest_fisherErr hτ hFe hFb).1
  rw [← hμ]
  exact abs_nonneg _

/-- **`E_F` from the two extreme eigenvalues.** If `μmin` is the smallest and `μmax` the largest
generalised eigenvalue of `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` (they exist by
`exists_isLeast_isGreatest_genEigenvalue`), then `E_F = max (½ ln μmax, −½ ln μmin)`: the
maximum in "E_F(θ) = max |½ ln λ| over the generalised eigenvalues" is taken at one of the two
ends of the spectrum. -/
theorem fisherErr_eq_max [Nonempty n] [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) {μmin μmax : ℝ}
    (hmin : IsLeast {μ | IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ} μmin)
    (hmax : IsGreatest {μ | IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ} μmax) :
    fisherErr τ Fe Fb = max (1 / 2 * Real.log μmax) (-(1 / 2 * Real.log μmin)) := by
  have hmin0 : 0 < μmin := isGenEigenvalue_reg_pos hτ hFe hFb hmin.1
  have hlog : Real.log μmin ≤ Real.log μmax := Real.log_le_log hmin0 (hmin.2 hmax.1)
  refine IsGreatest.csSup_eq ⟨?_, ?_⟩
  · rcases le_total (-(1 / 2 * Real.log μmin)) (1 / 2 * Real.log μmax) with h | h
    · refine ⟨μmax, hmax.1, ?_⟩
      simp only
      rw [max_eq_left h, abs_of_nonneg (by linarith)]
    · refine ⟨μmin, hmin.1, ?_⟩
      simp only
      rw [max_eq_right h, abs_of_nonpos (by linarith)]
  · rintro _ ⟨μ, hμ, rfl⟩
    have hμ0 : 0 < μ := isGenEigenvalue_reg_pos hτ hFe hFb hμ
    have h1 : Real.log μmin ≤ Real.log μ := Real.log_le_log hmin0 (hmin.2 hμ)
    have h2 : Real.log μ ≤ Real.log μmax := Real.log_le_log hμ0 (hmax.2 hμ)
    simp only
    rw [abs_le]
    constructor
    · have h3 := le_max_right (1 / 2 * Real.log μmax) (-(1 / 2 * Real.log μmin))
      linarith
    · have h3 := le_max_left (1 / 2 * Real.log μmax) (-(1 / 2 * Real.log μmin))
      linarith

/-- **EB4, EB5 at the pre-registered `τ = τPre = ln 1.5`.** For positive semidefinite `Fe`, `Fb`
on a nonempty index type, `fisherErr τPre Fe Fb` is attained at a generalised eigenvalue of
`(Fe + (1/τPre²) • 1, Fb + (1/τPre²) • 1)`, is the maximum of `|½ ln R(x)|` over nonzero `x`,
and `FisherErrLe τPre (matForm Fe) (matForm Fb) t ↔ fisherErr τPre Fe Fb ≤ t` for every `t`.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)"; "Thresholds: σ_f = τ = ln 1.5". -/
theorem fisherErr_pre [Nonempty n] [DecidableEq n] {Fe Fb : Matrix n n ℝ}
    (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) :
    IsGreatest ((fun μ : ℝ => |1 / 2 * Real.log μ|) ''
        {μ | IsGenEigenvalue (Fe + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
          (Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μ}) (fisherErr τPre Fe Fb) ∧
      IsGreatest ((fun x : EuclideanSpace ℝ n =>
        |1 / 2 * Real.log (regForm τPre (matForm Fe) x / regForm τPre (matForm Fb) x)|) ''
          {x | x ≠ 0}) (fisherErr τPre Fe Fb) ∧
      ∀ t : ℝ, FisherErrLe τPre (matForm Fe) (matForm Fb) t ↔ fisherErr τPre Fe Fb ≤ t :=
  ⟨isGreatest_fisherErr τPre_pos hFe hFb, isGreatest_fisherErr_rayleigh τPre_pos hFe hFb,
    fisherErrLe_iff_fisherErr_le τPre_pos hFe hFb⟩

/-! ## Finitely many generalised eigenvalues -/

/-- **EB6 (finitely many).** For positive semidefinite `Fb` and `τ > 0` (and any `Fe`) the pencil
`(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` has finitely many generalised eigenvalues, and at most
`card n` of them: at most one per parameter. So the pre-registered "max |½ ln λ| over the
generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)" is a maximum over a finite set. (The
finiteness is part of the statement, so `Set.ncard` is the number of elements.) -/
theorem finite_genEigenvalues_reg [DecidableEq n] {τ : ℝ} (hτ : 0 < τ) (Fe : Matrix n n ℝ)
    {Fb : Matrix n n ℝ} (hFb : Fb.PosSemidef) :
    {μ : ℝ | IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ}.Finite ∧
    {μ : ℝ | IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ}.ncard ≤ Fintype.card n :=
  have hB := (Matrix.isUnit_iff_isUnit_det _).mp (posDef_add_smul_one hτ hFb).isUnit
  ⟨finite_setOf_isGenEigenvalue _ hB, ncard_setOf_isGenEigenvalue_le _ hB⟩

/-! ## Diagonal Fisher matrices: the eigenvalues can be read off -/

/-- The generalised eigenvalues of a pencil of diagonal matrices `(diag a, diag b)`, `b`
without zero entries, are exactly the ratios `a i / b i`. -/
theorem isGenEigenvalue_diagonal_iff [DecidableEq n] {a b : n → ℝ} (hb : ∀ i, b i ≠ 0) (μ : ℝ) :
    IsGenEigenvalue (diagonal a) (diagonal b) μ ↔ ∃ i, μ = a i / b i := by
  constructor
  · rintro ⟨v, hv, h⟩
    obtain ⟨i, hi⟩ := Function.ne_iff.mp hv
    refine ⟨i, ?_⟩
    have h1 := congrFun h i
    simp only [Matrix.mulVec_diagonal, Pi.smul_apply, smul_eq_mul] at h1
    rw [eq_div_iff (hb i)]
    have hvi : v i ≠ 0 := by simpa using hi
    apply mul_right_cancel₀ hvi
    linarith
  · rintro ⟨i, rfl⟩
    refine ⟨Pi.single i 1, by simp, ?_⟩
    rw [Matrix.diagonal_mulVec_single, Matrix.diagonal_mulVec_single, ← Pi.single_smul]
    congr 1
    simp only [mul_one, smul_eq_mul]
    field_simp [hb i]

omit [Fintype n] in
theorem diagonal_add_smul_one [DecidableEq n] (a : n → ℝ) (c : ℝ) :
    diagonal a + c • (1 : Matrix n n ℝ) = diagonal fun i => a i + c := by
  rw [Matrix.smul_one_eq_diagonal, Matrix.diagonal_add]

/-- **EB7 (diagonal read-off).** For diagonal Fisher matrices `Fe = diag a`, `Fb = diag b` with
nonnegative entries and `τ > 0`, the generalised eigenvalues of the regularised pencil are the
ratios `(a i + 1/τ²) / (b i + 1/τ²)`, so `FisherErrLe τ (matForm Fe) (matForm Fb) t` holds iff
`|½ ln ((a i + 1/τ²) / (b i + 1/τ²))| ≤ t` for every coordinate `i`. This is the headline EB1
applied where "the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)" are explicit. -/
theorem fisherErrLe_diagonal_iff [DecidableEq n] {τ : ℝ} (hτ : 0 < τ) {a b : n → ℝ}
    (ha : ∀ i, 0 ≤ a i) (hb : ∀ i, 0 ≤ b i) (t : ℝ) :
    FisherErrLe τ (matForm (diagonal a)) (matForm (diagonal b)) t ↔
      ∀ i, |1 / 2 * Real.log ((a i + 1 / τ ^ 2) / (b i + 1 / τ ^ 2))| ≤ t := by
  have hc : 0 < 1 / τ ^ 2 := by positivity
  rw [fisherErrLe_iff_forall_isGenEigenvalue hτ (PosSemidef.diagonal ha) (PosSemidef.diagonal hb),
    diagonal_add_smul_one, diagonal_add_smul_one]
  have hne : ∀ i, b i + 1 / τ ^ 2 ≠ 0 := fun i => (add_pos_of_nonneg_of_pos (hb i) hc).ne'
  constructor
  · intro h i
    exact h _ ((isGenEigenvalue_diagonal_iff hne _).mpr ⟨i, rfl⟩)
  · intro h μ hμ
    obtain ⟨i, rfl⟩ := (isGenEigenvalue_diagonal_iff hne μ).mp hμ
    exact h i

/-- The two ratios of the 2×2 example. -/
theorem ex_ratios {τ : ℝ} (hτ : 0 < τ) :
    (3 / τ ^ 2 + 1 / τ ^ 2) / (1 / τ ^ 2 + 1 / τ ^ 2) = 2 ∧
      (0 + 1 / τ ^ 2) / (0 + 1 / τ ^ 2) = 1 := by
  have hτ2 : τ ^ 2 ≠ 0 := by positivity
  constructor
  · field_simp
    norm_num
  · field_simp

/-- **EB7, concrete 2×2 pencil.** For every `τ > 0`, "the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)" for the example `F_emu = diag(3/τ², 0)`, `F_box = diag(1/τ², 0)`
are exactly `2` and `1`. -/
theorem isGenEigenvalue_ex_iff {τ : ℝ} (hτ : 0 < τ) (μ : ℝ) :
    IsGenEigenvalue (exEmu τ + (1 / τ ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
      (exBox τ + (1 / τ ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ ↔ μ = 2 ∨ μ = 1 := by
  have hc : 0 < 1 / τ ^ 2 := by positivity
  have hne : ∀ i : Fin 2, (![1 / τ ^ 2, 0] : Fin 2 → ℝ) i + 1 / τ ^ 2 ≠ 0 :=
    fun i => (add_pos_of_nonneg_of_pos (exBox_nonneg τ i) hc).ne'
  rw [exEmu, exBox, diagonal_add_smul_one, diagonal_add_smul_one,
    isGenEigenvalue_diagonal_iff hne, Fin.exists_fin_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, (ex_ratios hτ).1, (ex_ratios hτ).2]

/-- **EB7, concrete 2×2 example of the bridge.** For every `τ > 0` and the example
`F_emu = diag(3/τ², 0)`, `F_box = diag(1/τ², 0)`: `FisherErrLe τ … t` holds iff `½ ln 2 ≤ t`.
The generalised eigenvalues are `2` and `1`, and the pre-registered "max |½ ln λ| over the
generalised eigenvalues" is `max (|½ ln 2|, |½ ln 1|) = ½ ln 2`. -/
theorem fisherErrLe_ex_iff {τ : ℝ} (hτ : 0 < τ) (t : ℝ) :
    FisherErrLe τ (matForm (exEmu τ)) (matForm (exBox τ)) t ↔ 1 / 2 * Real.log 2 ≤ t := by
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  rw [exEmu, exBox, fisherErrLe_diagonal_iff hτ (exEmu_nonneg τ) (exBox_nonneg τ),
    Fin.forall_fin_two]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, (ex_ratios hτ).1, (ex_ratios hτ).2,
    Real.log_one, mul_zero, abs_zero]
  rw [abs_of_pos (by positivity)]
  exact ⟨fun h => h.1, fun h => ⟨h, le_trans (by positivity) h⟩⟩

/-- **EB7, the value of `E_F` in the 2×2 example:** the pre-registered "E_F(θ) = max |½ ln λ|
over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)" equals `½ ln 2` for the example
`F_emu = diag(3/τ², 0)`, `F_box = diag(1/τ², 0)`, for every `τ > 0`. -/
theorem fisherErr_ex {τ : ℝ} (hτ : 0 < τ) :
    fisherErr τ (exEmu τ) (exBox τ) = 1 / 2 * Real.log 2 := by
  have h : ∀ t : ℝ, fisherErr τ (exEmu τ) (exBox τ) ≤ t ↔ 1 / 2 * Real.log 2 ≤ t := fun t =>
    (fisherErrLe_iff_fisherErr_le hτ (exEmu_posSemidef τ) (exBox_posSemidef τ) t).symm.trans
      (fisherErrLe_ex_iff hτ t)
  exact le_antisymm ((h _).mpr le_rfl) ((h _).mp le_rfl)

/-- EB7, the ratio form in the 2×2 example: for every `τ > 0`, `RatioLe τ κ` holds for the example
`F_emu = diag(3/τ², 0)`, `F_box = diag(1/τ², 0)` iff `2 ≤ κ` (the generalised eigenvalues `2` and
`1` must lie in `[1/κ, κ]`). This agrees with `fisherErrLe_ex_iff` through `κ = exp (2t)`. -/
theorem ratioLe_ex_iff {τ : ℝ} (hτ : 0 < τ) (κ : ℝ) :
    RatioLe τ κ (matForm (exEmu τ)) (matForm (exBox τ)) ↔ 2 ≤ κ := by
  rw [ratioLe_iff_forall_isGenEigenvalue hτ κ (exEmu_posSemidef τ) (exBox_posSemidef τ)]
  simp only [isGenEigenvalue_ex_iff hτ]
  constructor
  · intro h
    exact (h 2 (Or.inl rfl)).2
  · intro h μ hμ
    have hκ : 0 < κ := by linarith
    rcases hμ with rfl | rfl
    · exact ⟨by rw [div_le_iff₀ hκ]; linarith, h⟩
    · exact ⟨by rw [div_le_iff₀ hκ]; linarith, by linarith⟩

/-- The example at the pre-registered `τ = τPre`: the reported Fisher error is `½ ln 2`, the
generalised eigenvalues are `2` and `1`, and the largest one is where the maximum is taken. -/
example : fisherErr τPre (exEmu τPre) (exBox τPre) = 1 / 2 * Real.log 2 ∧
    (∀ μ : ℝ, IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
      (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ ↔ μ = 2 ∨ μ = 1) ∧
    ∀ t : ℝ, FisherErrLe τPre (matForm (exEmu τPre)) (matForm (exBox τPre)) t ↔
      1 / 2 * Real.log 2 ≤ t :=
  ⟨fisherErr_ex τPre_pos, isGenEigenvalue_ex_iff τPre_pos, fisherErrLe_ex_iff τPre_pos⟩

/-- Both outcomes occur on the example at the pre-registered `τ`: the bound `E_F ≤ t` holds at
`t = ½ ln 2` and fails at `t = ¼ ln 2`; the ratio bound holds at `κ = 2` and fails at
`κ = 3/2`. So neither side of the bridge is always true or always false. -/
example :
    FisherErrLe τPre (matForm (exEmu τPre)) (matForm (exBox τPre)) (1 / 2 * Real.log 2) ∧
    ¬ FisherErrLe τPre (matForm (exEmu τPre)) (matForm (exBox τPre)) (1 / 4 * Real.log 2) ∧
    RatioLe τPre 2 (matForm (exEmu τPre)) (matForm (exBox τPre)) ∧
    ¬ RatioLe τPre (3 / 2) (matForm (exEmu τPre)) (matForm (exBox τPre)) := by
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact (fisherErrLe_ex_iff τPre_pos _).mpr le_rfl
  · rw [fisherErrLe_ex_iff τPre_pos, not_le]
    linarith
  · exact (ratioLe_ex_iff τPre_pos 2).mpr le_rfl
  · rw [ratioLe_ex_iff τPre_pos, not_le]
    norm_num

/-- Non-vacuity of `fisherErr_eq_max` on the example: `μmin = 1`, `μmax = 2`, and the formula
gives `max (½ ln 2, −½ ln 1)`. -/
example : fisherErr τPre (exEmu τPre) (exBox τPre) =
    max (1 / 2 * Real.log 2) (-(1 / 2 * Real.log 1)) := by
  refine fisherErr_eq_max τPre_pos (exEmu_posSemidef τPre) (exBox_posSemidef τPre) ⟨?_, ?_⟩
    ⟨?_, ?_⟩
  · exact (isGenEigenvalue_ex_iff τPre_pos 1).mpr (Or.inr rfl)
  · intro μ hμ
    rcases (isGenEigenvalue_ex_iff τPre_pos μ).mp hμ with rfl | rfl <;> norm_num
  · exact (isGenEigenvalue_ex_iff τPre_pos 2).mpr (Or.inl rfl)
  · intro μ hμ
    rcases (isGenEigenvalue_ex_iff τPre_pos μ).mp hμ with rfl | rfl <;> norm_num

/-- Non-vacuity of EB4 and EB5 on the example at the pre-registered `τ`. -/
example :
    IsGreatest ((fun μ : ℝ => |1 / 2 * Real.log μ|) ''
        {μ | IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ})
        (fisherErr τPre (exEmu τPre) (exBox τPre)) ∧
      IsGreatest ((fun x : EuclideanSpace ℝ (Fin 2) =>
        |1 / 2 * Real.log (regForm τPre (matForm (exEmu τPre)) x /
          regForm τPre (matForm (exBox τPre)) x)|) '' {x | x ≠ 0})
        (fisherErr τPre (exEmu τPre) (exBox τPre)) ∧
      ∀ t : ℝ, FisherErrLe τPre (matForm (exEmu τPre)) (matForm (exBox τPre)) t ↔
        fisherErr τPre (exEmu τPre) (exBox τPre) ≤ t :=
  fisherErr_pre (exEmu_posSemidef τPre) (exBox_posSemidef τPre)

/-- **EB6, pre-registered instance** `τ = τPre = ln 1.5`: the pencil
`(Fe + (1/τPre²) • 1, Fb + (1/τPre²) • 1)`, `Fb` positive semidefinite, has finitely many
generalised eigenvalues, at most `card n`. Pre-registration: "max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)"; "Thresholds: σ_f = τ = ln 1.5". -/
theorem finite_genEigenvalues_reg_pre [DecidableEq n] (Fe : Matrix n n ℝ) {Fb : Matrix n n ℝ}
    (hFb : Fb.PosSemidef) :
    {μ : ℝ | IsGenEigenvalue (Fe + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μ}.Finite ∧
    {μ : ℝ | IsGenEigenvalue (Fe + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
      (Fb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μ}.ncard ≤ Fintype.card n :=
  finite_genEigenvalues_reg τPre_pos Fe hFb

/-- Non-vacuity of EB6 on the example: finitely many, at most two, generalised eigenvalues. -/
example :
    {μ : ℝ | IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
      (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ}.Finite ∧
    {μ : ℝ | IsGenEigenvalue (exEmu τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
      (exBox τPre + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ}.ncard ≤ 2 := by
  simpa using finite_genEigenvalues_reg_pre (exEmu τPre) (exBox_posSemidef τPre)

/-! ## Fisher matrices `F = JᵀJ` of Jacobians -/

omit [Fintype n] in
/-- A Fisher matrix `JᵀJ` is positive semidefinite. -/
theorem posSemidef_transpose_mul_self {m : Type*} [Fintype m] (J : Matrix m n ℝ) :
    (Jᵀ * J).PosSemidef := by
  have h := Matrix.posSemidef_conjTranspose_mul_self J
  rwa [Matrix.conjTranspose_eq_transpose_of_trivial] at h

/-- If a continuous linear map `J` between Euclidean spaces acts on coordinates as the matrix
`M` (`J x = M x`), then its Fisher form `x ↦ ‖J x‖²` is the quadratic form of `MᵀM`. -/
theorem fisherForm_eq_matForm_of_matrix {m : Type*} [Fintype m]
    {J : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m} {M : Matrix m n ℝ}
    (h : ∀ x, (J x).ofLp = M *ᵥ x.ofLp) : fisherForm J = matForm (Mᵀ * M) := by
  funext x
  rw [fisherForm_apply, matForm_apply, ← ofLp_dotProduct_self, h, ← Matrix.mulVec_mulVec,
    Matrix.dotProduct_mulVec x.ofLp Mᵀ, Matrix.vecMul_transpose]

/-- **EB8 (the bridge for Jacobians).** Let `Je`, `Jb` be the emulator and box Jacobians, as
continuous linear maps between Euclidean spaces, with matrices `Me`, `Mb` (`J x = M x` on
coordinates), and let `τ > 0`. Then `FisherErrLe τ (fisherForm Je) (fisherForm Jb) t` (the form
in which `E_F ≤ t` is used with Jacobians elsewhere in this project) holds if and only if every
generalised eigenvalue `μ` of the pencil `(MeᵀMe + (1/τ²) • 1, MbᵀMb + (1/τ²) • 1)` satisfies
`|½ ln μ| ≤ t`. No positivity hypothesis is left: Fisher matrices `JᵀJ` are positive
semidefinite.

Pre-registration: "the Fisher matrix is F = JᵀJ" and "Fisher error (reported): E_F(θ) =
max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)". -/
theorem fisherErrLe_fisherForm_iff_forall_isGenEigenvalue {m : Type*} [Fintype m] [DecidableEq n]
    {τ : ℝ} (hτ : 0 < τ) {Je Jb : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m}
    {Me Mb : Matrix m n ℝ} (hMe : ∀ x, (Je x).ofLp = Me *ᵥ x.ofLp)
    (hMb : ∀ x, (Jb x).ofLp = Mb *ᵥ x.ofLp) (t : ℝ) :
    FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (Meᵀ * Me + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (Mbᵀ * Mb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ → |1 / 2 * Real.log μ| ≤ t := by
  rw [fisherForm_eq_matForm_of_matrix hMe, fisherForm_eq_matForm_of_matrix hMb]
  exact fisherErrLe_iff_forall_isGenEigenvalue hτ (posSemidef_transpose_mul_self Me)
    (posSemidef_transpose_mul_self Mb) t

/-- **EB8, pre-registered instance** `τ = τPre = ln 1.5`: for Jacobians `Je`, `Jb` with matrices
`Me`, `Mb`, `FisherErrLe τPre (fisherForm Je) (fisherForm Jb) t` holds iff every generalised
eigenvalue `μ` of `(MeᵀMe + (1/τPre²) • 1, MbᵀMb + (1/τPre²) • 1)` satisfies `|½ ln μ| ≤ t`.
Pre-registration: "the Fisher matrix is F = JᵀJ"; "Fisher error (reported): E_F(θ) =
max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)";
"Thresholds: σ_f = τ = ln 1.5". -/
theorem fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_pre {m : Type*} [Fintype m]
    [DecidableEq n] {Je Jb : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m}
    {Me Mb : Matrix m n ℝ} (hMe : ∀ x, (Je x).ofLp = Me *ᵥ x.ofLp)
    (hMb : ∀ x, (Jb x).ofLp = Mb *ᵥ x.ofLp) (t : ℝ) :
    FisherErrLe τPre (fisherForm Je) (fisherForm Jb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (Meᵀ * Me + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
          (Mbᵀ * Mb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μ → |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_fisherForm_iff_forall_isGenEigenvalue τPre_pos hMe hMb t

/-- Non-vacuity of EB8: for arbitrary real `m × n` Jacobian matrices `Me`, `Mb` the linear maps
`x ↦ Me x`, `x ↦ Mb x` (Mathlib's `Matrix.toEuclideanLin`, made continuous) satisfy the
hypotheses, here at the pre-registered `τ` with 3 residuals and 2 parameters. -/
example (Me Mb : Matrix (Fin 3) (Fin 2) ℝ) (t : ℝ) :
    FisherErrLe τPre (fisherForm (LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin Me)))
        (fisherForm (LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin Mb))) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (Meᵀ * Me + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
          (Mbᵀ * Mb + (1 / τPre ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
        |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_pre (fun _ => rfl) (fun _ => rfl) t

/-! ## Nothing is lost by taking real eigenvalues and real eigenvectors -/

/-- For a symmetric matrix, `uᵀ A w = wᵀ A u`. -/
theorem dotProduct_mulVec_comm_of_isSymm {A : Matrix n n ℝ} (hA : A.IsSymm) (u w : n → ℝ) :
    u ⬝ᵥ A *ᵥ w = w ⬝ᵥ A *ᵥ u := by
  rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hA.eq, dotProduct_comm]

/-- The complex eigen-equation `A (a + i b) = (α + i β) B (a + i b)`, written in real and
imaginary parts, for a real symmetric `A` and a positive definite `B`: then `β = 0`, and `α` is
a generalised eigenvalue in the real sense. -/
theorem isGenEigenvalue_of_pair {A B : Matrix n n ℝ} (hA : A.IsSymm) (hB : B.PosDef) {α β : ℝ}
    {a b : n → ℝ} (hab : a ≠ 0 ∨ b ≠ 0)
    (h1 : A *ᵥ a = α • (B *ᵥ a) - β • (B *ᵥ b))
    (h2 : A *ᵥ b = β • (B *ᵥ a) + α • (B *ᵥ b)) :
    β = 0 ∧ IsGenEigenvalue A B α := by
  have sA := dotProduct_mulVec_comm_of_isSymm hA b a
  have sB := dotProduct_mulVec_comm_of_isSymm hB.isHermitian.isSymm b a
  have e1 : b ⬝ᵥ A *ᵥ a = α * (b ⬝ᵥ B *ᵥ a) - β * (b ⬝ᵥ B *ᵥ b) := by
    rw [h1, dotProduct_sub, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
  have e2 : a ⬝ᵥ A *ᵥ b = β * (a ⬝ᵥ B *ᵥ a) + α * (a ⬝ᵥ B *ᵥ b) := by
    rw [h2, dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
  have hpa : 0 ≤ a ⬝ᵥ B *ᵥ a := by
    have h := hB.posSemidef.dotProduct_mulVec_nonneg a
    rwa [star_trivial] at h
  have hpb : 0 ≤ b ⬝ᵥ B *ᵥ b := by
    have h := hB.posSemidef.dotProduct_mulVec_nonneg b
    rwa [star_trivial] at h
  have hpos : 0 < a ⬝ᵥ B *ᵥ a + b ⬝ᵥ B *ᵥ b := by
    rcases hab with h | h
    · have h' := hB.dotProduct_mulVec_pos h
      rw [star_trivial] at h'
      linarith
    · have h' := hB.dotProduct_mulVec_pos h
      rw [star_trivial] at h'
      linarith
  have hβ : β = 0 := by
    have h0 : β * (a ⬝ᵥ B *ᵥ a + b ⬝ᵥ B *ᵥ b) = 0 := by
      linear_combination (-1 : ℝ) * e2 + e1 - sA + α * sB
    exact (mul_eq_zero.mp h0).resolve_right hpos.ne'
  refine ⟨hβ, ?_⟩
  subst hβ
  simp only [zero_smul, sub_zero, zero_add] at h1 h2
  rcases hab with h | h
  · exact ⟨a, h, h1⟩
  · exact ⟨b, h, h2⟩

/-- **EB9 (no complex eigenvalue is lost).** Let `A` be real symmetric and `B` real positive
definite, and let a complex number `z` and a nonzero complex vector `w` satisfy the
eigen-equation `A w = z B w` (with `A`, `B` read as complex matrices). Then `z` is real, and its
real part is a generalised eigenvalue of `(A, B)` in the sense of `IsGenEigenvalue` (real
eigenvalue, real eigenvector). So "the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)" of the pre-registration are exactly the real numbers `μ`
quantified over in EB1; restricting to real `μ` and real `v` loses nothing. -/
theorem isGenEigenvalue_of_complex {A B : Matrix n n ℝ} (hA : A.IsSymm) (hB : B.PosDef) {z : ℂ}
    {w : n → ℂ} (hw : w ≠ 0)
    (h : A.map Complex.ofReal *ᵥ w = z • (B.map Complex.ofReal *ᵥ w)) :
    z.im = 0 ∧ IsGenEigenvalue A B z.re := by
  refine isGenEigenvalue_of_pair hA hB (a := fun i => (w i).re) (b := fun i => (w i).im) ?_ ?_ ?_
  · by_contra hcon
    rw [not_or, not_not, not_not] at hcon
    apply hw
    funext i
    exact Complex.ext (congrFun hcon.1 i) (congrFun hcon.2 i)
  · funext i
    have h1 := congrArg Complex.re (congrFun h i)
    simp only [Matrix.mulVec, dotProduct, Matrix.map_apply, Pi.smul_apply, smul_eq_mul,
      Complex.mul_im, Complex.mul_re, Complex.im_sum, Complex.re_sum, Complex.ofReal_re,
      Complex.ofReal_im, zero_mul, add_zero, sub_zero] at h1
    simp only [Matrix.mulVec, dotProduct, Pi.sub_apply, Pi.smul_apply, smul_eq_mul]
    linarith
  · funext i
    have h1 := congrArg Complex.im (congrFun h i)
    simp only [Matrix.mulVec, dotProduct, Matrix.map_apply, Pi.smul_apply, smul_eq_mul,
      Complex.mul_im, Complex.mul_re, Complex.im_sum, Complex.re_sum, Complex.ofReal_re,
      Complex.ofReal_im, zero_mul, add_zero, sub_zero] at h1
    simp only [Matrix.mulVec, dotProduct, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    linarith

/-- EB9 for the regularised pencil of the reported statistic: a complex eigenvalue `z` of
`(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` (positive semidefinite `Fe`, `Fb`, `τ > 0`) is real,
positive, and is one of the generalised eigenvalues over which EB1 quantifies. -/
theorem isGenEigenvalue_reg_of_complex [DecidableEq n] {τ : ℝ} (hτ : 0 < τ)
    {Fe Fb : Matrix n n ℝ} (hFe : Fe.PosSemidef) (hFb : Fb.PosSemidef) {z : ℂ} {w : n → ℂ}
    (hw : w ≠ 0)
    (h : (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ)).map Complex.ofReal *ᵥ w =
      z • ((Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)).map Complex.ofReal *ᵥ w)) :
    z.im = 0 ∧ 0 < z.re ∧
      IsGenEigenvalue (Fe + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
        (Fb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) z.re := by
  obtain ⟨h1, h2⟩ := isGenEigenvalue_of_complex
    (posDef_add_smul_one hτ hFe).isHermitian.isSymm (posDef_add_smul_one hτ hFb) hw h
  exact ⟨h1, isGenEigenvalue_reg_pos hτ hFe hFb h2, h2⟩

/-- Non-vacuity of EB9: the complex vector `(i, 0)` is an eigenvector of the pencil
`(diag(4, 1), diag(2, 1))` for the eigenvalue `2`; the theorem returns the real generalised
eigenvalue `2`. -/
example : IsGenEigenvalue (diagonal ![(4 : ℝ), 1]) (diagonal ![(2 : ℝ), 1]) 2 := by
  have h := isGenEigenvalue_of_complex (A := diagonal ![(4 : ℝ), 1])
    (B := diagonal ![(2 : ℝ), 1]) (z := 2) (w := ![Complex.I, 0]) (isSymm_diagonal _)
    (PosDef.diagonal (by intro i; fin_cases i <;> norm_num))
    (by intro h0; simpa using congrFun h0 0)
    (by
      ext i
      fin_cases i <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, diagonal_apply]
      ring)
  simpa using h.2

/-! ## Coordinate-free form: Jacobians on any finite-dimensional parameter space

`EmuGates.Basic` and the other files of this project state "`E_F ≤ t`" for Jacobians as
`FisherErrLe τ (fisherForm Je) (fisherForm Jb) t`, where `Je`, `Jb` are continuous linear maps on
a real inner product space `V` (the parameter space, or a subspace of it such as the free
subspace). This section turns that predicate into the eigenvalue statement, in any orthonormal
basis of `V`, with no hypothesis beyond `0 < τ`. -/

section Gram

variable {V W : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [NormedAddCommGroup W] [InnerProductSpace ℝ W]

/-- The Fisher matrix `F = JᵀJ` of a Jacobian `J : V →L[ℝ] W` in an orthonormal basis `b` of the
parameter space `V`: `F i j = ⟪J (b i), J (b j)⟫`, the inner product of the `i`-th and the `j`-th
column of `J`. (`fisherMatrix_basisFun`: for `V = EuclideanSpace ℝ n` with its standard basis and
`J` given by a matrix `M`, this is the matrix `MᵀM`.) -/
def fisherMatrix (b : OrthonormalBasis n ℝ V) (J : V →L[ℝ] W) : Matrix n n ℝ :=
  Matrix.of fun i j => inner ℝ (J (b i)) (J (b j))

theorem fisherMatrix_apply (b : OrthonormalBasis n ℝ V) (J : V →L[ℝ] W) (i j : n) :
    fisherMatrix b J i j = inner ℝ (J (b i)) (J (b j)) :=
  rfl

/-- In the coordinates `b.repr x` of an orthonormal basis `b`, the Fisher form `x ↦ ‖J x‖²` of
`EmuGates.Basic` is the quadratic form of the Fisher matrix: `‖J x‖² = cᵀ F c` for the coordinate
vector `c = b.repr x`. -/
theorem fisherForm_eq_matForm_fisherMatrix (b : OrthonormalBasis n ℝ V) (J : V →L[ℝ] W)
    (x : V) : fisherForm J x = matForm (fisherMatrix b J) (b.repr x) := by
  have hJ : J x = ∑ i, (b.repr x).ofLp i • J (b i) := by
    conv_lhs => rw [← b.sum_repr x]
    simp [map_sum]
  rw [fisherForm_apply, ← real_inner_self_eq_norm_sq, hJ, sum_inner]
  simp only [inner_sum, real_inner_smul_left, real_inner_smul_right, matForm_apply, dotProduct,
    Matrix.mulVec, fisherMatrix_apply, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

/-- A Fisher matrix `F = JᵀJ` is positive semidefinite (symmetric, with the nonnegative quadratic
form `c ↦ ‖J x‖²`). -/
theorem fisherMatrix_posSemidef (b : OrthonormalBasis n ℝ V) (J : V →L[ℝ] W) :
    (fisherMatrix b J).PosSemidef := by
  rw [posSemidef_iff_isSymm_and_matForm_nonneg]
  refine ⟨Matrix.IsSymm.ext fun i j => real_inner_comm _ _, fun y => ?_⟩
  have h := fisherForm_eq_matForm_fisherMatrix b J (b.repr.symm y)
  rw [LinearIsometryEquiv.apply_symm_apply] at h
  rw [← h, fisherForm_apply]
  positivity

/-- In the standard basis of `EuclideanSpace ℝ n`, the Fisher matrix of a Jacobian `J` that acts
on coordinates as the matrix `M` is `MᵀM`: the pre-registered "the Fisher matrix is F = JᵀJ". -/
theorem fisherMatrix_basisFun {m : Type*} [Fintype m] [DecidableEq n]
    {J : EuclideanSpace ℝ n →L[ℝ] EuclideanSpace ℝ m} {M : Matrix m n ℝ}
    (h : ∀ x, (J x).ofLp = M *ᵥ x.ofLp) :
    fisherMatrix (EuclideanSpace.basisFun n ℝ) J = Mᵀ * M := by
  ext i j
  rw [fisherMatrix_apply, EuclideanSpace.basisFun_apply, EuclideanSpace.basisFun_apply,
    EuclideanSpace.inner_eq_star_dotProduct, h, h]
  simp [Matrix.mul_apply, dotProduct, mul_comm]

/-- `FisherErrLe` for the Fisher forms of two Jacobians on `V` is `FisherErrLe` for the quadratic
forms of their Fisher matrices in any orthonormal basis `b` of `V`. (A change of variables
`x ↦ b.repr x`, which preserves norms; no hypothesis on `τ` is needed.) -/
theorem fisherErrLe_fisherForm_iff_matForm (b : OrthonormalBasis n ℝ V) (τ : ℝ)
    (Je Jb : V →L[ℝ] W) (t : ℝ) :
    FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ↔
      FisherErrLe τ (matForm (fisherMatrix b Je)) (matForm (fisherMatrix b Jb)) t := by
  have key : ∀ x : V, regForm τ (fisherForm Je) x / regForm τ (fisherForm Jb) x =
      regForm τ (matForm (fisherMatrix b Je)) (b.repr x) /
        regForm τ (matForm (fisherMatrix b Jb)) (b.repr x) := by
    intro x
    simp only [regForm, fisherForm_eq_matForm_fisherMatrix b, LinearIsometryEquiv.norm_map]
  constructor
  · intro h y hy
    have hx : b.repr.symm y ≠ 0 := by simpa using hy
    have h1 := h (b.repr.symm y) hx
    rwa [key, LinearIsometryEquiv.apply_symm_apply] at h1
  · intro h x hx
    have hy : b.repr x ≠ 0 := by simpa using hx
    have h1 := h (b.repr x) hy
    rwa [← key] at h1

/-- **EB10 (the bridge, coordinate-free).** Let `V` be a real inner product space with an
orthonormal basis `b` (so `V` is finite-dimensional), `W` a real inner product space,
`Je`, `Jb : V →L[ℝ] W` the emulator and box Jacobians, and `τ > 0`. Let `Fe`, `Fb` be their
Fisher matrices in the basis `b` (`F i j = ⟪J (b i), J (b j)⟫`, that is `F = JᵀJ`). Then
`FisherErrLe τ (fisherForm Je) (fisherForm Jb) t` holds if and only if every generalised
eigenvalue `μ` of the pencil `(Fe + (1/τ²) • 1, Fb + (1/τ²) • 1)` satisfies `|½ ln μ| ≤ t`.

No positivity hypothesis is left (Fisher matrices are positive semidefinite) and no coordinates
are fixed: `V` may be `ℝ`, a Euclidean space, or a subspace of the parameter space such as the
free subspace, and `b` is any orthonormal basis of it.

Pre-registration: "J = Dr; the Fisher matrix is F = JᵀJ" and "Fisher error (reported): E_F(θ) =
max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)". -/
theorem fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_basis [DecidableEq n] {τ : ℝ}
    (hτ : 0 < τ) (b : OrthonormalBasis n ℝ V) (Je Jb : V →L[ℝ] W) (t : ℝ) :
    FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (fisherMatrix b Je + (1 / τ ^ 2) • (1 : Matrix n n ℝ))
          (fisherMatrix b Jb + (1 / τ ^ 2) • (1 : Matrix n n ℝ)) μ →
        |1 / 2 * Real.log μ| ≤ t := by
  rw [fisherErrLe_fisherForm_iff_matForm b]
  exact fisherErrLe_iff_forall_isGenEigenvalue hτ (fisherMatrix_posSemidef b Je)
    (fisherMatrix_posSemidef b Jb) t

/-- **EB10, pre-registered instance** `τ = τPre = ln 1.5`: for Jacobians `Je`, `Jb : V →L[ℝ] W`
and an orthonormal basis `b` of `V`, `FisherErrLe τPre (fisherForm Je) (fisherForm Jb) t` holds
iff every generalised eigenvalue `μ` of the pencil of regularised Fisher matrices in the basis
`b` satisfies `|½ ln μ| ≤ t`. Pre-registration: "the Fisher matrix is F = JᵀJ"; "Fisher error
(reported): E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)"; "Thresholds: σ_f = τ = ln 1.5". -/
theorem fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_basis_pre [DecidableEq n]
    (b : OrthonormalBasis n ℝ V) (Je Jb : V →L[ℝ] W) (t : ℝ) :
    FisherErrLe τPre (fisherForm Je) (fisherForm Jb) t ↔
      ∀ μ : ℝ, IsGenEigenvalue (fisherMatrix b Je + (1 / τPre ^ 2) • (1 : Matrix n n ℝ))
          (fisherMatrix b Jb + (1 / τPre ^ 2) • (1 : Matrix n n ℝ)) μ →
        |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_basis τPre_pos b Je Jb t

/-- **EB10, as a statement about the number `E_F`.** With `V`, `b`, `Je`, `Jb`, `τ` as in EB10
and a nonempty index type (that is, `V ≠ 0`): `FisherErrLe τ (fisherForm Je) (fisherForm Jb) t`
holds iff `fisherErr τ Fe Fb ≤ t`, where `Fe`, `Fb` are the Fisher matrices in the basis `b` and
`fisherErr τ Fe Fb` is the pre-registered "max |½ ln λ| over the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)" (a maximum over a nonempty set, by EB4). -/
theorem fisherErrLe_fisherForm_iff_fisherErr_le [Nonempty n] [DecidableEq n] {τ : ℝ}
    (hτ : 0 < τ) (b : OrthonormalBasis n ℝ V) (Je Jb : V →L[ℝ] W) (t : ℝ) :
    FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ↔
      fisherErr τ (fisherMatrix b Je) (fisherMatrix b Jb) ≤ t := by
  rw [fisherErrLe_fisherForm_iff_matForm b]
  exact fisherErrLe_iff_fisherErr_le hτ (fisherMatrix_posSemidef b Je)
    (fisherMatrix_posSemidef b Jb) t

/-- **EB10, the reported `E_F` does not depend on the orthonormal basis.** For two orthonormal
bases `b`, `b'` of the parameter space `V` (indexed by nonempty finite types, possibly different
ones) and `τ > 0`, the number "max |½ ln λ| over the generalised eigenvalues of
(F_emu + I/τ², F_box + I/τ²)" is the same whether the Fisher matrices of `Je`, `Jb` are written
in `b` or in `b'`. (The pre-registration says of the structural rule "It is rotation-invariant";
this is the same property for the reported `E_F`.) -/
theorem fisherErr_fisherMatrix_basis_indep {n' : Type*} [Fintype n'] [Nonempty n] [Nonempty n']
    [DecidableEq n] [DecidableEq n'] {τ : ℝ} (hτ : 0 < τ) (b : OrthonormalBasis n ℝ V)
    (b' : OrthonormalBasis n' ℝ V) (Je Jb : V →L[ℝ] W) :
    fisherErr τ (fisherMatrix b Je) (fisherMatrix b Jb) =
      fisherErr τ (fisherMatrix b' Je) (fisherMatrix b' Jb) := by
  have h : ∀ t : ℝ, fisherErr τ (fisherMatrix b Je) (fisherMatrix b Jb) ≤ t ↔
      fisherErr τ (fisherMatrix b' Je) (fisherMatrix b' Jb) ≤ t := fun t =>
    (fisherErrLe_fisherForm_iff_fisherErr_le hτ b Je Jb t).symm.trans
      (fisherErrLe_fisherForm_iff_fisherErr_le hτ b' Je Jb t)
  exact le_antisymm ((h _).mpr le_rfl) ((h _).mp le_rfl)

/-- Non-vacuity of EB10 on a subspace: for any subspace `S` of a 3-parameter space (for instance
the free subspace, spanned by the coordinates not at a bound), any orthonormal basis of `S` (here
Mathlib's `stdOrthonormalBasis`), and arbitrary Jacobians `Je`, `Jb` with 4 residuals, restricted
to `S`, at the pre-registered `τ`. No hypothesis remains. -/
example (S : Submodule ℝ (EuclideanSpace ℝ (Fin 3)))
    (Je Jb : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 4)) (t : ℝ) :
    FisherErrLe τPre (fisherForm (Je.comp S.subtypeL)) (fisherForm (Jb.comp S.subtypeL)) t ↔
      ∀ μ : ℝ, IsGenEigenvalue
          (fisherMatrix (stdOrthonormalBasis ℝ S) (Je.comp S.subtypeL) +
            (1 / τPre ^ 2) • (1 : Matrix (Fin (Module.finrank ℝ S)) (Fin (Module.finrank ℝ S)) ℝ))
          (fisherMatrix (stdOrthonormalBasis ℝ S) (Jb.comp S.subtypeL) +
            (1 / τPre ^ 2) • (1 : Matrix (Fin (Module.finrank ℝ S)) (Fin (Module.finrank ℝ S)) ℝ))
          μ →
        |1 / 2 * Real.log μ| ≤ t :=
  fisherErrLe_fisherForm_iff_forall_isGenEigenvalue_basis_pre _ _ _ t

/-- The Fisher matrix of a Jacobian of one parameter, `J : ℝ →L[ℝ] W`, is the 1×1 matrix with
entry `‖J 1‖²`. -/
theorem fisherMatrix_singleton (J : ℝ →L[ℝ] W) :
    fisherMatrix (OrthonormalBasis.singleton (Fin 1) ℝ) J = diagonal fun _ => ‖J 1‖ ^ 2 := by
  ext i j
  rw [fisherMatrix_apply, OrthonormalBasis.singleton_apply, OrthonormalBasis.singleton_apply,
    real_inner_self_eq_norm_sq, Subsingleton.elim i j, diagonal_apply_eq]

/-- **EB10 for one parameter.** For Jacobians `Je`, `Jb : ℝ →L[ℝ] W` of a single parameter and
`τ > 0`, the regularised pencil has the single generalised eigenvalue
`(‖Je 1‖² + 1/τ²) / (‖Jb 1‖² + 1/τ²)`, so `FisherErrLe τ (fisherForm Je) (fisherForm Jb) t` holds
iff `|½ ln ((‖Je 1‖² + 1/τ²) / (‖Jb 1‖² + 1/τ²))| ≤ t`: the pre-registered "E_F(θ) =
max |½ ln λ| over the generalised eigenvalues of (F_emu + I/τ², F_box + I/τ²)" with one
eigenvalue. -/
theorem fisherErrLe_fisherForm_real_iff {τ : ℝ} (hτ : 0 < τ) (Je Jb : ℝ →L[ℝ] W) (t : ℝ) :
    FisherErrLe τ (fisherForm Je) (fisherForm Jb) t ↔
      |1 / 2 * Real.log ((‖Je 1‖ ^ 2 + 1 / τ ^ 2) / (‖Jb 1‖ ^ 2 + 1 / τ ^ 2))| ≤ t := by
  rw [fisherErrLe_fisherForm_iff_matForm (OrthonormalBasis.singleton (Fin 1) ℝ),
    fisherMatrix_singleton, fisherMatrix_singleton,
    fisherErrLe_diagonal_iff hτ (fun _ => by positivity) (fun _ => by positivity)]
  exact ⟨fun h => h 0, fun h _ => h⟩

/-- Non-vacuity of EB10 for one parameter, with numbers: emulator slope `2`, box slope `1`,
`τ = 1`. The generalised eigenvalue is `(4 + 1) / (1 + 1) = 5/2`, so `E_F ≤ t` iff
`½ ln (5/2) ≤ t`. -/
example (t : ℝ) :
    FisherErrLe 1 (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm (ContinuousLinearMap.id ℝ ℝ)) t ↔ 1 / 2 * Real.log (5 / 2) ≤ t := by
  have hlog : 0 < Real.log (5 / 2) := Real.log_pos (by norm_num)
  rw [fisherErrLe_fisherForm_real_iff one_pos]
  have h : ((‖((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ) 1‖ ^ 2 + 1 / (1 : ℝ) ^ 2) /
      (‖(ContinuousLinearMap.id ℝ ℝ) 1‖ ^ 2 + 1 / (1 : ℝ) ^ 2)) = 5 / 2 := by
    simp
    norm_num
  rw [h, abs_of_pos (by positivity)]

end Gram

/-! ## The symmetry hypothesis cannot be dropped

`Matrix.PosSemidef` includes symmetry. A matrix with a nonnegative quadratic form that is not
symmetric is not a Fisher matrix, and for such a matrix the bridge EB1 fails: the quadratic form
only sees the symmetric part, the eigen-equation sees all of the matrix. -/

/-- The matrix `[[3, 1], [−1, 3]]`: not symmetric; its quadratic form is `3 ‖x‖²`
(`matForm_exSkew`), the quadratic form of `3 • 1`. -/
def exSkew : Matrix (Fin 2) (Fin 2) ℝ := !![3, 1; -1, 3]

theorem matForm_exSkew (x : EuclideanSpace ℝ (Fin 2)) : matForm exSkew x = 3 * ‖x‖ ^ 2 := by
  rw [← ofLp_dotProduct_self]
  simp [matForm, exSkew, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  ring

theorem matForm_one [DecidableEq n] (x : EuclideanSpace ℝ n) :
    matForm (1 : Matrix n n ℝ) x = ‖x‖ ^ 2 := by
  rw [matForm_apply, Matrix.one_mulVec, ofLp_dotProduct_self]

/-- The pencil `(exSkew + 1, 1 + 1)` (regularisation at `τ = 1`) has no generalised eigenvalue:
its eigenvalues `2 ± i/2` are not real. -/
theorem not_isGenEigenvalue_exSkew (μ : ℝ) :
    ¬ IsGenEigenvalue (exSkew + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
      ((1 : Matrix (Fin 2) (Fin 2) ℝ) + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ := by
  rintro ⟨v, hv, h⟩
  have h0 := congrFun h 0
  have h1 := congrFun h 1
  simp [exSkew, Matrix.mulVec, dotProduct, Fin.sum_univ_two, Matrix.add_apply,
    Matrix.one_apply] at h0 h1
  have hsq : v 0 ^ 2 + v 1 ^ 2 = 0 := by linear_combination (v 1) * h0 - (v 0) * h1
  apply hv
  funext i
  fin_cases i
  · show v 0 = 0
    nlinarith [sq_nonneg (v 0), sq_nonneg (v 1)]
  · show v 1 = 0
    nlinarith [sq_nonneg (v 0), sq_nonneg (v 1)]

/-- For the non-symmetric `exSkew` against the identity at `τ = 1`, every regularised Rayleigh
quotient equals `(3 + 1) / (1 + 1) = 2`, so `FisherErrLe` holds iff `½ ln 2 ≤ t`. -/
theorem fisherErrLe_exSkew_iff (t : ℝ) :
    FisherErrLe 1 (matForm exSkew) (matForm (1 : Matrix (Fin 2) (Fin 2) ℝ)) t ↔
      1 / 2 * Real.log 2 ≤ t := by
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hR : ∀ x : EuclideanSpace ℝ (Fin 2), x ≠ 0 →
      regForm 1 (matForm exSkew) x / regForm 1 (matForm (1 : Matrix (Fin 2) (Fin 2) ℝ)) x
        = 2 := by
    intro x hx
    have hn : 0 < ‖x‖ ^ 2 := by positivity
    simp only [regForm, matForm_exSkew, matForm_one]
    field_simp
    norm_num
  constructor
  · intro h
    obtain ⟨x, hx⟩ := exists_ne (0 : EuclideanSpace ℝ (Fin 2))
    have h1 := h x hx
    rwa [hR x hx, abs_of_pos (by positivity)] at h1
  · intro h x hx
    rw [hR x hx, abs_of_pos (by positivity)]
    exact h

/-- **Symmetry is needed in EB1.** The matrix `exSkew = [[3, 1], [−1, 3]]` has a nonnegative
quadratic form but is not symmetric, the identity is positive semidefinite, and the statement of
EB1 fails for the pair `(exSkew, 1)` at `τ = 1`, `t = 0`: the regularised pencil has no
(real) generalised eigenvalue, so the eigenvalue side holds for every `t`, whereas
`FisherErrLe` fails at `t = 0` (it holds exactly when `½ ln 2 ≤ t`). So the hypothesis
"real symmetric positive-semidefinite" of the claim cannot be weakened to a nonnegative quadratic
form. -/
theorem symmetry_needed :
    (∀ x : EuclideanSpace ℝ (Fin 2), 0 ≤ matForm exSkew x) ∧ ¬ exSkew.IsSymm ∧
    (1 : Matrix (Fin 2) (Fin 2) ℝ).PosSemidef ∧
    ¬ (FisherErrLe 1 (matForm exSkew) (matForm (1 : Matrix (Fin 2) (Fin 2) ℝ)) 0 ↔
      ∀ μ : ℝ, IsGenEigenvalue (exSkew + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ))
        ((1 : Matrix (Fin 2) (Fin 2) ℝ) + (1 / (1 : ℝ) ^ 2) • (1 : Matrix (Fin 2) (Fin 2) ℝ)) μ →
          |1 / 2 * Real.log μ| ≤ 0) := by
  refine ⟨fun x => ?_, fun hs => ?_, PosSemidef.one, fun hiff => ?_⟩
  · rw [matForm_exSkew]
    positivity
  · have h := congrFun (congrFun hs 0) 1
    simp [exSkew] at h
    norm_num at h
  · have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
    have h := (fisherErrLe_exSkew_iff 0).mp
      (hiff.mpr fun μ hμ => absurd hμ (not_isGenEigenvalue_exSkew μ))
    linarith

end EmuGates.EigenBridge
