/-
# EmuGates.Independence — T5: neither of P1, P3 implies the other

Gate G-d of the pre-registration asks two things of every box / emulator pair:

> P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25.
> P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of coordinates not
> at a bound.
> G-d: at least k of 60 pairs pass P1 and P3, in each of the five gated families.

This file proves that neither criterion implies the other, so that G-d genuinely needs both.
Each direction is shown by an explicit box / emulator pair.

* **T5(i): P3 passes while P1 fails** (`p3_pass_p1_fail`, `p3_not_imp_p1`).
  On `ℝ`, box `r u = k·u`, emulator `r̃ u = k·(u − a)` with `k > 0`. Both maps have derivative
  `k` at every point, so the two Fisher forms are equal and the structural rule raises neither
  flag (`0 < c ≤ 1`). The box optimum is `0`, the emulator optimum is `a`, and the P1 excess is
  `k²a²`, which exceeds `1/4` exactly when `|a| > 1/(2k)`. The pair fits strictly inside the
  parameter box `|u| ≤ τ` for every `τ > 0`.

* **T5(ii): P1 passes while P3 fails** (`p1_pass_p3_fail`, `p1_not_imp_p3`).
  On Euclidean `ℝ²`, box `r (u₁,u₂) = (k·u₁, 0)`, emulator
  `r̃ (u₁,u₂) = (k·u₁, η·sin (M·u₂/η))` with `η > 0`. The point `0` is an optimum of both (the
  optima are not unique), so the P1 excess is `0`. At `0` the Jacobians are `diag(k, 0)` and
  `diag(k, M)`, so the emulator is INVENTED along `e₂`, an exact null of the box, as soon as
  `M > 1/τ`. Moreover `‖r̃ u − r u‖ ≤ η` for every `u`: the forward error is as small as one
  likes and the flag does not depend on it.

Complements: `p1_fail_iff` and `invented_jac2_iff` (the two conditions are sharp),
`p3_not_imp_p1_threshold` (any P1 threshold), `not_lost_jac2` (pair (ii) is never LOST),
`optima_not_unique` and `p1_pass_p3_fail_every_optimum` (the optima of pair (ii) are not
unique, and the conclusions hold at every choice of them),
`invented_free_subspace_every_optimum` and `no_flag_off_e2` (the same on the pre-registered
free subspace, with its one exception: an emulator optimum whose `u₂` sits exactly on a
bound).

How the pre-registered words are read here.

* P1 passes iff `p1Excess r ûe ûb ≤ 1/4`, where `r` is the BOX residual.
* P3 passes iff
  `¬ Invented c τ (fisherForm Je) (fisherForm J) ∧ ¬ Lost c τ (fisherForm Je) (fisherForm J)`,
  where `Je` and `J` are the Fréchet derivatives of the emulator and box residuals at `û_emu`.
* An optimum is a global minimiser of the corresponding `χ²` (`chiSq`). In the existential
  theorems (`p3_not_imp_p1`, `p1_not_imp_p3` and their instances) every optimum lies strictly
  inside the parameter box, so no coordinate is at a bound and the "subspace of coordinates
  not at a bound" is the whole space. The explicit-pair theorems state the full-space rule.

Scope. These are statements about the gate design. They say nothing about whether any real
emulator passes or fails either criterion.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.Independence

/-! ## Generalities on `χ²` and on the structural rule -/

section General

variable {U W : Type*} [NormedAddCommGroup W]

/-- `χ² ≥ 0`. -/
theorem chiSq_nonneg (r : U → W) (u : U) : 0 ≤ chiSq r u :=
  sq_nonneg _

/-- `χ²(u) = 0` exactly when the residual vanishes at `u`. -/
theorem chiSq_eq_zero_iff {r : U → W} {u : U} : chiSq r u = 0 ↔ r u = 0 := by
  simp [chiSq]

/-- A zero of the residual is a global minimiser of `χ²`. -/
theorem chiSq_le_of_residual_eq_zero {r : U → W} {u₀ : U} (h : r u₀ = 0) (u : U) :
    chiSq r u₀ ≤ chiSq r u := by
  rw [chiSq_eq_zero_iff.mpr h]
  exact chiSq_nonneg r u

/-- The P1 excess of a point against itself is `0`. -/
theorem p1Excess_self (r : U → W) (u : U) : p1Excess r u u = 0 :=
  sub_self _

end General

section Rule

variable {V : Type*} [NormedAddCommGroup V]

