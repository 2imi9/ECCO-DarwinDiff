/-
# EmuGates.Landau — T6: value accuracy plus a curvature bound gives Jacobian accuracy

Setting (see `EmuGates.Basic`). The box has the whitened residual `r`, the emulator has `r̃`,
with the same `y` and `s`, "so r̃ − r = (ρ_emu − ρ_box)/s", and `J̃ = J + E`. Restrict the value
error `r̃ − r` to a line `t ↦ u + t e` of parameter space: this is a curve `h : ℝ → W` whose
derivative `h' t = E(u + t e) e` is the Jacobian error along `e`.

The pre-registration says: "Forward accuracy (a) and gradient accuracy (b) are reported and
gate nothing: forward accuracy does not certify invertibility." T1 (another file) is the
negative half: a value error `η sin(M u/η)` is uniformly small and has slope `M`. This file is
the positive half (claim T6): value accuracy `|h| ≤ η` DOES bound the Jacobian error once a
curvature bound `|h''| ≤ L` is known, namely `|h'| ≤ 2 √(η L)` on every interval of length at
least `4 √(η/L)` (a Landau–Kolmogorov inequality on an interval).

Contents.
* `landau_scalar` (**T6**, the one-dimensional lemma exactly as claimed),
  `landau_scalar_hasDerivAt` (two-sided derivatives), `landau_vector` (vector-valued form).
* Generalisations: `landau_of_lipschitz` (only `h'` Lipschitz is needed, no second derivative,
  and `b − a ≥ 2 √(η/L)` is enough), `landau_window` (`‖h' x‖ ≤ 2η/ℓ + Lℓ/2` for every window
  length `0 < ℓ ≤ b − a`), `landau_vector_sharp`, `landau_scalar_sharp`, `taylor_bound`,
  `landau_along_line` (the Jacobian error of a map along a segment of parameter space) and
  `landau_opNorm_of_ball` (operator norm of the Jacobian error at the centre of a ball).
* `landau_le_of_value_accuracy`, `landau_exists_value_accuracy`: the value accuracy that
  guarantees a prescribed Jacobian accuracy `ε`.
* `landau_on_range`, `landau_on_range_pre`: the instance on the parameter range `[−τ, τ]`,
  and at the pre-registered `τ = ln 1.5`.
* The T1 check: `osc η M u = η sin(M u/η)` has `|osc| ≤ η` and curvature exactly `M²/η`, the
  lemma returns `2M` on every interval of length `≥ 4η/M`, the true slope at `0` is `M`, and
  the curvature `M²/η` is unbounded as `η → 0`.
* Remarks: the constant `2` is attained (`landau_constant_two_attained`) and a length
  condition is needed, with exact threshold `2 √(η/L)` (`landau_length_condition_needed`).

All derivative hypotheses are `HasDerivWithinAt … (Set.Icc a b)` (one-sided at the end points),
`HasDerivAt` or `HasFDerivAt`; no statement uses `deriv`.
-/
import EmuGates.Basic

open Set Filter Topology

noncomputable section

namespace EmuGates.Landau

/-! ## Taylor estimate with the factor `1/2` -/

