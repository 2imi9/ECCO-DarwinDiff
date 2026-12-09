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
* `taylor_bound`: `‖h y − h x − (y − x) h' x‖ ≤ (L/2) (y − x)²` on `[a, b]` (the factor `1/2`
  of the Lagrange remainder, proved without integrals and for vector-valued `h`).
* `landau_window`: `‖h' x‖ ≤ 2η/ℓ + Lℓ/2` for every window length `0 < ℓ ≤ b − a`.
* `landau_scalar` (**T6**, the one-dimensional lemma as claimed), `landau_scalar_hasDerivAt`
  (two-sided derivatives), `landau_vector` (vector-valued form), and the `_sharp` variants,
  which need only `b − a ≥ 2 √(η/L)`.

All derivative hypotheses are `HasDerivWithinAt … (Set.Icc a b)` (one-sided at the end points)
or `HasDerivAt`; no statement uses `deriv`.
-/
import EmuGates.Basic

open Set Filter Topology

noncomputable section

namespace EmuGates.Landau

/-! ## Taylor estimate with the factor `1/2` -/

section Taylor

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- If `‖h''‖ ≤ L` on `[a, b]` then `h'` is `L`-Lipschitz on `[a, b]` (mean value inequality). -/
theorem norm_deriv_sub_le {h' h'' : ℝ → W} {a b L : ℝ}
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) :
    ‖h' y - h' x‖ ≤ L * |y - x| := by
  have key := (convex_Icc a b).norm_image_sub_le_of_norm_hasDerivWithin_le hh' hL hx hy
  simpa [Real.norm_eq_abs] using key