/-- If `q₁ ≤ q₂` pointwise and `q₂ ≥ 0`, then `q₁` is never flagged against `q₂` when
`0 < c ≤ 1`: `q₁ ≤ q₂ ≤ q₂ / c ≤ q₂ / c + ‖x‖² / τ²`. The width `τ` is arbitrary: the proof
only uses that the allowance `‖x‖² / τ²` is nonnegative. -/
theorem not_invented_of_le {c : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (τ : ℝ) {q₁ q₂ : V → ℝ}
    (hle : ∀ x, q₁ x ≤ q₂ x) (hq : ∀ x, 0 ≤ q₂ x) : ¬ Invented c τ q₁ q₂ := by
  rw [not_invented_iff]
  intro x
  have h1 : q₂ x ≤ q₂ x / c := by
    rw [le_div_iff₀ hc]
    nlinarith [hq x]
  have h2 : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
  linarith [hle x]

/-- Equal nonnegative forms are never flagged INVENTED (`0 < c ≤ 1`). -/
theorem not_invented_self {c : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (τ : ℝ) {q : V → ℝ}
    (hq : ∀ x, 0 ≤ q x) : ¬ Invented c τ q q :=
  not_invented_of_le hc hc1 τ (fun _ => le_rfl) hq

/-- Equal nonnegative forms are never flagged LOST (`0 < c ≤ 1`). -/
theorem not_lost_self {c : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (τ : ℝ) {q : V → ℝ}
    (hq : ∀ x, 0 ≤ q x) : ¬ Lost c τ q q :=
  not_invented_self hc hc1 τ hq

end Rule

/-- `ln 1.5 > 1/3`. Used only to discharge hypotheses at the pre-registered width `τPre`
(for instance `1/4 < τPre` and `1/τPre < 3`). -/
theorem one_third_lt_τPre : 1 / 3 < τPre := by
  have h := Real.log_lt_sub_one_of_pos (by norm_num : (0 : ℝ) < 2 / 3) (by norm_num)
  have h2 : Real.log (3 / 2) = -Real.log (2 / 3) := by
    rw [← Real.log_inv]
    norm_num
  rw [τPre, h2]
  linarith

/-! ## T5(i): P3 passes while P1 fails -/

section OneDim

/-- Box residual of example (i): `r u = k·u` on `ℝ`. -/
def rBox1 (k : ℝ) : ℝ → ℝ := fun u => k * u

/-- Emulator residual of example (i): `r̃ u = k·(u − a)` on `ℝ`, the box residual shifted
by `a` in parameter space. -/
def rEmu1 (k a : ℝ) : ℝ → ℝ := fun u => k * (u - a)

/-- The common Jacobian of `rBox1 k` and `rEmu1 k a`: the linear map `x ↦ k·x`
(the `1 × 1` matrix `[k]`). -/
def jac1 (k : ℝ) : ℝ →L[ℝ] ℝ := k • ContinuousLinearMap.id ℝ ℝ

@[simp] theorem rBox1_apply (k u : ℝ) : rBox1 k u = k * u := rfl

@[simp] theorem rEmu1_apply (k a u : ℝ) : rEmu1 k a u = k * (u - a) := rfl

@[simp] theorem jac1_apply (k x : ℝ) : jac1 k x = k * x := by
  simp [jac1]

/-- The emulator of example (i) differs from the box by a constant whitened output offset. -/
theorem rEmu1_sub_rBox1 (k a u : ℝ) : rEmu1 k a u - rBox1 k u = -(k * a) := by
  simp only [rEmu1_apply, rBox1_apply]
  ring

/-- The box residual of example (i) has derivative `k` at every point. -/
theorem hasDerivAt_rBox1 (k u : ℝ) : HasDerivAt (rBox1 k) k u := by
  unfold rBox1
  simpa using (hasDerivAt_id u).const_mul k

/-- The emulator residual of example (i) has derivative `k` at every point. -/
theorem hasDerivAt_rEmu1 (k a u : ℝ) : HasDerivAt (rEmu1 k a) k u := by
  unfold rEmu1
  simpa using ((hasDerivAt_id u).sub_const a).const_mul k

/-- The Jacobian of the box residual of example (i) is `jac1 k` at every point. -/
theorem hasFDerivAt_rBox1 (k u : ℝ) : HasFDerivAt (rBox1 k) (jac1 k) u := by
  rw [hasFDerivAt_iff_hasDerivAt]
  simpa using hasDerivAt_rBox1 k u

/-- The Jacobian of the emulator residual of example (i) is `jac1 k` at every point. -/
theorem hasFDerivAt_rEmu1 (k a u : ℝ) : HasFDerivAt (rEmu1 k a) (jac1 k) u := by
  rw [hasFDerivAt_iff_hasDerivAt]
  simpa using hasDerivAt_rEmu1 k a u

/-- The Fisher form of `jac1 k` is `x ↦ k²x²`. -/
theorem fisherForm_jac1 (k x : ℝ) : fisherForm (jac1 k) x = k ^ 2 * x ^ 2 := by
  simp [fisherForm, mul_pow]

/-- The box misfit of example (i) is `χ²(u) = k²u²`. -/
theorem chiSq_rBox1 (k u : ℝ) : chiSq (rBox1 k) u = k ^ 2 * u ^ 2 := by
  simp [chiSq, mul_pow]

/-- The emulator misfit of example (i) is `χ²(u) = k²(u − a)²`. -/
theorem chiSq_rEmu1 (k a u : ℝ) : chiSq (rEmu1 k a) u = k ^ 2 * (u - a) ^ 2 := by
  simp [chiSq, mul_pow]

/-- `0` is a global minimiser of the box misfit of example (i). -/
theorem rBox1_min (k u : ℝ) : chiSq (rBox1 k) 0 ≤ chiSq (rBox1 k) u :=
  chiSq_le_of_residual_eq_zero (by simp) u

/-- `a` is a global minimiser of the emulator misfit of example (i). -/
theorem rEmu1_min (k a u : ℝ) : chiSq (rEmu1 k a) a ≤ chiSq (rEmu1 k a) u :=
  chiSq_le_of_residual_eq_zero (by simp) u

/-- For `k ≠ 0`, `0` is the only global minimiser of the box misfit of example (i). -/
theorem rBox1_min_unique {k : ℝ} (hk : k ≠ 0) {u : ℝ}
    (h : chiSq (rBox1 k) u ≤ chiSq (rBox1 k) 0) : u = 0 := by
  rw [chiSq_rBox1, chiSq_rBox1] at h
  have h1 : (k * u) ^ 2 ≤ 0 := by nlinarith
  have h2 : k * u = 0 := by nlinarith [sq_nonneg (k * u)]
  exact (mul_eq_zero.mp h2).resolve_left hk

/-- For `k ≠ 0`, `a` is the only global minimiser of the emulator misfit of example (i). -/
theorem rEmu1_min_unique {k : ℝ} (hk : k ≠ 0) {a u : ℝ}
    (h : chiSq (rEmu1 k a) u ≤ chiSq (rEmu1 k a) a) : u = a := by
  rw [chiSq_rEmu1, chiSq_rEmu1] at h
  have h1 : (k * (u - a)) ^ 2 ≤ 0 := by nlinarith
  have h2 : k * (u - a) = 0 := by nlinarith [sq_nonneg (k * (u - a))]
  exact sub_eq_zero.mp ((mul_eq_zero.mp h2).resolve_left hk)

/-- The P1 excess of example (i), `χ²_box(û_emu) − χ²_box(û_box)` with `û_emu = a` and
`û_box = 0`, equals `k²a²`. -/
theorem p1Excess_rBox1 (k a : ℝ) : p1Excess (rBox1 k) a 0 = k ^ 2 * a ^ 2 := by
  simp [p1Excess, chiSq_rBox1]

/-- In example (i) with `k > 0`, P1 fails exactly when `|a| > 1/(2k)`: the condition
`|a| > 1/(2k)` of `p3_pass_p1_fail` is sharp. -/
theorem p1_fail_iff {k : ℝ} (hk : 0 < k) (a : ℝ) :
    1 / 4 < p1Excess (rBox1 k) a 0 ↔ 1 / (2 * k) < |a| := by
  rw [p1Excess_rBox1, div_lt_iff₀ (by positivity : (0 : ℝ) < 2 * k)]
  have h2 : k ^ 2 * a ^ 2 = (k * |a|) ^ 2 := by rw [mul_pow, sq_abs]
  rw [h2]
  have h0 : 0 ≤ k * |a| := by positivity
  constructor
  · intro h
    by_contra hcon
    have hle : |a| * (2 * k) ≤ 1 := not_lt.mp hcon
    nlinarith
  · intro h
    nlinarith

/-- Any nonzero offset fails P1 against a stiff enough box: for `a ≠ 0` there is a stiffness
`k > 0` with `|a| > 1/(2k)` (namely `k = 1/|a|`). -/
theorem exists_stiffness {a : ℝ} (ha : a ≠ 0) : ∃ k : ℝ, 0 < k ∧ 1 / (2 * k) < |a| := by
  have h : 0 < |a| := abs_pos.mpr ha
  refine ⟨1 / |a|, by positivity, ?_⟩
  have h2 : 1 / (2 * (1 / |a|)) = |a| / 2 := by
    field_simp
  rw [h2]
  linarith

/-- The hypotheses of `p3_pass_p1_fail` can be met with the emulator optimum `a` strictly
inside the parameter box `|u| ≤ τ`, for every `τ > 0` (take `a = τ/2`). -/
theorem exists_stiffness_offset_in_box {τ : ℝ} (hτ : 0 < τ) :
    ∃ k a : ℝ, 0 < k ∧ 1 / (2 * k) < |a| ∧ |a| < τ := by
  have ha : τ / 2 ≠ 0 := by positivity
  obtain ⟨k, hk, hka⟩ := exists_stiffness ha
  refine ⟨k, τ / 2, hk, hka, ?_⟩
  rw [abs_of_pos (by positivity)]
  linarith

/-- **T5(i) (P3 passes while P1 fails), explicit pair.** Box `r u = k·u` and emulator
`r̃ u = k·(u − a)` on `ℝ`, with `k > 0` and `|a| > 1/(2k)`. Then, for every structural factor
`0 < c ≤ 1` and every `τ`:

* `0` is the unique global minimiser of the box misfit and `a` is the unique global minimiser
  of the emulator misfit, so `û_box = 0` and `û_emu = a`;
* at `û_emu` both residuals have the same Jacobian `x ↦ k·x`, so the structural rule raises
  neither INVENTED nor LOST: P3 passes;
* the P1 excess `χ²_box(û_emu) − χ²_box(û_box)` equals `k²a²` and exceeds `1/4`: P1 fails.

The emulator differs from the box by the constant whitened output offset `−k·a`
(`rEmu1_sub_rBox1`), which a comparison of Jacobians cannot see. Here `σ_box = 1/k`, so the
hypothesis `|a| > 1/(2k)` says that the emulator's answer is more than `0.5 σ_box` away from
the box's; by `p1_fail_iff` it is sharp.

The width `τ` is unrestricted (the case of interest is `τ > 0`): the proof only uses that the
allowance `‖x‖²/τ²` is nonnegative, so the conclusion does not depend on how the allowance is
read at `τ = 0`. The rule is stated on the whole space `ℝ`, which is the pre-registered free
subspace whenever `û_emu = a` is not at a bound (`|a| < τ`); if `a` is at a bound the free
subspace is `{0}` and nothing is tested there. By `exists_stiffness_offset_in_box` the
hypotheses can be met with `|a| < τ` for every `τ > 0`, i.e. with `û_emu` strictly inside the
parameter box.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25." and
"P3, same structure at û_emu: neither INVENTED nor LOST". -/
theorem p3_pass_p1_fail {c τ k a : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (hk : 0 < k)
    (ha : 1 / (2 * k) < |a|) :
    -- `û_box = 0` is the unique global minimiser of the box misfit
    ((∀ u, chiSq (rBox1 k) 0 ≤ chiSq (rBox1 k) u) ∧
      ∀ u, chiSq (rBox1 k) u ≤ chiSq (rBox1 k) 0 → u = 0) ∧
    -- `û_emu = a` is the unique global minimiser of the emulator misfit
    ((∀ u, chiSq (rEmu1 k a) a ≤ chiSq (rEmu1 k a) u) ∧
      ∀ u, chiSq (rEmu1 k a) u ≤ chiSq (rEmu1 k a) a → u = a) ∧
    -- box and emulator have the same Jacobian `jac1 k` at `û_emu = a`
    (HasFDerivAt (rBox1 k) (jac1 k) a ∧ HasFDerivAt (rEmu1 k a) (jac1 k) a) ∧
    -- P3 passes at `û_emu`: neither INVENTED nor LOST
    (¬ Invented c τ (fisherForm (jac1 k)) (fisherForm (jac1 k)) ∧
      ¬ Lost c τ (fisherForm (jac1 k)) (fisherForm (jac1 k))) ∧
    -- P1 fails: the excess `χ²_box(û_emu) − χ²_box(û_box) = k²a²` exceeds `1/4`
    (p1Excess (rBox1 k) a 0 = k ^ 2 * a ^ 2 ∧ 1 / 4 < p1Excess (rBox1 k) a 0) :=
  ⟨⟨rBox1_min k, fun _ h => rBox1_min_unique hk.ne' h⟩,
    ⟨rEmu1_min k a, fun _ h => rEmu1_min_unique hk.ne' h⟩,
    ⟨hasFDerivAt_rBox1 k a, hasFDerivAt_rEmu1 k a a⟩,
    ⟨not_invented_self hc hc1 τ (fisherForm_nonneg _),
      not_lost_self hc hc1 τ (fisherForm_nonneg _)⟩,
    ⟨p1Excess_rBox1 k a, (p1_fail_iff hk a).mpr ha⟩⟩

-- Non-vacuity of `p3_pass_p1_fail`: the pre-registered constants, stiffness `k = 4`, offset
-- `a = 1/4`. All four hypotheses are discharged.
example :=
  p3_pass_p1_fail (c := cPre) (τ := τPre) (k := 4) (a := 1 / 4) cPre_pos cPre_lt_one.le
    (by norm_num) (by rw [abs_of_pos (by norm_num)]; norm_num)

-- The same pair, read off: the P1 excess is `4² · (1/4)² = 1 > 1/4`, and the emulator optimum
-- `a = 1/4` lies strictly inside the pre-registered parameter box `|u| ≤ ln 1.5`.
example : p1Excess (rBox1 4) (1 / 4) 0 = 1 := by
  rw [p1Excess_rBox1]
  norm_num

example : |(1 / 4 : ℝ)| < τPre := by
  rw [abs_of_pos (by norm_num)]
  linarith [one_third_lt_τPre]

-- The hypotheses are also met on the edge of the parameter box, `a = τ`, `k = 1/τ`. There the
-- only coordinate is at a bound, so the free subspace of the pre-registered P3 is trivial; the
-- theorem shows that the full-space rule raises no flag either.
example {τ : ℝ} (hτ : 0 < τ) :=
  p3_pass_p1_fail (c := cPre) (τ := τ) (k := 1 / τ) (a := τ) cPre_pos cPre_lt_one.le
    (by positivity)
    (by
      have h : 1 / (2 * (1 / τ)) = τ / 2 := by
        field_simp
      rw [abs_of_pos hτ, h]
      linarith)

/-- **T5(i) (P3 does not imply P1), any P1 threshold.** For every structural factor
`0 < c ≤ 1`, every range width `τ > 0` and every P1 threshold `δ` there is a box / emulator
pair on `ℝ` such that

* both optima lie strictly inside the parameter box `|u| ≤ τ` (so no coordinate is at a bound),
  and each is the unique global minimiser of its misfit;
* the Jacobians of the box and of the emulator at `û_emu` coincide, and P3 passes at `û_emu`:
  neither INVENTED nor LOST between their Fisher forms;
* P1 fails at threshold `δ`: `χ²_box(û_emu) − χ²_box(û_box) > δ`.

The pair is `rBox1 k`, `rEmu1 k a` with `a = τ/2` and `k = 2(|δ| + 1)/τ`, for which the excess
is `(|δ| + 1)²`. This covers the pre-registered threshold `0.25` and its sensitivity rows
`0.12` and `0.5`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25." and
"Thresholds: [...] P1 ≤ 0.25 (rows 0.12, 0.5)". -/
theorem p3_not_imp_p1_threshold {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (hτ : 0 < τ) (δ : ℝ) :
    ∃ (r re : ℝ → ℝ) (J Je : ℝ →L[ℝ] ℝ) (uBox uEmu : ℝ),
      -- both optima lie strictly inside the parameter box `|u| ≤ τ`
      (|uBox| < τ ∧ |uEmu| < τ) ∧
      -- `uBox` is the unique global minimiser of the box misfit
      ((∀ u, chiSq r uBox ≤ chiSq r u) ∧ ∀ u, chiSq r u ≤ chiSq r uBox → u = uBox) ∧
      -- `uEmu` is the unique global minimiser of the emulator misfit
      ((∀ u, chiSq re uEmu ≤ chiSq re u) ∧ ∀ u, chiSq re u ≤ chiSq re uEmu → u = uEmu) ∧
      -- `J`, `Je` are the Jacobians of the box and of the emulator at `û_emu`; they coincide
      (HasFDerivAt r J uEmu ∧ HasFDerivAt re Je uEmu ∧ Je = J) ∧
      -- P3 passes: neither INVENTED nor LOST
      (¬ Invented c τ (fisherForm Je) (fisherForm J) ∧
        ¬ Lost c τ (fisherForm Je) (fisherForm J)) ∧
      -- P1 fails at threshold `δ`
      δ < p1Excess r uEmu uBox := by
  have hk : 0 < 2 * (|δ| + 1) / τ := by positivity
  have hexc : p1Excess (rBox1 (2 * (|δ| + 1) / τ)) (τ / 2) 0 = (|δ| + 1) ^ 2 := by
    rw [p1Excess_rBox1]
    field_simp
  refine ⟨rBox1 (2 * (|δ| + 1) / τ), rEmu1 (2 * (|δ| + 1) / τ) (τ / 2),
    jac1 (2 * (|δ| + 1) / τ), jac1 (2 * (|δ| + 1) / τ), 0, τ / 2, ⟨?_, ?_⟩,
    ⟨rBox1_min _, fun _ h => rBox1_min_unique hk.ne' h⟩,
    ⟨rEmu1_min _ _, fun _ h => rEmu1_min_unique hk.ne' h⟩,
    ⟨hasFDerivAt_rBox1 _ _, hasFDerivAt_rEmu1 _ _ _, rfl⟩,
    ⟨not_invented_self hc hc1 τ (fisherForm_nonneg _),
      not_lost_self hc hc1 τ (fisherForm_nonneg _)⟩, ?_⟩
  · rw [abs_zero]
    exact hτ
  · rw [abs_of_pos (by positivity)]
    linarith
  · rw [hexc]
    nlinarith [abs_nonneg δ, le_abs_self δ]

/-- **T5(i) (P3 does not imply P1).** For every structural factor `0 < c ≤ 1` and every range
width `τ > 0` there is a box / emulator pair on `ℝ` such that

* both optima lie strictly inside the parameter box `|u| ≤ τ` (so no coordinate is at a bound),
  and each is the unique global minimiser of its misfit;
* the Jacobians of the box and of the emulator at `û_emu` coincide, and P3 passes at `û_emu`:
  neither INVENTED nor LOST between their Fisher forms;
* P1 fails: `χ²_box(û_emu) − χ²_box(û_box) > 1/4`.

So P3 alone does not give P1, not even with identical Jacobians. This is
`p3_not_imp_p1_threshold` at `δ = 1/4`; the explicit pair is described in `p3_pass_p1_fail`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25.",
"P3, same structure at û_emu: neither INVENTED nor LOST" and
"G-d: at least k of 60 pairs pass P1 and P3". -/
theorem p3_not_imp_p1 {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (hτ : 0 < τ) :
    ∃ (r re : ℝ → ℝ) (J Je : ℝ →L[ℝ] ℝ) (uBox uEmu : ℝ),
      -- both optima lie strictly inside the parameter box `|u| ≤ τ`
      (|uBox| < τ ∧ |uEmu| < τ) ∧
      -- `uBox` is the unique global minimiser of the box misfit
      ((∀ u, chiSq r uBox ≤ chiSq r u) ∧ ∀ u, chiSq r u ≤ chiSq r uBox → u = uBox) ∧
      -- `uEmu` is the unique global minimiser of the emulator misfit
      ((∀ u, chiSq re uEmu ≤ chiSq re u) ∧ ∀ u, chiSq re u ≤ chiSq re uEmu → u = uEmu) ∧
      -- `J`, `Je` are the Jacobians of the box and of the emulator at `û_emu`; they coincide
      (HasFDerivAt r J uEmu ∧ HasFDerivAt re Je uEmu ∧ Je = J) ∧
      -- P3 passes: neither INVENTED nor LOST
      (¬ Invented c τ (fisherForm Je) (fisherForm J) ∧
        ¬ Lost c τ (fisherForm Je) (fisherForm J)) ∧
      -- P1 fails
      1 / 4 < p1Excess r uEmu uBox :=
  p3_not_imp_p1_threshold hc hc1 hτ (1 / 4)

/-- **T5(i), pre-registered instance** (`c = 0.64`, `τ = ln 1.5`): P3 does not imply P1.
The statement is `p3_not_imp_p1` at `c = cPre`, `τ = τPre`.

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem p3_not_imp_p1_pre :
    ∃ (r re : ℝ → ℝ) (J Je : ℝ →L[ℝ] ℝ) (uBox uEmu : ℝ),
      (|uBox| < τPre ∧ |uEmu| < τPre) ∧
      ((∀ u, chiSq r uBox ≤ chiSq r u) ∧ ∀ u, chiSq r u ≤ chiSq r uBox → u = uBox) ∧
      ((∀ u, chiSq re uEmu ≤ chiSq re u) ∧ ∀ u, chiSq re u ≤ chiSq re uEmu → u = uEmu) ∧
      (HasFDerivAt r J uEmu ∧ HasFDerivAt re Je uEmu ∧ Je = J) ∧
      (¬ Invented cPre τPre (fisherForm Je) (fisherForm J) ∧
        ¬ Lost cPre τPre (fisherForm Je) (fisherForm J)) ∧
      1 / 4 < p1Excess r uEmu uBox :=
  p3_not_imp_p1 cPre_pos cPre_lt_one.le τPre_pos

-- Non-vacuity of `p3_not_imp_p1` and `p3_not_imp_p1_threshold` at concrete values, including
-- the sensitivity rows `c = 0.72`, `c = 0.5` and the P1 row `0.5`.
example := p3_not_imp_p1 (c := 18 / 25) (τ := 1) (by norm_num) (by norm_num) one_pos

example := p3_not_imp_p1_threshold (c := 1 / 2) (τ := τPre) (by norm_num) (by norm_num)
  τPre_pos (1 / 2)

end OneDim

/-! ## T5(ii): P1 passes while P3 fails -/

section TwoDim

/-- `ℝ²` with the Euclidean norm. Coordinates are `u 0` (written `u₁` in the comments) and
`u 1` (written `u₂`). -/
abbrev E2 : Type := EuclideanSpace ℝ (Fin 2)

/-- The second basis vector `e₂ = (0, 1)` of `ℝ²`. -/
local notation "e₂" => (EuclideanSpace.single (1 : Fin 2) (1 : ℝ) : E2)

/-- Box residual of example (ii): `r (u₁, u₂) = (k·u₁, 0)`. The direction `u₂` is an exact
null of the box (`rBox2_eq_of_fst_eq`). -/
def rBox2 (k : ℝ) : E2 → E2 := fun u => !₂[k * u 0, 0]

/-- Emulator residual of example (ii): `r̃ (u₁, u₂) = (k·u₁, η·sin (M·u₂/η))`, the box
residual plus a ripple of amplitude `η` and slope `M` along the box's null direction. -/
def rEmu2 (k η M : ℝ) : E2 → E2 := fun u => !₂[k * u 0, η * Real.sin (M * u 1 / η)]

/-- The linear map of the diagonal matrix `diag(k, m)`, i.e. `(x₁, x₂) ↦ (k·x₁, m·x₂)`
(see `jac2_apply`). The box Jacobian of example (ii) is `jac2 k 0`; the emulator Jacobian at
`0` is `jac2 k M`. -/
def jac2 (k m : ℝ) : E2 →L[ℝ] E2 :=
  Matrix.toEuclideanCLM (n := Fin 2) (𝕜 := ℝ) !![k, 0; 0, m]

/-- `jac2 k m` is the map `(x₁, x₂) ↦ (k·x₁, m·x₂)`. -/
theorem jac2_apply (k m : ℝ) (x : E2) : jac2 k m x = !₂[k * x 0, m * x 1] := by
  ext i
  fin_cases i <;> simp [jac2, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

/-- The squared Euclidean norm of `(a, b)`. -/
theorem norm_sq_vec2 (a b : ℝ) : ‖(!₂[a, b] : E2)‖ ^ 2 = a ^ 2 + b ^ 2 := by
  simp [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]

/-- The squared Euclidean norm on `ℝ²` in coordinates. -/
theorem norm_sq_E2 (x : E2) : ‖x‖ ^ 2 = x 0 ^ 2 + x 1 ^ 2 := by
  simp [EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]

/-- The Fisher form of `jac2 k m` is `x ↦ k²x₁² + m²x₂²`. -/
theorem fisherForm_jac2 (k m : ℝ) (x : E2) :
    fisherForm (jac2 k m) x = k ^ 2 * x 0 ^ 2 + m ^ 2 * x 1 ^ 2 := by
  rw [fisherForm_apply, jac2_apply, norm_sq_vec2]
  ring

/-- Fréchet derivative of a map into `ℝ²` from the derivatives of its two coordinates. -/
theorem hasFDerivAt_vec2 {H : Type*} [NormedAddCommGroup H] [NormedSpace ℝ H]
    {f g : H → ℝ} {f' g' : H →L[ℝ] ℝ} {L : H →L[ℝ] E2} {u : H}
    (hf : HasFDerivAt f f' u) (hg : HasFDerivAt g g' u)
    (h0 : ∀ x, L x 0 = f' x) (h1 : ∀ x, L x 1 = g' x) :
    HasFDerivAt (fun x => (!₂[f x, g x] : E2)) L u := by
  rw [← hasFDerivWithinAt_univ, hasFDerivWithinAt_euclidean]
  intro i
  rw [hasFDerivWithinAt_univ]
  fin_cases i
  · exact hf.congr_fderiv (ContinuousLinearMap.ext fun x => (h0 x).symm)
  · exact hg.congr_fderiv (ContinuousLinearMap.ext fun x => (h1 x).symm)

/-- The ripple `t ↦ η·sin (M·t/η)` has derivative `M·cos (M·t/η)` (for `η ≠ 0`). -/
theorem hasDerivAt_ripple (M : ℝ) {η : ℝ} (hη : η ≠ 0) (t : ℝ) :
    HasDerivAt (fun t : ℝ => η * Real.sin (M * t / η)) (M * Real.cos (M * t / η)) t := by
  have hlin : HasDerivAt (fun t : ℝ => M * t / η) (M / η) t := by
    simpa using ((hasDerivAt_id t).const_mul M).div_const η
  have h := hlin.sin.const_mul η
  convert h using 1
  field_simp

/-- The Jacobian of the box residual of example (ii) is `diag(k, 0)` at every point. -/
theorem hasFDerivAt_rBox2 (k : ℝ) (u : E2) : HasFDerivAt (rBox2 k) (jac2 k 0) u := by
  have h0 : HasFDerivAt (fun x : E2 => k * x 0)
      (k • EuclideanSpace.proj (𝕜 := ℝ) (0 : Fin 2)) u :=
    (PiLp.hasFDerivAt_apply (𝕜 := ℝ) 2 u (0 : Fin 2)).const_mul k
  have h1 : HasFDerivAt (fun _ : E2 => (0 : ℝ)) (0 : E2 →L[ℝ] ℝ) u := hasFDerivAt_const 0 u
  exact hasFDerivAt_vec2 h0 h1 (fun x => by simp [jac2_apply]) (fun x => by simp [jac2_apply])

/-- The Jacobian of the emulator residual of example (ii) at `u` is
`diag(k, M·cos (M·u₂/η))` (for `η ≠ 0`). -/
theorem hasFDerivAt_rEmu2 (k M : ℝ) {η : ℝ} (hη : η ≠ 0) (u : E2) :
    HasFDerivAt (rEmu2 k η M) (jac2 k (M * Real.cos (M * u 1 / η))) u := by
  have h0 : HasFDerivAt (fun x : E2 => k * x 0)
      (k • EuclideanSpace.proj (𝕜 := ℝ) (0 : Fin 2)) u :=
    (PiLp.hasFDerivAt_apply (𝕜 := ℝ) 2 u (0 : Fin 2)).const_mul k
  have h1 : HasFDerivAt ((fun t : ℝ => η * Real.sin (M * t / η)) ∘ fun x : E2 => x 1)
      ((M * Real.cos (M * u 1 / η)) • EuclideanSpace.proj (𝕜 := ℝ) (1 : Fin 2)) u :=
    (hasDerivAt_ripple M hη (u 1)).comp_hasFDerivAt u
      (PiLp.hasFDerivAt_apply (𝕜 := ℝ) 2 u (1 : Fin 2))
  exact hasFDerivAt_vec2 h0 h1 (fun x => by simp [jac2_apply]) (fun x => by simp [jac2_apply])

/-- The Jacobian of the emulator residual of example (ii) at `0` is `diag(k, M)`
(for `η ≠ 0`). -/
theorem hasFDerivAt_rEmu2_zero (k M : ℝ) {η : ℝ} (hη : η ≠ 0) :
    HasFDerivAt (rEmu2 k η M) (jac2 k M) 0 := by
  simpa using hasFDerivAt_rEmu2 k M hη 0

/-- The box residual of example (ii) vanishes at `0`. -/
theorem rBox2_zero (k : ℝ) : rBox2 k 0 = 0 := by
  ext i
  fin_cases i <;> simp [rBox2]

/-- The emulator residual of example (ii) vanishes at `0`. -/
theorem rEmu2_zero (k η M : ℝ) : rEmu2 k η M 0 = 0 := by
  ext i
  fin_cases i <;> simp [rEmu2]

/-- The direction `u₂` is an exact null of the box of example (ii): the box residual does not
depend on `u₂` at all. -/
theorem rBox2_eq_of_fst_eq (k : ℝ) {u v : E2} (h : u 0 = v 0) : rBox2 k u = rBox2 k v := by
  simp only [rBox2, h]

/-- The box misfit of example (ii) is `χ²(u) = k²u₁²`. -/
theorem chiSq_rBox2 (k : ℝ) (u : E2) : chiSq (rBox2 k) u = k ^ 2 * u 0 ^ 2 := by
  simp only [chiSq, rBox2]
  rw [norm_sq_vec2]
  ring

/-- The emulator misfit of example (ii) is `χ²(u) = k²u₁² + η²·sin² (M·u₂/η)`. -/
theorem chiSq_rEmu2 (k η M : ℝ) (u : E2) :
    chiSq (rEmu2 k η M) u = k ^ 2 * u 0 ^ 2 + η ^ 2 * Real.sin (M * u 1 / η) ^ 2 := by
  simp only [chiSq, rEmu2]
  rw [norm_sq_vec2]
  ring

/-- `0` is a global minimiser of the box misfit of example (ii). -/
theorem rBox2_min (k : ℝ) (u : E2) : chiSq (rBox2 k) 0 ≤ chiSq (rBox2 k) u :=
  chiSq_le_of_residual_eq_zero (rBox2_zero k) u

/-- `0` is a global minimiser of the emulator misfit of example (ii). -/
theorem rEmu2_min (k η M : ℝ) (u : E2) : chiSq (rEmu2 k η M) 0 ≤ chiSq (rEmu2 k η M) u :=
  chiSq_le_of_residual_eq_zero (rEmu2_zero k η M) u

/-- In example (ii) the emulator differs from the box only by the ripple in the second
output. -/
theorem rEmu2_sub_rBox2 (k η M : ℝ) (u : E2) :
    rEmu2 k η M u - rBox2 k u = !₂[0, η * Real.sin (M * u 1 / η)] := by
  ext i
  fin_cases i <;> simp [rEmu2, rBox2]

/-- In example (ii) the whitened forward error of the emulator is at most `η` at every point
(Euclidean norm, `η ≥ 0`). -/
theorem norm_rEmu2_sub_rBox2_le (k M : ℝ) {η : ℝ} (hη : 0 ≤ η) (u : E2) :
    ‖rEmu2 k η M u - rBox2 k u‖ ≤ η := by
  have h1 : ‖rEmu2 k η M u - rBox2 k u‖ ^ 2 = (η * Real.sin (M * u 1 / η)) ^ 2 := by
    rw [rEmu2_sub_rBox2, norm_sq_vec2]
    ring
  have h2 : (η * Real.sin (M * u 1 / η)) ^ 2 ≤ η ^ 2 := by
    have := Real.sin_sq_le_one (M * u 1 / η)
    rw [mul_pow]
    nlinarith [sq_nonneg η]
  exact le_of_sq_le_sq (h1 ▸ h2) hη

/-- First coordinate of the second basis vector `e₂`. -/
theorem e2_zero : e₂ 0 = 0 := by
  simp

/-- Second coordinate of the second basis vector `e₂`. -/
theorem e2_one : e₂ 1 = 1 := by
  simp

/-- The second basis vector `e₂` is a unit vector. -/
theorem norm_e2 : ‖e₂‖ = 1 := by
  simp

/-- Along `e₂` the form `diag(k², m²)` holds information `m²`. In particular the box form
`diag(k², 0)` holds none there (`σ_box` infinite along `e₂`), and for the emulator form
`diag(k², M²)` the conditional `σ` along `e₂` is `1/|M|`. -/
theorem fisherForm_jac2_e2 (k m : ℝ) : fisherForm (jac2 k m) e₂ = m ^ 2 := by
  rw [fisherForm_jac2, e2_zero, e2_one]
  ring

/-- The Fisher form of `diag(k, m)` depends on `m` only through `m²`. -/
theorem fisherForm_jac2_congr (k : ℝ) {m m' : ℝ} (h : m ^ 2 = m' ^ 2) :
    fisherForm (jac2 k m) = fisherForm (jac2 k m') := by
  funext x
  rw [fisherForm_jac2, fisherForm_jac2, h]

/-- The INVENTED inequality for the emulator form `diag(k², m²)` against the box form
`diag(k², 0)` holds at the second basis vector `e₂` as soon as `|m| > 1/τ`: there the emulator
holds information `m²`, the box holds none, and the allowance is `1/τ²`.

The hypothesis `0 < c` is not used by the proof (the box form vanishes at `e₂`); it only
excludes `c = 0`, where `qb x / c` would be evaluated by the convention `x / 0 = 0`. -/
theorem invented_jac2_at_e2 {c τ : ℝ} (_hc : 0 < c) (hτ : 0 < τ) {m : ℝ} (hm : 1 / τ < |m|)
    (k : ℝ) :
    fisherForm (jac2 k m) e₂ > fisherForm (jac2 k 0) e₂ / c + ‖e₂‖ ^ 2 / τ ^ 2 := by
  have h0 : 0 < 1 / τ := by positivity
  have h1 : (1 / τ) ^ 2 < m ^ 2 := by
    rw [← sq_abs m]
    exact pow_lt_pow_left₀ hm h0.le two_ne_zero
  rw [fisherForm_jac2_e2, fisherForm_jac2_e2, norm_e2]
  have h2 : (0 : ℝ) ^ 2 / c + 1 ^ 2 / τ ^ 2 = (1 / τ) ^ 2 := by
    ring
  rw [h2]
  exact h1

/-- The emulator form `diag(k², m²)` is INVENTED against the box form `diag(k², 0)` as soon as
`|m| > 1/τ`, with witness `e₂` (`invented_jac2_at_e2`). For the role of `0 < c` see there. -/
theorem invented_jac2 {c τ : ℝ} (hc : 0 < c) (hτ : 0 < τ) {m : ℝ} (hm : 1 / τ < |m|) (k : ℝ) :
    Invented c τ (fisherForm (jac2 k m)) (fisherForm (jac2 k 0)) :=
  ⟨e₂, invented_jac2_at_e2 hc hτ hm k⟩

/-- Sharpness: for `0 < c ≤ 1` and `τ > 0`, the emulator form `diag(k², m²)` is INVENTED
against the box form `diag(k², 0)` exactly when `|m| > 1/τ`, i.e. exactly when the emulator's
conditional `σ` along the box's null direction, `1/|m|`, is smaller than `τ`. -/
theorem invented_jac2_iff {c τ : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (hτ : 0 < τ) (k m : ℝ) :
    Invented c τ (fisherForm (jac2 k m)) (fisherForm (jac2 k 0)) ↔ 1 / τ < |m| := by
  refine ⟨?_, fun hm => invented_jac2 hc hτ hm k⟩
  rintro ⟨x, hx⟩
  rw [fisherForm_jac2, fisherForm_jac2, norm_sq_E2] at hx
  have hA : k ^ 2 * x 0 ^ 2 + 0 ^ 2 * x 1 ^ 2 ≤ (k ^ 2 * x 0 ^ 2 + 0 ^ 2 * x 1 ^ 2) / c := by
    rw [le_div_iff₀ hc]
    nlinarith [mul_nonneg (sq_nonneg k) (sq_nonneg (x 0))]
  have hsplit : (x 0 ^ 2 + x 1 ^ 2) / τ ^ 2 = x 0 ^ 2 * (1 / τ) ^ 2 + x 1 ^ 2 * (1 / τ) ^ 2 := by
    ring
  rw [hsplit] at hx
  have hT : 0 ≤ x 0 ^ 2 * (1 / τ) ^ 2 := by positivity
  have hkey : x 1 ^ 2 * (1 / τ) ^ 2 < m ^ 2 * x 1 ^ 2 := by linarith
  have hsq : (1 / τ) ^ 2 < m ^ 2 := by
    by_contra hcon
    have hle : m ^ 2 ≤ (1 / τ) ^ 2 := not_lt.mp hcon
    nlinarith [sq_nonneg (x 1)]
  have habs := sq_lt_sq.mp hsq
  rwa [abs_of_pos (by positivity : (0 : ℝ) < 1 / τ)] at habs

/-- The emulator form `diag(k², m²)` is never LOST against the box form `diag(k², 0)`
(`0 < c ≤ 1`): the emulator holds at least as much information as the box in every direction.
So in example (ii) P3 fails through INVENTED only. -/
theorem not_lost_jac2 {c : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (τ k m : ℝ) :
    ¬ Lost c τ (fisherForm (jac2 k m)) (fisherForm (jac2 k 0)) := by
  refine not_invented_of_le hc hc1 τ (fun x => ?_) (fisherForm_nonneg _)
  rw [fisherForm_jac2, fisherForm_jac2]
  nlinarith [mul_nonneg (sq_nonneg m) (sq_nonneg (x 1))]

/-- **T5(ii) (P1 passes while P3 fails), explicit pair.** Box `r (u₁,u₂) = (k·u₁, 0)` and
emulator `r̃ (u₁,u₂) = (k·u₁, η·sin (M·u₂/η))` on Euclidean `ℝ²`, with `η > 0`, `τ > 0`,
`M > 1/τ`, any `k`, and any structural factor `c > 0`. Then:

* `0` is a global minimiser of the box misfit and of the emulator misfit (both residuals
  vanish there), so `û_box = û_emu = 0`;
* at `û_emu = 0` the box Jacobian is `diag(k, 0)` and the emulator Jacobian is `diag(k, M)`;
* the P1 excess `χ²_box(û_emu) − χ²_box(û_box)` is `0 ≤ 1/4`: P1 passes;
* the emulator is INVENTED at `û_emu` (witness `e₂`: the emulator holds information
  `M² > 1/τ²` in a direction where the box holds none): P3 fails;
* `‖r̃ u − r u‖ ≤ η` at every `u`: the whitened forward error is uniformly at most `η`, and
  none of the above depends on how small `η` is.

Since `τ > 0`, the optimum `0` is strictly inside the parameter box `|u_j| ≤ τ`: no coordinate
is at a bound, so the rule on the whole space, stated here, is the pre-registered P3.

The direction `u₂` is an exact null of the box, so the box optimum is not unique, and the
emulator misfit has further global minimisers as well (`optima_not_unique`): "both optima at
0" means that `0` is an optimum of both. `p1_pass_p3_fail_every_optimum` shows that P1 passes
and the emulator is INVENTED for every choice of the two optima (see there for the reading at
an optimum on the edge of the parameter box). `invented_jac2_iff` shows that the condition
`M > 1/τ` is sharp, and `not_lost_jac2` that the pair is never LOST.

Changed vs target: the hypothesis `0 < c` is added. The proof does not use it; it only
excludes `c = 0`, where `qb x / c` would be evaluated by the convention `x / 0 = 0`.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25." and
"P3, same structure at û_emu: neither INVENTED nor LOST". -/
theorem p1_pass_p3_fail {c τ k η M : ℝ} (hc : 0 < c) (hτ : 0 < τ) (hη : 0 < η)
    (hM : 1 / τ < M) :
    -- `û_box = 0` and `û_emu = 0` are global minimisers of the box / emulator misfit
    ((∀ u, chiSq (rBox2 k) 0 ≤ chiSq (rBox2 k) u) ∧
      ∀ u, chiSq (rEmu2 k η M) 0 ≤ chiSq (rEmu2 k η M) u) ∧
    -- the Jacobians at `û_emu = 0` are `diag(k, 0)` (box) and `diag(k, M)` (emulator)
    (HasFDerivAt (rBox2 k) (jac2 k 0) 0 ∧ HasFDerivAt (rEmu2 k η M) (jac2 k M) 0) ∧
    -- P1 passes: the excess is `0`
    (p1Excess (rBox2 k) 0 0 = 0 ∧ p1Excess (rBox2 k) 0 0 ≤ 1 / 4) ∧
    -- P3 fails: INVENTED
    Invented c τ (fisherForm (jac2 k M)) (fisherForm (jac2 k 0)) ∧
    -- the whitened forward error of the emulator is at most `η` everywhere
    ∀ u, ‖rEmu2 k η M u - rBox2 k u‖ ≤ η := by
  have hp : p1Excess (rBox2 k) 0 0 = 0 := p1Excess_self _ _
  refine ⟨⟨rBox2_min k, rEmu2_min k η M⟩,
    ⟨hasFDerivAt_rBox2 k 0, hasFDerivAt_rEmu2_zero k M hη.ne'⟩, ⟨hp, ?_⟩,
    invented_jac2 hc hτ (lt_of_lt_of_le hM (le_abs_self M)) k,
    norm_rEmu2_sub_rBox2_le k M hη.le⟩
  rw [hp]
  norm_num

-- Non-vacuity of `p1_pass_p3_fail`: the pre-registered constants, `k = 1`, ripple amplitude
-- `η = 1/100`, slope `M = 3 > 1/ln 1.5`. All four hypotheses are discharged.
example :=
  p1_pass_p3_fail (c := cPre) (τ := τPre) (k := 1) (η := 1 / 100) (M := 3) cPre_pos τPre_pos
    (by norm_num) (by rw [div_lt_iff₀ τPre_pos]; linarith [one_third_lt_τPre])

/-- **T5(ii) (P1 does not imply P3).** For every structural factor `c > 0`, every range width
`τ > 0` and every tolerance `η > 0` there is a box / emulator pair on Euclidean `ℝ²` such that

* both optima lie strictly inside the parameter box `|u_j| ≤ τ` (so no coordinate is at a
  bound), each is a global minimiser of its misfit, and they coincide: `û_emu = û_box`;
* P1 passes: `χ²_box(û_emu) − χ²_box(û_box) = 0 ≤ 1/4`;
* P3 fails at `û_emu`: the emulator is INVENTED against the box, between the Fisher forms of
  the two Jacobians at `û_emu`;
* the whitened forward error of the emulator is at most `η` at every `u`.

So P1 alone does not give P3, not even with identical answers and an arbitrarily small uniform
forward error. The pair is `rBox2 1`, `rEmu2 1 η (2/τ)` of `p1_pass_p3_fail`, with both optima
at `0`.

Changed vs target: the hypothesis `0 < c` is added (see `p1_pass_p3_fail`).

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25.",
"P3, same structure at û_emu: neither INVENTED nor LOST",
"G-d: at least k of 60 pairs pass P1 and P3" and
"forward accuracy does not certify invertibility". -/
theorem p1_not_imp_p3 {c τ η : ℝ} (hc : 0 < c) (hτ : 0 < τ) (hη : 0 < η) :
    ∃ (r re : E2 → E2) (J Je : E2 →L[ℝ] E2) (uBox uEmu : E2),
      -- both optima lie strictly inside the parameter box `|u_j| ≤ τ`
      ((∀ i, |uBox i| < τ) ∧ ∀ i, |uEmu i| < τ) ∧
      -- `uBox`, `uEmu` are global minimisers of the box / emulator misfit; they coincide
      ((∀ u, chiSq r uBox ≤ chiSq r u) ∧ (∀ u, chiSq re uEmu ≤ chiSq re u) ∧ uEmu = uBox) ∧
      -- `J`, `Je` are the Jacobians of the box and of the emulator at `û_emu`
      (HasFDerivAt r J uEmu ∧ HasFDerivAt re Je uEmu) ∧
      -- P1 passes: the excess is `0`
      (p1Excess r uEmu uBox = 0 ∧ p1Excess r uEmu uBox ≤ 1 / 4) ∧
      -- P3 fails: INVENTED
      Invented c τ (fisherForm Je) (fisherForm J) ∧
      -- the whitened forward error of the emulator is at most `η` everywhere
      ∀ u, ‖re u - r u‖ ≤ η := by
  have hM : 1 / τ < 2 / τ := by
    rw [div_lt_div_iff_of_pos_right hτ]
    norm_num
  obtain ⟨⟨h1, h1'⟩, h2, h3, h4, h5⟩ := p1_pass_p3_fail (k := 1) hc hτ hη hM
  exact ⟨rBox2 1, rEmu2 1 η (2 / τ), jac2 1 0, jac2 1 (2 / τ), 0, 0,
    ⟨fun i => by simpa using hτ, fun i => by simpa using hτ⟩, ⟨h1, h1', rfl⟩, h2, h3, h4, h5⟩

/-- **T5(ii), pre-registered instance** (`c = 0.64`, `τ = ln 1.5`): P1 does not imply P3, for
every forward tolerance `η > 0`. The statement is `p1_not_imp_p3` at `c = cPre`, `τ = τPre`.

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64". -/
theorem p1_not_imp_p3_pre {η : ℝ} (hη : 0 < η) :
    ∃ (r re : E2 → E2) (J Je : E2 →L[ℝ] E2) (uBox uEmu : E2),
      ((∀ i, |uBox i| < τPre) ∧ ∀ i, |uEmu i| < τPre) ∧
      ((∀ u, chiSq r uBox ≤ chiSq r u) ∧ (∀ u, chiSq re uEmu ≤ chiSq re u) ∧ uEmu = uBox) ∧
      (HasFDerivAt r J uEmu ∧ HasFDerivAt re Je uEmu) ∧
      (p1Excess r uEmu uBox = 0 ∧ p1Excess r uEmu uBox ≤ 1 / 4) ∧
      Invented cPre τPre (fisherForm Je) (fisherForm J) ∧
      ∀ u, ‖re u - r u‖ ≤ η :=
  p1_not_imp_p3 cPre_pos τPre_pos hη

-- Non-vacuity of `p1_not_imp_p3` at concrete values, including the sensitivity rows
-- `c = 0.72` and `c = 0.5`.
example := p1_not_imp_p3 (c := 18 / 25) (τ := 1) (η := 1 / 1000) (by norm_num) one_pos
  (by norm_num)

example := p1_not_imp_p3 (c := 1 / 2) (τ := τPre) (η := 1 / 1000) (by norm_num) τPre_pos
  (by norm_num)

example := p1_not_imp_p3_pre (η := 1 / 1000) (by norm_num)

/-! ### The optima of pair (ii) are not unique, and the choice does not matter -/

/-- Non-uniqueness of the box optimum in example (ii): every point with `u₁ = 0` is a global
minimiser of the box misfit, whatever its `u₂`. -/
theorem rBox2_min_of_fst_eq_zero (k : ℝ) {u : E2} (h : u 0 = 0) (v : E2) :
    chiSq (rBox2 k) u ≤ chiSq (rBox2 k) v := by
  have h0 : chiSq (rBox2 k) u = 0 := by
    rw [chiSq_rBox2, h]
    ring
  rw [h0]
  exact chiSq_nonneg _ _

/-- Non-uniqueness of the emulator optimum in example (ii): the ripple vanishes again at
`u₂ = π·η/M`, so `(0, π·η/M)` is a global minimiser of the emulator misfit
(`η ≠ 0`, `M ≠ 0`). -/
theorem rEmu2_min_at_ripple_zero (k : ℝ) {η M : ℝ} (hη : η ≠ 0) (hM : M ≠ 0) (v : E2) :
    chiSq (rEmu2 k η M) !₂[0, Real.pi * η / M] ≤ chiSq (rEmu2 k η M) v := by
  have h : M * (Real.pi * η / M) / η = Real.pi := by
    field_simp
  have h0 : chiSq (rEmu2 k η M) !₂[0, Real.pi * η / M] = 0 := by
    rw [chiSq_rEmu2]
    simp [h]
  rw [h0]
  exact chiSq_nonneg _ _

/-- In example (ii) neither optimum is unique: besides `0`, the box misfit is also minimised at
`e₂` and the emulator misfit at `(0, π·η/M)` (`η ≠ 0`, `M ≠ 0`). So "both optima at 0" means
that `0` is an optimum of both; `p1_pass_p3_fail_every_optimum` deals with the other
choices. -/
theorem optima_not_unique (k : ℝ) {η M : ℝ} (hη : η ≠ 0) (hM : M ≠ 0) :
    (∃ u : E2, u ≠ 0 ∧ ∀ v, chiSq (rBox2 k) u ≤ chiSq (rBox2 k) v) ∧
    ∃ u : E2, u ≠ 0 ∧ ∀ v, chiSq (rEmu2 k η M) u ≤ chiSq (rEmu2 k η M) v := by
  refine ⟨⟨e₂, ?_, rBox2_min_of_fst_eq_zero k e2_zero⟩,
    ⟨!₂[0, Real.pi * η / M], ?_, rEmu2_min_at_ripple_zero k hη hM⟩⟩
  · intro h
    have h1 : e₂ 1 = (0 : E2) 1 := by rw [h]
    rw [e2_one] at h1
    simp at h1
  · intro h
    have h1 : (!₂[0, Real.pi * η / M] : E2) 1 = (0 : E2) 1 := by rw [h]
    have h2 : Real.pi * η / M ≠ 0 := by
      have := Real.pi_ne_zero
      positivity
    apply h2
    simpa using h1

/-- The emulator optima of example (ii) (`η ≠ 0`, `τ > 0`). If `uEmu` does at least as well on
the emulator misfit as every point of the parameter box `|u_j| ≤ τ`, then the emulator misfit
vanishes at `uEmu`: `k²·uEmu₁² = 0`, the ripple vanishes, `sin (M·uEmu₂/η) = 0`, and so the
slope of the ripple there is `±M`. -/
theorem rEmu2_optimum_spec {τ k η M : ℝ} (hτ : 0 < τ) (hη : η ≠ 0) {uEmu : E2}
    (hEmu : ∀ u : E2, (∀ i, |u i| ≤ τ) →
      chiSq (rEmu2 k η M) uEmu ≤ chiSq (rEmu2 k η M) u) :
    k ^ 2 * uEmu 0 ^ 2 = 0 ∧ Real.sin (M * uEmu 1 / η) = 0 ∧
      (M * Real.cos (M * uEmu 1 / η)) ^ 2 = M ^ 2 := by
  have h0in : ∀ i, |(0 : E2) i| ≤ τ := fun i => by simpa using hτ.le
  have hE0 : chiSq (rEmu2 k η M) uEmu = 0 := by
    have h := hEmu 0 h0in
    rw [chiSq_eq_zero_iff.mpr (rEmu2_zero k η M)] at h
    exact le_antisymm h (chiSq_nonneg _ _)
  rw [chiSq_rEmu2] at hE0
  have ha : 0 ≤ k ^ 2 * uEmu 0 ^ 2 := by positivity
  have hb : 0 ≤ η ^ 2 * Real.sin (M * uEmu 1 / η) ^ 2 := by positivity
  have hk0 : k ^ 2 * uEmu 0 ^ 2 = 0 := by linarith
  have hs0 : η ^ 2 * Real.sin (M * uEmu 1 / η) ^ 2 = 0 := by linarith
  have hsin : Real.sin (M * uEmu 1 / η) ^ 2 = 0 := by
    rcases mul_eq_zero.mp hs0 with h | h
    · exact absurd ((pow_eq_zero_iff two_ne_zero).mp h) hη
    · exact h
  have hcos : Real.cos (M * uEmu 1 / η) ^ 2 = 1 := by
    have h := Real.sin_sq_add_cos_sq (M * uEmu 1 / η)
    linarith
  refine ⟨hk0, (pow_eq_zero_iff two_ne_zero).mp hsin, ?_⟩
  rw [mul_pow, hcos, mul_one]

/-- **T5(ii), every choice of optima.** In example (ii) the optima are not unique (the box has
an exact null direction, and the ripple has many zeros). This theorem shows that the choice
does not matter. Let `η ≠ 0`, `τ > 0`, `|M| > 1/τ`, `c > 0`. Let `uBox` be ANY point that does
at least as well on the box misfit as every point of the parameter box `|u_j| ≤ τ`, and
`uEmu` ANY point that does at least as well on the emulator misfit as every point of the
parameter box. This covers every minimiser over the parameter box and every global minimiser.
Then

* the P1 excess `χ²_box(uEmu) − χ²_box(uBox)` is exactly `0`: P1 passes;
* at `uEmu` the box Jacobian is `diag(k, 0)` and the emulator Jacobian is
  `diag(k, M·cos (M·uEmu₂/η))`, whose Fisher form is the same as at `0`, namely that of
  `diag(k, M)`;
* the emulator is INVENTED against the box at `uEmu`.

The INVENTED statement is the rule on the whole space, which is the pre-registered P3 whenever
no coordinate of `uEmu` is at a bound. `invented_free_subspace_every_optimum` gives the
pre-registered reading "on the subspace of coordinates not at a bound" whenever the coordinate
`u₂` of `uEmu` is not at a bound, and by `rEmu2_optimum_snd_not_at_bound` that is automatic
when `sin (M·τ/η) ≠ 0`. An optimum with `u₂` exactly at a bound is NOT covered by that reading:
there the pre-registered P3 drops `e₂` from the free subspace, and it passes when `c ≤ 1`
(`no_flag_off_e2`).

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25." and
"P3, same structure at û_emu: neither INVENTED nor LOST". -/
theorem p1_pass_p3_fail_every_optimum {c τ k η M : ℝ} (hc : 0 < c) (hτ : 0 < τ) (hη : η ≠ 0)
    (hM : 1 / τ < |M|) {uBox uEmu : E2}
    (hBox : ∀ u : E2, (∀ i, |u i| ≤ τ) → chiSq (rBox2 k) uBox ≤ chiSq (rBox2 k) u)
    (hEmu : ∀ u : E2, (∀ i, |u i| ≤ τ) →
      chiSq (rEmu2 k η M) uEmu ≤ chiSq (rEmu2 k η M) u) :
    -- P1 passes: the excess is `0`
    p1Excess (rBox2 k) uEmu uBox = 0 ∧
    -- the Jacobians of the box and of the emulator at `uEmu`
    HasFDerivAt (rBox2 k) (jac2 k 0) uEmu ∧
    HasFDerivAt (rEmu2 k η M) (jac2 k (M * Real.cos (M * uEmu 1 / η))) uEmu ∧
    -- the emulator's Fisher form at `uEmu` is the same as at `0`
    fisherForm (jac2 k (M * Real.cos (M * uEmu 1 / η))) = fisherForm (jac2 k M) ∧
    -- P3 fails: INVENTED
    Invented c τ (fisherForm (jac2 k (M * Real.cos (M * uEmu 1 / η))))
      (fisherForm (jac2 k 0)) := by
  have h0in : ∀ i, |(0 : E2) i| ≤ τ := fun i => by simpa using hτ.le
  have hB0 : chiSq (rBox2 k) uBox = 0 := by
    have h := hBox 0 h0in
    rw [chiSq_eq_zero_iff.mpr (rBox2_zero k)] at h
    exact le_antisymm h (chiSq_nonneg _ _)
  obtain ⟨hk0, -, hsq⟩ := rEmu2_optimum_spec hτ hη hEmu
  have habs : |M * Real.cos (M * uEmu 1 / η)| = |M| :=
    (sq_eq_sq_iff_abs_eq_abs _ _).mp hsq
  refine ⟨?_, hasFDerivAt_rBox2 k uEmu, hasFDerivAt_rEmu2 k M hη uEmu,
    fisherForm_jac2_congr k hsq, invented_jac2 hc hτ (habs ▸ hM) k⟩
  rw [p1Excess, chiSq_rBox2, hk0, hB0, sub_zero]

-- Non-vacuity of `p1_pass_p3_fail_every_optimum`: the two optima at `0`, with the
-- pre-registered constants, `k = 1`, `η = 1/100`, `M = -3` (a negative slope is allowed here).
example :=
  p1_pass_p3_fail_every_optimum (c := cPre) (τ := τPre) (k := 1) (η := 1 / 100) (M := -3)
    (uBox := 0) (uEmu := 0) cPre_pos τPre_pos (by norm_num)
    (by
      rw [div_lt_iff₀ τPre_pos, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 3)]
      linarith [one_third_lt_τPre])
    (fun u _ => rBox2_min 1 u) (fun u _ => rEmu2_min 1 (1 / 100) (-3) u)

/-- **T5(ii), every choice of the emulator optimum, on the free subspace.** Setting of
`p1_pass_p3_fail_every_optimum`. If the coordinate `u₂` of the emulator optimum `uEmu` is not
at a bound (`|uEmu₂| ≠ τ`), then the INVENTED inequality holds at a direction `x` of the
pre-registered free subspace at `uEmu`, that is, a direction whose coordinate `x_i` vanishes
whenever the coordinate `uEmu_i` is at a bound (`|uEmu_i| = τ`). The direction is `e₂`. So P3
also fails in the pre-registered reading "on the subspace of coordinates not at a bound", and
not only for the rule on the whole space.

By `rEmu2_optimum_snd_not_at_bound` the hypothesis `|uEmu₂| ≠ τ` holds at every emulator
optimum as soon as `sin (M·τ/η) ≠ 0`. By `no_flag_off_e2` it cannot be dropped when `c ≤ 1`:
if `u₂` is at a bound, every direction of the free subspace has `x₂ = 0`, and no such
direction satisfies the inequality.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem invented_free_subspace_every_optimum {c τ k η M : ℝ} (hc : 0 < c) (hτ : 0 < τ)
    (hη : η ≠ 0) (hM : 1 / τ < |M|) {uEmu : E2}
    (hEmu : ∀ u : E2, (∀ i, |u i| ≤ τ) →
      chiSq (rEmu2 k η M) uEmu ≤ chiSq (rEmu2 k η M) u)
    (hfree : |uEmu 1| ≠ τ) :
    ∃ x : E2, (∀ i, |uEmu i| = τ → x i = 0) ∧
      fisherForm (jac2 k (M * Real.cos (M * uEmu 1 / η))) x >
        fisherForm (jac2 k 0) x / c + ‖x‖ ^ 2 / τ ^ 2 := by
  obtain ⟨-, -, hsq⟩ := rEmu2_optimum_spec hτ hη hEmu
  refine ⟨e₂, Fin.forall_fin_two.mpr ⟨fun _ => e2_zero, fun h => absurd h hfree⟩, ?_⟩
  rw [fisherForm_jac2_congr k hsq]
  exact invented_jac2_at_e2 hc hτ hM k

/-- For generic parameters no emulator optimum of example (ii) has its coordinate `u₂` at a
bound: if `sin (M·τ/η) ≠ 0`, the ripple does not vanish at `u₂ = ±τ` (`η ≠ 0`, `τ > 0`). -/
theorem rEmu2_optimum_snd_not_at_bound {τ k η M : ℝ} (hτ : 0 < τ) (hη : η ≠ 0)
    (hgen : Real.sin (M * τ / η) ≠ 0) {uEmu : E2}
    (hEmu : ∀ u : E2, (∀ i, |u i| ≤ τ) →
      chiSq (rEmu2 k η M) uEmu ≤ chiSq (rEmu2 k η M) u) :
    |uEmu 1| ≠ τ := by
  intro habs
  obtain ⟨-, hsin, -⟩ := rEmu2_optimum_spec hτ hη hEmu
  rcases (abs_eq hτ.le).mp habs with h | h
  · rw [h] at hsin
    exact hgen hsin
  · rw [h] at hsin
    have h2 : M * -τ / η = -(M * τ / η) := by ring
    rw [h2, Real.sin_neg, neg_eq_zero] at hsin
    exact hgen hsin

/-- The edge case left out by `invented_free_subspace_every_optimum` is real. On the directions
with `x₂ = 0` the emulator form `diag(k², m²)` and the box form `diag(k², 0)` coincide, so
neither the INVENTED nor the LOST inequality holds there (`0 < c ≤ 1`). Hence at an emulator
optimum whose coordinate `u₂` sits exactly on a bound, where the pre-registered free subspace
drops `e₂`, P3 passes. Such an optimum exists only when `sin (M·τ/η) = 0`
(`rEmu2_optimum_snd_not_at_bound`); for instance `(0, π·η/M)` when `π·η/M = τ`
(`rEmu2_min_at_ripple_zero`). -/
theorem no_flag_off_e2 {c : ℝ} (hc : 0 < c) (hc1 : c ≤ 1) (τ k m : ℝ) {x : E2} (hx : x 1 = 0) :
    fisherForm (jac2 k m) x ≤ fisherForm (jac2 k 0) x / c + ‖x‖ ^ 2 / τ ^ 2 ∧
    fisherForm (jac2 k 0) x ≤ fisherForm (jac2 k m) x / c + ‖x‖ ^ 2 / τ ^ 2 := by
  have hq : 0 ≤ k ^ 2 * x 0 ^ 2 := by positivity
  have h1 : k ^ 2 * x 0 ^ 2 ≤ k ^ 2 * x 0 ^ 2 / c := by
    rw [le_div_iff₀ hc]
    nlinarith
  have h2 : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
  have hm : fisherForm (jac2 k m) x = k ^ 2 * x 0 ^ 2 := by
    rw [fisherForm_jac2, hx]
    ring
  have h0 : fisherForm (jac2 k 0) x = k ^ 2 * x 0 ^ 2 := by
    rw [fisherForm_jac2, hx]
    ring
  rw [hm, h0]
  exact ⟨by linarith, by linarith⟩

-- Non-vacuity of `invented_free_subspace_every_optimum` and of
-- `rEmu2_optimum_snd_not_at_bound`: `c = cPre`, `τ = 1`, `k = 1`, `η = 1`, `M = 2`, emulator
-- optimum `0`. Here `sin (M·τ/η) = sin 2 ≠ 0` because `0 < 2 < π`.
example :=
  invented_free_subspace_every_optimum (c := cPre) (τ := 1) (k := 1) (η := 1) (M := 2)
    (uEmu := 0) cPre_pos one_pos one_ne_zero
    (by rw [abs_of_pos (by norm_num : (0 : ℝ) < 2)]; norm_num)
    (fun u _ => rEmu2_min 1 1 2 u) (by simp)

example {uEmu : E2}
    (hEmu : ∀ u : E2, (∀ i, |u i| ≤ 1) → chiSq (rEmu2 1 1 2) uEmu ≤ chiSq (rEmu2 1 1 2) u) :
    |uEmu 1| ≠ 1 := by
  refine rEmu2_optimum_snd_not_at_bound (k := 1) (M := 2) one_pos one_ne_zero ?_ hEmu
  have h : (2 : ℝ) * 1 / 1 = 2 := by norm_num
  rw [h]
  exact (Real.sin_pos_of_pos_of_lt_pi (by norm_num) (by linarith [Real.pi_gt_three])).ne'

end TwoDim

end EmuGates.Independence
