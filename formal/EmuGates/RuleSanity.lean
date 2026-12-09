/-
# EmuGates.RuleSanity — T4: the structural rule behaves as the pre-registration says

The pre-registration uses one structural comparison throughout (with `τ = σ_f`):

> - INVENTED if F_emu ⋠ F_box/0.64 + I/τ². Some direction holds more emulator information
>   than 1.56× the box's plus one range-width's worth.
> - LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image.

and then says what the rule means:

> - Where the box constrains tightly, the I/τ² term is negligible and the rule is
>   σ_emu/σ_box ∈ [0.8, 1.25].
> - On an exact null (σ_box infinite) it is σ_emu ≥ σ_f. An emulator may not put R_PICPOC's
>   ±40% band inside 1σ from iron data.
> - It is rotation-invariant, so near-equal box eigenvalues cannot flip it.
>
> Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised eigenvalues of
> (F_emu + I/τ², F_box + I/τ²).

This file machine-checks those readings for the rule `Invented` / `Lost` of `EmuGates.Basic`.
A symmetric matrix `F` is represented by its quadratic form `q x = xᵀFx`, and the conditional
`σ` along a unit direction `e` is `1/√(eᵀFe) = 1/√(q e)`.

## What is proved

* **T4(a)** `perfect_not_flagged`: for `0 < c ≤ 1` a nonnegative form is neither INVENTED nor
  LOST against itself (a perfect emulator is never flagged). Neither hypothesis can be
  dropped: `invented_self_of_neg`, `invented_self_of_one_lt`.
* **T4(b)** `rotation_invariant`: for a linear isometry equivalence `Q` (a rotation) the
  verdict for `(qe ∘ Q, qb ∘ Q)` equals the verdict for `(qe, qb)`; `linearIsometry_invariant`:
  the same for every linear isometry of a finite-dimensional space to itself (which is
  automatically onto). Fisher-form and matrix readings: `fisher_rotation_invariant`,
  `matForm_rotation_invariant`. For a linear isometry that is not onto (restriction to a
  subspace) only one direction holds: `invented_of_invented_comp`,
  `subspace_can_hide_invented`.
* **T4(c)** `exact_null_le`, `invented_of_exact_null`: on a unit direction `e` with
  `qb e = 0`, not INVENTED implies `qe e ≤ 1/τ²`, and `qe e > 1/τ²` implies INVENTED. In `σ`
  form: `exact_null_sigma_ge`, `invented_of_exact_null_sigma_lt`. Restricted to the null line
  the rule is exactly `σ_emu(e) ≥ τ`: `null_one_dim_not_flagged_iff_sigma`,
  `fisher_null_line_not_flagged_iff_sigma`.
* **T4(d)** `not_flagged_of_sandwich` (`c·qb ≤ qe ≤ qb/c` pointwise implies not flagged);
  `ratio_bounds_of_not_flagged`, `ratio_bounds_one_dim` (not flagged implies
  `c − c/(τ²·F_box) ≤ F_emu/F_box ≤ 1/c + 1/(τ²·F_box)`); the limits `tendsto_ratio_lower`,
  `tendsto_ratio_upper`; the `σ` reading `sigma_ratio_bounds_one_dim`, `tendsto_sigma_lower`,
  `tendsto_sigma_upper`, and in one dimension the exact form `not_flagged_one_dim_iff_sigma`
  (for `τ²·F_box > 1` the rule is `σ_emu/σ_box ∈ [L(F_box), U(F_box)]` with `L → √c`,
  `U → 1/√c`); the summaries `tight_regime`, `tight_regime_pre` (one dimension) and
  `tight_regime_directional` (any dimension, one threshold for all directions). The interval
  `[0.8, 1.25]` is the LIMIT of the pass region as `F_box → ∞`. At every finite `F_box > 0`
  the pass region is strictly wider: some passing emulator has `σ_emu/σ_box < 0.8`
  (`sigma_ratio_lt_at_boundary_pre`), and when `τ²·F_box > 1` another has
  `σ_emu/σ_box > 1.25` (`sigma_ratio_gt_at_boundary_pre`).
* **T4(e)** `not_flagged_of_reg_ratio`, `not_flagged_of_ratioLe`, `not_flagged_of_fisherErrLe`:
  for `c ≥ 1/2`, `E_F ≤ ½·ln(1/c)` implies neither INVENTED nor LOST (the reported statistic
  is conservative). The threshold `1/2` is sharp (`ratioLe_and_invented_of_lt_half`), and the
  converse fails (`not_flagged_and_not_ratioLe`).

## Conventions

* Hypotheses on `c` and `τ` appear only where a proof needs them. Where no hypothesis on `τ`
  appears the statement is true for every real `τ`; at `τ = 0` Lean's convention `x / 0 = 0`
  removes the slack term `‖x‖²/τ²` from hypothesis and conclusion alike (the rule without
  slack), so no statement owes its truth in the intended regime `0 < c`, `0 < τ` to that
  convention. Likewise, where no hypothesis on `c` appears (T4(b), T4(c)) the statement holds
  for every real `c`.
* In every bound on a conditional `σ` each `Real.sqrt` is taken of a quantity that the
  hypotheses, or an explicit conjunct of the conclusion such as `0 < Fe`, make positive. In
  the limit statements (`Filter.Tendsto … atTop`) only large `F` matters, and there the
  radicands are positive.
* One-dimensional statements use `V = ℝ` (norm `|x|`) and the forms `fun x => F * x ^ 2`,
  which are all the quadratic forms on `ℝ`.
* "Not flagged" always means `¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb`.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.RuleSanity

open Filter Topology

/-! ## Numerical bounds on the pre-registered range width `τ = ln 1.5`

Only used to discharge hypotheses in the concrete examples below. -/

/-- `ln 1.5 ≤ 1/2`. -/
theorem τPre_le_half : τPre ≤ 1 / 2 := by
  have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 3 / 2 by norm_num)
  have e : τPre = Real.log (3 / 2) := rfl
  rw [e]
  linarith

/-- `1/3 ≤ ln 1.5`. -/
theorem third_le_τPre : 1 / 3 ≤ τPre := by
  have h := Real.one_sub_inv_le_log_of_pos (show (0 : ℝ) < 3 / 2 by norm_num)
  have e : τPre = Real.log (3 / 2) := rfl
  have e2 : (1 : ℝ) - (3 / 2)⁻¹ = 1 / 3 := by norm_num
  rw [e]
  linarith

/-- `4 ≤ 1/(ln 1.5)²`. -/
theorem four_le_inv_τPre_sq : 4 ≤ 1 / τPre ^ 2 := by
  have h1 := τPre_pos
  have h2 := τPre_le_half
  rw [le_div_iff₀ (by positivity)]
  nlinarith

/-- `1/(ln 1.5)² ≤ 9`. -/
theorem inv_τPre_sq_le_nine : 1 / τPre ^ 2 ≤ 9 := by
  have h1 := τPre_pos
  have h2 := third_le_τPre
  rw [div_le_iff₀ (by positivity)]
  nlinarith

/-! ## One dimension: the rule is a scalar inequality -/

/-- In one dimension (`V = ℝ`, forms `x ↦ F·x²`) INVENTED is the scalar inequality
`F_emu > F_box / c + 1/τ²`. No hypothesis on `c`, `τ`, `Fe`, `Fb`. -/
theorem invented_one_dim_iff {c τ Fe Fb : ℝ} :
    Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ↔
      Fb / c + 1 / τ ^ 2 < Fe := by
  constructor
  · rintro ⟨x, hx⟩
    have hx' : Fb * x ^ 2 / c + x ^ 2 / τ ^ 2 < Fe * x ^ 2 := by
      simpa only [Real.norm_eq_abs, sq_abs, gt_iff_lt] using hx
    by_contra h
    have h' : Fe * x ^ 2 ≤ (Fb / c + 1 / τ ^ 2) * x ^ 2 :=
      mul_le_mul_of_nonneg_right (not_lt.mp h) (sq_nonneg x)
    have e : (Fb / c + 1 / τ ^ 2) * x ^ 2 = Fb * x ^ 2 / c + x ^ 2 / τ ^ 2 := by ring
    linarith
  · intro h
    exact ⟨1, by simpa using h⟩

/-- In one dimension LOST is the scalar inequality `F_box > F_emu / c + 1/τ²`. -/
theorem lost_one_dim_iff {c τ Fe Fb : ℝ} :
    Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ↔
      Fe / c + 1 / τ ^ 2 < Fb :=
  invented_one_dim_iff

/-- In one dimension `RatioLe τ κ` is a pair of scalar inequalities between the regularised
informations `F + 1/τ²`. -/
theorem ratioLe_one_dim_iff {τ κ Fe Fb : ℝ} :
    RatioLe τ κ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ↔
      Fe + 1 / τ ^ 2 ≤ κ * (Fb + 1 / τ ^ 2) ∧ Fb + 1 / τ ^ 2 ≤ κ * (Fe + 1 / τ ^ 2) := by
  have key : ∀ F x : ℝ, regForm τ (fun x : ℝ => F * x ^ 2) x = (F + 1 / τ ^ 2) * x ^ 2 := by
    intro F x
    simp only [regForm, Real.norm_eq_abs, sq_abs]
    ring
  constructor
  · intro h
    have h1 := h 1
    rw [key, key] at h1
    simpa using h1
  · rintro ⟨h1, h2⟩ x
    rw [key, key]
    have hx : 0 ≤ x ^ 2 := sq_nonneg x
    constructor
    · nlinarith [mul_le_mul_of_nonneg_right h1 hx]
    · nlinarith [mul_le_mul_of_nonneg_right h2 hx]

/-! ## T4(a): a perfect emulator is never flagged -/

section Perfect

variable {V : Type*} [NormedAddCommGroup V]

/-- A nonnegative form is never INVENTED against itself when `0 < c ≤ 1`: `q x ≤ q x / c`
and the slack term `‖x‖²/τ²` is nonnegative. -/
theorem not_invented_self {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) {q : V → ℝ}
    (hq : ∀ x, 0 ≤ q x) : ¬ Invented c τ q q := by
  rw [not_invented_iff]
  intro x
  have h1 : q x ≤ q x / c := by
    rw [le_div_iff₀ hc]
    nlinarith [hq x]
  have h2 : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
  linarith

/-- **T4(a) (a perfect emulator is never flagged).** If the emulator's Fisher form equals the
box's (`qe = qb = q`) with `q x ≥ 0` for every `x` (true of every Fisher form), and
`0 < c ≤ 1`, then the pair is neither INVENTED nor LOST, for every `τ`.

This is the first sanity property of the pre-registered comparison "INVENTED if
F_emu ⋠ F_box/0.64 + I/τ²" / "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image.": an
emulator that reproduces the box's Fisher matrix exactly cannot be flagged.

Changed vs target: the target says only "for a nonnegative form `q`". The hypothesis
`0 < c ≤ 1` is added because the statement is false for `c > 1`
(`invented_self_of_one_lt`); the pre-registered `c = 0.64` satisfies it. Nonnegativity cannot
be dropped either (`invented_self_of_neg`). No hypothesis on `τ` is needed. -/
theorem perfect_not_flagged {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) {q : V → ℝ}
    (hq : ∀ x, 0 ≤ q x) : ¬ Invented c τ q q ∧ ¬ Lost c τ q q :=
  ⟨not_invented_self hc hc1 hq, not_invented_self hc hc1 hq⟩

/-- T4(a) at the pre-registered constants `c = 0.64`, `τ = ln 1.5`. -/
theorem perfect_not_flagged_pre {q : V → ℝ} (hq : ∀ x, 0 ≤ q x) :
    ¬ Invented cPre τPre q q ∧ ¬ Lost cPre τPre q q :=
  perfect_not_flagged cPre_pos cPre_lt_one.le hq

/-- **T4(a), Fisher form.** For any Jacobian `J` and `0 < c ≤ 1`, the Fisher form
`x ↦ ‖J x‖²` (the form of `F = JᵀJ`) is neither INVENTED nor LOST against itself. -/
theorem fisher_perfect_not_flagged [NormedSpace ℝ V] {W : Type*} [NormedAddCommGroup W]
    [NormedSpace ℝ W] {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (J : V →L[ℝ] W) :
    ¬ Invented c τ (fisherForm J) (fisherForm J) ∧ ¬ Lost c τ (fisherForm J) (fisherForm J) :=
  perfect_not_flagged hc hc1 (fisherForm_nonneg J)

/-- T4(a), Fisher form, at the pre-registered constants. -/
theorem fisher_perfect_not_flagged_pre [NormedSpace ℝ V] {W : Type*} [NormedAddCommGroup W]
    [NormedSpace ℝ W] (J : V →L[ℝ] W) :
    ¬ Invented cPre τPre (fisherForm J) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm J) (fisherForm J) :=
  fisher_perfect_not_flagged cPre_pos cPre_lt_one.le J

-- Non-vacuity of T4(a): a concrete one-dimensional form at the pre-registered constants.
example : ¬ Invented cPre τPre (fun x : ℝ => 3 * x ^ 2) (fun x : ℝ => 3 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 3 * x ^ 2) (fun x : ℝ => 3 * x ^ 2) :=
  perfect_not_flagged cPre_pos cPre_lt_one.le (fun x => by positivity)

-- Non-vacuity of T4(a), Fisher form: the identity Jacobian on `ℝ³`.
example :
    ¬ Invented cPre τPre (fisherForm (ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 3))))
        (fisherForm (ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 3)))) ∧
      ¬ Lost cPre τPre (fisherForm (ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 3))))
        (fisherForm (ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 3)))) :=
  fisher_perfect_not_flagged_pre _

/-- **Nonnegativity cannot be dropped in T4(a).** Let `0 < c < 1`, `0 < τ` and
`K·(1 − c)·τ² > c`. Then `K > 0`, so the form `x ↦ −K·x²` on `ℝ` is negative away from `0`,
and it is INVENTED against itself (hence also LOST against itself, because
`Lost c τ q q` is `Invented c τ q q`). -/
theorem invented_self_of_neg {c τ K : ℝ} (hc : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hK : c < K * (1 - c) * τ ^ 2) :
    0 < K ∧ Invented c τ (fun x : ℝ => -K * x ^ 2) (fun x : ℝ => -K * x ^ 2) := by
  have hτ2 : 0 < τ ^ 2 := by positivity
  have h1 : 0 < (1 - c) * τ ^ 2 := mul_pos (by linarith) hτ2
  refine ⟨?_, ?_⟩
  · by_contra hK0
    have h2 : K * ((1 - c) * τ ^ 2) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (not_lt.mp hK0) h1.le
    nlinarith
  · rw [invented_one_dim_iff, div_add_div _ _ hc.ne' hτ2.ne', div_lt_iff₀ (mul_pos hc hτ2)]
    nlinarith

/-- **`c ≤ 1` cannot be dropped in T4(a).** Let `c > 1`, `0 < τ` and `K·(c − 1)·τ² > c`.
Then `K > 0`, so the form `x ↦ K·x²` on `ℝ` is nonnegative, and it is INVENTED against
itself (hence also LOST against itself). -/
theorem invented_self_of_one_lt {c τ K : ℝ} (hc : 1 < c) (hτ : 0 < τ)
    (hK : c < K * (c - 1) * τ ^ 2) :
    0 < K ∧ Invented c τ (fun x : ℝ => K * x ^ 2) (fun x : ℝ => K * x ^ 2) := by
  have hc0 : 0 < c := by linarith
  have hτ2 : 0 < τ ^ 2 := by positivity
  have h1 : 0 < (c - 1) * τ ^ 2 := mul_pos (by linarith) hτ2
  refine ⟨?_, ?_⟩
  · by_contra hK0
    have h2 : K * ((c - 1) * τ ^ 2) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (not_lt.mp hK0) h1.le
    nlinarith
  · rw [invented_one_dim_iff, div_add_div _ _ hc0.ne' hτ2.ne', div_lt_iff₀ (mul_pos hc0 hτ2)]
    nlinarith

-- The negative form `x ↦ −(2/τ²)·x²` is flagged against itself at the pre-registered constants.
example : Invented cPre τPre (fun x : ℝ => -(2 / τPre ^ 2) * x ^ 2)
    (fun x : ℝ => -(2 / τPre ^ 2) * x ^ 2) := by
  refine (invented_self_of_neg cPre_pos cPre_lt_one τPre_pos ?_).2
  have h : 2 / τPre ^ 2 * (1 - cPre) * τPre ^ 2 = 2 * (1 - cPre) := by
    have := τPre_pos
    field_simp
  rw [h]
  norm_num [cPre]

-- With `c = 2 > 1` the nonnegative form `x ↦ 5·x²` is flagged against itself (`τ = 1`).
example : Invented 2 1 (fun x : ℝ => 5 * x ^ 2) (fun x : ℝ => 5 * x ^ 2) :=
  (invented_self_of_one_lt (by norm_num) (by norm_num) (by norm_num)).2

end Perfect

/-! ## T4(b): rotation invariance -/

section Rotation