section Taylor

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- Taylor estimate to the right of the base point, for `x ≤ y` in `[a, b]`. -/
private theorem taylor_right {h h' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hLip : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ‖h' y - h' x‖ ≤ L * |y - x|)
    {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) (hxy : x ≤ y) :
    ‖h y - h x - (y - x) • h' x‖ ≤ L / 2 * (y - x) ^ 2 := by
  have hsub : Icc x y ⊆ Icc a b := Icc_subset_Icc hx.1 hy.2
  have hcont : ContinuousOn (fun s => h s - h x - (s - x) • h' x) (Icc x y) := by
    intro s hs
    have h1 : ContinuousWithinAt h (Icc x y) s := ((hh s (hsub hs)).mono hsub).continuousWithinAt
    have h2 : ContinuousWithinAt (fun s : ℝ => (s - x) • h' x) (Icc x y) s := by
      fun_prop
    exact (h1.sub continuousWithinAt_const).sub h2
  have hderiv : ∀ s ∈ Ico x y,
      HasDerivWithinAt (fun s => h s - h x - (s - x) • h' x) (h' s - h' x) (Ici s) s := by
    intro s hs
    have hs' : s ∈ Icc a b := hsub (Ico_subset_Icc_self hs)
    have h1 : HasDerivWithinAt h (h' s) (Ici s) s :=
      (hh s hs').mono_of_mem_nhdsWithin
        (Icc_mem_nhdsGE_of_mem ⟨hs'.1, lt_of_lt_of_le hs.2 hy.2⟩)
    have h2 : HasDerivWithinAt (fun s : ℝ => (s - x) • h' x) ((1 : ℝ) • h' x) (Ici s) s :=
      (((hasDerivAt_id s).sub_const x).smul_const (h' x)).hasDerivWithinAt
    have h3 := (h1.sub_const (h x)).fun_sub h2
    simpa using h3
  have hB : ∀ s, HasDerivAt (fun s : ℝ => L / 2 * (s - x) ^ 2) (L * (s - x)) s := by
    intro s
    have h1 : HasDerivAt (fun s : ℝ => (s - x) ^ 2) (2 * (s - x) ^ 1 * 1) s :=
      ((hasDerivAt_id s).sub_const x).pow 2
    have h2 := h1.const_mul (L / 2)
    convert h2 using 1
    ring
  have hbound : ∀ s ∈ Ico x y, ‖h' s - h' x‖ ≤ L * (s - x) := by
    intro s hs
    have h1 := hLip x hx s (hsub (Ico_subset_Icc_self hs))
    rwa [abs_of_nonneg (sub_nonneg.mpr hs.1)] at h1
  have key := image_norm_le_of_norm_deriv_right_le_deriv_boundary hcont hderiv
    (B := fun s : ℝ => L / 2 * (s - x) ^ 2) (B' := fun s : ℝ => L * (s - x))
    (by simp) hB hbound (right_mem_Icc.mpr hxy)
  simpa using key

/-- Taylor estimate to the left of the base point, for `y ≤ x` in `[a, b]`. -/
private theorem taylor_left {h h' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hLip : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ‖h' y - h' x‖ ≤ L * |y - x|)
    {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) (hyx : y ≤ x) :
    ‖h x - h y - (x - y) • h' x‖ ≤ L / 2 * (x - y) ^ 2 := by
  have hsub : Icc y x ⊆ Icc a b := Icc_subset_Icc hy.1 hx.2
  have hcont : ContinuousOn (fun s => h s - h y - (s - y) • h' x) (Icc y x) := by
    intro s hs
    have h1 : ContinuousWithinAt h (Icc y x) s := ((hh s (hsub hs)).mono hsub).continuousWithinAt
    have h2 : ContinuousWithinAt (fun s : ℝ => (s - y) • h' x) (Icc y x) s := by
      fun_prop
    exact (h1.sub continuousWithinAt_const).sub h2
  have hderiv : ∀ s ∈ Ico y x,
      HasDerivWithinAt (fun s => h s - h y - (s - y) • h' x) (h' s - h' x) (Ici s) s := by
    intro s hs
    have hs' : s ∈ Icc a b := hsub (Ico_subset_Icc_self hs)
    have h1 : HasDerivWithinAt h (h' s) (Ici s) s :=
      (hh s hs').mono_of_mem_nhdsWithin
        (Icc_mem_nhdsGE_of_mem ⟨hs'.1, lt_of_lt_of_le hs.2 hx.2⟩)
    have h2 : HasDerivWithinAt (fun s : ℝ => (s - y) • h' x) ((1 : ℝ) • h' x) (Ici s) s :=
      (((hasDerivAt_id s).sub_const y).smul_const (h' x)).hasDerivWithinAt
    have h3 := (h1.sub_const (h y)).fun_sub h2
    simpa using h3
  have hB : ∀ s, HasDerivAt (fun s : ℝ => L / 2 * ((x - y) ^ 2 - (x - s) ^ 2))
      (L * (x - s)) s := by
    intro s
    have h1 : HasDerivAt (fun s : ℝ => (x - s) ^ 2) (2 * (x - s) ^ 1 * (-1)) s :=
      ((hasDerivAt_id s).const_sub x).pow 2
    have h2 := (h1.const_sub ((x - y) ^ 2)).const_mul (L / 2)
    convert h2 using 1
    ring
  have hbound : ∀ s ∈ Ico y x, ‖h' s - h' x‖ ≤ L * (x - s) := by
    intro s hs
    have h1 := hLip x hx s (hsub (Ico_subset_Icc_self hs))
    rwa [abs_of_nonpos (sub_nonpos.mpr hs.2.le), neg_sub] at h1
  have key := image_norm_le_of_norm_deriv_right_le_deriv_boundary hcont hderiv
    (B := fun s : ℝ => L / 2 * ((x - y) ^ 2 - (x - s) ^ 2)) (B' := fun s : ℝ => L * (x - s))
    (by simp) hB hbound (right_mem_Icc.mpr hyx)
  simpa using key

/-- **T6 (Taylor step, Lipschitz form).** If `h` has derivative `h'` within `[a, b]` and `h'` is
`L`-Lipschitz on `[a, b]`, then for all `x, y ∈ [a, b]`
`‖h y − h x − (y − x) h' x‖ ≤ (L/2) (y − x)²`.
This is the step "Taylor with Lagrange remainder" of the hand proof of claim T6, as a norm
bound (so it holds for vector-valued `h`) and without a second derivative. -/
theorem taylor_bound_of_lipschitz {h h' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hLip : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ‖h' y - h' x‖ ≤ L * |y - x|)
    {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) :
    ‖h y - h x - (y - x) • h' x‖ ≤ L / 2 * (y - x) ^ 2 := by
  rcases le_total x y with hxy | hyx
  · exact taylor_right hh hLip hx hy hxy
  · have key := taylor_left hh hLip hx hy hyx
    have e1 : h y - h x - (y - x) • h' x = -(h x - h y - (x - y) • h' x) := by
      module
    rw [e1, norm_neg, show (y - x) ^ 2 = (x - y) ^ 2 by ring]
    exact key

/-- A bounded second derivative makes the first derivative Lipschitz (mean value inequality):
if `h'` has derivative `h''` within `[a, b]` and `‖h''‖ ≤ L` there, then
`‖h' y − h' x‖ ≤ L |y − x|` for `x, y ∈ [a, b]`. This turns the curvature bound "|h″| ≤ L" of
claim T6 into the Lipschitz hypothesis of the `_of_lipschitz` theorems. -/
theorem norm_deriv_sub_le {h' h'' : ℝ → W} {a b L : ℝ}
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) :
    ‖h' y - h' x‖ ≤ L * |y - x| := by
  have key := (convex_Icc a b).norm_image_sub_le_of_norm_hasDerivWithin_le hh' hL hx hy
  simpa [Real.norm_eq_abs] using key

/-- **T6 (Taylor step).** If `h` has derivative `h'` and `h'` has derivative `h''` within
`[a, b]`, and `‖h''‖ ≤ L` there, then for all `x, y ∈ [a, b]`
`‖h y − h x − (y − x) h' x‖ ≤ (L/2) (y − x)²`.
This is the step "Taylor with Lagrange remainder" of the hand proof of claim T6. -/
theorem taylor_bound {h h' h'' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) :
    ‖h y - h x - (y - x) • h' x‖ ≤ L / 2 * (y - x) ^ 2 :=
  taylor_bound_of_lipschitz hh (fun _ hx _ hy => norm_deriv_sub_le hh' hL hx hy) hx hy

end Taylor

/-! ## The Landau inequality on an interval -/

section Landau

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T6 (the inequality of the hand proof, Lipschitz derivative).** If `h` has derivative `h'`
within `[a, b]`, `‖h‖ ≤ η` on `[a, b]` and `h'` is `L`-Lipschitz on `[a, b]`, then for every
window length `0 < ℓ ≤ b − a` and every `x ∈ [a, b]`: `ℓ ‖h' x‖ ≤ 2η + (L/2) ℓ²`.
Claim T6: "Taylor with Lagrange remainder gives |h′ x|·t ≤ 2η + L·t²/2." The hand proof
steps by `t` to one side of `x` ("one of x ± t lies in [a,b]") and so needs `2t ≤ b − a`; here
a window `[p, p + ℓ] ⊆ [a, b]` containing `x` is used (Taylor on both sides of `x`), which only
needs `ℓ ≤ b − a`. No sign condition on `η` or `L` is assumed. -/
theorem landau_window_mul_of_lipschitz {h h' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η)
    (hLip : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ‖h' y - h' x‖ ≤ L * |y - x|)
    {ℓ : ℝ} (hℓ : 0 < ℓ) (hℓab : ℓ ≤ b - a) {x : ℝ} (hx : x ∈ Icc a b) :
    ℓ * ‖h' x‖ ≤ 2 * η + L / 2 * ℓ ^ 2 := by
  -- a window `[p, p + ℓ] ⊆ [a, b]` containing `x`
  obtain ⟨p, hp1, hp2, hp3, hp4⟩ : ∃ p : ℝ, a ≤ p ∧ p ≤ x ∧ x ≤ p + ℓ ∧ p + ℓ ≤ b := by
    refine ⟨max a (x - ℓ), le_max_left _ _, max_le hx.1 (by linarith), ?_, ?_⟩
    · have := le_max_right a (x - ℓ)
      linarith
    · have : max a (x - ℓ) ≤ b - ℓ := max_le (by linarith) (by linarith [hx.2])
      linarith
  have hpI : p ∈ Icc a b := ⟨hp1, hp2.trans hx.2⟩
  have hqI : p + ℓ ∈ Icc a b := ⟨hx.1.trans hp3, hp4⟩
  have hL0 : 0 ≤ L := by
    have h0 := (norm_nonneg _).trans (hLip p hpI (p + ℓ) hqI)
    rw [add_sub_cancel_left, abs_of_pos hℓ] at h0
    exact nonneg_of_mul_nonneg_left h0 hℓ
  have hR := taylor_bound_of_lipschitz hh hLip hx hqI
  have hLf := taylor_bound_of_lipschitz hh hLip hx hpI
  have hid : ℓ • h' x = (h (p + ℓ) - h p) - (h (p + ℓ) - h x - (p + ℓ - x) • h' x)
      + (h p - h x - (p - x) • h' x) := by
    module
  have hnorm : ℓ * ‖h' x‖ = ‖ℓ • h' x‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos hℓ]
  have h1 : ‖ℓ • h' x‖ ≤ ‖h (p + ℓ) - h p‖ + ‖h (p + ℓ) - h x - (p + ℓ - x) • h' x‖
      + ‖h p - h x - (p - x) • h' x‖ := by
    rw [hid]
    exact (norm_add_le _ _).trans (add_le_add (norm_sub_le _ _) le_rfl)
  have h2 : ‖h (p + ℓ) - h p‖ ≤ η + η :=
    (norm_sub_le _ _).trans (add_le_add (hη _ hqI) (hη _ hpI))
  have h3 : 0 ≤ L * ((p + ℓ - x) * (x - p)) :=
    mul_nonneg hL0 (mul_nonneg (by linarith) (by linarith))
  nlinarith [h1, h2, h3, hR, hLf]

/-- **T6 (the inequality of the hand proof).** If `h'` is the derivative of `h` and `h''` the
derivative of `h'` within `[a, b]`, `‖h‖ ≤ η` and `‖h''‖ ≤ L` on `[a, b]`, then for every
window length `0 ≤ ℓ ≤ b − a` and every `x ∈ [a, b]`: `ℓ ‖h' x‖ ≤ 2η + (L/2) ℓ²`.
Claim T6: "Taylor with Lagrange remainder gives |h′ x|·t ≤ 2η + L·t²/2" (there with
`2t ≤ b − a`; see `landau_window_mul_of_lipschitz`). -/
theorem landau_window_mul {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    {ℓ : ℝ} (hℓ : 0 ≤ ℓ) (hℓab : ℓ ≤ b - a) {x : ℝ} (hx : x ∈ Icc a b) :
    ℓ * ‖h' x‖ ≤ 2 * η + L / 2 * ℓ ^ 2 := by
  rcases hℓ.eq_or_lt with h0 | hpos
  · have hη0 : 0 ≤ η := (norm_nonneg _).trans (hη x hx)
    rw [← h0]
    simpa using hη0
  · exact landau_window_mul_of_lipschitz hh hη
      (fun _ hx _ hy => norm_deriv_sub_le hh' hL hx hy) hpos hℓab hx

/-- **T6 (window form, Lipschitz derivative).** `landau_window_mul_of_lipschitz` divided by
`ℓ`: if `h` has derivative `h'` within `[a, b]`, `‖h‖ ≤ η` on `[a, b]` and `h'` is `L`-Lipschitz
on `[a, b]`, then for every window length `0 < ℓ ≤ b − a` and every `x ∈ [a, b]`:
`‖h' x‖ ≤ 2η/ℓ + Lℓ/2`. At `ℓ = 2 √(η/L)` the right-hand side equals `2 √(η L)`; this gives
`landau_of_lipschitz`. -/
theorem landau_window_of_lipschitz {h h' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η)
    (hLip : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ‖h' y - h' x‖ ≤ L * |y - x|)
    {ℓ : ℝ} (hℓ : 0 < ℓ) (hℓab : ℓ ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * η / ℓ + L * ℓ / 2 := by
  intro x hx
  have key := landau_window_mul_of_lipschitz hh hη hLip hℓ hℓab hx
  have e1 : 2 * η / ℓ + L * ℓ / 2 = (2 * η + L / 2 * ℓ ^ 2) / ℓ := by
    field_simp
  rw [e1, le_div_iff₀ hℓ]
  linarith

/-- **T6 (window form).** If `h'` is the derivative of `h` and `h''` the derivative of `h'`
within `[a, b]`, `‖h‖ ≤ η` and `‖h''‖ ≤ L` on `[a, b]`, then for every window length
`0 < ℓ ≤ b − a` and every `x ∈ [a, b]`: `‖h' x‖ ≤ 2η/ℓ + Lℓ/2`.
Claim T6: "Taylor with Lagrange remainder gives |h′ x|·t ≤ 2η + L·t²/2" (see
`landau_window_mul_of_lipschitz` for the difference with the hand proof). -/
theorem landau_window {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    {ℓ : ℝ} (hℓ : 0 < ℓ) (hℓab : ℓ ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * η / ℓ + L * ℓ / 2 :=
  landau_window_of_lipschitz hh hη (fun _ hx _ hy => norm_deriv_sub_le hh' hL hx hy) hℓ hℓab

/-- Facts about `r = √(η/L)`: `r > 0`, `η = L r²` and `√(η L) = L r`. -/
private theorem sqrt_facts {η L : ℝ} (hη : 0 < η) (hL : 0 < L) :
    0 < Real.sqrt (η / L) ∧ η = L * Real.sqrt (η / L) ^ 2 ∧
      Real.sqrt (η * L) = L * Real.sqrt (η / L) := by
  have hr : 0 < Real.sqrt (η / L) := Real.sqrt_pos.mpr (div_pos hη hL)
  have hr2 : Real.sqrt (η / L) ^ 2 = η / L := Real.sq_sqrt (div_pos hη hL).le
  have hηr : η = L * Real.sqrt (η / L) ^ 2 := by
    rw [hr2]
    field_simp
  refine ⟨hr, hηr, ?_⟩
  have e1 : η * L = (L * Real.sqrt (η / L)) ^ 2 := by
    rw [mul_pow, hr2]
    field_simp
  rw [e1, Real.sqrt_sq (by positivity)]

/-- **T6 (general form: Lipschitz derivative, sharper length condition).** Let `W` be a real
normed space and `h, h' : ℝ → W` with `h'` the derivative of `h` within `[a, b]`. If `‖h‖ ≤ η`
on `[a, b]`, `h'` is `L`-Lipschitz on `[a, b]`, `η > 0`, `L > 0` and `b − a ≥ 2 √(η/L)`, then
`‖h' x‖ ≤ 2 √(η L)` for every `x ∈ [a, b]`.

Changed vs target: both hypotheses are WEAKER than in claim T6 and the conclusion is the same.
(1) The curvature bound "|h″| ≤ L" is replaced by its consequence that `h'` is `L`-Lipschitz
(`norm_deriv_sub_le`), so no second derivative is needed. (2) The length condition is
`b − a ≥ 2 √(η/L)` in place of "b − a ≥ 4·√(η/L)". By `landau_length_condition_needed` the
threshold `2 √(η/L)` cannot be lowered. -/
theorem landau_of_lipschitz {h h' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η)
    (hLip : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, ‖h' y - h' x‖ ≤ L * |y - x|)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 2 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * Real.sqrt (η * L) := by
  intro x hx
  obtain ⟨hr, hηr, hsq⟩ := sqrt_facts hη0 hL0
  have key := landau_window_mul_of_lipschitz hh hη hLip (ℓ := 2 * Real.sqrt (η / L))
    (by positivity) hlen hx
  rw [hsq]
  have h1 : 2 * Real.sqrt (η / L) * ‖h' x‖
      ≤ 2 * Real.sqrt (η / L) * (2 * (L * Real.sqrt (η / L))) := by
    nlinarith [key, hηr]
  exact le_of_mul_le_mul_left h1 (by positivity)

/-- **T6 (vector-valued form, sharper length condition).** Let `W` be a real normed space and
`h, h', h'' : ℝ → W` with `h'` the derivative of `h` and `h''` the derivative of `h'` within
`[a, b]`. If `‖h‖ ≤ η` and `‖h''‖ ≤ L` on `[a, b]`, `η > 0`, `L > 0` and
`b − a ≥ 2 √(η/L)`, then `‖h' x‖ ≤ 2 √(η L)` for every `x ∈ [a, b]`.

Changed vs target: the length hypothesis is WEAKER than in claim T6, which asks for
"b − a ≥ 4·√(η/L)"; the conclusion is the same. `landau_vector` and `landau_scalar` below are
the forms with the claimed hypothesis. -/
theorem landau_vector_sharp {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 2 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * Real.sqrt (η * L) :=
  landau_of_lipschitz hh hη (fun _ hx _ hy => norm_deriv_sub_le hh' hL hx hy) hη0 hL0 hlen

/-- **T6 (vector-valued form).** Let `W` be a real normed space (for instance a real
inner-product space, or `EuclideanSpace ℝ (Fin m)`) and `h, h', h'' : ℝ → W` with `h'` the
derivative of `h` and `h''` the derivative of `h'` within `[a, b]` (one-sided at the end
points). If `‖h‖ ≤ η` and `‖h''‖ ≤ L` on `[a, b]`, `η > 0`, `L > 0` and `b − a ≥ 4 √(η/L)`,
then `‖h' x‖ ≤ 2 √(η L)` for every `x ∈ [a, b]`.

With `h` the value error `r̃ − r` along a line of parameter space, `h'` is the Jacobian error
`E e` along that line: value accuracy plus a curvature bound gives Jacobian accuracy.
Claim T6: "h twice differentiable on [a,b], |h| ≤ η and |h″| ≤ L there, η > 0, L > 0,
b − a ≥ 4·√(η/L); then |h′ x| ≤ 2·√(η·L) for every x ∈ [a,b]." Pre-registration context:
"Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing: forward
accuracy does not certify invertibility." -/
theorem landau_vector {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 4 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * Real.sqrt (η * L) :=
  landau_vector_sharp hh hh' hη hL hη0 hL0
    (by linarith [Real.sqrt_nonneg (η / L)])

/-- Non-vacuity of `landau_vector` with a genuinely two-dimensional curve: the unit circle
`h t = exp(i t)` in `ℂ` (a real inner-product space) on `[0, 4]`, with `η = L = 1`:
`‖h‖ = ‖h''‖ = 1`, the interval has length `4 = 4 √(1/1)`, and the theorem gives
`‖h' t‖ = ‖i exp(i t)‖ ≤ 2 √(1·1)`. -/
example : ∀ t ∈ Icc (0 : ℝ) 4,
    ‖Complex.exp (t * Complex.I) * Complex.I‖ ≤ 2 * Real.sqrt (1 * 1) := by
  have hd : ∀ (c : ℂ) (t : ℝ), HasDerivAt (fun t : ℝ => Complex.exp (t * Complex.I) * c)
      (Complex.exp (t * Complex.I) * Complex.I * c) t := by
    intro c t
    have h1 : HasDerivAt (fun z : ℂ => Complex.exp (z * Complex.I))
        (Complex.exp (t * Complex.I) * (1 * Complex.I)) (t : ℂ) :=
      ((hasDerivAt_id (t : ℂ)).mul_const Complex.I).cexp
    have h2 := (h1.comp_ofReal).mul_const c
    simpa using h2
  have hh : ∀ t ∈ Icc (0 : ℝ) 4, HasDerivWithinAt (fun t : ℝ => Complex.exp (t * Complex.I))
      (Complex.exp (t * Complex.I) * Complex.I) (Icc 0 4) t := by
    intro t _
    simpa using (hd 1 t).hasDerivWithinAt (s := Icc (0 : ℝ) 4)
  have hh' : ∀ t ∈ Icc (0 : ℝ) 4,
      HasDerivWithinAt (fun t : ℝ => Complex.exp (t * Complex.I) * Complex.I)
        (Complex.exp (t * Complex.I) * Complex.I * Complex.I) (Icc 0 4) t :=
    fun t _ => (hd Complex.I t).hasDerivWithinAt
  refine landau_vector hh hh' ?_ ?_ one_pos one_pos (by norm_num)
  · intro t _
    simp [Complex.norm_exp_ofReal_mul_I]
  · intro t _
    simp [Complex.norm_exp_ofReal_mul_I]

/-- **T6 (required value accuracy).** `landau_vector` solved for the value accuracy: to get a
Jacobian error `‖h' x‖ ≤ ε` on all of `[a, b]` it is enough that `‖h‖ ≤ η` and `‖h''‖ ≤ L` on
`[a, b]` with `0 < η ≤ ε²/(4L)` (so that `2 √(η L) ≤ ε`) and `η ≤ L (b − a)²/16` (which is the
length condition `b − a ≥ 4 √(η/L)`). -/
theorem landau_le_of_value_accuracy {h h' h'' : ℝ → W} {a b η L ε : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hε : 0 < ε)
    (hηε : η ≤ ε ^ 2 / (4 * L)) (hηlen : η ≤ L * (b - a) ^ 2 / 16) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ ε := by
  intro x hx
  have hab : a ≤ b := hx.1.trans hx.2
  have hlen : 4 * Real.sqrt (η / L) ≤ b - a := by
    have h1 : Real.sqrt (η / L) ≤ (b - a) / 4 := by
      rw [Real.sqrt_le_left (by linarith), div_le_iff₀ hL0]
      nlinarith
    linarith
  have hbound : 2 * Real.sqrt (η * L) ≤ ε := by
    have h1 : Real.sqrt (η * L) ≤ ε / 2 := by
      rw [Real.sqrt_le_left (by linarith)]
      rw [le_div_iff₀ (by positivity)] at hηε
      nlinarith
    linarith
  exact (landau_vector hh hh' hη hL hη0 hL0 hlen x hx).trans hbound

/-- **T6 (qualitative form).** Value accuracy plus a curvature bound gives Jacobian accuracy:
on a non-degenerate interval `[a, b]`, for every curvature bound `L > 0` and every tolerance
`ε > 0` there is a value accuracy `η₀ > 0` (namely `min (ε²/(4L)) (L (b − a)²/16)`) such that
every `h` with `‖h‖ ≤ η₀` and `‖h''‖ ≤ L` on `[a, b]` has `‖h' x‖ ≤ ε` for all `x ∈ [a, b]`.
This is the positive counterpart of the pre-registered sentence "forward accuracy does not
certify invertibility" (T1): with the curvature bounded, it does certify the Jacobian. -/
theorem landau_exists_value_accuracy {a b L ε : ℝ} (hab : a < b) (hL0 : 0 < L) (hε : 0 < ε) :
    ∃ η₀ : ℝ, 0 < η₀ ∧ ∀ h h' h'' : ℝ → W,
      (∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x) →
      (∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x) →
      (∀ x ∈ Icc a b, ‖h x‖ ≤ η₀) → (∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) →
      ∀ x ∈ Icc a b, ‖h' x‖ ≤ ε := by
  have hba : 0 < b - a := sub_pos.mpr hab
  refine ⟨min (ε ^ 2 / (4 * L)) (L * (b - a) ^ 2 / 16), lt_min (by positivity) (by positivity),
    fun h h' h'' hh hh' hη hL => ?_⟩
  exact landau_le_of_value_accuracy hh hh' hη hL (lt_min (by positivity) (by positivity)) hL0
    hε (min_le_left _ _) (min_le_right _ _)

end Landau

/-! ## The one-dimensional lemma (claim T6) -/

section Scalar

/-- **T6 (one-dimensional lemma).** Let `h, h', h'' : ℝ → ℝ` with `h'` the derivative of `h` and
`h''` the derivative of `h'` within `[a, b]` (one-sided at the end points). If `|h| ≤ η` and
`|h''| ≤ L` on `[a, b]`, `η > 0`, `L > 0` and `b − a ≥ 4 √(η/L)`, then `|h' x| ≤ 2 √(η L)` for
every `x ∈ [a, b]`.

Claim T6: "value accuracy plus a curvature bound gives Jacobian accuracy. One-dimensional
lemma: h twice differentiable on [a,b], |h| ≤ η and |h″| ≤ L there, η > 0, L > 0,
b − a ≥ 4·√(η/L); then |h′ x| ≤ 2·√(η·L) for every x ∈ [a,b]." Pre-registration context:
"Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing: forward
accuracy does not certify invertibility." -/
theorem landau_scalar {h h' h'' : ℝ → ℝ} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, |h x| ≤ η) (hL : ∀ x ∈ Icc a b, |h'' x| ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 4 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, |h' x| ≤ 2 * Real.sqrt (η * L) :=
  landau_vector (W := ℝ) hh hh' hη hL hη0 hL0 hlen

/-- **T6 (one-dimensional lemma, sharper length condition).** Same as `landau_scalar` with the
weaker hypothesis `b − a ≥ 2 √(η/L)`.

Changed vs target: weaker length hypothesis than claim T6 (`2` in place of `4`), same
conclusion. -/
theorem landau_scalar_sharp {h h' h'' : ℝ → ℝ} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, |h x| ≤ η) (hL : ∀ x ∈ Icc a b, |h'' x| ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 2 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, |h' x| ≤ 2 * Real.sqrt (η * L) :=
  landau_vector_sharp (W := ℝ) hh hh' hη hL hη0 hL0 hlen

/-- **T6 (one-dimensional lemma, two-sided derivatives).** The corollary of `landau_scalar`
for functions that are differentiable in the usual two-sided sense at every point of `[a, b]`:
`HasDerivAt h (h' x) x` and `HasDerivAt h' (h'' x) x` for `x ∈ [a, b]`. Same bounds, same
length condition, same conclusion `|h' x| ≤ 2 √(η L)` on `[a, b]`.

Claim T6: "h twice differentiable on [a,b], |h| ≤ η and |h″| ≤ L there, η > 0, L > 0,
b − a ≥ 4·√(η/L); then |h′ x| ≤ 2·√(η·L) for every x ∈ [a,b]." -/
theorem landau_scalar_hasDerivAt {h h' h'' : ℝ → ℝ} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivAt h (h' x) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivAt h' (h'' x) x)
    (hη : ∀ x ∈ Icc a b, |h x| ≤ η) (hL : ∀ x ∈ Icc a b, |h'' x| ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 4 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, |h' x| ≤ 2 * Real.sqrt (η * L) :=
  landau_scalar (fun x hx => (hh x hx).hasDerivWithinAt) (fun x hx => (hh' x hx).hasDerivWithinAt)
    hη hL hη0 hL0 hlen

/-- Non-vacuity of `landau_scalar`: `h x = x²/2 − 1` on `[−2, 2]` has `|h| ≤ 1`, `h'' = 1`, the
interval has length `4 = 4 √(1/1)`, and the lemma gives `|x| ≤ 2 √(1·1)` (which is sharp). -/
example : ∀ x ∈ Icc (-2 : ℝ) 2, |x| ≤ 2 * Real.sqrt (1 * 1) := by
  have hh : ∀ x ∈ Icc (-2 : ℝ) 2,
      HasDerivWithinAt (fun x : ℝ => x ^ 2 / 2 - 1) x (Icc (-2) 2) x := by
    intro x _
    have := (((hasDerivAt_id x).pow 2).div_const 2).sub_const 1
    exact (by simpa using this : HasDerivAt (fun x : ℝ => x ^ 2 / 2 - 1) x x).hasDerivWithinAt
  have hh' : ∀ x ∈ Icc (-2 : ℝ) 2, HasDerivWithinAt (fun x : ℝ => x) 1 (Icc (-2) 2) x :=
    fun x _ => (hasDerivAt_id x).hasDerivWithinAt
  refine landau_scalar (h := fun x : ℝ => x ^ 2 / 2 - 1) (h' := fun x : ℝ => x)
    (h'' := fun _ => 1) hh hh' ?_ ?_ one_pos one_pos ?_
  · intro x hx
    rw [abs_le]
    constructor <;> nlinarith [hx.1, hx.2]
  · intro x _
    norm_num
  · norm_num

/-- Non-vacuity of `landau_scalar_sharp`: the same parabola `h x = x²/2 − 1` on `[0, 2]`, an
interval of length `2 = 2 √(1/1)` (too short for `landau_scalar`); the lemma gives
`|x| ≤ 2 √(1·1)` on `[0, 2]`, with equality at `x = 2`. -/
example : ∀ x ∈ Icc (0 : ℝ) 2, |x| ≤ 2 * Real.sqrt (1 * 1) := by
  have hh : ∀ x ∈ Icc (0 : ℝ) 2,
      HasDerivWithinAt (fun x : ℝ => x ^ 2 / 2 - 1) x (Icc 0 2) x := by
    intro x _
    have := (((hasDerivAt_id x).pow 2).div_const 2).sub_const 1
    exact (by simpa using this : HasDerivAt (fun x : ℝ => x ^ 2 / 2 - 1) x x).hasDerivWithinAt
  have hh' : ∀ x ∈ Icc (0 : ℝ) 2, HasDerivWithinAt (fun x : ℝ => x) 1 (Icc 0 2) x :=
    fun x _ => (hasDerivAt_id x).hasDerivWithinAt
  refine landau_scalar_sharp (h := fun x : ℝ => x ^ 2 / 2 - 1) (h' := fun x : ℝ => x)
    (h'' := fun _ => 1) hh hh' ?_ ?_ one_pos one_pos ?_
  · intro x hx
    rw [abs_le]
    constructor <;> nlinarith [hx.1, hx.2]
  · intro x _
    norm_num
  · norm_num

/-- Non-vacuity of `landau_scalar_hasDerivAt`: `sin` on `[0, 4]`, with `η = L = 1`; the lemma
gives `|cos x| ≤ 2 √(1·1)`. -/
example : ∀ x ∈ Icc (0 : ℝ) 4, |Real.cos x| ≤ 2 * Real.sqrt (1 * 1) := by
  refine landau_scalar_hasDerivAt (h := Real.sin) (h' := Real.cos) (h'' := fun x => -Real.sin x)
    (fun x _ => Real.hasDerivAt_sin x) (fun x _ => Real.hasDerivAt_cos x) ?_ ?_ one_pos one_pos ?_
  · exact fun x _ => Real.abs_sin_le_one x
  · intro x _
    rw [abs_neg]
    exact Real.abs_sin_le_one x
  · norm_num

end Scalar

/-! ## Along a segment of parameter space, and on the parameter range `[−τ, τ]` -/

section Line

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T6 (along a segment of parameter space).** Let `δ : V → W` be a map between real normed
spaces (the value error `r̃ − r`) with Fréchet derivative `E v` at the points `v = u + t e`,
`t ∈ [a, b]`, of a segment (the Jacobian error `E = J̃ − J`). If `‖δ‖ ≤ η` on the segment, the
directional derivative `t ↦ E(u + t e) e` is `L`-Lipschitz in `t` on `[a, b]` (a curvature bound
along `e`), `η > 0`, `L > 0` and `b − a ≥ 2 √(η/L)`, then `‖E(u + t e) e‖ ≤ 2 √(η L)` for every
`t ∈ [a, b]`: value accuracy plus a curvature bound gives Jacobian accuracy along `e`.

Changed vs target: this is `landau_of_lipschitz` (Lipschitz derivative, length `2 √(η/L)`)
applied to `h t = δ (u + t e)`; claim T6 states only the one-dimensional lemma. -/
theorem landau_along_line {δ : V → W} {E : V → V →L[ℝ] W} {u e : V} {a b η L : ℝ}
    (hδ : ∀ t ∈ Icc a b, HasFDerivAt δ (E (u + t • e)) (u + t • e))
    (hη : ∀ t ∈ Icc a b, ‖δ (u + t • e)‖ ≤ η)
    (hLip : ∀ s ∈ Icc a b, ∀ t ∈ Icc a b, ‖E (u + t • e) e - E (u + s • e) e‖ ≤ L * |t - s|)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 2 * Real.sqrt (η / L) ≤ b - a) :
    ∀ t ∈ Icc a b, ‖E (u + t • e) e‖ ≤ 2 * Real.sqrt (η * L) := by
  have hline : ∀ t : ℝ, HasDerivAt (fun s : ℝ => u + s • e) e t := by
    intro t
    have := ((hasDerivAt_id t).smul_const e).const_add u
    simpa using this
  have hh : ∀ t ∈ Icc a b,
      HasDerivWithinAt (fun s : ℝ => δ (u + s • e)) (E (u + t • e) e) (Icc a b) t :=
    fun t ht => ((hδ t ht).comp_hasDerivAt t (hline t)).hasDerivWithinAt
  exact landau_of_lipschitz (h := fun s : ℝ => δ (u + s • e))
    (h' := fun s : ℝ => E (u + s • e) e) hh hη hLip hη0 hL0 hlen

/-- Non-vacuity of `landau_along_line`: `V = W = ℝ`, `δ v = v²/2 − 1` with Fréchet derivative
`E v = (x ↦ x • v)`, base point `u = 0`, direction `e = 1`, `t ∈ [0, 2]`, `η = L = 1` (the
segment has length `2 = 2 √(1/1)`); the theorem gives `|t| ≤ 2 √(1·1)`. -/
example : ∀ t ∈ Icc (0 : ℝ) 2, |t| ≤ 2 * Real.sqrt (1 * 1) := by
  have hδ : ∀ t ∈ Icc (0 : ℝ) 2, HasFDerivAt (fun v : ℝ => v ^ 2 / 2 - 1)
      ((1 : ℝ →L[ℝ] ℝ).smulRight ((0 : ℝ) + t • (1 : ℝ))) ((0 : ℝ) + t • (1 : ℝ)) := by
    intro t _
    have h0 : HasDerivAt (fun v : ℝ => v ^ 2 / 2 - 1) ((0 : ℝ) + t • (1 : ℝ))
        ((0 : ℝ) + t • (1 : ℝ)) := by
      have := (((hasDerivAt_id ((0 : ℝ) + t • (1 : ℝ))).pow 2).div_const 2).sub_const 1
      simpa using this
    exact h0.hasFDerivAt
  have hη : ∀ t ∈ Icc (0 : ℝ) 2, ‖((0 : ℝ) + t • (1 : ℝ)) ^ 2 / 2 - 1‖ ≤ 1 := by
    intro t ht
    simp only [zero_add, smul_eq_mul, mul_one, Real.norm_eq_abs, abs_le]
    constructor <;> nlinarith [ht.1, ht.2]
  have hLip : ∀ s ∈ Icc (0 : ℝ) 2, ∀ t ∈ Icc (0 : ℝ) 2,
      ‖(1 : ℝ →L[ℝ] ℝ).smulRight ((0 : ℝ) + t • (1 : ℝ)) 1
        - (1 : ℝ →L[ℝ] ℝ).smulRight ((0 : ℝ) + s • (1 : ℝ)) 1‖ ≤ 1 * |t - s| := by
    intro s _ t _
    simp
  have key := landau_along_line (δ := fun v : ℝ => v ^ 2 / 2 - 1)
    (E := fun v : ℝ => (1 : ℝ →L[ℝ] ℝ).smulRight v) (u := 0) (e := 1)
    hδ hη hLip one_pos one_pos (by norm_num)
  simpa using key

/-- **T6 (operator-norm form on a ball).** Let `δ : V → W` be a map between real normed spaces
(the value error `r̃ − r`) with Fréchet derivative `E v` at every point `v` of the closed ball
of radius `ρ` around `u` (the Jacobian error `E = J̃ − J`). If `‖δ‖ ≤ η` on the ball, `E` is
`L`-Lipschitz on the ball in operator norm (a curvature bound), `η > 0`, `L > 0` and
`ρ ≥ √(η/L)`, then the operator norm of the Jacobian error at the centre satisfies
`‖E u‖ ≤ 2 √(η L)`: value accuracy plus a curvature bound gives Jacobian accuracy.

Changed vs target: this is `landau_along_line` applied on the diameter `t ∈ [−ρ, ρ]` in every
unit direction (length `2ρ ≥ 2 √(η/L)`); claim T6 states only the one-dimensional lemma. -/
theorem landau_opNorm_of_ball {δ : V → W} {E : V → V →L[ℝ] W} {u : V} {ρ η L : ℝ}
    (hδ : ∀ v ∈ Metric.closedBall u ρ, HasFDerivAt δ (E v) v)
    (hη : ∀ v ∈ Metric.closedBall u ρ, ‖δ v‖ ≤ η)
    (hLip : ∀ v ∈ Metric.closedBall u ρ, ∀ w ∈ Metric.closedBall u ρ,
      ‖E w - E v‖ ≤ L * ‖w - v‖)
    (hη0 : 0 < η) (hL0 : 0 < L) (hρ : Real.sqrt (η / L) ≤ ρ) :
    ‖E u‖ ≤ 2 * Real.sqrt (η * L) := by
  have hρ0 : 0 ≤ ρ := (Real.sqrt_nonneg _).trans hρ
  refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun x => ?_
  rcases eq_or_ne x 0 with rfl | hx
  · simp
  have hxpos : 0 < ‖x‖ := norm_pos_iff.mpr hx
  -- the unit vector `e = x / ‖x‖`
  obtain ⟨e, he, hen⟩ : ∃ e : V, x = ‖x‖ • e ∧ ‖e‖ = 1 := by
    refine ⟨‖x‖⁻¹ • x, ?_, ?_⟩
    · rw [smul_smul, mul_inv_cancel₀ hxpos.ne', one_smul]
    · rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hxpos.ne']
  have hmem : ∀ t ∈ Icc (-ρ) ρ, u + t • e ∈ Metric.closedBall u ρ := by
    intro t ht
    rw [mem_closedBall_iff_norm, add_sub_cancel_left, norm_smul, hen, mul_one, Real.norm_eq_abs]
    exact abs_le.mpr ht
  have hLip' : ∀ s ∈ Icc (-ρ) ρ, ∀ t ∈ Icc (-ρ) ρ,
      ‖E (u + t • e) e - E (u + s • e) e‖ ≤ L * |t - s| := by
    intro s hs t ht
    calc ‖E (u + t • e) e - E (u + s • e) e‖
        = ‖(E (u + t • e) - E (u + s • e)) e‖ := by rw [sub_apply]
      _ ≤ ‖E (u + t • e) - E (u + s • e)‖ * ‖e‖ := ContinuousLinearMap.le_opNorm _ _
      _ ≤ L * ‖(u + t • e) - (u + s • e)‖ * ‖e‖ := by
          gcongr
          exact hLip _ (hmem s hs) _ (hmem t ht)
      _ = L * |t - s| := by
          rw [hen, mul_one, add_sub_add_left_eq_sub, ← sub_smul, norm_smul, hen, mul_one,
            Real.norm_eq_abs]
  have key := landau_along_line (δ := δ) (E := E) (u := u) (e := e) (a := -ρ) (b := ρ)
    (fun t ht => hδ _ (hmem t ht)) (fun t ht => hη _ (hmem t ht)) hLip' hη0 hL0 (by linarith)
    0 ⟨by linarith, hρ0⟩
  rw [zero_smul, add_zero] at key
  calc ‖E u x‖ = ‖x‖ * ‖E u e‖ := by
        conv_lhs => rw [he]
        rw [map_smul, norm_smul, norm_norm]
    _ ≤ ‖x‖ * (2 * Real.sqrt (η * L)) := by gcongr
    _ = 2 * Real.sqrt (η * L) * ‖x‖ := by ring

/-- Non-vacuity of `landau_opNorm_of_ball`: `V = W = ℝ`, `δ v = v²/2 − 1` with Fréchet
derivative `E v = (x ↦ x • v)`, centre `u = 1`, radius `ρ = 1 = √(1/1)` (the ball is `[0, 2]`),
`η = L = 1`; the theorem gives `‖E 1‖ ≤ 2 √(1·1)`. -/
example : ‖(1 : ℝ →L[ℝ] ℝ).smulRight (1 : ℝ)‖ ≤ 2 * Real.sqrt (1 * 1) := by
  have hball : ∀ v ∈ Metric.closedBall (1 : ℝ) 1, 0 ≤ v ∧ v ≤ 2 := by
    intro v hv
    rw [Real.closedBall_eq_Icc] at hv
    constructor <;> linarith [hv.1, hv.2]
  refine landau_opNorm_of_ball (δ := fun v : ℝ => v ^ 2 / 2 - 1)
    (E := fun v : ℝ => (1 : ℝ →L[ℝ] ℝ).smulRight v) (u := 1) (ρ := 1) (η := 1) (L := 1)
    ?_ ?_ ?_ one_pos one_pos (by norm_num)
  · intro v _
    have h0 : HasDerivAt (fun v : ℝ => v ^ 2 / 2 - 1) v v := by
      have := (((hasDerivAt_id v).pow 2).div_const 2).sub_const 1
      simpa using this
    exact h0.hasFDerivAt
  · intro v hv
    obtain ⟨h0, h2⟩ := hball v hv
    rw [Real.norm_eq_abs, abs_le]
    constructor <;> nlinarith
  · intro v _ w _
    have e1 : (1 : ℝ →L[ℝ] ℝ).smulRight w - (1 : ℝ →L[ℝ] ℝ).smulRight v
        = (1 : ℝ →L[ℝ] ℝ).smulRight (w - v) := by
      ext
      simp
    rw [e1, ContinuousLinearMap.norm_smulRight_apply]
    simp

/-- **T6 (on the parameter range).** The vector-valued form of claim T6 on the range
`[−τ, τ]` of one log-parameter ("each |u_j| ≤ τ"), whose length is `2τ`: if `‖h‖ ≤ η` and
`‖h''‖ ≤ L` on `[−τ, τ]`, `η > 0`, `L > 0` and `4 √(η/L) ≤ 2τ`, then `‖h' u‖ ≤ 2 √(η L)` for
every `u ∈ [−τ, τ]`. -/
theorem landau_on_range {h h' h'' : ℝ → W} {τ η L : ℝ}
    (hh : ∀ u ∈ Icc (-τ) τ, HasDerivWithinAt h (h' u) (Icc (-τ) τ) u)
    (hh' : ∀ u ∈ Icc (-τ) τ, HasDerivWithinAt h' (h'' u) (Icc (-τ) τ) u)
    (hη : ∀ u ∈ Icc (-τ) τ, ‖h u‖ ≤ η) (hL : ∀ u ∈ Icc (-τ) τ, ‖h'' u‖ ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 4 * Real.sqrt (η / L) ≤ 2 * τ) :
    ∀ u ∈ Icc (-τ) τ, ‖h' u‖ ≤ 2 * Real.sqrt (η * L) :=
  landau_vector hh hh' hη hL hη0 hL0 (by linarith)

/-- **T6 (on the pre-registered range).** `landau_on_range` at the pre-registered
`τ = τPre = ln 1.5` ("Thresholds: σ_f = τ = ln 1.5"): on `[−ln 1.5, ln 1.5]`, if `‖h‖ ≤ η`,
`‖h''‖ ≤ L`, `η > 0`, `L > 0` and `4 √(η/L) ≤ 2 ln 1.5`, then `‖h' u‖ ≤ 2 √(η L)`. -/
theorem landau_on_range_pre {h h' h'' : ℝ → W} {η L : ℝ}
    (hh : ∀ u ∈ Icc (-τPre) τPre, HasDerivWithinAt h (h' u) (Icc (-τPre) τPre) u)
    (hh' : ∀ u ∈ Icc (-τPre) τPre, HasDerivWithinAt h' (h'' u) (Icc (-τPre) τPre) u)
    (hη : ∀ u ∈ Icc (-τPre) τPre, ‖h u‖ ≤ η) (hL : ∀ u ∈ Icc (-τPre) τPre, ‖h'' u‖ ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 4 * Real.sqrt (η / L) ≤ 2 * τPre) :
    ∀ u ∈ Icc (-τPre) τPre, ‖h' u‖ ≤ 2 * Real.sqrt (η * L) :=
  landau_on_range hh hh' hη hL hη0 hL0 hlen

/-- Non-vacuity of `landau_on_range_pre`: `h u = u²/2 − τ²/4` on the pre-registered range, with
`η = τ²/4`, `L = 1` (so `4 √(η/L) = 2τ` exactly); the theorem gives `|u| ≤ 2 √(τ²/4 · 1) = τ`. -/
example : ∀ u ∈ Icc (-τPre) τPre, |u| ≤ 2 * Real.sqrt (τPre ^ 2 / 4 * 1) := by
  have hτ := τPre_pos
  have hsq : Real.sqrt (τPre ^ 2 / 4 / 1) = τPre / 2 := by
    rw [show τPre ^ 2 / 4 / 1 = (τPre / 2) ^ 2 by ring, Real.sqrt_sq (by positivity)]
  have hh : ∀ u ∈ Icc (-τPre) τPre,
      HasDerivWithinAt (fun u : ℝ => u ^ 2 / 2 - τPre ^ 2 / 4) u (Icc (-τPre) τPre) u := by
    intro u _
    have := (((hasDerivAt_id u).pow 2).div_const 2).sub_const (τPre ^ 2 / 4)
    exact (by simpa using this :
      HasDerivAt (fun u : ℝ => u ^ 2 / 2 - τPre ^ 2 / 4) u u).hasDerivWithinAt
  have hh' : ∀ u ∈ Icc (-τPre) τPre,
      HasDerivWithinAt (fun u : ℝ => u) 1 (Icc (-τPre) τPre) u :=
    fun u _ => (hasDerivAt_id u).hasDerivWithinAt
  refine landau_on_range_pre (W := ℝ) (h := fun u : ℝ => u ^ 2 / 2 - τPre ^ 2 / 4)
    (h' := fun u : ℝ => u) (h'' := fun _ => 1) hh hh' ?_ ?_ (by positivity) one_pos ?_
  · intro u hu
    rw [Real.norm_eq_abs, abs_le]
    constructor <;> nlinarith [hu.1, hu.2]
  · intro u _
    norm_num
  · rw [hsq]
    linarith

end Line

/-! ## The T1 check

Claim T6: "Check T1 against it: η·sin(M u/η) has L = M²/η, and the bound returns 2M, the right
order." -/

section T1Check

/-- The value error of T1: `g(u) = η · sin(M u / η)`. -/
def osc (η M u : ℝ) : ℝ := η * Real.sin (M * u / η)

/-- The derivative of `osc`: `g'(u) = M · cos(M u / η)` (see `hasDerivAt_osc`). -/
def oscDeriv (η M u : ℝ) : ℝ := M * Real.cos (M * u / η)

/-- The second derivative of `osc`: `g''(u) = −(M²/η) · sin(M u / η)` (see
`hasDerivAt_oscDeriv`). -/
def oscDeriv2 (η M u : ℝ) : ℝ := -(M ^ 2 / η) * Real.sin (M * u / η)

/-- `g = osc η M` has derivative `g'(u) = M cos(M u/η)` at every `u` (for `η ≠ 0`). -/
theorem hasDerivAt_osc {η : ℝ} (hη : η ≠ 0) (M u : ℝ) :
    HasDerivAt (osc η M) (oscDeriv η M u) u := by
  have h1 : HasDerivAt (fun u : ℝ => M * u / η) (M / η) u := by
    have := ((hasDerivAt_id u).const_mul M).div_const η
    simpa using this
  have h2 : HasDerivAt (osc η M) (η * (Real.cos (M * u / η) * (M / η))) u :=
    h1.sin.const_mul η
  convert h2 using 1
  unfold oscDeriv
  field_simp

/-- `g' = oscDeriv η M` has derivative `g''(u) = −(M²/η) sin(M u/η)` at every `u`
(for `η ≠ 0`). -/
theorem hasDerivAt_oscDeriv {η : ℝ} (hη : η ≠ 0) (M u : ℝ) :
    HasDerivAt (oscDeriv η M) (oscDeriv2 η M u) u := by
  have h1 : HasDerivAt (fun u : ℝ => M * u / η) (M / η) u := by
    have := ((hasDerivAt_id u).const_mul M).div_const η
    simpa using this
  have h2 : HasDerivAt (oscDeriv η M) (M * (-Real.sin (M * u / η) * (M / η))) u :=
    h1.cos.const_mul M
  convert h2 using 1
  unfold oscDeriv2
  field_simp

/-- Value accuracy of the T1 oscillation: `|g(u)| ≤ η` for every `u` (`η > 0`). -/
theorem abs_osc_le {η : ℝ} (hη : 0 < η) (M u : ℝ) : |osc η M u| ≤ η := by
  unfold osc
  rw [abs_mul, abs_of_pos hη]
  exact mul_le_of_le_one_right hη.le (Real.abs_sin_le_one _)

/-- **T6 (T1 check: curvature).** The second derivative of `g(u) = η sin(M u/η)` is bounded
by `M²/η` everywhere: `|g''(u)| ≤ M²/η` (`η > 0`).
Claim T6: "η·sin(M u/η) has L = M²/η". -/
theorem abs_oscDeriv2_le {η : ℝ} (hη : 0 < η) (M u : ℝ) : |oscDeriv2 η M u| ≤ M ^ 2 / η := by
  unfold oscDeriv2
  rw [abs_mul, abs_neg, abs_of_nonneg (by positivity)]
  exact mul_le_of_le_one_right (by positivity) (Real.abs_sin_le_one _)

/-- The curvature bound `M²/η` is attained: `|g''(u)| = M²/η` at `u = π η / (2M)`
(`η > 0`, `M ≠ 0`). -/
theorem abs_oscDeriv2_eq {η M : ℝ} (hη : 0 < η) (hM : M ≠ 0) :
    |oscDeriv2 η M (Real.pi * η / (2 * M))| = M ^ 2 / η := by
  have e1 : M * (Real.pi * η / (2 * M)) / η = Real.pi / 2 := by
    field_simp
  unfold oscDeriv2
  rw [e1, Real.sin_pi_div_two, mul_one, abs_neg, abs_of_nonneg (by positivity)]

/-- With `L = M²/η` the length threshold of the lemma is `4 √(η/L) = 4η/M`. -/
theorem osc_landau_length {η M : ℝ} (hη : 0 < η) (hM : 0 < M) :
    4 * Real.sqrt (η / (M ^ 2 / η)) = 4 * η / M := by
  rw [show η / (M ^ 2 / η) = (η / M) ^ 2 by field_simp, Real.sqrt_sq (by positivity)]
  ring

/-- **T6 (T1 check: the bound).** With `L = M²/η` the bound of the lemma is `2 √(η L) = 2M`.
Claim T6: "η·sin(M u/η) has L = M²/η, and the bound returns 2M". -/
theorem osc_landau_bound {η M : ℝ} (hη : 0 < η) (hM : 0 < M) :
    2 * Real.sqrt (η * (M ^ 2 / η)) = 2 * M := by
  rw [show η * (M ^ 2 / η) = M ^ 2 by field_simp, Real.sqrt_sq hM.le]

/-- **T6 (T1 check: the lemma applied).** For `η > 0`, `M > 0` and `g(u) = η sin(M u/η)`, the
one-dimensional lemma (`landau_scalar_hasDerivAt` with `L = M²/η`) gives `|g'(u)| ≤ 2M` on every
interval `[a, b]` of length at least `4η/M`.
Claim T6: "Check T1 against it: η·sin(M u/η) has L = M²/η, and the bound returns 2M, the right
order." -/
theorem abs_oscDeriv_le_two_mul {η M : ℝ} (hη : 0 < η) (hM : 0 < M) {a b : ℝ}
    (hlen : 4 * η / M ≤ b - a) : ∀ u ∈ Icc a b, |oscDeriv η M u| ≤ 2 * M := by
  have key := landau_scalar_hasDerivAt (h := osc η M) (h' := oscDeriv η M)
    (h'' := oscDeriv2 η M) (a := a) (b := b)
    (fun u _ => hasDerivAt_osc hη.ne' M u) (fun u _ => hasDerivAt_oscDeriv hη.ne' M u)
    (fun u _ => abs_osc_le hη M u) (fun u _ => abs_oscDeriv2_le hη M u) hη (by positivity)
    (by rw [osc_landau_length hη hM]; exact hlen)
  rwa [osc_landau_bound hη hM] at key

/-- Non-vacuity of `abs_oscDeriv_le_two_mul`: `η = 1/10`, `M = 3` on `[0, 1]`
(`4η/M = 2/15 ≤ 1`): `|g'(u)| ≤ 6`. -/
example : ∀ u ∈ Icc (0 : ℝ) 1, |oscDeriv (1 / 10) 3 u| ≤ 2 * 3 :=
  abs_oscDeriv_le_two_mul (by norm_num) (by norm_num) (by norm_num)

/-- **T6 (T1 check: the true slope).** `g'(0) = M`: the T1 oscillation `g(u) = η sin(M u/η)`
has derivative exactly `M` at `u = 0`, whatever `η ≠ 0` is. -/
theorem hasDerivAt_osc_zero {η : ℝ} (hη : η ≠ 0) (M : ℝ) : HasDerivAt (osc η M) M 0 := by
  have key := hasDerivAt_osc hη M 0
  have e1 : oscDeriv η M 0 = M := by simp [oscDeriv]
  rwa [e1] at key

/-- **T6 (T1 check: right order).** On an interval `[a, b]` containing `0` and of length at
least `4η/M`, the bound `B = 2 √(η L)` of the lemma (with `L = M²/η`) holds for `|g'|` on the
whole interval, and it is attained up to the factor `2`: `B = 2 |g'(0)|`.
Claim T6: "the bound returns 2M, the right order." -/
theorem osc_landau_within_factor_two {η M : ℝ} (hη : 0 < η) (hM : 0 < M) {a b : ℝ}
    (ha : a ≤ 0) (hb : 0 ≤ b) (hlen : 4 * η / M ≤ b - a) :
    (∀ u ∈ Icc a b, |oscDeriv η M u| ≤ 2 * Real.sqrt (η * (M ^ 2 / η))) ∧
      ∃ u ∈ Icc a b, 2 * Real.sqrt (η * (M ^ 2 / η)) = 2 * |oscDeriv η M u| := by
  rw [osc_landau_bound hη hM]
  refine ⟨abs_oscDeriv_le_two_mul hη hM hlen, 0, ⟨ha, hb⟩, ?_⟩
  have e1 : oscDeriv η M 0 = M := by simp [oscDeriv]
  rw [e1, abs_of_pos hM]

/-- **T6 (T1 check: the curvature blows up).** With `M ≠ 0` fixed, the curvature `L = M²/η` of
the T1 oscillation tends to `+∞` as `η → 0⁺`. So T1 (value accuracy without Jacobian accuracy)
does not contradict T6: the oscillation escapes only through an unbounded curvature. -/
theorem tendsto_osc_curvature {M : ℝ} (hM : M ≠ 0) :
    Tendsto (fun η : ℝ => M ^ 2 / η) (𝓝[>] 0) atTop := by
  have hM2 : 0 < M ^ 2 := by positivity
  simpa [div_eq_mul_inv] using tendsto_inv_nhdsGT_zero.const_mul_atTop hM2

/-- Any curvature bound valid for `g(u) = η sin(M u/η)` at every `u` is at least `M²/η`. -/
theorem le_of_forall_abs_oscDeriv2_le {η M L : ℝ} (hη : 0 < η) (hM : M ≠ 0)
    (hL : ∀ u, |oscDeriv2 η M u| ≤ L) : M ^ 2 / η ≤ L := by
  rw [← abs_oscDeriv2_eq hη hM]
  exact hL _

/-- **T6 (T1 check: no uniform curvature bound).** For `M ≠ 0` there is no `L` that bounds the
second derivative of `g(u) = η sin(M u/η)` for all `η > 0` at once. -/
theorem osc_no_uniform_curvature_bound {M : ℝ} (hM : M ≠ 0) :
    ¬ ∃ L : ℝ, ∀ η : ℝ, 0 < η → ∀ u : ℝ, |oscDeriv2 η M u| ≤ L := by
  rintro ⟨L, hL⟩
  have hM2 : 0 < M ^ 2 := by positivity
  have hη₀ : 0 < M ^ 2 / (|L| + 1) := by positivity
  have h1 := le_of_forall_abs_oscDeriv2_le hη₀ hM (hL _ hη₀)
  have h2 : M ^ 2 / (M ^ 2 / (|L| + 1)) = |L| + 1 := by
    field_simp
  have h3 := le_abs_self L
  linarith

end T1Check

/-! ## Remarks: the constant `2` and the length condition -/

section Remarks

/-- Derivative of a quadratic polynomial: `(A − B x + (C/2) x²)' = −B + C x`. -/
private theorem hasDerivAt_quadratic (A B C x : ℝ) :
    HasDerivAt (fun x : ℝ => A - B * x + C / 2 * x ^ 2) (-B + C * x) x := by
  have h1 : HasDerivAt (fun x : ℝ => x ^ 2) (2 * x) x := by
    simpa using hasDerivAt_pow 2 x
  have h2 : HasDerivAt (fun x : ℝ => B * x) B x := by
    simpa using (hasDerivAt_id x).const_mul B
  have h3 := (h2.const_sub A).fun_add (h1.const_mul (C / 2))
  convert h3 using 1
  ring

/-- **T6 (remark: the constant 2 is attained).** For every `η > 0` and `L > 0` there is a
function satisfying all hypotheses of the one-dimensional lemma, on an interval of length
exactly `4 √(η/L)`, with `|h' x| = 2 √(η L)` at a point of the interval (the parabola
`h x = (L/2) x² − η` on `[−2√(η/L), 2√(η/L)]`, at the right end point). So the constant `2` in
"|h′ x| ≤ 2·√(η·L)" cannot be replaced by a smaller one. -/
theorem landau_constant_two_attained {η L : ℝ} (hη : 0 < η) (hL : 0 < L) :
    ∃ (h h' h'' : ℝ → ℝ) (a b : ℝ),
      (∀ x, HasDerivAt h (h' x) x) ∧ (∀ x, HasDerivAt h' (h'' x) x) ∧
      (∀ x ∈ Icc a b, |h x| ≤ η) ∧ (∀ x ∈ Icc a b, |h'' x| ≤ L) ∧
      4 * Real.sqrt (η / L) ≤ b - a ∧
      ∃ x ∈ Icc a b, |h' x| = 2 * Real.sqrt (η * L) := by
  obtain ⟨hr, hηr, hsq⟩ := sqrt_facts hη hL
  generalize Real.sqrt (η / L) = r at hr hηr hsq
  refine ⟨fun x => L / 2 * x ^ 2 - η, fun x => L * x, fun _ => L, -(2 * r), 2 * r,
    ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro x
    convert hasDerivAt_quadratic (-η) 0 L x using 1
    · funext y
      ring
    · ring
  · intro x
    simpa using (hasDerivAt_id x).const_mul L
  · intro x hx
    have h1 : 0 ≤ (2 * r - x) * (x + 2 * r) := mul_nonneg (by linarith [hx.2]) (by linarith [hx.1])
    rw [abs_le]
    constructor
    · nlinarith [sq_nonneg x]
    · nlinarith
  · intro x _
    rw [abs_of_pos hL]
  · linarith
  · refine ⟨2 * r, ⟨by linarith, le_rfl⟩, ?_⟩
    rw [hsq, abs_of_pos (by positivity)]
    ring

/-- **T6 (remark: a length condition is needed).** For every `η > 0`, `L > 0` and every length
`0 < ℓ < 2 √(η/L)` there is a function on an interval of length `ℓ` with `|h| ≤ η` and
`|h''| ≤ L` there, and `|h' x| > 2 √(η L)` at a point of the interval
(`h x = η − s x + (L/2) x²` on `[0, ℓ]` with `s = 2η/ℓ + Lℓ/2`, at `x = 0`).
So the conclusion of claim T6 fails on short intervals, and the threshold `2 √(η/L)` of
`landau_of_lipschitz` is exact. (Claim T6 asks for `b − a ≥ 4·√(η/L)`, which is sufficient
but not necessary.) -/
theorem landau_length_condition_needed {η L ℓ : ℝ} (hη : 0 < η) (hL : 0 < L) (hℓ : 0 < ℓ)
    (hshort : ℓ < 2 * Real.sqrt (η / L)) :
    ∃ (h h' h'' : ℝ → ℝ) (a b : ℝ), b - a = ℓ ∧
      (∀ x, HasDerivAt h (h' x) x) ∧ (∀ x, HasDerivAt h' (h'' x) x) ∧
      (∀ x ∈ Icc a b, |h x| ≤ η) ∧ (∀ x ∈ Icc a b, |h'' x| ≤ L) ∧
      ∃ x ∈ Icc a b, 2 * Real.sqrt (η * L) < |h' x| := by
  obtain ⟨hr, hηr, hsq⟩ := sqrt_facts hη hL
  generalize Real.sqrt (η / L) = r at hr hηr hsq hshort
  -- the slope at `0`
  obtain ⟨s, hs⟩ : ∃ s : ℝ, s * ℓ = 2 * η + L / 2 * ℓ ^ 2 :=
    ⟨(2 * η + L / 2 * ℓ ^ 2) / ℓ, by field_simp⟩
  have hs2 : 2 * (L * r) < s := by
    have h1 : 0 < L * ((2 * r - ℓ) * (2 * r - ℓ)) :=
      mul_pos hL (mul_pos (by linarith) (by linarith))
    have h2 : 2 * (L * r) * ℓ < s * ℓ := by
      rw [hs, hηr]
      nlinarith
    exact lt_of_mul_lt_mul_right h2 hℓ.le
  refine ⟨fun x => η - s * x + L / 2 * x ^ 2, fun x => -s + L * x, fun _ => L, 0, ℓ,
    by ring, ?_, ?_, ?_, ?_, ?_⟩
  · intro x
    exact hasDerivAt_quadratic η s L x
  · intro x
    simpa using ((hasDerivAt_id x).const_mul L).const_add (-s)
  · intro x hx
    have hx0 : 0 ≤ x := hx.1
    have hxℓ : x ≤ ℓ := hx.2
    have hsx : s * x * ℓ = (2 * η + L / 2 * ℓ ^ 2) * x := by
      rw [← hs]
      ring
    -- `(L/2) x² ≤ s x ≤ 2η + (L/2) x²`, after multiplication by `ℓ`
    have hup : L / 2 * x ^ 2 * ℓ ≤ s * x * ℓ := by
      rw [hsx]
      nlinarith [mul_nonneg hη.le hx0,
        mul_nonneg (mul_nonneg hL.le (mul_nonneg hℓ.le hx0)) (sub_nonneg.mpr hxℓ)]
    have hlo : s * x * ℓ ≤ (2 * η + L / 2 * x ^ 2) * ℓ := by
      rw [hsx]
      have h1 : 0 ≤ L * ((2 * r - ℓ) * (2 * r + ℓ)) :=
        mul_nonneg hL.le (mul_nonneg (by linarith) (by linarith))
      have h2 : 0 ≤ L * ℓ * (ℓ - x) := mul_nonneg (mul_nonneg hL.le hℓ.le) (by linarith)
      have h3 : 0 ≤ (ℓ - x) * (2 * η - L * ℓ * x / 2) := by
        apply mul_nonneg (by linarith)
        rw [hηr]
        nlinarith
      nlinarith
    have hup' := le_of_mul_le_mul_right hup hℓ
    have hlo' := le_of_mul_le_mul_right hlo hℓ
    rw [abs_le]
    constructor <;> linarith
  · intro x _
    rw [abs_of_pos hL]
  · refine ⟨0, ⟨le_rfl, hℓ.le⟩, ?_⟩
    rw [hsq]
    have h1 : |(-s + L * 0)| = s := by
      rw [mul_zero, add_zero, abs_neg, abs_of_pos (by nlinarith)]
    rw [h1]
    exact hs2

end Remarks

end EmuGates.Landau