/-- Taylor estimate to the right of the base point: for `x ≤ y` in `[a, b]`,
`‖h y − h x − (y − x) h' x‖ ≤ (L/2) (y − x)²`. -/
theorem taylor_right {h h' h'' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b)
    (hxy : x ≤ y) :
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
    have h1 := norm_deriv_sub_le hh' hL hx (hsub (Ico_subset_Icc_self hs))
    rwa [abs_of_nonneg (sub_nonneg.mpr hs.1)] at h1
  have key := image_norm_le_of_norm_deriv_right_le_deriv_boundary hcont hderiv
    (B := fun s : ℝ => L / 2 * (s - x) ^ 2) (B' := fun s : ℝ => L * (s - x))
    (by simp) hB hbound (right_mem_Icc.mpr hxy)
  simpa using key

/-- Taylor estimate to the left of the base point: for `y ≤ x` in `[a, b]`,
`‖h x − h y − (x − y) h' x‖ ≤ (L/2) (x − y)²`. -/
theorem taylor_left {h h' h'' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b)
    (hyx : y ≤ x) :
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
  have hB : ∀ s, HasDerivAt (fun s : ℝ => L / 2 * ((x - y) ^ 2 - (x - s) ^ 2)) (L * (x - s)) s := by
    intro s
    have h1 : HasDerivAt (fun s : ℝ => (x - s) ^ 2) (2 * (x - s) ^ 1 * (-1)) s :=
      ((hasDerivAt_id s).const_sub x).pow 2
    have h2 := (h1.const_sub ((x - y) ^ 2)).const_mul (L / 2)
    convert h2 using 1
    ring
  have hbound : ∀ s ∈ Ico y x, ‖h' s - h' x‖ ≤ L * (x - s) := by
    intro s hs
    have h1 := norm_deriv_sub_le hh' hL hx (hsub (Ico_subset_Icc_self hs))
    rwa [abs_of_nonpos (sub_nonpos.mpr hs.2.le), neg_sub] at h1
  have key := image_norm_le_of_norm_deriv_right_le_deriv_boundary hcont hderiv
    (B := fun s : ℝ => L / 2 * ((x - y) ^ 2 - (x - s) ^ 2)) (B' := fun s : ℝ => L * (x - s))
    (by simp) hB hbound (right_mem_Icc.mpr hyx)
  simpa using key

/-- **T6 (Taylor step).** If `h` has derivative `h'` and `h'` has derivative `h''` within
`[a, b]`, and `‖h''‖ ≤ L` there, then for all `x, y ∈ [a, b]`
`‖h y − h x − (y − x) h' x‖ ≤ (L/2) (y − x)²`.
This is the step "Taylor with Lagrange remainder" of the hand proof of claim T6, in the form
of a norm bound so that it also holds for vector-valued `h`. -/
theorem taylor_bound {h h' h'' : ℝ → W} {a b L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L) {x y : ℝ} (hx : x ∈ Icc a b) (hy : y ∈ Icc a b) :
    ‖h y - h x - (y - x) • h' x‖ ≤ L / 2 * (y - x) ^ 2 := by
  rcases le_total x y with hxy | hyx
  · exact taylor_right hh hh' hL hx hy hxy
  · have key := taylor_left hh hh' hL hx hy hyx
    have e1 : h y - h x - (y - x) • h' x = -(h x - h y - (x - y) • h' x) := by
      module
    rw [e1, norm_neg, show (y - x) ^ 2 = (x - y) ^ 2 by ring]
    exact key

end Taylor

/-! ## The Landau inequality on an interval -/

section Landau

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- Window form, without division: for a window length `0 ≤ ℓ ≤ b − a`,
`ℓ ‖h' x‖ ≤ 2η + (L/2) ℓ²`. -/
theorem landau_window_mul {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    {ℓ : ℝ} (hℓ : 0 ≤ ℓ) (hℓab : ℓ ≤ b - a) {x : ℝ} (hx : x ∈ Icc a b) :
    ℓ * ‖h' x‖ ≤ 2 * η + L / 2 * ℓ ^ 2 := by
  have hL0 : 0 ≤ L := (norm_nonneg _).trans (hL x hx)
  -- a window `[p, p + ℓ] ⊆ [a, b]` containing `x`
  obtain ⟨p, hp1, hp2, hp3, hp4⟩ : ∃ p : ℝ, a ≤ p ∧ p ≤ x ∧ x ≤ p + ℓ ∧ p + ℓ ≤ b := by
    refine ⟨max a (x - ℓ), le_max_left _ _, max_le hx.1 (by linarith), ?_, ?_⟩
    · have := le_max_right a (x - ℓ)
      linarith
    · have : max a (x - ℓ) ≤ b - ℓ := max_le (by linarith) (by linarith [hx.2])
      linarith
  have hpI : p ∈ Icc a b := ⟨hp1, hp2.trans hx.2⟩
  have hqI : p + ℓ ∈ Icc a b := ⟨hx.1.trans hp3, hp4⟩
  have hR := taylor_bound hh hh' hL hx hqI
  have hLf := taylor_bound hh hh' hL hx hpI
  have hid : ℓ • h' x = (h (p + ℓ) - h p) - (h (p + ℓ) - h x - (p + ℓ - x) • h' x)
      + (h p - h x - (p - x) • h' x) := by
    module
  have hnorm : ℓ * ‖h' x‖ = ‖ℓ • h' x‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg hℓ]
  have h1 : ‖ℓ • h' x‖ ≤ ‖h (p + ℓ) - h p‖ + ‖h (p + ℓ) - h x - (p + ℓ - x) • h' x‖
      + ‖h p - h x - (p - x) • h' x‖ := by
    rw [hid]
    exact (norm_add_le _ _).trans (add_le_add (norm_sub_le _ _) le_rfl)
  have h2 : ‖h (p + ℓ) - h p‖ ≤ η + η :=
    (norm_sub_le _ _).trans (add_le_add (hη _ hqI) (hη _ hpI))
  have h3 : 0 ≤ L * ((p + ℓ - x) * (x - p)) :=
    mul_nonneg hL0 (mul_nonneg (by linarith) (by linarith))
  nlinarith [h1, h2, h3, hR, hLf]

/-- **T6 (window form).** If `‖h‖ ≤ η` and `‖h''‖ ≤ L` on `[a, b]`, then for every window
length `0 < ℓ ≤ b − a` and every `x ∈ [a, b]`: `‖h' x‖ ≤ 2η/ℓ + Lℓ/2`.
This is the inequality "|h′ x|·t ≤ 2η + L·t²/2" of the hand proof of claim T6. The hand proof
steps by `t` to one side of `x` and so needs `2t ≤ b − a`; here a window of length `ℓ`
containing `x` is used (Taylor on both sides), which only needs `ℓ ≤ b − a`.
No sign condition on `η` or `L` is needed. -/
theorem landau_window {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    {ℓ : ℝ} (hℓ : 0 < ℓ) (hℓab : ℓ ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * η / ℓ + L * ℓ / 2 := by
  intro x hx
  have key := landau_window_mul hh hh' hη hL hℓ.le hℓab hx
  have e1 : 2 * η / ℓ + L * ℓ / 2 = (2 * η + L / 2 * ℓ ^ 2) / ℓ := by
    field_simp
  rw [e1, le_div_iff₀ hℓ]
  linarith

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

/-- **T6 (vector-valued form, sharper length condition).** Let `W` be a real normed space and
`h, h', h'' : ℝ → W` with `h'` the derivative of `h` and `h''` the derivative of `h'` within
`[a, b]`. If `‖h‖ ≤ η` and `‖h''‖ ≤ L` on `[a, b]`, `η > 0`, `L > 0` and
`b − a ≥ 2 √(η/L)`, then `‖h' x‖ ≤ 2 √(η L)` for every `x ∈ [a, b]`.

Changed vs target: the hypothesis is WEAKER than in claim T6, which asks for
`b − a ≥ 4·√(η/L)`; the conclusion is the same. `landau_vector` and `landau_scalar` below are
the forms with the claimed hypothesis. -/
theorem landau_vector_sharp {h h' h'' : ℝ → W} {a b η L : ℝ}
    (hh : ∀ x ∈ Icc a b, HasDerivWithinAt h (h' x) (Icc a b) x)
    (hh' : ∀ x ∈ Icc a b, HasDerivWithinAt h' (h'' x) (Icc a b) x)
    (hη : ∀ x ∈ Icc a b, ‖h x‖ ≤ η) (hL : ∀ x ∈ Icc a b, ‖h'' x‖ ≤ L)
    (hη0 : 0 < η) (hL0 : 0 < L) (hlen : 2 * Real.sqrt (η / L) ≤ b - a) :
    ∀ x ∈ Icc a b, ‖h' x‖ ≤ 2 * Real.sqrt (η * L) := by
  intro x hx
  obtain ⟨hr, hηr, hsq⟩ := sqrt_facts hη0 hL0
  have key := landau_window_mul hh hh' hη hL (ℓ := 2 * Real.sqrt (η / L)) (by positivity) hlen hx
  rw [hsq]
  have h1 : 2 * Real.sqrt (η / L) * ‖h' x‖
      ≤ 2 * Real.sqrt (η / L) * (2 * (L * Real.sqrt (η / L))) := by
    nlinarith [key, hηr]
  exact le_of_mul_le_mul_left h1 (by positivity)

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

/-- Non-vacuity of `landau_vector`: for a unit vector `w`, the curve `t ↦ (t²/2 − 1) w` on
`[−2, 2]` has `‖h‖ ≤ 1`, `‖h''‖ = 1`, and the theorem gives `‖t w‖ ≤ 2 √(1·1)`. -/
example (w : W) (hw : ‖w‖ = 1) :
    ∀ t ∈ Icc (-2 : ℝ) 2, ‖t • w‖ ≤ 2 * Real.sqrt (1 * 1) := by
  have hh : ∀ t ∈ Icc (-2 : ℝ) 2,
      HasDerivWithinAt (fun t : ℝ => (t ^ 2 / 2 - 1) • w) (t • w) (Icc (-2) 2) t := by
    intro t _
    have h1 : HasDerivAt (fun t : ℝ => t ^ 2 / 2 - 1) t t := by
      have := (((hasDerivAt_id t).pow 2).div_const 2).sub_const 1
      simpa using this
    exact (h1.smul_const w).hasDerivWithinAt
  have hh' : ∀ t ∈ Icc (-2 : ℝ) 2,
      HasDerivWithinAt (fun t : ℝ => t • w) w (Icc (-2) 2) t := by
    intro t _
    have := ((hasDerivAt_id t).smul_const w).hasDerivWithinAt (s := Icc (-2 : ℝ) 2)
    simpa using this
  refine landau_vector (h := fun t : ℝ => (t ^ 2 / 2 - 1) • w) (h' := fun t : ℝ => t • w)
    (h'' := fun _ => w) hh hh' ?_ ?_ one_pos one_pos ?_
  · intro t ht
    rw [norm_smul, hw, mul_one, Real.norm_eq_abs, abs_le]
    constructor <;> nlinarith [ht.1, ht.2]
  · intro t _
    rw [hw]
  · norm_num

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

Changed vs target: weaker hypothesis than claim T6 (`2` in place of `4`), same conclusion. -/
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

end EmuGates.Landau