variable {V V' : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup V'] [NormedSpace ℝ V']

/-- One direction of invariance, valid for every linear isometry `Q : V →ₗᵢ[ℝ] V'` (not
necessarily onto, e.g. the inclusion of a subspace): if the pulled-back pair
`(qe ∘ Q, qb ∘ Q)` is INVENTED then so is `(qe, qb)`. -/
theorem invented_of_invented_comp (Q : V →ₗᵢ[ℝ] V') {c τ : ℝ} {qe qb : V' → ℝ}
    (h : Invented c τ (qe ∘ Q) (qb ∘ Q)) : Invented c τ qe qb := by
  obtain ⟨x, hx⟩ := h
  refine ⟨Q x, ?_⟩
  rw [Q.norm_map]
  exact hx

/-- The LOST counterpart of `invented_of_invented_comp`. -/
theorem lost_of_lost_comp (Q : V →ₗᵢ[ℝ] V') {c τ : ℝ} {qe qb : V' → ℝ}
    (h : Lost c τ (qe ∘ Q) (qb ∘ Q)) : Lost c τ qe qb :=
  invented_of_invented_comp Q h

/-- **Restriction to a subspace keeps a pass.** If `(qe, qb)` is neither INVENTED nor LOST
on `V'`, then for every linear isometry `Q : V →ₗᵢ[ℝ] V'` (for instance the inclusion of the
subspace of free coordinates) the restricted pair `(qe ∘ Q, qb ∘ Q)` is neither INVENTED nor
LOST. Pre-registration, P3: "neither INVENTED nor LOST, on the subspace of coordinates not at
a bound." The converse is false (`subspace_can_hide_invented`). -/
theorem not_flagged_comp_of_not_flagged (Q : V →ₗᵢ[ℝ] V') {c τ : ℝ} {qe qb : V' → ℝ}
    (h : ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb) :
    ¬ Invented c τ (qe ∘ Q) (qb ∘ Q) ∧ ¬ Lost c τ (qe ∘ Q) (qb ∘ Q) :=
  ⟨fun h' => h.1 (invented_of_invented_comp Q h'), fun h' => h.2 (lost_of_lost_comp Q h')⟩

/-- INVENTED is invariant under a linear isometry equivalence. -/
theorem invented_comp_iff (Q : V ≃ₗᵢ[ℝ] V') {c τ : ℝ} {qe qb : V' → ℝ} :
    Invented c τ (qe ∘ Q) (qb ∘ Q) ↔ Invented c τ qe qb := by
  constructor
  · exact invented_of_invented_comp Q.toLinearIsometry
  · rintro ⟨y, hy⟩
    refine ⟨Q.symm y, ?_⟩
    simp only [Function.comp_apply, LinearIsometryEquiv.apply_symm_apply,
      LinearIsometryEquiv.norm_map]
    exact hy

/-- LOST is invariant under a linear isometry equivalence. -/
theorem lost_comp_iff (Q : V ≃ₗᵢ[ℝ] V') {c τ : ℝ} {qe qb : V' → ℝ} :
    Lost c τ (qe ∘ Q) (qb ∘ Q) ↔ Lost c τ qe qb :=
  invented_comp_iff Q

/-- **T4(b) (rotation invariance).** For a linear isometry equivalence `Q : V ≃ₗᵢ[ℝ] V'` (a
rotation or reflection when `V' = V`; in general an orthonormal change of coordinates
`u = Q u'`) the verdict for the transported pair `(qe ∘ Q, qb ∘ Q)` equals the verdict for
`(qe, qb)`: INVENTED iff INVENTED, and LOST iff LOST. No hypothesis on `c`, `τ` or the
forms. In matrix language `qe ∘ Q` is the form of `Qᵀ F_emu Q` (`matForm_rotation_invariant`).

Pre-registration: "It is rotation-invariant, so near-equal box eigenvalues cannot flip it."
What is proved is the invariance itself: the verdict does not depend on the orthonormal basis
(for instance on which eigenbasis of a nearly degenerate `F_box`) in which the two Fisher
matrices are written.

Changed vs target: the target says "a linear isometry `Q`"; equality of the verdicts needs
`Q` onto (an isometry equivalence). A linear isometry of a finite-dimensional space to itself
is onto, so there the target holds exactly as worded (`linearIsometry_invariant`). For an
isometry that is not onto only the direction `invented_of_invented_comp` is available; the
other direction can fail (`subspace_can_hide_invented`). -/
theorem rotation_invariant (Q : V ≃ₗᵢ[ℝ] V') (c τ : ℝ) (qe qb : V' → ℝ) :
    (Invented c τ (qe ∘ Q) (qb ∘ Q) ↔ Invented c τ qe qb) ∧
      (Lost c τ (qe ∘ Q) (qb ∘ Q) ↔ Lost c τ qe qb) :=
  ⟨invented_comp_iff Q, lost_comp_iff Q⟩

/-- T4(b) at the pre-registered constants. -/
theorem rotation_invariant_pre (Q : V ≃ₗᵢ[ℝ] V') (qe qb : V' → ℝ) :
    (Invented cPre τPre (qe ∘ Q) (qb ∘ Q) ↔ Invented cPre τPre qe qb) ∧
      (Lost cPre τPre (qe ∘ Q) (qb ∘ Q) ↔ Lost cPre τPre qe qb) :=
  rotation_invariant Q cPre τPre qe qb

/-- T4(b) for a linear isometry between finite-dimensional spaces of equal dimension: such a
map is onto, so the verdict for `(qe ∘ Q, qb ∘ Q)` equals the verdict for `(qe, qb)`. -/
theorem linearIsometry_invariant_of_finrank_eq [FiniteDimensional ℝ V] [FiniteDimensional ℝ V']
    (Q : V →ₗᵢ[ℝ] V') (hd : Module.finrank ℝ V = Module.finrank ℝ V') (c τ : ℝ)
    (qe qb : V' → ℝ) :
    (Invented c τ (qe ∘ Q) (qb ∘ Q) ↔ Invented c τ qe qb) ∧
      (Lost c τ (qe ∘ Q) (qb ∘ Q) ↔ Lost c τ qe qb) :=
  rotation_invariant (Q.toLinearIsometryEquiv hd) c τ qe qb

/-- **T4(b) (invariance under a linear isometry, as worded in the target).** Let `V` be a
finite-dimensional real normed space (for the pre-registered rule: `EuclideanSpace ℝ (Fin d)`,
the space of log-parameters) and `Q : V →ₗᵢ[ℝ] V` any linear isometry of `V` to itself. Then
the verdict for `(qe ∘ Q, qb ∘ Q)` equals the verdict for `(qe, qb)`: INVENTED iff INVENTED and
LOST iff LOST. No hypothesis on `c`, `τ` or the forms.

Pre-registration: "It is rotation-invariant, so near-equal box eigenvalues cannot flip it."

Changed vs target: finite dimension of `V` is assumed (it makes `Q` onto). For a linear
isometry into a larger space the claim is false (`subspace_can_hide_invented`). -/
theorem linearIsometry_invariant {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [FiniteDimensional ℝ V] (Q : V →ₗᵢ[ℝ] V) (c τ : ℝ) (qe qb : V → ℝ) :
    (Invented c τ (qe ∘ Q) (qb ∘ Q) ↔ Invented c τ qe qb) ∧
      (Lost c τ (qe ∘ Q) (qb ∘ Q) ↔ Lost c τ qe qb) :=
  linearIsometry_invariant_of_finrank_eq Q rfl c τ qe qb

-- Non-vacuity: every linear isometry of `ℝ^d` (Euclidean norm) to itself, pre-registered
-- constants.
example (d : ℕ) (Q : EuclideanSpace ℝ (Fin d) →ₗᵢ[ℝ] EuclideanSpace ℝ (Fin d))
    (qe qb : EuclideanSpace ℝ (Fin d) → ℝ) :
    (Invented cPre τPre (qe ∘ Q) (qb ∘ Q) ↔ Invented cPre τPre qe qb) ∧
      (Lost cPre τPre (qe ∘ Q) (qb ∘ Q) ↔ Lost cPre τPre qe qb) :=
  linearIsometry_invariant Q cPre τPre qe qb

/-- Reparametrising `u = Q u'` turns the Jacobian `J` into `J ∘ Q`, and the Fisher form of
`J ∘ Q` is the Fisher form of `J` composed with `Q`. -/
theorem fisherForm_comp {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]
    (J : V' →L[ℝ] W) (Q : V →L[ℝ] V') : fisherForm (J.comp Q) = fisherForm J ∘ Q :=
  rfl

/-- **T4(b), Fisher form.** Reparametrising the log-parameters by a linear isometry
equivalence, `u = Q u'`, replaces the Jacobians `J̃`, `J` by `J̃ ∘ Q`, `J ∘ Q`; the verdict
computed from the new Jacobians equals the verdict computed from the old ones.

Pre-registration: "It is rotation-invariant, so near-equal box eigenvalues cannot flip it." -/
theorem fisher_rotation_invariant {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]
    (Q : V ≃ₗᵢ[ℝ] V') (c τ : ℝ) (Je Jb : V' →L[ℝ] W) :
    (Invented c τ (fisherForm (Je.comp (Q : V →L[ℝ] V')))
          (fisherForm (Jb.comp (Q : V →L[ℝ] V'))) ↔
        Invented c τ (fisherForm Je) (fisherForm Jb)) ∧
      (Lost c τ (fisherForm (Je.comp (Q : V →L[ℝ] V')))
          (fisherForm (Jb.comp (Q : V →L[ℝ] V'))) ↔
        Lost c τ (fisherForm Je) (fisherForm Jb)) :=
  rotation_invariant Q c τ (fisherForm Je) (fisherForm Jb)

-- Non-vacuity of T4(b): a genuine rotation of the Euclidean plane `ℂ ≅ ℝ²` by any angle.
example (a : Circle) (qe qb : ℂ → ℝ) :
    (Invented cPre τPre (qe ∘ rotation a) (qb ∘ rotation a) ↔ Invented cPre τPre qe qb) ∧
      (Lost cPre τPre (qe ∘ rotation a) (qb ∘ rotation a) ↔ Lost cPre τPre qe qb) :=
  rotation_invariant (rotation a) cPre τPre qe qb

-- Non-vacuity of T4(b), Fisher form: the same rotation applied to two Jacobians `ℂ → ℂ`.
example (a : Circle) (Je Jb : ℂ →L[ℝ] ℂ) :
    Invented cPre τPre (fisherForm (Je.comp (rotation a : ℂ →L[ℝ] ℂ)))
        (fisherForm (Jb.comp (rotation a : ℂ →L[ℝ] ℂ))) ↔
      Invented cPre τPre (fisherForm Je) (fisherForm Jb) :=
  (fisher_rotation_invariant (rotation a) cPre τPre Je Jb).1

/-- **The converse of `invented_of_invented_comp` is false: a subspace can hide a flag.**
For every `c`, `τ` there are nonnegative forms `qe`, `qb` on the Euclidean plane and a linear
isometry `Q : ℝ → ℝ²` such that `(qe, qb)` is INVENTED on the plane while the restricted pair
`(qe ∘ Q, qb ∘ Q)` is neither INVENTED nor LOST. (In the proof `Q` is the inclusion of the
first coordinate axis, `qb = 0` and `qe y = (1/τ² + 1)·y₂²`.) So equality of the verdicts needs
`Q` onto, and a pass on the free subspace says nothing about the coordinates left out. -/
theorem subspace_can_hide_invented (c τ : ℝ) :
    ∃ (Q : ℝ →ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 2)) (qe qb : EuclideanSpace ℝ (Fin 2) → ℝ),
      (∀ y, 0 ≤ qe y) ∧ (∀ y, 0 ≤ qb y) ∧ Invented c τ qe qb ∧
        ¬ Invented c τ (qe ∘ Q) (qb ∘ Q) ∧ ¬ Lost c τ (qe ∘ Q) (qb ∘ Q) := by
  have hv : ‖(EuclideanSpace.single (0 : Fin 2) (1 : ℝ))‖ = 1 := by simp
  refine ⟨LinearIsometry.toSpanSingleton ℝ _ hv,
    fun y => (1 / τ ^ 2 + 1) * (y 1) ^ 2, fun _ => 0, ?_, ?_, ?_, ?_, ?_⟩
  · intro y
    positivity
  · intro y
    exact le_rfl
  · refine ⟨EuclideanSpace.single (1 : Fin 2) (1 : ℝ), ?_⟩
    simp
  · rw [not_invented_iff]
    intro x
    have hs : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
    simpa [LinearIsometry.toSpanSingleton_apply] using hs
  · rw [not_lost_iff]
    intro x
    have hs : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
    simpa [LinearIsometry.toSpanSingleton_apply] using hs

end Rotation

/-! ### Matrix readings of T4(b) (`F ↦ Qᵀ F Q` with `Q` orthogonal) and of T4(a) -/

section MatrixRotation

open Matrix

variable {n : Type*} [Fintype n]

/-- The squared Euclidean norm is the dot product of the coordinate vector with itself. -/
theorem norm_sq_eq_dotProduct (x : EuclideanSpace ℝ n) : ‖x‖ ^ 2 = x.ofLp ⬝ᵥ x.ofLp := by
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [dotProduct, sq]

/-- The form of `Qᵀ F Q` at `x` is the form of `F` at `Q x`. -/
theorem matForm_conj (F Q : Matrix n n ℝ) (x : EuclideanSpace ℝ n) :
    matForm (Qᵀ * F * Q) x = matForm F (WithLp.toLp 2 (Q *ᵥ x.ofLp)) := by
  simp only [matForm_apply]
  rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, Matrix.dotProduct_mulVec,
    Matrix.vecMul_transpose]

/-- An orthogonal matrix (`Qᵀ Q = 1`) preserves the Euclidean norm. -/
theorem norm_toLp_mulVec [DecidableEq n] {Q : Matrix n n ℝ} (hQ : Qᵀ * Q = 1)
    (x : EuclideanSpace ℝ n) :
    ‖(WithLp.toLp 2 (Q *ᵥ x.ofLp) : EuclideanSpace ℝ n)‖ = ‖x‖ := by
  have h : ‖(WithLp.toLp 2 (Q *ᵥ x.ofLp) : EuclideanSpace ℝ n)‖ ^ 2 = ‖x‖ ^ 2 := by
    rw [norm_sq_eq_dotProduct, norm_sq_eq_dotProduct]
    calc (Q *ᵥ x.ofLp) ⬝ᵥ (Q *ᵥ x.ofLp)
        = (x.ofLp ᵥ* Qᵀ) ⬝ᵥ (Q *ᵥ x.ofLp) := by rw [Matrix.vecMul_transpose]
      _ = x.ofLp ⬝ᵥ (Qᵀ *ᵥ (Q *ᵥ x.ofLp)) := (Matrix.dotProduct_mulVec _ _ _).symm
      _ = x.ofLp ⬝ᵥ x.ofLp := by rw [Matrix.mulVec_mulVec, hQ, Matrix.one_mulVec]
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp h

/-- INVENTED is unchanged when both matrices are conjugated by the same orthogonal `Q`. -/
theorem invented_matForm_conj_iff [DecidableEq n] {Q : Matrix n n ℝ} (hQ : Qᵀ * Q = 1)
    (c τ : ℝ) (Fe Fb : Matrix n n ℝ) :
    Invented c τ (matForm (Qᵀ * Fe * Q)) (matForm (Qᵀ * Fb * Q)) ↔
      Invented c τ (matForm Fe) (matForm Fb) := by
  have hQ' : Q * Qᵀ = 1 := mul_eq_one_comm.mp hQ
  constructor
  · rintro ⟨x, hx⟩
    refine ⟨WithLp.toLp 2 (Q *ᵥ x.ofLp), ?_⟩
    rw [norm_toLp_mulVec hQ, ← matForm_conj, ← matForm_conj]
    exact hx
  · rintro ⟨y, hy⟩
    refine ⟨WithLp.toLp 2 (Qᵀ *ᵥ y.ofLp), ?_⟩
    have e : (WithLp.toLp 2 (Q *ᵥ (WithLp.toLp 2 (Qᵀ *ᵥ y.ofLp) : EuclideanSpace ℝ n).ofLp) :
        EuclideanSpace ℝ n) = y := by
      simp [Matrix.mulVec_mulVec, hQ']
    have hn : ‖(WithLp.toLp 2 (Qᵀ *ᵥ y.ofLp) : EuclideanSpace ℝ n)‖ = ‖y‖ :=
      norm_toLp_mulVec (Q := Qᵀ) (by simpa using hQ') y
    rw [matForm_conj, matForm_conj, e, hn]
    exact hy

/-- **T4(b), matrix form.** Let `Q` be an orthogonal matrix (`Qᵀ Q = 1`). Writing both Fisher
matrices in the rotated basis, `F ↦ Qᵀ F Q`, does not change the verdict: INVENTED iff
INVENTED and LOST iff LOST, with the Euclidean norm on `ℝⁿ`. No hypothesis on `c`, `τ`, or on
the matrices (symmetry is not needed).

Pre-registration: "It is rotation-invariant, so near-equal box eigenvalues cannot flip it." -/
theorem matForm_rotation_invariant [DecidableEq n] {Q : Matrix n n ℝ} (hQ : Qᵀ * Q = 1)
    (c τ : ℝ) (Fe Fb : Matrix n n ℝ) :
    (Invented c τ (matForm (Qᵀ * Fe * Q)) (matForm (Qᵀ * Fb * Q)) ↔
        Invented c τ (matForm Fe) (matForm Fb)) ∧
      (Lost c τ (matForm (Qᵀ * Fe * Q)) (matForm (Qᵀ * Fb * Q)) ↔
        Lost c τ (matForm Fe) (matForm Fb)) :=
  ⟨invented_matForm_conj_iff hQ c τ Fe Fb, invented_matForm_conj_iff hQ c τ Fb Fe⟩

-- Non-vacuity of the matrix form: the rotation of the plane with cosine 3/5 and sine 4/5.
example (Fe Fb : Matrix (Fin 2) (Fin 2) ℝ) :
    Invented cPre τPre (matForm ((!![3/5, -4/5; 4/5, 3/5] : Matrix (Fin 2) (Fin 2) ℝ)ᵀ * Fe *
          !![3/5, -4/5; 4/5, 3/5]))
        (matForm ((!![3/5, -4/5; 4/5, 3/5] : Matrix (Fin 2) (Fin 2) ℝ)ᵀ * Fb *
          !![3/5, -4/5; 4/5, 3/5])) ↔
      Invented cPre τPre (matForm Fe) (matForm Fb) :=
  (matForm_rotation_invariant (by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [Matrix.mul_apply, Fin.sum_univ_two])
    cPre τPre Fe Fb).1

/-- The form of a positive semidefinite matrix is nonnegative. -/
theorem matForm_nonneg_of_posSemidef {F : Matrix n n ℝ} (hF : F.PosSemidef)
    (x : EuclideanSpace ℝ n) : 0 ≤ matForm F x := by
  have h := hF.dotProduct_mulVec_nonneg x.ofLp
  simpa using h

/-- **T4(a), matrix form.** A positive semidefinite matrix `F` (every Fisher matrix `JᵀJ` is
one) is neither INVENTED nor LOST against itself, for `0 < c ≤ 1`. -/
theorem matForm_perfect_not_flagged {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) {F : Matrix n n ℝ}
    (hF : F.PosSemidef) :
    ¬ Invented c τ (matForm F) (matForm F) ∧ ¬ Lost c τ (matForm F) (matForm F) :=
  perfect_not_flagged hc hc1 (matForm_nonneg_of_posSemidef hF)

end MatrixRotation

/-! ## T4(c): the exact null -/

section ExactNull

variable {V : Type*} [NormedAddCommGroup V]

/-- **T4(c) (exact null, forward).** Let `e` be a unit direction on which the box holds no
information: `qb e = 0`, i.e. `σ_box(e)` is infinite (an exact null). If the pair is not
INVENTED then `qe e ≤ 1/τ²`: along `e` the emulator holds at most one range-width's worth of
information, i.e. its conditional `σ_emu(e) = 1/√(qe e)` is at least `τ`
(`exact_null_sigma_ge`). No hypothesis on `c`, `τ` or the forms.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f."

Changed vs target: nothing. -/
theorem exact_null_le {c τ : ℝ} {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1) (hb : qb e = 0)
    (h : ¬ Invented c τ qe qb) : qe e ≤ 1 / τ ^ 2 := by
  have h1 := not_invented_iff.mp h e
  rw [he, hb, zero_div, zero_add, one_pow] at h1
  exact h1

/-- **T4(c) (exact null, converse).** If `qb e = 0` on a unit direction `e` and the emulator
holds more than one range-width's worth of information there, `qe e > 1/τ²`, then the pair is
INVENTED. (This is the contrapositive of `exact_null_le`, stated separately because it is the
form in which the gate is applied.)

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." and "Exact nulls,
checked individually: INVENTED if σ_emu(e_R) < σ_f."

Changed vs target: nothing; `e` is the unit direction of the first clause, and the unit norm
cannot be dropped (`exact_null_needs_unit`). -/
theorem invented_of_exact_null {c τ : ℝ} {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hb : qb e = 0) (h : 1 / τ ^ 2 < qe e) : Invented c τ qe qb := by
  refine ⟨e, ?_⟩
  rw [he, hb, zero_div, zero_add, one_pow]
  exact h

/-- **The unit norm cannot be dropped in the converse of T4(c).** For `τ > 0` and any `c`, the
one-dimensional pair `F_emu = 1/(2τ²)`, `F_box = 0` and the vector `e = 2` (of norm `2`)
satisfy `qb e = 0` and `qe e > 1/τ²`, yet the pair is not INVENTED. -/
theorem exact_null_needs_unit {c τ : ℝ} (hτ : 0 < τ) :
    (fun x : ℝ => 0 * x ^ 2) 2 = 0 ∧
      1 / τ ^ 2 < (fun x : ℝ => 1 / (2 * τ ^ 2) * x ^ 2) 2 ∧
      ¬ Invented c τ (fun x : ℝ => 1 / (2 * τ ^ 2) * x ^ 2) (fun x : ℝ => 0 * x ^ 2) := by
  have hs : 0 < 1 / τ ^ 2 := by positivity
  have e : 1 / (2 * τ ^ 2) = 1 / τ ^ 2 / 2 := by ring
  refine ⟨by norm_num, ?_, ?_⟩
  · show 1 / τ ^ 2 < 1 / (2 * τ ^ 2) * 2 ^ 2
    rw [e]
    linarith
  · rw [invented_one_dim_iff, zero_div, zero_add, not_lt, e]
    linarith

/-- For `τ > 0` and `F > 0`: `1/√F < τ` iff `F > 1/τ²` (conditional `σ` below `τ` iff the
information exceeds one range-width's worth). -/
theorem one_div_sqrt_lt_iff {τ F : ℝ} (hτ : 0 < τ) (hF : 0 < F) :
    1 / Real.sqrt F < τ ↔ 1 / τ ^ 2 < F := by
  have hs : 0 < Real.sqrt F := Real.sqrt_pos.mpr hF
  have hsq : Real.sqrt F ^ 2 = F := Real.sq_sqrt hF.le
  have hτ2 : 0 < τ ^ 2 := by positivity
  rw [div_lt_iff₀ hs, div_lt_iff₀ hτ2]
  constructor
  · intro h
    nlinarith
  · intro h
    by_contra h'
    have h'' : τ * Real.sqrt F ≤ 1 := not_lt.mp h'
    nlinarith [mul_pos hτ hs]

/-- **T4(c) (exact null, `σ` form).** Let `e` be a unit direction with `qb e = 0` and
`qe e > 0` (so that the conditional `σ_emu(e) = 1/√(qe e)` is a finite positive number). If
the pair is not INVENTED then `τ ≤ σ_emu(e)`. No hypothesis on `c`; none on `τ` either (for
`τ ≤ 0` the conclusion holds because `σ_emu(e) > 0`).

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f."

Changed vs target: the target's parenthesis "(conditional σ_emu(e) ≥ τ)" carries the extra
hypothesis `qe e > 0` here. When `qe e = 0` the emulator's conditional `σ` along `e` is
infinite and the bound holds in the extended sense, but Lean's `1/√0 = 0` would make the
literal inequality `τ ≤ 1/√(qe e)` false for `τ > 0`; that case is covered by `exact_null_le`,
which needs no such hypothesis. -/
theorem exact_null_sigma_ge {c τ : ℝ} {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hb : qb e = 0) (hpos : 0 < qe e) (h : ¬ Invented c τ qe qb) :
    τ ≤ 1 / Real.sqrt (qe e) := by
  by_contra h'
  have h'' : 1 / Real.sqrt (qe e) < τ := not_le.mp h'
  have hσ : 0 < 1 / Real.sqrt (qe e) := one_div_pos.mpr (Real.sqrt_pos.mpr hpos)
  have hτ : 0 < τ := lt_trans hσ h''
  exact not_lt.mpr (exact_null_le he hb h) ((one_div_sqrt_lt_iff hτ hpos).mp h'')

/-- **T4(c) (exact null, `σ` form, converse).** If `qb e = 0` on a unit direction `e`,
`qe e > 0`, and the emulator's conditional `σ_emu(e) = 1/√(qe e)` is below `τ`, then the pair
is INVENTED. (`0 < τ` follows from the hypotheses.)

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." -/
theorem invented_of_exact_null_sigma_lt {c τ : ℝ} {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hb : qb e = 0) (hpos : 0 < qe e) (h : 1 / Real.sqrt (qe e) < τ) :
    Invented c τ qe qb := by
  have hτ : 0 < τ := lt_trans (by positivity) h
  exact invented_of_exact_null he hb ((one_div_sqrt_lt_iff hτ hpos).mp h)

/-- T4(c) at the pre-registered constants: on an exact null of the box, an emulator that is
not INVENTED has conditional `σ_emu(e) ≥ ln 1.5`. -/
theorem exact_null_sigma_ge_pre {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1) (hb : qb e = 0)
    (hpos : 0 < qe e) (h : ¬ Invented cPre τPre qe qb) :
    Real.log (3 / 2) ≤ 1 / Real.sqrt (qe e) :=
  exact_null_sigma_ge he hb hpos h

/-- T4(c), converse, at the pre-registered constants: conditional `σ_emu(e) < ln 1.5` on an
exact null of the box is INVENTED. -/
theorem invented_of_exact_null_sigma_lt_pre {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hb : qb e = 0) (hpos : 0 < qe e) (h : 1 / Real.sqrt (qe e) < Real.log (3 / 2)) :
    Invented cPre τPre qe qb :=
  invented_of_exact_null_sigma_lt he hb hpos h

/-- A remark on the pre-registered numbers, not a claim item. Under the hypotheses of
`exact_null_sigma_ge_pre` the emulator's conditional `σ_emu(e)` exceeds `ln 1.4`, the upper
edge in log units of a ±40% band around the reference; so the emulator's ±1σ interval along a
box-null direction is never contained in that band. This is one reading of the
pre-registration sentence "An emulator may not put R_PICPOC's ±40% band inside 1σ from iron
data."; the theorem states only the inequality `ln 1.4 < σ_emu(e)`. -/
theorem exact_null_sigma_gt_log_band_pre {qe qb : V → ℝ} {e : V} (he : ‖e‖ = 1)
    (hb : qb e = 0) (hpos : 0 < qe e) (h : ¬ Invented cPre τPre qe qb) :
    Real.log (7 / 5) < 1 / Real.sqrt (qe e) :=
  lt_of_lt_of_le (Real.log_lt_log (by norm_num) (by norm_num))
    (exact_null_sigma_ge_pre he hb hpos h)

/-- **T4(c), one dimension: against an exact null the rule is `F_emu ≤ 1/τ²`.** For `0 < c`
and `F_emu ≥ 0`, the one-dimensional pair `(F_emu, F_box = 0)` is neither INVENTED nor LOST
if and only if `F_emu ≤ 1/τ²`. (LOST cannot fire against an exact null.) -/
theorem null_one_dim_not_flagged_iff {c τ Fe : ℝ} (hc : 0 < c) (hFe : 0 ≤ Fe) :
    (¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => 0 * x ^ 2)) ↔
      Fe ≤ 1 / τ ^ 2 := by
  rw [invented_one_dim_iff, lost_one_dim_iff, zero_div, zero_add, not_lt, not_lt]
  constructor
  · exact fun h => h.1
  · intro h
    have h1 : 0 ≤ Fe / c := div_nonneg hFe hc.le
    have h2 : 0 ≤ 1 / τ ^ 2 := by positivity
    exact ⟨h, by linarith⟩

/-- **T4(c), one dimension, `σ` form: against an exact null the rule is `σ_emu ≥ τ`.** For
`0 < c`, `0 < τ` and `F_emu > 0`, the one-dimensional pair `(F_emu, F_box = 0)` is neither
INVENTED nor LOST if and only if `τ ≤ σ_emu = 1/√F_emu`.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." -/
theorem null_one_dim_not_flagged_iff_sigma {c τ Fe : ℝ} (hc : 0 < c) (hτ : 0 < τ)
    (hFe : 0 < Fe) :
    (¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => 0 * x ^ 2)) ↔
      τ ≤ 1 / Real.sqrt Fe := by
  rw [null_one_dim_not_flagged_iff hc hFe.le]
  constructor
  · intro h
    by_contra h'
    exact absurd ((one_div_sqrt_lt_iff hτ hFe).mp (not_le.mp h')) (not_lt.mpr h)
  · intro h
    by_contra h'
    exact absurd ((one_div_sqrt_lt_iff hτ hFe).mpr (not_le.mp h')) (not_lt.mpr h)

/-- T4(c), one dimension, at the pre-registered constants: against an exact null of the box
(`F_box = 0`) an emulator with `F_emu > 0` is neither INVENTED nor LOST if and only if
`σ_emu = 1/√F_emu ≥ ln 1.5`. -/
theorem null_one_dim_not_flagged_iff_sigma_pre {Fe : ℝ} (hFe : 0 < Fe) :
    (¬ Invented cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
        ¬ Lost cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => 0 * x ^ 2)) ↔
      Real.log (3 / 2) ≤ 1 / Real.sqrt Fe :=
  null_one_dim_not_flagged_iff_sigma cPre_pos τPre_pos hFe

-- Non-vacuity of T4(c), forward, at the pre-registered `τ`: `F_emu = 4` on an exact null is
-- not INVENTED (because `4 ≤ 1/(ln 1.5)²`), and the theorem returns exactly that bound.
example : (fun x : ℝ => 4 * x ^ 2) 1 ≤ 1 / τPre ^ 2 :=
  exact_null_le (c := cPre) (qe := fun x : ℝ => 4 * x ^ 2) (qb := fun x : ℝ => 0 * x ^ 2)
    (e := (1 : ℝ)) (by simp) (by simp)
    (by
      rw [invented_one_dim_iff, zero_div, zero_add, not_lt]
      exact four_le_inv_τPre_sq)

-- Non-vacuity of T4(c), `σ` form, on the same pair.
example : τPre ≤ 1 / Real.sqrt ((fun x : ℝ => 4 * x ^ 2) 1) :=
  exact_null_sigma_ge (c := cPre) (qe := fun x : ℝ => 4 * x ^ 2) (qb := fun x : ℝ => 0 * x ^ 2)
    (e := (1 : ℝ))
    (by simp) (by simp) (by norm_num)
    (by
      rw [invented_one_dim_iff, zero_div, zero_add, not_lt]
      exact four_le_inv_τPre_sq)

-- Non-vacuity of T4(c), converse, at the pre-registered `τ`: `F_emu = 10` on an exact null
-- is INVENTED (because `1/(ln 1.5)² ≤ 9 < 10`).
example : Invented cPre τPre (fun x : ℝ => 10 * x ^ 2) (fun _ : ℝ => 0) :=
  invented_of_exact_null (e := (1 : ℝ)) (by simp) rfl
    (lt_of_le_of_lt inv_τPre_sq_le_nine (by norm_num))

-- Non-vacuity of the `σ` converse on the same pair: `σ_emu = 1/√10 < ln 1.5`.
example : Invented cPre τPre (fun x : ℝ => 10 * x ^ 2) (fun _ : ℝ => 0) := by
  refine invented_of_exact_null_sigma_lt (e := (1 : ℝ)) (by simp) rfl (by norm_num) ?_
  show 1 / Real.sqrt (10 * (1 : ℝ) ^ 2) < τPre
  rw [one_pow, mul_one]
  exact (one_div_sqrt_lt_iff τPre_pos (by norm_num)).mpr
    (lt_of_le_of_lt inv_τPre_sq_le_nine (by norm_num))

-- The rule against an exact null at the pre-registered constants: `F_emu = 4`, `F_box = 0`
-- has `σ_emu = 1/2 ≥ ln 1.5`, so it is neither INVENTED nor LOST.
example : ¬ Invented cPre τPre (fun x : ℝ => 4 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 4 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) := by
  refine (null_one_dim_not_flagged_iff_sigma_pre (by norm_num)).mpr ?_
  have h2 : Real.sqrt 4 = 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num]
    exact Real.sqrt_sq (by norm_num)
  rw [h2]
  exact τPre_le_half

end ExactNull

/-! ### T4(c) for Jacobians, and the rule restricted to the null line -/

section ExactNullFisher

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T4(c) for Jacobians.** Let `e` be a unit direction annihilated by the box Jacobian,
`J e = 0` (the box observables do not respond to `e` at all), and let `0 < τ`. If the pair of
Fisher forms is not INVENTED then `‖J̃ e‖ ≤ 1/τ`; equivalently, when `J̃ e ≠ 0`, the
emulator's conditional `σ_emu(e) = 1/‖J̃ e‖` is at least `τ` (`fisher_exact_null_sigma_ge`).

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." -/
theorem fisher_exact_null_norm_le {c τ : ℝ} (hτ : 0 < τ) (Je Jb : V →L[ℝ] W) {e : V}
    (he : ‖e‖ = 1) (hb : Jb e = 0) (h : ¬ Invented c τ (fisherForm Je) (fisherForm Jb)) :
    ‖Je e‖ ≤ 1 / τ := by
  have h0 : fisherForm Jb e = 0 := by simp [fisherForm, hb]
  have h1 : ‖Je e‖ ^ 2 ≤ 1 / τ ^ 2 :=
    exact_null_le (qe := fisherForm Je) (qb := fisherForm Jb) he h0 h
  have h2 : (1 / τ) ^ 2 = 1 / τ ^ 2 := by rw [one_div_pow]
  have h3 : 0 ≤ 1 / τ := by positivity
  exact (sq_le_sq₀ (norm_nonneg _) h3).mp (h1.trans_eq h2.symm)

/-- **T4(c) for Jacobians, `σ` form.** With `J e = 0`, `‖e‖ = 1` and `J̃ e ≠ 0`: if the pair
of Fisher forms is not INVENTED then `τ ≤ 1/‖J̃ e‖ = σ_emu(e)`. (No sign hypothesis on `τ`: for
`τ ≤ 0` the conclusion holds because `σ_emu(e) > 0`.) -/
theorem fisher_exact_null_sigma_ge {c τ : ℝ} (Je Jb : V →L[ℝ] W) {e : V}
    (he : ‖e‖ = 1) (hb : Jb e = 0) (hne : Je e ≠ 0)
    (h : ¬ Invented c τ (fisherForm Je) (fisherForm Jb)) : τ ≤ 1 / ‖Je e‖ := by
  have hpos : 0 < ‖Je e‖ := norm_pos_iff.mpr hne
  rcases le_or_gt τ 0 with hτ | hτ
  · exact hτ.trans (by positivity)
  · have h1 := fisher_exact_null_norm_le hτ Je Jb he hb h
    rw [le_div_iff₀ hpos]
    have h2 := mul_le_mul_of_nonneg_left h1 hτ.le
    have h3 : τ * (1 / τ) = 1 := by field_simp
    linarith

/-- Along the line through a unit vector `e`, isometrically parametrised by `t ↦ t • e`, a
Fisher form is the one-dimensional form `t ↦ (‖J e‖²)·t²`. -/
theorem fisherForm_comp_toSpanSingleton (J : V →L[ℝ] W) {e : V} (he : ‖e‖ = 1) :
    fisherForm J ∘ LinearIsometry.toSpanSingleton ℝ V he =
      fun t : ℝ => fisherForm J e * t ^ 2 := by
  funext t
  simp [fisherForm, LinearIsometry.toSpanSingleton_apply, norm_smul, mul_pow, mul_comm]

/-- **T4(c), the rule restricted to the null line.** Let `e` be a unit direction with
`J e = 0`. The INVENTED rule applied to the two Fisher forms restricted to the line `ℝ·e`
(pulled back along the isometry `t ↦ t • e`) fires if and only if `‖J̃ e‖² > 1/τ²`. So for an
exact null checked on its own the rule is exactly "emulator information along `e` above one
range-width's worth". No hypothesis on `c` or `τ`.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." -/
theorem fisher_null_line_invented_iff (Je Jb : V →L[ℝ] W) {e : V} (he : ‖e‖ = 1)
    (hb : Jb e = 0) (c τ : ℝ) :
    Invented c τ (fisherForm Je ∘ LinearIsometry.toSpanSingleton ℝ V he)
        (fisherForm Jb ∘ LinearIsometry.toSpanSingleton ℝ V he) ↔
      1 / τ ^ 2 < fisherForm Je e := by
  have h0 : fisherForm Jb e = 0 := by simp [fisherForm, hb]
  rw [fisherForm_comp_toSpanSingleton, fisherForm_comp_toSpanSingleton, invented_one_dim_iff,
    h0, zero_div, zero_add]

/-- **T4(c), the rule restricted to the null line, `σ` form.** With `J e = 0`, `‖e‖ = 1`,
`0 < τ` and `J̃ e ≠ 0`, the INVENTED rule restricted to the line `ℝ·e` fires if and only if
the emulator's conditional `σ_emu(e) = 1/√(eᵀ F_emu e)` is below `τ`.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." and "Exact nulls,
checked individually: INVENTED if σ_emu(e_R) < σ_f." -/
theorem fisher_null_line_invented_iff_sigma {c τ : ℝ} (hτ : 0 < τ) (Je Jb : V →L[ℝ] W)
    {e : V} (he : ‖e‖ = 1) (hb : Jb e = 0) (hne : Je e ≠ 0) :
    Invented c τ (fisherForm Je ∘ LinearIsometry.toSpanSingleton ℝ V he)
        (fisherForm Jb ∘ LinearIsometry.toSpanSingleton ℝ V he) ↔
      1 / Real.sqrt (fisherForm Je e) < τ := by
  have hpos : 0 < fisherForm Je e := by
    have : 0 < ‖Je e‖ := norm_pos_iff.mpr hne
    simp only [fisherForm_apply]
    positivity
  rw [fisher_null_line_invented_iff Je Jb he hb, one_div_sqrt_lt_iff hτ hpos]

/-- On the null line the mirror flag never fires: with `J e = 0`, `‖e‖ = 1` and `0 < c`, the
pair of Fisher forms restricted to the line `ℝ·e` is not LOST. So on an exact null checked on
its own, the whole rule (INVENTED or LOST) reduces to the INVENTED test of
`fisher_null_line_invented_iff`. -/
theorem fisher_null_line_not_lost {c τ : ℝ} (hc : 0 < c) (Je Jb : V →L[ℝ] W) {e : V}
    (he : ‖e‖ = 1) (hb : Jb e = 0) :
    ¬ Lost c τ (fisherForm Je ∘ LinearIsometry.toSpanSingleton ℝ V he)
        (fisherForm Jb ∘ LinearIsometry.toSpanSingleton ℝ V he) := by
  have h0 : fisherForm Jb e = 0 := by simp [fisherForm, hb]
  have h1 : 0 ≤ fisherForm Je e / c := div_nonneg (fisherForm_nonneg Je e) hc.le
  have h2 : 0 ≤ 1 / τ ^ 2 := by positivity
  rw [fisherForm_comp_toSpanSingleton, fisherForm_comp_toSpanSingleton, lost_one_dim_iff, h0,
    not_lt]
  linarith

/-- **T4(c), the whole rule restricted to the null line, `σ` form.** With `J e = 0`,
`‖e‖ = 1`, `0 < c`, `0 < τ` and `J̃ e ≠ 0`: the pair of Fisher forms restricted to the line
`ℝ·e` is neither INVENTED nor LOST if and only if `τ ≤ σ_emu(e) = 1/√(eᵀ F_emu e)`.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f." -/
theorem fisher_null_line_not_flagged_iff_sigma {c τ : ℝ} (hc : 0 < c) (hτ : 0 < τ)
    (Je Jb : V →L[ℝ] W) {e : V} (he : ‖e‖ = 1) (hb : Jb e = 0) (hne : Je e ≠ 0) :
    (¬ Invented c τ (fisherForm Je ∘ LinearIsometry.toSpanSingleton ℝ V he)
          (fisherForm Jb ∘ LinearIsometry.toSpanSingleton ℝ V he) ∧
        ¬ Lost c τ (fisherForm Je ∘ LinearIsometry.toSpanSingleton ℝ V he)
          (fisherForm Jb ∘ LinearIsometry.toSpanSingleton ℝ V he)) ↔
      τ ≤ 1 / Real.sqrt (fisherForm Je e) := by
  rw [fisher_null_line_invented_iff_sigma hτ Je Jb he hb hne, not_lt]
  exact ⟨fun h => h.1, fun h => ⟨h, fisher_null_line_not_lost hc Je Jb he hb⟩⟩

-- Non-vacuity of T4(c) for Jacobians, in the Euclidean plane with `τ = 1`: the box sees only
-- the first coordinate (`J = proj₀`), the emulator only the second (`J̃ = proj₁`), so `e₂` is
-- an exact null of the box. The pair is not INVENTED, and the theorem gives
-- `τ = 1 ≤ 1/‖J̃ e₂‖`.
example : (1 : ℝ) ≤ 1 / ‖(EuclideanSpace.proj (1 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)
    (EuclideanSpace.single (1 : Fin 2) (1 : ℝ))‖ := by
  refine fisher_exact_null_sigma_ge (c := cPre)
    (EuclideanSpace.proj (1 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)
    (EuclideanSpace.proj (0 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)
    (by simp) (by simp) (by simp) ?_
  rw [not_invented_iff]
  intro x
  have hn : ‖x‖ ^ 2 = x 0 ^ 2 + x 1 ^ 2 := by
    rw [EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_two]
  have h1 : 0 ≤ x 0 ^ 2 / cPre := div_nonneg (sq_nonneg _) cPre_pos.le
  have h2 : 0 ≤ x 0 ^ 2 := sq_nonneg _
  simp only [fisherForm_apply, PiLp.proj_apply, Real.norm_eq_abs, sq_abs, hn]
  simp only [one_pow, div_one]
  linarith

end ExactNullFisher

/-! ## T4(d): the tight regime -/

section Tight

variable {V : Type*} [NormedAddCommGroup V]

/-- **T4(d) (tight regime, sufficient side: the sandwich).** If `0 < c` and
`c·F_box ⪯ F_emu ⪯ F_box/c` in the Loewner order (pointwise on the forms:
`c * qb x ≤ qe x` and `qe x ≤ qb x / c` for every `x`), then the pair is neither INVENTED nor
LOST, for every `τ`. In directions where both forms are positive the hypothesis reads
`σ_emu/σ_box ∈ [√c, 1/√c]`, which is `[0.8, 1.25]` for `c = 0.64`.

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]." This is the half "ratio inside the interval implies pass"; it
holds at every `F_box`, not only in the tight regime.

Changed vs target: `0 < c` is made explicit (the target leaves the sign of `c` unsaid). For
arbitrary real-valued forms it cannot be dropped: with `c = −2` the statement fails (see the
example after `not_flagged_of_sandwich_pre`). The forms themselves need no hypothesis. -/
theorem not_flagged_of_sandwich {c τ : ℝ} (hc : 0 < c) {qe qb : V → ℝ}
    (h : ∀ x, c * qb x ≤ qe x ∧ qe x ≤ qb x / c) :
    ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb := by
  constructor
  · rw [not_invented_iff]
    intro x
    have h1 := (h x).2
    have h2 : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
    linarith
  · rw [not_lost_iff]
    intro x
    have h1 : qb x ≤ qe x / c := by
      rw [le_div_iff₀ hc, mul_comm]
      exact (h x).1
    have h2 : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
    linarith

/-- T4(d), sandwich, at the pre-registered constants. -/
theorem not_flagged_of_sandwich_pre {qe qb : V → ℝ}
    (h : ∀ x, cPre * qb x ≤ qe x ∧ qe x ≤ qb x / cPre) :
    ¬ Invented cPre τPre qe qb ∧ ¬ Lost cPre τPre qe qb :=
  not_flagged_of_sandwich cPre_pos h

-- Non-vacuity of the sandwich at the pre-registered constants: `F_emu/F_box = 3/4`.
example : ¬ Invented cPre τPre (fun x : ℝ => 3 * x ^ 2) (fun x : ℝ => 4 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 3 * x ^ 2) (fun x : ℝ => 4 * x ^ 2) :=
  not_flagged_of_sandwich_pre (fun x => by
    have hx : 0 ≤ x ^ 2 := sq_nonneg x
    have hc : cPre = 16 / 25 := rfl
    rw [hc]
    constructor
    · nlinarith
    · rw [le_div_iff₀ (by norm_num)]
      nlinarith)

-- `0 < c` cannot be dropped from the sandwich: with `c = −2`, `τ = 1`, `qe x = −3x²` and
-- `qb x = 3x²` the two pointwise inequalities hold and LOST fires.
example : (∀ x : ℝ, (-2 : ℝ) * (3 * x ^ 2) ≤ -3 * x ^ 2 ∧ -3 * x ^ 2 ≤ 3 * x ^ 2 / (-2)) ∧
    Lost (-2) 1 (fun x : ℝ => -3 * x ^ 2) (fun x : ℝ => 3 * x ^ 2) := by
  constructor
  · intro x
    have hx : 0 ≤ x ^ 2 := sq_nonneg x
    constructor <;> linarith
  · rw [lost_one_dim_iff]
    norm_num

/-- Real-number core of the ratio bounds: `e`, `b` play `F_emu`, `F_box` along one unit
direction and `s` plays `1/τ²`. -/
theorem ratio_bounds_core {c s e b : ℝ} (hc : 0 < c) (hb : 0 < b)
    (h1 : e ≤ b / c + s) (h2 : b ≤ e / c + s) :
    c - c * s / b ≤ e / b ∧ e / b ≤ 1 / c + s / b := by
  constructor
  · rw [le_div_iff₀ hb, sub_mul, div_mul_cancel₀ _ hb.ne']
    have h3 : b * c ≤ (e / c + s) * c := mul_le_mul_of_nonneg_right h2 hc.le
    rw [add_mul, div_mul_cancel₀ _ hc.ne'] at h3
    linarith
  · rw [div_le_iff₀ hb, add_mul, div_mul_cancel₀ _ hb.ne']
    have h3 : 1 / c * b = b / c := by ring
    linarith

/-- **T4(d) (tight regime, necessary side, directional form).** Let `0 < c` and let `x` be a
unit direction with `qb x > 0`. If the pair is neither INVENTED nor LOST then

`c − c/(τ²·qb x) ≤ qe x / qb x ≤ 1/c + 1/(τ²·qb x)`.

The corrections `c/(τ²·qb x)` and `1/(τ²·qb x)` are the contribution of the slack `I/τ²`.
They vanish as `qb x → ∞` (`tendsto_ratio_lower`, `tendsto_ratio_upper`), which leaves
`[c, 1/c]` for the information ratio, that is `[√c, 1/√c]` for `σ_emu/σ_box`. At finite
`qb x` (and `τ ≠ 0`) the interval is strictly wider than `[c, 1/c]`. In one dimension, for
`c ≤ 1` and `τ > 0`, its upper end point is attained by a passing emulator
(`sigma_ratio_lt_at_boundary`), and so is its lower end point when `τ²·qb x > 1`
(`sigma_ratio_gt_at_boundary`).

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]."

Changed vs target: the target states this in one dimension (`ratio_bounds_one_dim`); this is
the same bound along any unit direction of any normed space. `0 < c` and `qb x > 0` are made
explicit. -/
theorem ratio_bounds_of_not_flagged {c τ : ℝ} (hc : 0 < c) {qe qb : V → ℝ} {x : V}
    (hx : ‖x‖ = 1) (hb : 0 < qb x) (hI : ¬ Invented c τ qe qb) (hL : ¬ Lost c τ qe qb) :
    c - c / (τ ^ 2 * qb x) ≤ qe x / qb x ∧ qe x / qb x ≤ 1 / c + 1 / (τ ^ 2 * qb x) := by
  have h1 := not_invented_iff.mp hI x
  have h2 := not_lost_iff.mp hL x
  rw [hx, one_pow] at h1 h2
  have h := ratio_bounds_core hc hb h1 h2
  have e1 : c / (τ ^ 2 * qb x) = c * (1 / τ ^ 2) / qb x := by ring
  have e2 : 1 / (τ ^ 2 * qb x) = 1 / τ ^ 2 / qb x := by ring
  rw [e1, e2]
  exact h

-- Non-vacuity of the directional form in the Euclidean plane at the pre-registered constants:
-- `F_emu = diag(3, 1)`, `F_box = diag(4, 1)`, unit direction `e₁`, where `F_emu/F_box = 3/4`.
example : cPre - cPre / (τPre ^ 2 * 4) ≤ (3 : ℝ) / 4 ∧
    (3 : ℝ) / 4 ≤ 1 / cPre + 1 / (τPre ^ 2 * 4) := by
  have hsand : ∀ x : EuclideanSpace ℝ (Fin 2),
      cPre * (4 * x 0 ^ 2 + x 1 ^ 2) ≤ 3 * x 0 ^ 2 + x 1 ^ 2 ∧
        3 * x 0 ^ 2 + x 1 ^ 2 ≤ (4 * x 0 ^ 2 + x 1 ^ 2) / cPre := by
    intro x
    have h0 : 0 ≤ x 0 ^ 2 := sq_nonneg _
    have h1 : 0 ≤ x 1 ^ 2 := sq_nonneg _
    have hc : cPre = 16 / 25 := rfl
    rw [hc]
    constructor
    · nlinarith
    · rw [le_div_iff₀ (by norm_num)]
      nlinarith
  have hnf := not_flagged_of_sandwich_pre
    (qe := fun x : EuclideanSpace ℝ (Fin 2) => 3 * x 0 ^ 2 + x 1 ^ 2)
    (qb := fun x : EuclideanSpace ℝ (Fin 2) => 4 * x 0 ^ 2 + x 1 ^ 2) hsand
  have h := ratio_bounds_of_not_flagged (x := EuclideanSpace.single (0 : Fin 2) (1 : ℝ))
    cPre_pos (by simp) (by simp) hnf.1 hnf.2
  simpa using h

/-- **T4(d), one dimension, exact form.** For `0 < c` and `F_box > 0`, the one-dimensional
pair `(F_emu, F_box)` is neither INVENTED nor LOST if and only if
`c − c/(τ²·F_box) ≤ F_emu/F_box ≤ 1/c + 1/(τ²·F_box)`. So in one dimension the two ratio
bounds are not only necessary but are the rule itself. -/
theorem not_flagged_one_dim_iff {c τ Fe Fb : ℝ} (hc : 0 < c) (hFb : 0 < Fb) :
    (¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ↔
      (c - c / (τ ^ 2 * Fb) ≤ Fe / Fb ∧ Fe / Fb ≤ 1 / c + 1 / (τ ^ 2 * Fb)) := by
  rw [lost_one_dim_iff, invented_one_dim_iff, not_lt, not_lt]
  have e1 : c / (τ ^ 2 * Fb) = c * (1 / τ ^ 2) / Fb := by ring
  have e2 : 1 / (τ ^ 2 * Fb) = 1 / τ ^ 2 / Fb := by ring
  rw [e1, e2]
  constructor
  · rintro ⟨h1, h2⟩
    exact ratio_bounds_core hc hFb h1 h2
  · rintro ⟨h1, h2⟩
    constructor
    · rw [div_le_iff₀ hFb, add_mul, div_mul_cancel₀ _ hFb.ne'] at h2
      have h3 : 1 / c * Fb = Fb / c := by ring
      linarith
    · rw [le_div_iff₀ hFb, sub_mul, div_mul_cancel₀ _ hFb.ne'] at h1
      rw [← sub_le_iff_le_add, le_div_iff₀ hc]
      linarith

/-- **T4(d) (tight regime, necessary side, one dimension).** For `0 < c` and `F_box > 0`: if
the one-dimensional pair `(F_emu, F_box)` (forms `x ↦ F·x²` on `ℝ`) is neither INVENTED nor
LOST, then `c − c/(τ²·F_box) ≤ F_emu/F_box ≤ 1/c + 1/(τ²·F_box)`.

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]."

Changed vs target: `0 < c` and `F_box > 0` are made explicit; the target leaves them unsaid.
`F_box > 0` is needed for the ratio `F_emu/F_box` to exist (at `F_box = 0` Lean's `x/0 = 0`
would turn the lower bound into the false statement `c ≤ 0`). The converse also holds
(`not_flagged_one_dim_iff`). -/
theorem ratio_bounds_one_dim {c τ Fe Fb : ℝ} (hc : 0 < c) (hFb : 0 < Fb)
    (hI : ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2))
    (hL : ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) :
    c - c / (τ ^ 2 * Fb) ≤ Fe / Fb ∧ Fe / Fb ≤ 1 / c + 1 / (τ ^ 2 * Fb) :=
  (not_flagged_one_dim_iff hc hFb).mp ⟨hI, hL⟩

-- Non-vacuity of the ratio bounds: `c = 0.64`, `τ = 1`, `F_emu = 3`, `F_box = 4`.
example : (16 / 25 : ℝ) - 16 / 25 / (1 ^ 2 * 4) ≤ 3 / 4 ∧
    (3 / 4 : ℝ) ≤ 1 / (16 / 25) + 1 / (1 ^ 2 * 4) :=
  ratio_bounds_one_dim (c := 16 / 25) (τ := 1) (Fe := 3) (Fb := 4) (by norm_num) (by norm_num)
    (by rw [invented_one_dim_iff]; norm_num) (by rw [lost_one_dim_iff]; norm_num)

/-- **T4(d), limit of the lower ratio bound.** `c − c/(τ²·F) → c` as `F → ∞`. -/
theorem tendsto_ratio_lower (c τ : ℝ) :
    Tendsto (fun F : ℝ => c - c / (τ ^ 2 * F)) atTop (𝓝 c) := by
  have h : Tendsto (fun F : ℝ => c - c / τ ^ 2 * F⁻¹) atTop (𝓝 (c - c / τ ^ 2 * 0)) :=
    tendsto_const_nhds.sub (tendsto_inv_atTop_zero.const_mul _)
  rw [mul_zero, sub_zero] at h
  refine h.congr fun F => ?_
  ring

/-- **T4(d), limit of the upper ratio bound.** `1/c + 1/(τ²·F) → 1/c` as `F → ∞`. -/
theorem tendsto_ratio_upper (c τ : ℝ) :
    Tendsto (fun F : ℝ => 1 / c + 1 / (τ ^ 2 * F)) atTop (𝓝 (1 / c)) := by
  have h : Tendsto (fun F : ℝ => 1 / c + 1 / τ ^ 2 * F⁻¹) atTop (𝓝 (1 / c + 1 / τ ^ 2 * 0)) :=
    tendsto_const_nhds.add (tendsto_inv_atTop_zero.const_mul _)
  rw [mul_zero, add_zero] at h
  refine h.congr fun F => ?_
  ring

/-! ### The `σ` reading of T4(d)

With conditional `σ = 1/√F`, the ratio `σ_emu/σ_box` is `(1/√F_emu)/(1/√F_box)`. -/

/-- `σ_emu/σ_box`, written with `σ = 1/√F`, equals `1/√(F_emu/F_box)`. -/
theorem sigma_ratio_eq {Fe Fb : ℝ} (hFe : 0 < Fe) (hFb : 0 < Fb) :
    (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) = 1 / Real.sqrt (Fe / Fb) := by
  rw [Real.sqrt_div hFe.le]
  have h1 : Real.sqrt Fe ≠ 0 := (Real.sqrt_pos.mpr hFe).ne'
  have h2 : Real.sqrt Fb ≠ 0 := (Real.sqrt_pos.mpr hFb).ne'
  field_simp

/-- `σ_emu/σ_box`, written with `σ = 1/√F`, equals `√(F_box/F_emu)`. -/
theorem sigma_ratio_eq_sqrt {Fe Fb : ℝ} (hFe : 0 < Fe) (hFb : 0 < Fb) :
    (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) = Real.sqrt (Fb / Fe) := by
  rw [Real.sqrt_div hFb.le]
  have h1 : Real.sqrt Fe ≠ 0 := (Real.sqrt_pos.mpr hFe).ne'
  have h2 : Real.sqrt Fb ≠ 0 := (Real.sqrt_pos.mpr hFb).ne'
  field_simp

/-- The lower ratio bound is positive once `τ²·F > 1`, so its square root below is genuine. -/
theorem ratio_lower_pos {c τ F : ℝ} (hc : 0 < c) (hT : 1 < τ ^ 2 * F) :
    0 < c - c / (τ ^ 2 * F) := by
  have h0 : 0 < τ ^ 2 * F := by linarith
  have h1 : c / (τ ^ 2 * F) < c := by
    rw [div_lt_iff₀ h0]
    nlinarith
  linarith

/-- At every finite `F` with `τ²·F > 1` the two `σ` bounds of T4(d) lie strictly outside
`[√c, 1/√c]`: `1/√(1/c + 1/(τ²·F)) < √c` and `1/√c < 1/√(c − c/(τ²·F))`. So the bounds allow
strictly more than `[√c, 1/√c]` at finite `F` and reach that interval only in the limit. -/
theorem sigma_bounds_strict {c τ F : ℝ} (hc : 0 < c) (hT : 1 < τ ^ 2 * F) :
    1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * F)) < Real.sqrt c ∧
      1 / Real.sqrt c < 1 / Real.sqrt (c - c / (τ ^ 2 * F)) := by
  have h0 : 0 < τ ^ 2 * F := by linarith
  have hpos : 0 < 1 / (τ ^ 2 * F) := by positivity
  have hcpos : 0 < c / (τ ^ 2 * F) := by positivity
  have hlow : 0 < c - c / (τ ^ 2 * F) := ratio_lower_pos hc hT
  have hinv : 0 < 1 / c := by positivity
  constructor
  · have h1 : Real.sqrt (1 / c) < Real.sqrt (1 / c + 1 / (τ ^ 2 * F)) :=
      Real.sqrt_lt_sqrt hinv.le (by linarith)
    have h2 : 0 < Real.sqrt (1 / c) := Real.sqrt_pos.mpr hinv
    have h3 : 1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * F)) < 1 / Real.sqrt (1 / c) :=
      one_div_lt_one_div_of_lt h2 h1
    have e : 1 / Real.sqrt (1 / c) = Real.sqrt c := by
      rw [one_div, one_div, Real.sqrt_inv, inv_inv]
    rw [e] at h3
    exact h3
  · have h1 : Real.sqrt (c - c / (τ ^ 2 * F)) < Real.sqrt c :=
      Real.sqrt_lt_sqrt hlow.le (by linarith)
    exact one_div_lt_one_div_of_lt (Real.sqrt_pos.mpr hlow) h1

/-- Real-number core of the `σ` bounds: `e`, `b` play `F_emu`, `F_box` along one unit
direction and `s` plays `1/τ²`; `s < b` says `τ²·F_box > 1`. -/
theorem sigma_bounds_core {c s e b : ℝ} (hc : 0 < c) (hs : 0 ≤ s) (hT : s < b)
    (h1 : e ≤ b / c + s) (h2 : b ≤ e / c + s) :
    0 < e ∧ 1 / Real.sqrt (1 / c + s / b) ≤ (1 / Real.sqrt e) / (1 / Real.sqrt b) ∧
      (1 / Real.sqrt e) / (1 / Real.sqrt b) ≤ 1 / Real.sqrt (c - c * s / b) := by
  have hb : 0 < b := lt_of_le_of_lt hs hT
  have he : 0 < e := by
    have h3 : (b - s) * c ≤ e := by
      rw [← le_div_iff₀ hc]
      linarith
    have h4 : 0 < (b - s) * c := mul_pos (by linarith) hc
    linarith
  obtain ⟨hL, hU⟩ := ratio_bounds_core hc hb h1 h2
  have hLpos : 0 < c - c * s / b := by
    have e1 : c - c * s / b = c * (b - s) / b := by
      field_simp
    rw [e1]
    exact div_pos (mul_pos hc (by linarith)) hb
  have hr : 0 < e / b := div_pos he hb
  rw [sigma_ratio_eq he hb]
  refine ⟨he, ?_, ?_⟩
  · exact one_div_le_one_div_of_le (Real.sqrt_pos.mpr hr) (Real.sqrt_le_sqrt hU)
  · exact one_div_le_one_div_of_le (Real.sqrt_pos.mpr hLpos) (Real.sqrt_le_sqrt hL)

/-- **T4(d) (`σ` reading, directional form).** Let `0 < c` and let `x` be a unit direction
with `τ²·qb x > 1` (the box's conditional `σ_box(x) = 1/√(qb x)` is below `|τ|`; in
particular `τ ≠ 0` and `qb x > 0`). If the pair is neither INVENTED nor LOST then `qe x > 0` and

`1/√(1/c + 1/(τ²·qb x)) ≤ σ_emu(x)/σ_box(x) ≤ 1/√(c − c/(τ²·qb x))`,

where `σ_emu(x)/σ_box(x) = (1/√(qe x))/(1/√(qb x))`. Both square roots are of positive
numbers (`ratio_lower_pos`). The two bounds tend to `√c` and `1/√c` as `qb x → ∞`
(`tendsto_sigma_lower`, `tendsto_sigma_upper`); at finite `qb x` they are strictly outside
`[√c, 1/√c]` (`sigma_bounds_strict`).

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]." -/
theorem sigma_ratio_bounds_of_not_flagged {c τ : ℝ} (hc : 0 < c) {qe qb : V → ℝ} {x : V}
    (hx : ‖x‖ = 1) (hT : 1 < τ ^ 2 * qb x) (hI : ¬ Invented c τ qe qb)
    (hL : ¬ Lost c τ qe qb) :
    0 < qe x ∧
      1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * qb x)) ≤
        (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) ∧
      (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) ≤
        1 / Real.sqrt (c - c / (τ ^ 2 * qb x)) := by
  have hτ0 : τ ≠ 0 := by
    rintro rfl
    norm_num at hT
  have hτ2 : 0 < τ ^ 2 := by positivity
  have h1 := not_invented_iff.mp hI x
  have h2 := not_lost_iff.mp hL x
  rw [hx, one_pow] at h1 h2
  have hT' : 1 / τ ^ 2 < qb x := by
    rw [div_lt_iff₀ hτ2, mul_comm]
    exact hT
  have h := sigma_bounds_core hc (by positivity) hT' h1 h2
  have e1 : c / (τ ^ 2 * qb x) = c * (1 / τ ^ 2) / qb x := by ring
  have e2 : 1 / (τ ^ 2 * qb x) = 1 / τ ^ 2 / qb x := by ring
  rw [e1, e2]
  exact h

/-- **T4(d) (`σ` reading, one dimension).** For `0 < c` and `τ²·F_box > 1`: if the
one-dimensional pair `(F_emu, F_box)` is neither INVENTED nor LOST then `F_emu > 0` and

`1/√(1/c + 1/(τ²·F_box)) ≤ σ_emu/σ_box ≤ 1/√(c − c/(τ²·F_box))`,

with `σ_emu/σ_box = (1/√F_emu)/(1/√F_box) = √(F_box/F_emu)` (`sigma_ratio_eq_sqrt`).

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]." -/
theorem sigma_ratio_bounds_one_dim {c τ Fe Fb : ℝ} (hc : 0 < c) (hT : 1 < τ ^ 2 * Fb)
    (hI : ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2))
    (hL : ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) :
    0 < Fe ∧
      1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * Fb)) ≤ (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
      (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤ 1 / Real.sqrt (c - c / (τ ^ 2 * Fb)) := by
  have h := sigma_ratio_bounds_of_not_flagged (x := (1 : ℝ)) hc (by simp)
    (by simpa using hT) hI hL
  simpa using h

-- Non-vacuity of the `σ` bounds at the pre-registered constants: `F_emu = F_box = 900`
-- (a perfect emulator, and `τ²·900 ≥ 100 > 1` because `ln 1.5 ≥ 1/3`).
example : 0 < (900 : ℝ) ∧
    1 / Real.sqrt (1 / cPre + 1 / (τPre ^ 2 * 900)) ≤
      (1 / Real.sqrt 900) / (1 / Real.sqrt 900) ∧
    (1 / Real.sqrt 900) / (1 / Real.sqrt 900) ≤
      1 / Real.sqrt (cPre - cPre / (τPre ^ 2 * 900)) :=
  sigma_ratio_bounds_one_dim cPre_pos (by nlinarith [third_le_τPre, τPre_pos])
    (perfect_not_flagged_pre (q := fun x : ℝ => 900 * x ^ 2) (fun x => by positivity)).1
    (perfect_not_flagged_pre (q := fun x : ℝ => 900 * x ^ 2) (fun x => by positivity)).2

/-- The bounds of `sigma_ratio_bounds_one_dim` with `σ_emu/σ_box` written as `√(F_box/F_emu)`:
for `0 < c` and `τ²·F_box > 1`, a one-dimensional pair that is neither INVENTED nor LOST has
`F_emu > 0` and `1/√(1/c + 1/(τ²·F_box)) ≤ √(F_box/F_emu) ≤ 1/√(c − c/(τ²·F_box))`. -/
theorem sqrt_ratio_bounds_one_dim {c τ Fe Fb : ℝ} (hc : 0 < c) (hT : 1 < τ ^ 2 * Fb)
    (hI : ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2))
    (hL : ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) :
    0 < Fe ∧ 1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * Fb)) ≤ Real.sqrt (Fb / Fe) ∧
      Real.sqrt (Fb / Fe) ≤ 1 / Real.sqrt (c - c / (τ ^ 2 * Fb)) := by
  obtain ⟨h0, h1, h2⟩ := sigma_ratio_bounds_one_dim hc hT hI hL
  have hFb : 0 < Fb := by
    by_contra h
    have h3 := mul_nonpos_of_nonneg_of_nonpos (sq_nonneg τ) (not_lt.mp h)
    linarith
  rw [sigma_ratio_eq_sqrt h0 hFb] at h1 h2
  exact ⟨h0, h1, h2⟩

/-- **T4(d) (`σ` reading, one dimension, exact form).** For `0 < c`, `F_emu > 0` and
`τ²·F_box > 1`, the one-dimensional pair is neither INVENTED nor LOST if and only if

`1/√(1/c + 1/(τ²·F_box)) ≤ σ_emu/σ_box ≤ 1/√(c − c/(τ²·F_box))`,

with `σ_emu/σ_box = (1/√F_emu)/(1/√F_box)`. So in this regime the rule IS the statement that
`σ_emu/σ_box` lies in an interval; its end points are strictly outside `[√c, 1/√c]`
(`sigma_bounds_strict`) and tend to `√c` and `1/√c` as `F_box → ∞` (`tendsto_sigma_lower`,
`tendsto_sigma_upper`). (`F_emu > 0` keeps `σ_emu` a genuine number; a pair that is not
flagged has `F_emu > 0` anyway, by `sigma_ratio_bounds_one_dim`.)

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]." -/
theorem not_flagged_one_dim_iff_sigma {c τ Fe Fb : ℝ} (hc : 0 < c) (hFe : 0 < Fe)
    (hT : 1 < τ ^ 2 * Fb) :
    (¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ↔
      (1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * Fb)) ≤ (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
        (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤ 1 / Real.sqrt (c - c / (τ ^ 2 * Fb))) := by
  have hFb : 0 < Fb := by
    by_contra h
    have h3 := mul_nonpos_of_nonneg_of_nonpos (sq_nonneg τ) (not_lt.mp h)
    linarith
  have h0 : 0 < τ ^ 2 * Fb := by linarith
  have hlow : 0 < c - c / (τ ^ 2 * Fb) := ratio_lower_pos hc hT
  have hr : 0 < Fe / Fb := div_pos hFe hFb
  have hup : 0 < 1 / c + 1 / (τ ^ 2 * Fb) := by positivity
  constructor
  · rintro ⟨hI, hL⟩
    exact (sigma_ratio_bounds_one_dim hc hT hI hL).2
  · rintro ⟨h1, h2⟩
    rw [sigma_ratio_eq hFe hFb] at h1 h2
    have hsr : 0 < Real.sqrt (Fe / Fb) := Real.sqrt_pos.mpr hr
    have hsU : 0 < Real.sqrt (1 / c + 1 / (τ ^ 2 * Fb)) := Real.sqrt_pos.mpr hup
    have hsL : 0 < Real.sqrt (c - c / (τ ^ 2 * Fb)) := Real.sqrt_pos.mpr hlow
    have a1 : Real.sqrt (Fe / Fb) ≤ Real.sqrt (1 / c + 1 / (τ ^ 2 * Fb)) :=
      (one_div_le_one_div hsU hsr).mp h1
    have a2 : Real.sqrt (c - c / (τ ^ 2 * Fb)) ≤ Real.sqrt (Fe / Fb) :=
      (one_div_le_one_div hsr hsL).mp h2
    have b1 : Fe / Fb ≤ 1 / c + 1 / (τ ^ 2 * Fb) := (Real.sqrt_le_sqrt_iff hup.le).mp a1
    have b2 : c - c / (τ ^ 2 * Fb) ≤ Fe / Fb := (Real.sqrt_le_sqrt_iff hr.le).mp a2
    exact (not_flagged_one_dim_iff hc hFb).mpr ⟨b2, b1⟩

/-- T4(d), `σ` reading, one dimension, exact form, at the pre-registered constants
`c = 0.64`, `τ = ln 1.5`. The two end points tend to `0.8` and `1.25`
(`tendsto_sigma_lower_pre`, `tendsto_sigma_upper_pre`) and are strictly outside `[0.8, 1.25]`
at every finite `F_box` (`sigma_bounds_strict_pre`). -/
theorem not_flagged_one_dim_iff_sigma_pre {Fe Fb : ℝ} (hFe : 0 < Fe)
    (hT : 1 < τPre ^ 2 * Fb) :
    (¬ Invented cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ↔
      (1 / Real.sqrt (1 / cPre + 1 / (τPre ^ 2 * Fb)) ≤
          (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
        (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤
          1 / Real.sqrt (cPre - cPre / (τPre ^ 2 * Fb))) :=
  not_flagged_one_dim_iff_sigma cPre_pos hFe hT

/-- At the pre-registered constants and every finite `F` with `τ²·F > 1`, the lower `σ` bound
is strictly below `0.8` and the upper `σ` bound strictly above `1.25`. -/
theorem sigma_bounds_strict_pre {F : ℝ} (hT : 1 < τPre ^ 2 * F) :
    1 / Real.sqrt (1 / cPre + 1 / (τPre ^ 2 * F)) < 4 / 5 ∧
      5 / 4 < 1 / Real.sqrt (cPre - cPre / (τPre ^ 2 * F)) := by
  have e : (1 : ℝ) / (4 / 5) = 5 / 4 := by norm_num
  have h := sigma_bounds_strict cPre_pos hT
  rwa [sqrt_cPre, e] at h

/-- **T4(d), limit of the lower `σ` bound.** For `0 < c`,
`1/√(1/c + 1/(τ²·F)) → √c` as `F → ∞`. -/
theorem tendsto_sigma_lower {c : ℝ} (hc : 0 < c) (τ : ℝ) :
    Tendsto (fun F : ℝ => 1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * F))) atTop
      (𝓝 (Real.sqrt c)) := by
  have h := ((tendsto_ratio_upper c τ).sqrt).inv₀ (by positivity)
  have e : (Real.sqrt (1 / c))⁻¹ = Real.sqrt c := by
    rw [one_div, Real.sqrt_inv, inv_inv]
  rw [e] at h
  exact h.congr fun F => (one_div _).symm

/-- **T4(d), limit of the upper `σ` bound.** For `0 < c`,
`1/√(c − c/(τ²·F)) → 1/√c` as `F → ∞`. -/
theorem tendsto_sigma_upper {c : ℝ} (hc : 0 < c) (τ : ℝ) :
    Tendsto (fun F : ℝ => 1 / Real.sqrt (c - c / (τ ^ 2 * F))) atTop
      (𝓝 (1 / Real.sqrt c)) := by
  have h := ((tendsto_ratio_lower c τ).sqrt).inv₀ (by positivity)
  rw [← one_div] at h
  exact h.congr fun F => (one_div _).symm

/-- **T4(d), pre-registered lower limit.** With `c = 0.64`, `τ = ln 1.5` the lower bound on
`σ_emu/σ_box` tends to `4/5 = 0.8` as `F_box → ∞`.

Pre-registration: "the rule is σ_emu/σ_box ∈ [0.8, 1.25]". -/
theorem tendsto_sigma_lower_pre :
    Tendsto (fun F : ℝ => 1 / Real.sqrt (1 / cPre + 1 / (τPre ^ 2 * F))) atTop
      (𝓝 (4 / 5)) := by
  have h := tendsto_sigma_lower cPre_pos τPre
  rwa [sqrt_cPre] at h

/-- **T4(d), pre-registered upper limit.** With `c = 0.64`, `τ = ln 1.5` the upper bound on
`σ_emu/σ_box` tends to `5/4 = 1.25` as `F_box → ∞`.

Pre-registration: "the rule is σ_emu/σ_box ∈ [0.8, 1.25]". -/
theorem tendsto_sigma_upper_pre :
    Tendsto (fun F : ℝ => 1 / Real.sqrt (cPre - cPre / (τPre ^ 2 * F))) atTop
      (𝓝 (5 / 4)) := by
  have h := tendsto_sigma_upper cPre_pos τPre
  have e : (1 : ℝ) / (4 / 5) = 5 / 4 := by norm_num
  rwa [sqrt_cPre, e] at h

/-- **T4(d) (`σ` reading, sufficient side, one dimension).** For `0 < c`, `F_emu > 0`,
`F_box > 0`: if `√c ≤ σ_emu/σ_box ≤ 1/√c` then the one-dimensional pair is neither INVENTED
nor LOST, for every `τ` and every `F_box`. -/
theorem not_flagged_of_sigma_ratio {c τ Fe Fb : ℝ} (hc : 0 < c) (hFe : 0 < Fe) (hFb : 0 < Fb)
    (h1 : Real.sqrt c ≤ (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb))
    (h2 : (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤ 1 / Real.sqrt c) :
    ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
      ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) := by
  rw [sigma_ratio_eq_sqrt hFe hFb] at h1 h2
  have hr : 0 < Fb / Fe := div_pos hFb hFe
  have a1 : c ≤ Fb / Fe := (Real.sqrt_le_sqrt_iff hr.le).mp h1
  have a2 : Fb / Fe ≤ 1 / c := by
    have e : 1 / Real.sqrt c = Real.sqrt (1 / c) := by
      rw [one_div, one_div, Real.sqrt_inv]
    rw [e] at h2
    exact (Real.sqrt_le_sqrt_iff (by positivity)).mp h2
  rw [le_div_iff₀ hFe] at a1
  rw [div_le_iff₀ hFe] at a2
  have a3 : Fb * c ≤ Fe := by
    have h3 := mul_le_mul_of_nonneg_right a2 hc.le
    have e : 1 / c * Fe * c = Fe := by field_simp
    linarith
  apply not_flagged_of_sandwich hc
  intro x
  have hx : 0 ≤ x ^ 2 := sq_nonneg x
  constructor
  · nlinarith
  · rw [le_div_iff₀ hc]
    nlinarith

/-- T4(d), `σ` reading, sufficient side, at the pre-registered `c = 0.64`: a one-dimensional
pair with `0.8 ≤ σ_emu/σ_box ≤ 1.25` is neither INVENTED nor LOST (for every `τ`, in particular
`τ = ln 1.5`, and at every `F_box > 0`). -/
theorem not_flagged_of_sigma_ratio_pre {τ Fe Fb : ℝ} (hFe : 0 < Fe) (hFb : 0 < Fb)
    (h1 : 4 / 5 ≤ (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb))
    (h2 : (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤ 5 / 4) :
    ¬ Invented cPre τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
      ¬ Lost cPre τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) := by
  have e : (1 : ℝ) / (4 / 5) = 5 / 4 := by norm_num
  apply not_flagged_of_sigma_ratio cPre_pos hFe hFb
  · rw [sqrt_cPre]
    exact h1
  · rw [sqrt_cPre, e]
    exact h2

/-- A statement about real numbers only. For `0 < c`, `τ ≠ 0` and `ε > 0`: for all sufficiently
large `F` we have `F > 0`, `τ²·F > 1`, and the two `σ` bounds of
`sigma_ratio_bounds_of_not_flagged` are within `ε` of their limits `√c` and `1/√c`. -/
theorem sigma_bounds_eventually {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ F in atTop, 0 < F ∧ 1 < τ ^ 2 * F ∧
      Real.sqrt c - ε < 1 / Real.sqrt (1 / c + 1 / (τ ^ 2 * F)) ∧
      1 / Real.sqrt (c - c / (τ ^ 2 * F)) < 1 / Real.sqrt c + ε := by
  have hτ2 : 0 < τ ^ 2 := by positivity
  have h1 := (tendsto_sigma_lower hc τ).eventually_const_lt
    (show Real.sqrt c - ε < Real.sqrt c by linarith)
  have h2 := (tendsto_sigma_upper hc τ).eventually_lt_const
    (show 1 / Real.sqrt c < 1 / Real.sqrt c + ε by linarith)
  have h3 : ∀ᶠ F : ℝ in atTop, 1 < τ ^ 2 * F := by
    filter_upwards [eventually_gt_atTop (1 / τ ^ 2)] with F hF
    rw [div_lt_iff₀ hτ2] at hF
    linarith
  filter_upwards [h1, h2, h3, eventually_gt_atTop (0 : ℝ)] with F a1 a2 a3 a4
  exact ⟨a4, a3, a1, a2⟩

/-- **T4(d), eventual form.** For `0 < c`, `τ ≠ 0` and any tolerance `ε > 0`: for all
sufficiently large `F_box` (which is then positive), every `F_emu` whose pair is neither
INVENTED nor LOST satisfies `F_emu > 0` and `√c − ε < σ_emu/σ_box < 1/√c + ε`. -/
theorem tight_regime_eventually {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ Fb in atTop, 0 < Fb ∧ ∀ Fe : ℝ,
      ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
      ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
        0 < Fe ∧ Real.sqrt c - ε < (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
          (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) < 1 / Real.sqrt c + ε := by
  filter_upwards [sigma_bounds_eventually hc hτ hε] with Fb h
  obtain ⟨a4, a3, a1, a2⟩ := h
  refine ⟨a4, fun Fe hI hL => ?_⟩
  obtain ⟨b0, b1, b2⟩ := sigma_ratio_bounds_one_dim hc a3 hI hL
  exact ⟨b0, lt_of_lt_of_le a1 b1, lt_of_le_of_lt b2 a2⟩

/-- **T4(d) (the tight regime, summary).** Let `0 < c` and `τ ≠ 0`, in one dimension, with
`σ_emu/σ_box = (1/√F_emu)/(1/√F_box)`.

1. (Inner bound, every `F_box`.) If `F_emu, F_box > 0` and `√c ≤ σ_emu/σ_box ≤ 1/√c` then the
   pair is neither INVENTED nor LOST.
2. (Outer bound, large `F_box`.) For every `ε > 0` there is `F₀ > 0` such that for every
   `F_box ≥ F₀` and every `F_emu`: if the pair is neither INVENTED nor LOST then `F_emu > 0`
   and `√c − ε < σ_emu/σ_box < 1/√c + ε`.

So as `F_box → ∞` the set of passing ratios converges to `[√c, 1/√c]`. For `c ≤ 1` and `τ > 0`
it is NOT equal to that interval at any finite `F_box > 0`: some passing emulator has a ratio
below `√c` (`sigma_ratio_lt_at_boundary`), and when `τ²·F_box > 1` another has a ratio above
`1/√c` (`sigma_ratio_gt_at_boundary`).

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]."

Changed vs target: the target's "which gives σ_emu/σ_box → [0.8, 1.25] as F_box grows" is made
precise as items 1 and 2; the limits of the two bounds themselves are `tendsto_sigma_lower`
and `tendsto_sigma_upper`. `0 < c` is explicit, and `τ ≠ 0` excludes only the degenerate rule
in which Lean's `1/0² = 0` removes the slack. -/
theorem tight_regime {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) :
    (∀ Fe Fb : ℝ, 0 < Fe → 0 < Fb →
        Real.sqrt c ≤ (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) →
        (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤ 1 / Real.sqrt c →
        ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
          ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ∧
      (∀ ε : ℝ, 0 < ε → ∃ F₀ : ℝ, 0 < F₀ ∧ ∀ Fb : ℝ, F₀ ≤ Fb → ∀ Fe : ℝ,
        ¬ Invented c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
        ¬ Lost c τ (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
          0 < Fe ∧ Real.sqrt c - ε < (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
            (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) < 1 / Real.sqrt c + ε) := by
  refine ⟨fun Fe Fb hFe hFb h1 h2 => not_flagged_of_sigma_ratio hc hFe hFb h1 h2, ?_⟩
  intro ε hε
  obtain ⟨a, ha⟩ := eventually_atTop.mp (tight_regime_eventually hc hτ hε)
  refine ⟨max a 1, lt_of_lt_of_le one_pos (le_max_right a 1), fun Fb hFb Fe hI hL => ?_⟩
  exact (ha Fb (le_trans (le_max_left a 1) hFb)).2 Fe hI hL

/-- **T4(d) (the tight regime, pre-registered constants `c = 0.64`, `τ = ln 1.5`).** In one
dimension, with `σ_emu/σ_box = (1/√F_emu)/(1/√F_box)`:

1. if `F_emu, F_box > 0` and `0.8 ≤ σ_emu/σ_box ≤ 1.25` then the pair is neither INVENTED nor
   LOST (at every `F_box`);
2. for every `ε > 0` there is `F₀ > 0` such that for every `F_box ≥ F₀` and every `F_emu`: if
   the pair is neither INVENTED nor LOST then `F_emu > 0` and
   `0.8 − ε < σ_emu/σ_box < 1.25 + ε`.

The interval `[0.8, 1.25]` is the limit of the pass region; the theorem does not say (and it
is false) that the pass region equals `[0.8, 1.25]` at a finite `F_box`.

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]." -/
theorem tight_regime_pre :
    (∀ Fe Fb : ℝ, 0 < Fe → 0 < Fb →
        4 / 5 ≤ (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) →
        (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ≤ 5 / 4 →
        ¬ Invented cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
          ¬ Lost cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ∧
      (∀ ε : ℝ, 0 < ε → ∃ F₀ : ℝ, 0 < F₀ ∧ ∀ Fb : ℝ, F₀ ≤ Fb → ∀ Fe : ℝ,
        ¬ Invented cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
        ¬ Lost cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
          0 < Fe ∧ 4 / 5 - ε < (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
            (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) < 5 / 4 + ε) := by
  have e : (1 : ℝ) / (4 / 5) = 5 / 4 := by norm_num
  have h := tight_regime cPre_pos τPre_pos.ne'
  rw [sqrt_cPre, e] at h
  exact h

-- Non-vacuity of the summary at the pre-registered constants, with tolerance `ε = 1/100`.
example : ∃ F₀ : ℝ, 0 < F₀ ∧ ∀ Fb : ℝ, F₀ ≤ Fb → ∀ Fe : ℝ,
    ¬ Invented cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
    ¬ Lost cPre τPre (fun x : ℝ => Fe * x ^ 2) (fun x : ℝ => Fb * x ^ 2) →
      0 < Fe ∧ 4 / 5 - 1 / 100 < (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) ∧
        (1 / Real.sqrt Fe) / (1 / Real.sqrt Fb) < 5 / 4 + 1 / 100 :=
  tight_regime_pre.2 (1 / 100) (by norm_num)

-- Non-vacuity of the inner bound: `F_emu = 1`, `F_box = 1` has `σ_emu/σ_box = 1 ∈ [0.8, 1.25]`.
example : ¬ Invented cPre τPre (fun x : ℝ => 1 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 1 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) :=
  tight_regime_pre.1 1 1 one_pos one_pos (by norm_num) (by norm_num)

/-- **The interval `[√c, 1/√c]` is not the pass region at any finite `F_box`.** For
`0 < c ≤ 1`, `0 < τ` and any `F_box > 0`, the emulator with `F_emu = F_box/c + 1/τ²` (the
largest information that is not INVENTED) is neither INVENTED nor LOST, yet its
`σ_emu/σ_box` is strictly below `√c`. For `c = 0.64` this is a passing emulator with
`σ_emu/σ_box < 0.8`: the slack `I/τ²` widens the pass region at every finite `F_box`, and
`[0.8, 1.25]` is only its limit. -/
theorem sigma_ratio_lt_at_boundary {c τ Fb : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (hτ : 0 < τ)
    (hFb : 0 < Fb) :
    (¬ Invented c τ (fun x : ℝ => (Fb / c + 1 / τ ^ 2) * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => (Fb / c + 1 / τ ^ 2) * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ∧
      (1 / Real.sqrt (Fb / c + 1 / τ ^ 2)) / (1 / Real.sqrt Fb) < Real.sqrt c := by
  have hs : 0 < 1 / τ ^ 2 := by positivity
  have hq : 0 < Fb / c := div_pos hFb hc
  have hFe : 0 < Fb / c + 1 / τ ^ 2 := by linarith
  have hle : Fb ≤ Fb / c := by
    rw [le_div_iff₀ hc]
    nlinarith
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · rw [invented_one_dim_iff]
    exact lt_irrefl _
  · rw [lost_one_dim_iff, not_lt]
    have h1 : Fb / c + 1 / τ ^ 2 ≤ (Fb / c + 1 / τ ^ 2) / c := by
      rw [le_div_iff₀ hc]
      nlinarith
    linarith
  · rw [sigma_ratio_eq_sqrt hFe hFb]
    apply Real.sqrt_lt_sqrt (div_pos hFb hFe).le
    rw [div_lt_iff₀ hFe]
    have e : c * (Fb / c + 1 / τ ^ 2) = Fb + c * (1 / τ ^ 2) := by
      field_simp
    have h2 : 0 < c * (1 / τ ^ 2) := mul_pos hc hs
    linarith

/-- At the pre-registered constants and any `F_box > 0`, the emulator with
`F_emu = F_box/0.64 + 1/(ln 1.5)²` is neither INVENTED nor LOST and has
`σ_emu/σ_box < 0.8`. -/
theorem sigma_ratio_lt_at_boundary_pre {Fb : ℝ} (hFb : 0 < Fb) :
    (¬ Invented cPre τPre (fun x : ℝ => (Fb / cPre + 1 / τPre ^ 2) * x ^ 2)
          (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost cPre τPre (fun x : ℝ => (Fb / cPre + 1 / τPre ^ 2) * x ^ 2)
          (fun x : ℝ => Fb * x ^ 2)) ∧
      (1 / Real.sqrt (Fb / cPre + 1 / τPre ^ 2)) / (1 / Real.sqrt Fb) < 4 / 5 := by
  have h := sigma_ratio_lt_at_boundary cPre_pos cPre_lt_one.le τPre_pos hFb
  rwa [sqrt_cPre] at h

/-- **The other side.** For `0 < c ≤ 1`, `0 < τ` and `τ²·F_box > 1`, the emulator with
`F_emu = c·(F_box − 1/τ²)` (the smallest information that is not LOST) has `F_emu > 0`, is
neither INVENTED nor LOST, and its `σ_emu/σ_box` is strictly above `1/√c`. For `c = 0.64`
this is a passing emulator with `σ_emu/σ_box > 1.25`. -/
theorem sigma_ratio_gt_at_boundary {c τ Fb : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (hτ : 0 < τ)
    (hT : 1 < τ ^ 2 * Fb) :
    0 < c * (Fb - 1 / τ ^ 2) ∧
      (¬ Invented c τ (fun x : ℝ => c * (Fb - 1 / τ ^ 2) * x ^ 2) (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => c * (Fb - 1 / τ ^ 2) * x ^ 2) (fun x : ℝ => Fb * x ^ 2)) ∧
      1 / Real.sqrt c <
        (1 / Real.sqrt (c * (Fb - 1 / τ ^ 2))) / (1 / Real.sqrt Fb) := by
  have hτ2 : 0 < τ ^ 2 := by positivity
  have hs : 0 < 1 / τ ^ 2 := by positivity
  have hsb : 1 / τ ^ 2 < Fb := by
    rw [div_lt_iff₀ hτ2, mul_comm]
    exact hT
  have hFb : 0 < Fb := lt_trans hs hsb
  have hFe : 0 < c * (Fb - 1 / τ ^ 2) := mul_pos hc (by linarith)
  have hle : Fb ≤ Fb / c := by
    rw [le_div_iff₀ hc]
    nlinarith
  refine ⟨hFe, ⟨?_, ?_⟩, ?_⟩
  · rw [invented_one_dim_iff, not_lt]
    have h1 : c * (Fb - 1 / τ ^ 2) ≤ Fb := by nlinarith
    linarith
  · rw [lost_one_dim_iff, not_lt]
    have e : c * (Fb - 1 / τ ^ 2) / c = Fb - 1 / τ ^ 2 := by field_simp
    rw [e]
    linarith
  · rw [sigma_ratio_eq_sqrt hFe hFb]
    have e : 1 / Real.sqrt c = Real.sqrt (1 / c) := by
      rw [one_div, one_div, Real.sqrt_inv]
    rw [e]
    apply Real.sqrt_lt_sqrt (by positivity)
    rw [lt_div_iff₀ hFe]
    have e2 : 1 / c * (c * (Fb - 1 / τ ^ 2)) = Fb - 1 / τ ^ 2 := by field_simp
    rw [e2]
    linarith

/-- At the pre-registered constants and `τ²·F_box > 1`, the emulator with
`F_emu = 0.64·(F_box − 1/(ln 1.5)²)` is neither INVENTED nor LOST and has
`σ_emu/σ_box > 1.25`. -/
theorem sigma_ratio_gt_at_boundary_pre {Fb : ℝ} (hT : 1 < τPre ^ 2 * Fb) :
    0 < cPre * (Fb - 1 / τPre ^ 2) ∧
      (¬ Invented cPre τPre (fun x : ℝ => cPre * (Fb - 1 / τPre ^ 2) * x ^ 2)
          (fun x : ℝ => Fb * x ^ 2) ∧
        ¬ Lost cPre τPre (fun x : ℝ => cPre * (Fb - 1 / τPre ^ 2) * x ^ 2)
          (fun x : ℝ => Fb * x ^ 2)) ∧
      5 / 4 < (1 / Real.sqrt (cPre * (Fb - 1 / τPre ^ 2))) / (1 / Real.sqrt Fb) := by
  have e : (1 : ℝ) / (4 / 5) = 5 / 4 := by norm_num
  have h := sigma_ratio_gt_at_boundary cPre_pos cPre_lt_one.le τPre_pos hT
  rwa [sqrt_cPre, e] at h

end Tight

/-! ### T4(d) in any dimension: one threshold for every direction -/

section TightDirectional

/-- **T4(d) (the tight regime in any dimension, directional form).** Let `0 < c`, `τ ≠ 0` and
`ε > 0`. There is a threshold `F₀ > 0`, depending only on `c`, `τ`, `ε`, such that for every
normed space `V`, every pair of forms on `V` and every unit direction `x` along which the box
holds at least `F₀` of information (`qb x ≥ F₀`): if the pair is neither INVENTED nor LOST
then `qe x > 0` and

`√c − ε < σ_emu(x)/σ_box(x) < 1/√c + ε`,

where `σ_emu(x)/σ_box(x) = (1/√(qe x))/(1/√(qb x))` is the ratio of conditional `σ` along `x`.
With `not_flagged_of_sandwich` (ratio in `[√c, 1/√c]` in every direction implies pass) this is
the reading, in any dimension, of

Pre-registration: "Where the box constrains tightly, the I/τ² term is negligible and the rule
is σ_emu/σ_box ∈ [0.8, 1.25]." -/
theorem tight_regime_directional.{u} {c τ : ℝ} (hc : 0 < c) (hτ : τ ≠ 0) {ε : ℝ}
    (hε : 0 < ε) :
    ∃ F₀ : ℝ, 0 < F₀ ∧ ∀ (V : Type u) [NormedAddCommGroup V] (qe qb : V → ℝ) (x : V),
      ‖x‖ = 1 → F₀ ≤ qb x → ¬ Invented c τ qe qb → ¬ Lost c τ qe qb →
        0 < qe x ∧ Real.sqrt c - ε < (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) ∧
          (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) < 1 / Real.sqrt c + ε := by
  obtain ⟨a, ha⟩ := eventually_atTop.mp (sigma_bounds_eventually hc hτ hε)
  refine ⟨max a 1, lt_of_lt_of_le one_pos (le_max_right a 1), ?_⟩
  intro V _ qe qb x hx hF hI hL
  obtain ⟨-, a3, a1, a2⟩ := ha (qb x) (le_trans (le_max_left a 1) hF)
  obtain ⟨b0, b1, b2⟩ := sigma_ratio_bounds_of_not_flagged hc hx a3 hI hL
  exact ⟨b0, lt_of_lt_of_le a1 b1, lt_of_le_of_lt b2 a2⟩

/-- T4(d) in any dimension at the pre-registered constants `c = 0.64`, `τ = ln 1.5`: for every
`ε > 0` there is `F₀ > 0` such that, in any normed space and along any unit direction `x` with
`qb x ≥ F₀`, a pair that is neither INVENTED nor LOST has `qe x > 0` and
`0.8 − ε < σ_emu(x)/σ_box(x) < 1.25 + ε`. -/
theorem tight_regime_directional_pre.{u} {ε : ℝ} (hε : 0 < ε) :
    ∃ F₀ : ℝ, 0 < F₀ ∧ ∀ (V : Type u) [NormedAddCommGroup V] (qe qb : V → ℝ) (x : V),
      ‖x‖ = 1 → F₀ ≤ qb x → ¬ Invented cPre τPre qe qb → ¬ Lost cPre τPre qe qb →
        0 < qe x ∧ 4 / 5 - ε < (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) ∧
          (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) < 5 / 4 + ε := by
  have e : (1 : ℝ) / (4 / 5) = 5 / 4 := by norm_num
  have h := tight_regime_directional.{u} cPre_pos τPre_pos.ne' hε
  rw [sqrt_cPre, e] at h
  exact h

-- Non-vacuity of the directional form: Euclidean `ℝ³`, pre-registered constants, `ε = 1/100`.
example : ∃ F₀ : ℝ, 0 < F₀ ∧
    ∀ (qe qb : EuclideanSpace ℝ (Fin 3) → ℝ) (x : EuclideanSpace ℝ (Fin 3)),
      ‖x‖ = 1 → F₀ ≤ qb x → ¬ Invented cPre τPre qe qb → ¬ Lost cPre τPre qe qb →
        0 < qe x ∧ 4 / 5 - 1 / 100 < (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) ∧
          (1 / Real.sqrt (qe x)) / (1 / Real.sqrt (qb x)) < 5 / 4 + 1 / 100 := by
  obtain ⟨F₀, h0, h⟩ := tight_regime_directional_pre.{0} (ε := 1 / 100) (by norm_num)
  exact ⟨F₀, h0, fun qe qb x => h (EuclideanSpace ℝ (Fin 3)) qe qb x⟩

end TightDirectional

/-! ## T4(e): the reported statistic `E_F` is conservative -/

section Conservative

variable {V : Type*} [NormedAddCommGroup V]

/-- One half of T4(e): for `c ≥ 1/2`, `F_emu + I/τ² ⪯ (F_box + I/τ²)/c` implies not
INVENTED. (From the hypothesis, `qe x ≤ qb x / c + (1/c − 1)·‖x‖²/τ²`, and `1/c − 1 ≤ 1`.) -/
theorem not_invented_of_reg_le {c τ : ℝ} (hc : 1 / 2 ≤ c) {qe qb : V → ℝ}
    (h : ∀ x, qe x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qb x + ‖x‖ ^ 2 / τ ^ 2) / c) :
    ¬ Invented c τ qe qb := by
  rw [not_invented_iff]
  intro x
  have hc0 : 0 < c := by linarith
  have hs : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
  have h1 := h x
  rw [add_div] at h1
  have h2 : ‖x‖ ^ 2 / τ ^ 2 / c ≤ 2 * (‖x‖ ^ 2 / τ ^ 2) := by
    rw [div_le_iff₀ hc0]
    nlinarith
  linarith

/-- **T4(e) (the reported statistic is conservative, explicit form).** Let `c ≥ 1/2`. If for
every `x`

`qe x + ‖x‖²/τ² ≤ (qb x + ‖x‖²/τ²)/c` and `qb x + ‖x‖²/τ² ≤ (qe x + ‖x‖²/τ²)/c`

(all generalised eigenvalues of the pencil `(F_emu + I/τ², F_box + I/τ²)` lie in `[c, 1/c]`,
which is `E_F ≤ ½·ln(1/c)`: see `fisherErrLe_half_log_inv_iff_explicit`), then the pair is
neither INVENTED nor LOST. No hypothesis on `τ` or on the forms.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." The theorem says that a reported
`E_F ≤ ½·ln(1/c)` certifies P3; `c ≥ 1/2` cannot be weakened
(`ratioLe_and_invented_of_lt_half`), and it covers the pre-registered `0.64` and both
sensitivity rows `0.72` and `0.5`.

Changed vs target: nothing. -/
theorem not_flagged_of_reg_ratio {c τ : ℝ} (hc : 1 / 2 ≤ c) {qe qb : V → ℝ}
    (h1 : ∀ x, qe x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qb x + ‖x‖ ^ 2 / τ ^ 2) / c)
    (h2 : ∀ x, qb x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qe x + ‖x‖ ^ 2 / τ ^ 2) / c) :
    ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb :=
  ⟨not_invented_of_reg_le hc h1, not_invented_of_reg_le hc h2⟩

/-- **T4(e) (the reported statistic is conservative, `RatioLe` form).** For `c ≥ 1/2`, if all
generalised Rayleigh quotients of the regularised forms lie in `[c, 1/c]`
(`RatioLe τ (1/c) qe qb`) then the pair is neither INVENTED nor LOST.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem not_flagged_of_ratioLe {c τ : ℝ} (hc : 1 / 2 ≤ c) {qe qb : V → ℝ}
    (h : RatioLe τ (1 / c) qe qb) : ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb := by
  refine not_flagged_of_reg_ratio hc (fun x => ?_) (fun x => ?_)
  · have e : (qb x + ‖x‖ ^ 2 / τ ^ 2) / c = 1 / c * (qb x + ‖x‖ ^ 2 / τ ^ 2) := by ring
    rw [e]
    exact (h x).1
  · have e : (qe x + ‖x‖ ^ 2 / τ ^ 2) / c = 1 / c * (qe x + ‖x‖ ^ 2 / τ ^ 2) := by ring
    rw [e]
    exact (h x).2

/-- `E_F ≤ s` and `s ≤ t` give `E_F ≤ t`. -/
theorem fisherErrLe_mono {τ : ℝ} {qe qb : V → ℝ} {s t : ℝ} (h : FisherErrLe τ qe qb s)
    (hst : s ≤ t) : FisherErrLe τ qe qb t :=
  fun x hx => (h x hx).trans hst

/-- `exp (2·(½·ln(1/c))) = 1/c` for `c > 0`. -/
theorem exp_two_mul_half_log_inv {c : ℝ} (hc : 0 < c) :
    Real.exp (2 * (1 / 2 * Real.log (1 / c))) = 1 / c := by
  rw [show 2 * (1 / 2 * Real.log (1 / c)) = Real.log (1 / c) by ring,
    Real.exp_log (by positivity)]

/-- `E_F ≤ ½·ln(1/c)` is the same as the two-sided ratio bound with `κ = 1/c` (for `c > 0`,
`τ > 0`, nonnegative forms vanishing at `0`). -/
theorem fisherErrLe_half_log_inv_iff {c τ : ℝ} (hc : 0 < c) (hτ : 0 < τ) {qe qb : V → ℝ}
    (hqe : ∀ x, 0 ≤ qe x) (hqb : ∀ x, 0 ≤ qb x) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0) :
    FisherErrLe τ qe qb (1 / 2 * Real.log (1 / c)) ↔ RatioLe τ (1 / c) qe qb := by
  rw [fisherErrLe_iff_ratioLe hτ hqe hqb hqe0 hqb0, exp_two_mul_half_log_inv hc]

/-- `RatioLe τ (1/c)` written out is the pair of inequalities in the hypothesis of the target
T4(e). No hypothesis on `c`, `τ` or the forms. -/
theorem ratioLe_one_div_iff {c τ : ℝ} {qe qb : V → ℝ} :
    RatioLe τ (1 / c) qe qb ↔
      ∀ x, qe x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qb x + ‖x‖ ^ 2 / τ ^ 2) / c ∧
        qb x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qe x + ‖x‖ ^ 2 / τ ^ 2) / c := by
  have e : ∀ a : ℝ, 1 / c * a = a / c := fun a => by ring
  simp only [RatioLe, regForm, e]

/-- **The "that is" of the target T4(e).** For `c > 0`, `τ > 0` and nonnegative forms
vanishing at `0`: `E_F ≤ ½·ln(1/c)` holds if and only if, for every `x`, both
`qe x + ‖x‖²/τ² ≤ (qb x + ‖x‖²/τ²)/c` and `qb x + ‖x‖²/τ² ≤ (qe x + ‖x‖²/τ²)/c`. -/
theorem fisherErrLe_half_log_inv_iff_explicit {c τ : ℝ} (hc : 0 < c) (hτ : 0 < τ)
    {qe qb : V → ℝ} (hqe : ∀ x, 0 ≤ qe x) (hqb : ∀ x, 0 ≤ qb x) (hqe0 : qe 0 = 0)
    (hqb0 : qb 0 = 0) :
    FisherErrLe τ qe qb (1 / 2 * Real.log (1 / c)) ↔
      ∀ x, qe x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qb x + ‖x‖ ^ 2 / τ ^ 2) / c ∧
        qb x + ‖x‖ ^ 2 / τ ^ 2 ≤ (qe x + ‖x‖ ^ 2 / τ ^ 2) / c := by
  rw [fisherErrLe_half_log_inv_iff hc hτ hqe hqb hqe0 hqb0, ratioLe_one_div_iff]

/-- **T4(e) (the reported statistic is conservative, `E_F` form).** Let `c ≥ 1/2`, `τ > 0`,
and let `qe`, `qb` be nonnegative forms vanishing at `0` (true of Fisher forms). If the
reported Fisher error satisfies `E_F ≤ ½·ln(1/c)` then the pair is neither INVENTED nor LOST.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." Here `E_F ≤ t` is `FisherErrLe τ qe qb t` of
`EmuGates.Basic` (a bound on `|½ ln|` of every generalised Rayleigh quotient).

Changed vs target: the `E_F` wording needs `τ > 0` and nonnegative forms vanishing at `0`, so
that both regularised forms are positive away from `0` and the logarithm is genuine; the
explicit form `not_flagged_of_reg_ratio` needs none of these. -/
theorem not_flagged_of_fisherErrLe {c τ : ℝ} (hc : 1 / 2 ≤ c) (hτ : 0 < τ) {qe qb : V → ℝ}
    (hqe : ∀ x, 0 ≤ qe x) (hqb : ∀ x, 0 ≤ qb x) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0)
    (h : FisherErrLe τ qe qb (1 / 2 * Real.log (1 / c))) :
    ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb :=
  not_flagged_of_ratioLe hc
    ((fisherErrLe_half_log_inv_iff (by linarith) hτ hqe hqb hqe0 hqb0).mp h)

/-- T4(e) with any reported bound: if `E_F ≤ t` and `t ≤ ½·ln(1/c)` (same hypotheses as
`not_flagged_of_fisherErrLe`) then the pair is neither INVENTED nor LOST. -/
theorem not_flagged_of_fisherErrLe_of_le {c τ t : ℝ} (hc : 1 / 2 ≤ c) (hτ : 0 < τ)
    {qe qb : V → ℝ} (hqe : ∀ x, 0 ≤ qe x) (hqb : ∀ x, 0 ≤ qb x) (hqe0 : qe 0 = 0)
    (hqb0 : qb 0 = 0) (h : FisherErrLe τ qe qb t) (ht : t ≤ 1 / 2 * Real.log (1 / c)) :
    ¬ Invented c τ qe qb ∧ ¬ Lost c τ qe qb :=
  not_flagged_of_fisherErrLe hc hτ hqe hqb hqe0 hqb0 (fisherErrLe_mono h ht)

/-- **T4(e), Fisher forms.** For Jacobians `J̃`, `J`, `c ≥ 1/2` and `τ > 0`: if
`E_F ≤ ½·ln(1/c)` then the pair of Fisher forms is neither INVENTED nor LOST. -/
theorem fisher_not_flagged_of_fisherErrLe [NormedSpace ℝ V] {W : Type*} [NormedAddCommGroup W]
    [NormedSpace ℝ W] {c τ : ℝ} (hc : 1 / 2 ≤ c) (hτ : 0 < τ) (Je Jb : V →L[ℝ] W)
    (h : FisherErrLe τ (fisherForm Je) (fisherForm Jb) (1 / 2 * Real.log (1 / c))) :
    ¬ Invented c τ (fisherForm Je) (fisherForm Jb) ∧
      ¬ Lost c τ (fisherForm Je) (fisherForm Jb) :=
  not_flagged_of_fisherErrLe hc hτ (fisherForm_nonneg Je) (fisherForm_nonneg Jb)
    (fisherForm_zero Je) (fisherForm_zero Jb) h

/-- `½·ln(1/0.64) = ln(5/4)`: the pre-registered certificate level for `E_F`. -/
theorem half_log_inv_cPre : 1 / 2 * Real.log (1 / cPre) = Real.log (5 / 4) := by
  have h : (1 : ℝ) / cPre = (5 / 4) ^ 2 := by norm_num [cPre]
  rw [h, Real.log_pow]
  push_cast
  ring

/-- **T4(e) at the pre-registered constants.** With `c = 0.64`, `τ = ln 1.5` and nonnegative
forms vanishing at `0`: `E_F ≤ ln(5/4)` (about `0.223`) implies neither INVENTED nor LOST.

Pre-registration: "Fisher error (reported): E_F(θ) = max |½ ln λ| over the generalised
eigenvalues of (F_emu + I/τ², F_box + I/τ²)." -/
theorem not_flagged_of_fisherErrLe_pre {qe qb : V → ℝ}
    (hqe : ∀ x, 0 ≤ qe x) (hqb : ∀ x, 0 ≤ qb x) (hqe0 : qe 0 = 0) (hqb0 : qb 0 = 0)
    (h : FisherErrLe τPre qe qb (Real.log (5 / 4))) :
    ¬ Invented cPre τPre qe qb ∧ ¬ Lost cPre τPre qe qb := by
  rw [← half_log_inv_cPre] at h
  exact not_flagged_of_fisherErrLe half_le_cPre τPre_pos hqe hqb hqe0 hqb0 h

/-- T4(e) at the pre-registered constants, for Jacobians: `E_F ≤ ln(5/4)` implies that the
pair of Fisher forms is neither INVENTED nor LOST. -/
theorem fisher_not_flagged_of_fisherErrLe_pre [NormedSpace ℝ V] {W : Type*}
    [NormedAddCommGroup W] [NormedSpace ℝ W] (Je Jb : V →L[ℝ] W)
    (h : FisherErrLe τPre (fisherForm Je) (fisherForm Jb) (Real.log (5 / 4))) :
    ¬ Invented cPre τPre (fisherForm Je) (fisherForm Jb) ∧
      ¬ Lost cPre τPre (fisherForm Je) (fisherForm Jb) :=
  not_flagged_of_fisherErrLe_pre (fisherForm_nonneg Je) (fisherForm_nonneg Jb)
    (fisherForm_zero Je) (fisherForm_zero Jb) h

end Conservative

/-! ### T4(e): examples and sharpness -/

section ConservativeSharp

-- Non-vacuity of T4(e), explicit form, at the pre-registered constants: `F_emu = 5/4`,
-- `F_box = 1`. Both hypotheses of `not_flagged_of_reg_ratio` are discharged directly.
example : ¬ Invented cPre τPre (fun x : ℝ => 5 / 4 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 5 / 4 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) := by
  have hs : 0 < 1 / τPre ^ 2 := by
    have := τPre_pos
    positivity
  have hc : cPre = 16 / 25 := rfl
  refine not_flagged_of_reg_ratio half_le_cPre (fun x => ?_) (fun x => ?_)
  · have hx : 0 ≤ x ^ 2 := sq_nonneg x
    have hm : 0 ≤ x ^ 2 * (1 / τPre ^ 2) := mul_nonneg hx hs.le
    have e : x ^ 2 / τPre ^ 2 = x ^ 2 * (1 / τPre ^ 2) := by ring
    simp only [Real.norm_eq_abs, sq_abs]
    rw [hc, le_div_iff₀ (by norm_num), e]
    nlinarith
  · have hx : 0 ≤ x ^ 2 := sq_nonneg x
    have hm : 0 ≤ x ^ 2 * (1 / τPre ^ 2) := mul_nonneg hx hs.le
    have e : x ^ 2 / τPre ^ 2 = x ^ 2 * (1 / τPre ^ 2) := by ring
    simp only [Real.norm_eq_abs, sq_abs]
    rw [hc, le_div_iff₀ (by norm_num), e]
    nlinarith

-- Non-vacuity of T4(e), `RatioLe` form, at the pre-registered constants:
-- `F_emu = 5/4`, `F_box = 1`.
example : ¬ Invented cPre τPre (fun x : ℝ => 5 / 4 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 5 / 4 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) := by
  apply not_flagged_of_ratioLe half_le_cPre
  rw [ratioLe_one_dim_iff]
  have hs : 0 < 1 / τPre ^ 2 := by
    have := τPre_pos
    positivity
  have hc : (1 : ℝ) / cPre = 25 / 16 := by norm_num [cPre]
  rw [hc]
  constructor <;> nlinarith

-- Non-vacuity of T4(e), `E_F` form, at the pre-registered constants, on the same pair: the
-- hypothesis `E_F ≤ ln(5/4)` is discharged.
example : ¬ Invented cPre τPre (fun x : ℝ => 5 / 4 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) ∧
    ¬ Lost cPre τPre (fun x : ℝ => 5 / 4 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) := by
  apply not_flagged_of_fisherErrLe_pre (fun x => by positivity) (fun x => by positivity)
    (by simp) (by simp)
  rw [← half_log_inv_cPre, fisherErrLe_half_log_inv_iff cPre_pos τPre_pos
    (fun x => by positivity) (fun x => by positivity) (by simp) (by simp), ratioLe_one_dim_iff]
  have hs : 0 < 1 / τPre ^ 2 := by
    have := τPre_pos
    positivity
  have hc : (1 : ℝ) / cPre = 25 / 16 := by norm_num [cPre]
  rw [hc]
  constructor <;> nlinarith

-- The boundary sensitivity row `c = 0.5` is covered: `F_emu = 2`, `F_box = 1`, `τ = 1`.
example : ¬ Invented (1 / 2) 1 (fun x : ℝ => 2 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) ∧
    ¬ Lost (1 / 2) 1 (fun x : ℝ => 2 * x ^ 2) (fun x : ℝ => 1 * x ^ 2) := by
  apply not_flagged_of_ratioLe le_rfl
  rw [ratioLe_one_dim_iff]
  norm_num

/-- **`c ≥ 1/2` cannot be dropped in T4(e).** For every `0 < c < 1/2` and `τ > 0` there is a
one-dimensional pair, `F_emu = (1/c − 1)/τ²` against an exact null `F_box = 0`, that satisfies
the hypothesis of T4(e) (`RatioLe τ (1/c)`) and is nevertheless INVENTED. -/
theorem ratioLe_and_invented_of_lt_half {c τ : ℝ} (hc : 0 < c) (hc2 : c < 1 / 2)
    (hτ : 0 < τ) :
    RatioLe τ (1 / c) (fun x : ℝ => (1 / c - 1) / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
      Invented c τ (fun x : ℝ => (1 / c - 1) / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) := by
  have hs : 0 < 1 / τ ^ 2 := by positivity
  have hinv : 2 < 1 / c := by
    rw [lt_div_iff₀ hc]
    linarith
  have e : (1 / c - 1) / τ ^ 2 = (1 / c - 1) * (1 / τ ^ 2) := by ring
  constructor
  · rw [ratioLe_one_dim_iff, e]
    constructor
    · have h1 : (1 / c - 1) * (1 / τ ^ 2) + 1 / τ ^ 2 = 1 / c * (0 + 1 / τ ^ 2) := by ring
      exact h1.le
    · have h1 : 1 / c * ((1 / c - 1) * (1 / τ ^ 2) + 1 / τ ^ 2) =
          1 / c * (1 / c) * (1 / τ ^ 2) := by
        ring
      rw [h1]
      have h4 : 1 ≤ 1 / c * (1 / c) := by nlinarith
      have h5 := mul_le_mul_of_nonneg_right h4 hs.le
      linarith
  · rw [invented_one_dim_iff, e, zero_div, zero_add]
    nlinarith

-- For instance at `c = 0.4` (just below the sensitivity row `0.5`) and `τ = ln 1.5`.
example :
    RatioLe τPre (1 / (2 / 5)) (fun x : ℝ => (1 / (2 / 5) - 1) / τPre ^ 2 * x ^ 2)
        (fun x : ℝ => 0 * x ^ 2) ∧
      Invented (2 / 5) τPre (fun x : ℝ => (1 / (2 / 5) - 1) / τPre ^ 2 * x ^ 2)
        (fun x : ℝ => 0 * x ^ 2) :=
  ratioLe_and_invented_of_lt_half (by norm_num) (by norm_num) τPre_pos

/-- The same counterexample in `E_F` language: for `0 < c < 1/2` and `τ > 0` the pair has
`E_F ≤ ½·ln(1/c)` and is INVENTED. -/
theorem fisherErrLe_and_invented_of_lt_half {c τ : ℝ} (hc : 0 < c) (hc2 : c < 1 / 2)
    (hτ : 0 < τ) :
    FisherErrLe τ (fun x : ℝ => (1 / c - 1) / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2)
        (1 / 2 * Real.log (1 / c)) ∧
      Invented c τ (fun x : ℝ => (1 / c - 1) / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) := by
  obtain ⟨h1, h2⟩ := ratioLe_and_invented_of_lt_half hc hc2 hτ
  have hK : 0 ≤ (1 / c - 1) / τ ^ 2 := by
    have h3 : 2 < 1 / c := by
      rw [lt_div_iff₀ hc]
      linarith
    have h4 : 0 ≤ 1 / c - 1 := by linarith
    positivity
  refine ⟨?_, h2⟩
  rw [fisherErrLe_half_log_inv_iff hc hτ (fun x => by positivity) (fun x => by positivity)
    (by simp) (by simp)]
  exact h1

/-- **The converse of T4(e) fails: `E_F` is strictly conservative.** For `c > 1/2` and
`τ > 0` the one-dimensional pair `F_emu = 1/τ²` against an exact null `F_box = 0` is neither
INVENTED nor LOST, but violates the ratio bound `RatioLe τ (1/c)` (its regularised ratio is
`2 > 1/c`). So a reported `E_F` above `½·ln(1/c)` does not by itself mean a flag. -/
theorem not_flagged_and_not_ratioLe {c τ : ℝ} (hc : 1 / 2 < c) (hτ : 0 < τ) :
    (¬ Invented c τ (fun x : ℝ => 1 / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => 1 / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2)) ∧
      ¬ RatioLe τ (1 / c) (fun x : ℝ => 1 / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) := by
  have hc0 : 0 < c := by linarith
  have hs : 0 < 1 / τ ^ 2 := by positivity
  have hinv : 1 / c < 2 := by
    rw [div_lt_iff₀ hc0]
    linarith
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · rw [invented_one_dim_iff, zero_div, zero_add]
    exact lt_irrefl _
  · rw [lost_one_dim_iff, not_lt]
    have h1 : 0 < 1 / τ ^ 2 / c := div_pos hs hc0
    linarith
  · rw [ratioLe_one_dim_iff]
    rintro ⟨h1, -⟩
    nlinarith

/-- The same in `E_F` language: for `c > 1/2` and `τ > 0` the pair is neither INVENTED nor
LOST although `E_F ≤ ½·ln(1/c)` fails. -/
theorem not_flagged_and_not_fisherErrLe {c τ : ℝ} (hc : 1 / 2 < c) (hτ : 0 < τ) :
    (¬ Invented c τ (fun x : ℝ => 1 / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2) ∧
        ¬ Lost c τ (fun x : ℝ => 1 / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2)) ∧
      ¬ FisherErrLe τ (fun x : ℝ => 1 / τ ^ 2 * x ^ 2) (fun x : ℝ => 0 * x ^ 2)
        (1 / 2 * Real.log (1 / c)) := by
  obtain ⟨h1, h2⟩ := not_flagged_and_not_ratioLe hc hτ
  refine ⟨h1, fun h => h2 ?_⟩
  exact (fisherErrLe_half_log_inv_iff (by linarith) hτ (fun x => by positivity)
    (fun x => by positivity) (by simp) (by simp)).mp h

end ConservativeSharp

end EmuGates.RuleSanity
