/-
# EmuGates.Counterexample — T1: output accuracy does not prevent invention

Pre-registration sentence backed by this file:

  "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing: forward
  accuracy does not certify invertibility."

Setting (see `EmuGates.Basic`). `r` is the whitened box residual `(ρ_box(u) − y)/s`, `J = Dr`
its Jacobian and `fisherForm J x = ‖J x‖²` the quadratic form of the Fisher matrix `JᵀJ`.
The emulator has its own residual `r̃` with the same `y` and `s`, so `r̃ − r` is the whitened
output error `(ρ_emu − ρ_box)/s`, and "the emulator is within `η` of the box everywhere" reads
`∀ u, ‖r̃ u − r u‖ ≤ η`.

What is proved (for general `c` and `τ`; the pre-registered instance `c = cPre = 0.64`,
`τ = τPre = ln 1.5` is given as corollaries).

* Part 1 — `ripple_small_steep`, `exists_smooth_small_steep`. For every `η > 0` and every real
  `M` the ripple `g u = η · sin (M u / η)` is smooth of every order (indeed real-analytic), has
  `|g u| ≤ η` for all `u`, and `g′(0) = M`. Uniformly tiny and arbitrarily steep.
* Part 2 — `one_dim_spec`, `exists_invented_within_one_dim`. One parameter, one output: if the
  box residual is exactly flat at a point (derivative `0`, Fisher form `0`), then for every
  `η > 0` there is an emulator residual within `η` of the box at every `u` that is INVENTED
  at that point.
* Part 3 — `rippleEmulator_spec`, `rippleEmulator_spec_zero`. Any dimension: for a box `f`
  differentiable at `u₀` with `Df(u₀) e = 0` for a unit `e`, and a unit output direction `w`,
  the emulator `u ↦ f u + η · sin (M ⟪e, u − u₀⟫ / η) • w` is within `η` of `f` everywhere, and
  its Fisher form at `u₀` along `e` equals `M²`; it is INVENTED as soon as `M > 1/τ`.
* Headline — `exists_invented_within`: for every tolerance `η > 0`, however small, there is an
  emulator within `η` of the box everywhere that is INVENTED at the point.

What is not proved here: nothing about real data or about any particular trained emulator.
The file only shows that a bound on the output error, however small, cannot by itself rule
out INVENTED; this is why the gates test the Fisher structure directly.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.Counterexample

open scoped InnerProductSpace ContDiff

/-! ## Part 1. The ripple `g(t) = η · sin (M t / η)`: uniformly small, steep at `0` -/

/-- The ripple `g(t) = η · sin (M t / η)`: amplitude `η`, slope `M` at `0`.
(For `η = 0` the Lean convention `x / 0 = 0` makes it the zero function; every statement
below about its slope assumes `η ≠ 0`, and every headline statement assumes `η > 0`.) -/
def ripple (η M : ℝ) : ℝ → ℝ :=
  fun t => η * Real.sin (M * t / η)

theorem ripple_apply (η M t : ℝ) : ripple η M t = η * Real.sin (M * t / η) :=
  rfl

/-- The ripple vanishes at the origin. -/
@[simp] theorem ripple_zero (η M : ℝ) : ripple η M 0 = 0 := by
  simp [ripple]

/-- The ripple never exceeds its amplitude: `|g t| ≤ η` for every `t`, whatever the slope. -/
theorem abs_ripple_le {η : ℝ} (hη : 0 ≤ η) (M t : ℝ) : |ripple η M t| ≤ η := by
  rw [ripple_apply, abs_mul, abs_of_nonneg hη]
  exact mul_le_of_le_one_right hη (Real.abs_sin_le_one _)

/-- The ripple is smooth of every order: `C^n` for every `n : WithTop ℕ∞`. This covers each
finite order, `C^∞` (`n = ∞`) and real-analytic (`n = ω`). -/
theorem contDiff_ripple (η M : ℝ) (n : WithTop ℕ∞) : ContDiff ℝ n (ripple η M) := by
  unfold ripple
  fun_prop

/-- The ripple is real-analytic on the whole line. -/
theorem analyticOnNhd_ripple (η M : ℝ) : AnalyticOnNhd ℝ (ripple η M) Set.univ :=
  (contDiff_ripple η M ω).analyticOnNhd

/-- The derivative of the ripple at any point: `g′(t) = M · cos (M t / η)`. -/
theorem hasDerivAt_ripple {η : ℝ} (hη : η ≠ 0) (M t : ℝ) :
    HasDerivAt (ripple η M) (M * Real.cos (M * t / η)) t := by
  have h1 : HasDerivAt (fun t : ℝ => M * t / η) (M / η) t := by
    simpa using ((hasDerivAt_id t).const_mul M).div_const η
  have h3 : HasDerivAt (ripple η M) (η * (Real.cos (M * t / η) * (M / η))) t :=
    h1.sin.const_mul η
  convert h3 using 1
  field_simp

/-- The slope of the ripple at the origin is exactly `M`. -/
theorem hasDerivAt_ripple_zero {η : ℝ} (hη : η ≠ 0) (M : ℝ) : HasDerivAt (ripple η M) M 0 := by
  simpa using hasDerivAt_ripple hη M 0

/-- **T1 (part 1: uniformly small, steep at the origin).** For every `η > 0` and every real
`M`, the function `g u = η · sin (M u / η)`

* is smooth of every order: `ContDiff ℝ n g` for every `n : WithTop ℕ∞`, which covers each
  finite order, `C^∞` (`n = ∞`) and real-analytic (`n = ω`);
* satisfies `|g u| ≤ η` for all `u`;
* has derivative exactly `M` at `0`.

So a perturbation of an output can be uniformly as small as one likes and still have any
prescribed slope. This is the mechanism behind the pre-registration sentence
"Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing: forward
accuracy does not certify invertibility."

Changed vs target: the target takes `M > 0`; no sign condition on `M` is needed, so none is
assumed (the statement is strictly more general). -/
theorem ripple_small_steep {η : ℝ} (hη : 0 < η) (M : ℝ) :
    (∀ n : WithTop ℕ∞, ContDiff ℝ n (fun u : ℝ => η * Real.sin (M * u / η))) ∧
      (∀ u : ℝ, |η * Real.sin (M * u / η)| ≤ η) ∧
      HasDerivAt (fun u : ℝ => η * Real.sin (M * u / η)) M 0 :=
  ⟨fun n => contDiff_ripple η M n, fun u => abs_ripple_le hη.le M u,
    hasDerivAt_ripple_zero hη.ne' M⟩

/-- **T1 (part 1, existence form).** For every `η > 0` and every real `M` there is a function
`g : ℝ → ℝ`, smooth of every order (each finite order, `C^∞` and real-analytic), with
`|g u| ≤ η` for all `u` and `g′(0) = M`. The witness is `g u = η · sin (M u / η)`, see
`ripple_small_steep`.

Formalises the mechanism behind: "Forward accuracy (a) and gradient accuracy (b) are reported
and gate nothing: forward accuracy does not certify invertibility."

Changed vs target: `M` is any real number (the target takes `M > 0`). -/
theorem exists_smooth_small_steep {η : ℝ} (hη : 0 < η) (M : ℝ) :
    ∃ g : ℝ → ℝ, (∀ n : WithTop ℕ∞, ContDiff ℝ n g) ∧ (∀ u, |g u| ≤ η) ∧ HasDerivAt g M 0 :=
  ⟨fun u => η * Real.sin (M * u / η), ripple_small_steep hη M⟩

/-- Non-vacuity: amplitude one thousandth, slope one thousand. -/
example : ∃ g : ℝ → ℝ, (∀ n : WithTop ℕ∞, ContDiff ℝ n g) ∧ (∀ u, |g u| ≤ 1 / 1000) ∧
    HasDerivAt g 1000 0 :=
  exists_smooth_small_steep (by norm_num) 1000

/-! ## Two numerical helpers -/

/-- If `M > 1/τ` (with `τ > 0`) then `M² > 1/τ²`: the slope beats one range-width's worth. -/
theorem one_div_sq_lt_sq {τ M : ℝ} (hτ : 0 < τ) (hM : 1 / τ < M) : 1 / τ ^ 2 < M ^ 2 := by
  have h0 : 0 < 1 / τ := by positivity
  have h1 : (1 / τ) ^ 2 < M ^ 2 := by nlinarith
  have h2 : 1 / τ ^ 2 = (1 / τ) ^ 2 := by ring
  rw [h2]
  exact h1

/-- For the pre-registered `τ = ln 1.5 ≈ 0.405` one has `1/τ ≈ 2.47 < 3`: slope `3` is already
above the threshold `1/τ`. -/
theorem one_div_τPre_lt_three : 1 / τPre < 3 := by
  have h1 : Real.log (2 / 3) < 2 / 3 - 1 :=
    Real.log_lt_sub_one_of_pos (by norm_num) (by norm_num)
  have h2 : Real.log (2 / 3) = -Real.log (3 / 2) := by
    rw [← Real.log_inv]
    norm_num
  have h3 : 1 / 3 < τPre := by
    unfold τPre
    linarith
  rw [div_lt_iff₀ τPre_pos]
  linarith

/-! ## Part 2. One dimension: a flat box and an INVENTED emulator within `η` -/

/-- Adding the ripple centred at `u₀` to a function adds exactly `M` to its derivative at
`u₀`. -/
theorem hasDerivAt_add_ripple {r : ℝ → ℝ} {r' u₀ : ℝ} (hr : HasDerivAt r r' u₀) {η : ℝ}
    (hη : η ≠ 0) (M : ℝ) :
    HasDerivAt (fun u => r u + ripple η M (u - u₀)) (r' + M) u₀ := by
  have h : HasDerivAt (ripple η M) M (u₀ - u₀) := by
    rw [sub_self]
    exact hasDerivAt_ripple_zero hη M
  exact hr.add (h.comp_sub_const u₀ u₀)

/-- **T1 (part 2, explicit emulator in one dimension).** Let the box residual `r : ℝ → ℝ` be
exactly flat at `u₀` (derivative `0` there). For `η > 0` and any real `M`, the emulator
residual `re u = r u + η · sin (M (u − u₀) / η)`

* is within `η` of the box at every `u`: `|re u − r u| ≤ η`;
* is differentiable at `u₀` with Jacobian `x ↦ M x` (written `M • id`);
* has Fisher information `M²` there (`fisherForm (M • id) 1 = M²`), whereas the box has `0`;
* is INVENTED at `u₀` for every `c` and every `τ > 0` with `M > 1/τ`.

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem one_dim_spec {r : ℝ → ℝ} {u₀ : ℝ} (hr : HasFDerivAt r (0 : ℝ →L[ℝ] ℝ) u₀)
    {η : ℝ} (hη : 0 < η) (M : ℝ) :
    (∀ u, |(r u + η * Real.sin (M * (u - u₀) / η)) - r u| ≤ η) ∧
      HasFDerivAt (fun u => r u + η * Real.sin (M * (u - u₀) / η))
        (M • ContinuousLinearMap.id ℝ ℝ) u₀ ∧
      fisherForm (M • ContinuousLinearMap.id ℝ ℝ) 1 = M ^ 2 ∧
      (∀ c τ : ℝ, 0 < τ → 1 / τ < M →
        Invented c τ (fisherForm (M • ContinuousLinearMap.id ℝ ℝ))
          (fisherForm (0 : ℝ →L[ℝ] ℝ))) := by
  have hF : fisherForm (M • ContinuousLinearMap.id ℝ ℝ) 1 = M ^ 2 := by
    simp [fisherForm]
  refine ⟨fun u => ?_, ?_, hF, fun c τ hτ hM => ⟨1, ?_⟩⟩
  · rw [add_sub_cancel_left]
    exact abs_ripple_le hη.le M (u - u₀)
  · have h0 : HasDerivAt r 0 u₀ := by simpa using hr.hasDerivAt
    have h1 : HasDerivAt (fun u => r u + ripple η M (u - u₀)) (0 + M) u₀ :=
      hasDerivAt_add_ripple h0 hη.ne' M
    rw [hasFDerivAt_iff_hasDerivAt]
    simpa [ripple_apply] using h1
  · rw [hF]
    have := one_div_sq_lt_sq hτ hM
    simpa [fisherForm] using this

/-- **T1 (part 2: one dimension).** Let the box residual `r : ℝ → ℝ` be exactly flat at `u₀`:
its derivative there is `0`, so its Fisher form `fisherForm 0` is identically `0` (an exact
null, `σ_box` infinite). Then for every tolerance `η > 0` — `η` is given first, the emulator
is chosen after it — there is an emulator residual `re` with

* output error at most `η` everywhere: `|re u − r u| ≤ η` for all `u`;
* a derivative `Je` at `u₀`;
* `Invented c τ (fisherForm Je) (fisherForm 0)`: the emulator is INVENTED at `u₀`.

This holds for every `τ > 0` and every `c`: the box term of the rule is `0 / c = 0`, so `c`
plays no role (for `c = 0`, which the rule never uses, Lean reads `0 / 0` as `0`). The witness
is `re u = r u + η · sin (M (u − u₀) / η)` with `M = 2/τ > 1/τ`, see `one_dim_spec`.

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem exists_invented_within_one_dim {r : ℝ → ℝ} {u₀ : ℝ}
    (hr : HasFDerivAt r (0 : ℝ →L[ℝ] ℝ) u₀) (c : ℝ) {τ : ℝ} (hτ : 0 < τ) {η : ℝ} (hη : 0 < η) :
    ∃ (re : ℝ → ℝ) (Je : ℝ →L[ℝ] ℝ),
      (∀ u, |re u - r u| ≤ η) ∧ HasFDerivAt re Je u₀ ∧
        Invented c τ (fisherForm Je) (fisherForm (0 : ℝ →L[ℝ] ℝ)) := by
  have hM : 1 / τ < 2 / τ := div_lt_div_of_pos_right one_lt_two hτ
  obtain ⟨h1, h2, -, h4⟩ := one_dim_spec hr hη (2 / τ)
  exact ⟨_, _, h1, h2, h4 c τ hτ hM⟩

/-- **T1 (part 2, pre-registered instance).** With the pre-registered `c = 0.64` and
`τ = ln 1.5`: for a box residual exactly flat at `u₀` and every `η > 0` there is an emulator
residual within `η` of the box everywhere that is INVENTED at `u₀`.

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem exists_invented_within_one_dim_pre {r : ℝ → ℝ} {u₀ : ℝ}
    (hr : HasFDerivAt r (0 : ℝ →L[ℝ] ℝ) u₀) {η : ℝ} (hη : 0 < η) :
    ∃ (re : ℝ → ℝ) (Je : ℝ →L[ℝ] ℝ),
      (∀ u, |re u - r u| ≤ η) ∧ HasFDerivAt re Je u₀ ∧
        Invented cPre τPre (fisherForm Je) (fisherForm (0 : ℝ →L[ℝ] ℝ)) :=
  exists_invented_within_one_dim hr cPre τPre_pos hη

/-- Non-vacuity: a box output that does not depend on the parameter at all (constant `7`),
tolerance one thousandth, pre-registered constants. -/
example : ∃ (re : ℝ → ℝ) (Je : ℝ →L[ℝ] ℝ),
    (∀ u, |re u - 7| ≤ 1 / 1000) ∧ HasFDerivAt re Je 0 ∧
      Invented cPre τPre (fisherForm Je) (fisherForm (0 : ℝ →L[ℝ] ℝ)) :=
  exists_invented_within_one_dim_pre (r := fun _ => 7) (hasFDerivAt_const (7 : ℝ) (0 : ℝ))
    (by norm_num)

/-- Non-vacuity of the explicit form: constant box, `η = 1/1000`, slope `3`, pre-registered
constants. The emulator `u ↦ 7 + (1/1000) · sin (3 u / (1/1000))` is INVENTED at `0`. -/
example : Invented cPre τPre (fisherForm ((3 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
    (fisherForm (0 : ℝ →L[ℝ] ℝ)) :=
  (one_dim_spec (r := fun _ => 7) (hasFDerivAt_const (7 : ℝ) (0 : ℝ))
    (show (0 : ℝ) < 1 / 1000 by norm_num) 3).2.2.2 cPre τPre τPre_pos one_div_τPre_lt_three

/-! ## Part 3. Any dimension: the ripple emulator -/

section Dim

variable {V W : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- The ripple emulator: the box `f` plus a ripple of amplitude `η` and slope `M` along the
parameter direction `e`, centred at `u₀`, written into the output direction `w`:
`u ↦ f u + η · sin (M ⟪e, u − u₀⟫ / η) • w`. -/
def rippleEmulator (f : V → W) (u₀ e : V) (w : W) (η M : ℝ) : V → W :=
  fun u => f u + ripple η M ⟪e, u - u₀⟫_ℝ • w

/-- The Jacobian of the ripple emulator at `u₀`: `J + M · w eᵀ`, i.e.
`x ↦ J x + (M ⟪e, x⟫) • w` (see `rippleJacobian_apply`). It is the box Jacobian plus a
rank-one error `E = M · w eᵀ`. -/
def rippleJacobian (J : V →L[ℝ] W) (e : V) (w : W) (M : ℝ) : V →L[ℝ] W :=
  J + (M • innerSL ℝ e).smulRight w

theorem rippleEmulator_apply (f : V → W) (u₀ e : V) (w : W) (η M : ℝ) (u : V) :
    rippleEmulator f u₀ e w η M u = f u + (η * Real.sin (M * ⟪e, u - u₀⟫_ℝ / η)) • w :=
  rfl

@[simp] theorem rippleJacobian_apply (J : V →L[ℝ] W) (e : V) (w : W) (M : ℝ) (x : V) :
    rippleJacobian J e w M x = J x + (M * ⟪e, x⟫_ℝ) • w := by
  simp [rippleJacobian]

/-- The ripple emulator agrees with the box exactly at the base point. -/
theorem rippleEmulator_self (f : V → W) (u₀ e : V) (w : W) (η M : ℝ) :
    rippleEmulator f u₀ e w η M u₀ = f u₀ := by
  simp [rippleEmulator]

/-- The ripple emulator is within `η` of the box at every point (for a unit output direction
`w`). No regularity of the box is needed. -/
theorem norm_rippleEmulator_sub_le (f : V → W) (u₀ e : V) {w : W} (hw : ‖w‖ = 1) {η : ℝ}
    (hη : 0 ≤ η) (M : ℝ) (u : V) : ‖rippleEmulator f u₀ e w η M u - f u‖ ≤ η := by
  simp only [rippleEmulator, add_sub_cancel_left, norm_smul, hw, mul_one, Real.norm_eq_abs]
  exact abs_ripple_le hη M _

/-- The difference between the ripple emulator and the box is smooth of every order (each
finite order, `C^∞` and real-analytic), whatever the box is. -/
theorem contDiff_rippleEmulator_sub (f : V → W) (u₀ e : V) (w : W) (η M : ℝ) (n : WithTop ℕ∞) :
    ContDiff ℝ n (fun u => rippleEmulator f u₀ e w η M u - f u) := by
  have h : (fun u => rippleEmulator f u₀ e w η M u - f u)
      = fun u => ripple η M ⟪e, u - u₀⟫_ℝ • w := by
    funext u
    simp [rippleEmulator]
  rw [h]
  have h1 : ContDiff ℝ n (fun u : V => ⟪e, u - u₀⟫_ℝ) :=
    contDiff_const.inner ℝ (contDiff_id.sub contDiff_const)
  exact ((contDiff_ripple η M n).comp h1).smul contDiff_const

/-- The ripple emulator is exactly as smooth as the box: if the box is `C^n` then so is the
emulator, for every `n : WithTop ℕ∞`. -/
theorem contDiff_rippleEmulator {f : V → W} {n : WithTop ℕ∞} (hf : ContDiff ℝ n f)
    (u₀ e : V) (w : W) (η M : ℝ) : ContDiff ℝ n (rippleEmulator f u₀ e w η M) := by
  have h := hf.add (contDiff_rippleEmulator_sub f u₀ e w η M n)
  have h2 : (fun u => f u + (rippleEmulator f u₀ e w η M u - f u))
      = rippleEmulator f u₀ e w η M := by
    funext u
    abel
  rw [← h2]
  exact h

/-- If the box has derivative `J` at `u₀`, the ripple emulator has derivative
`rippleJacobian J e w M = J + M · w eᵀ` at `u₀`. -/
theorem hasFDerivAt_rippleEmulator {f : V → W} {J : V →L[ℝ] W} {u₀ : V}
    (hf : HasFDerivAt f J u₀) (e : V) (w : W) {η : ℝ} (hη : η ≠ 0) (M : ℝ) :
    HasFDerivAt (rippleEmulator f u₀ e w η M) (rippleJacobian J e w M) u₀ := by
  have h1 : HasFDerivAt (fun u : V => ⟪e, u - u₀⟫_ℝ) (innerSL ℝ e) u₀ := by
    have h := (innerSL ℝ e).hasFDerivAt.comp u₀ ((hasFDerivAt_id u₀).sub_const u₀)
    rw [ContinuousLinearMap.comp_id] at h
    exact h
  have h2 : HasFDerivAt (fun u : V => ripple η M ⟪e, u - u₀⟫_ℝ) (M • innerSL ℝ e) u₀ := by
    have h : HasDerivAt (ripple η M) M ⟪e, u₀ - u₀⟫_ℝ := by
      rw [sub_self, inner_zero_right]
      exact hasDerivAt_ripple_zero hη M
    have h3 : HasFDerivAt (ripple η M ∘ fun u : V => ⟪e, u - u₀⟫_ℝ) (M • innerSL ℝ e) u₀ :=
      h.comp_hasFDerivAt u₀ h1
    exact h3
  exact hf.add (h2.smul_const w)

/-- Along a unit direction `e` in which the box is flat (`J e = 0`), the Fisher form of the
ripple Jacobian equals `M²` (for a unit output direction `w`). -/
theorem fisherForm_rippleJacobian {J : V →L[ℝ] W} {e : V} (hJe : J e = 0) (he : ‖e‖ = 1)
    {w : W} (hw : ‖w‖ = 1) (M : ℝ) :
    fisherForm (rippleJacobian J e w M) e = M ^ 2 := by
  simp [fisherForm, hJe, he, norm_smul, hw]

/-- The same statement for the Fréchet derivative itself: the Fisher form of the ripple
emulator at `u₀`, along `e`, equals `M²`. (The emulator is differentiable at `u₀` by
`hasFDerivAt_rippleEmulator`, so `fderiv` is its genuine derivative here.) -/
theorem fisherForm_fderiv_rippleEmulator {f : V → W} {J : V →L[ℝ] W} {u₀ e : V}
    (hf : HasFDerivAt f J u₀) (hJe : J e = 0) (he : ‖e‖ = 1) {w : W} (hw : ‖w‖ = 1) {η : ℝ}
    (hη : η ≠ 0) (M : ℝ) :
    fisherForm (fderiv ℝ (rippleEmulator f u₀ e w η M) u₀) e = M ^ 2 := by
  rw [(hasFDerivAt_rippleEmulator hf e w hη M).fderiv]
  exact fisherForm_rippleJacobian hJe he hw M

/-- If the box is flat along the unit direction `e` and `M > 1/τ`, the ripple Jacobian is
INVENTED against the box, for every `c`: in direction `e` the emulator holds `M² > 1/τ²`
while the box holds `0`. -/
theorem invented_rippleJacobian {J : V →L[ℝ] W} {e : V} (hJe : J e = 0) (he : ‖e‖ = 1)
    {w : W} (hw : ‖w‖ = 1) (c : ℝ) {τ : ℝ} (hτ : 0 < τ) {M : ℝ} (hM : 1 / τ < M) :
    Invented c τ (fisherForm (rippleJacobian J e w M)) (fisherForm J) := by
  refine ⟨e, ?_⟩
  rw [fisherForm_rippleJacobian hJe he hw, fisherForm_apply, hJe, he]
  have := one_div_sq_lt_sq hτ hM
  simpa using this

/-- **T1 (part 3: d-dimensional form, base point `u₀`).** Let `V` be a real inner-product
space (the log-parameters) and `W` a real normed space (the whitened outputs). Let the box
`f : V → W` have derivative `J` at `u₀`, flat along a unit direction `e` (`J e = 0`), and let
`w` be a unit output direction. For `η > 0` and any real `M`, the emulator
`fe u = f u + η · sin (M ⟪e, u − u₀⟫ / η) • w` (`rippleEmulator`)

* is within `η` of the box everywhere: `‖fe u − f u‖ ≤ η` for all `u`;
* has derivative `Je = J + M · w eᵀ` (`rippleJacobian`) at `u₀`;
* has Fisher form `M²` along `e` at `u₀`: `fisherForm Je e = M²`, whereas the box has `0`;
* is INVENTED at `u₀` for every `c` and every `τ > 0` with `M > 1/τ`.

The gates are evaluated at optima, not at the origin, hence the arbitrary base point `u₀`;
`rippleEmulator_spec_zero` is the case `u₀ = 0`.

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem rippleEmulator_spec {f : V → W} {J : V →L[ℝ] W} {u₀ e : V} (hf : HasFDerivAt f J u₀)
    (hJe : J e = 0) (he : ‖e‖ = 1) {w : W} (hw : ‖w‖ = 1) {η : ℝ} (hη : 0 < η) (M : ℝ) :
    (∀ u, ‖rippleEmulator f u₀ e w η M u - f u‖ ≤ η) ∧
      HasFDerivAt (rippleEmulator f u₀ e w η M) (rippleJacobian J e w M) u₀ ∧
      fisherForm (rippleJacobian J e w M) e = M ^ 2 ∧
      (∀ c τ : ℝ, 0 < τ → 1 / τ < M →
        Invented c τ (fisherForm (rippleJacobian J e w M)) (fisherForm J)) :=
  ⟨norm_rippleEmulator_sub_le f u₀ e hw hη.le M, hasFDerivAt_rippleEmulator hf e w hη.ne' M,
    fisherForm_rippleJacobian hJe he hw M,
    fun c _ hτ hM => invented_rippleJacobian hJe he hw c hτ hM⟩

/-- **T1 (part 3: d-dimensional form at `0`, the formula of the target).** Let `f : V → W`
have derivative `J` at `0` with `J e = 0` for a unit `e`, and let `w` be a unit vector of
`W`. For `η > 0` and any real `M`, the map `u ↦ f u + η · sin (M ⟪e, u⟫ / η) • w`

* is within `η` of `f` everywhere;
* has derivative `rippleJacobian J e w M = J + M · w eᵀ` at `0`;
* has Fisher form at `0` along `e` equal to `M²`;
* is INVENTED at `0` for every `c` and every `τ > 0` with `M > 1/τ`.

Only differentiability of `f` at the point is used (the target says "differentiable `f`").

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem rippleEmulator_spec_zero {f : V → W} {J : V →L[ℝ] W} {e : V} (hf : HasFDerivAt f J 0)
    (hJe : J e = 0) (he : ‖e‖ = 1) {w : W} (hw : ‖w‖ = 1) {η : ℝ} (hη : 0 < η) (M : ℝ) :
    (∀ u, ‖(f u + (η * Real.sin (M * ⟪e, u⟫_ℝ / η)) • w) - f u‖ ≤ η) ∧
      HasFDerivAt (fun u => f u + (η * Real.sin (M * ⟪e, u⟫_ℝ / η)) • w)
        (rippleJacobian J e w M) 0 ∧
      fisherForm (rippleJacobian J e w M) e = M ^ 2 ∧
      (∀ c τ : ℝ, 0 < τ → 1 / τ < M →
        Invented c τ (fisherForm (rippleJacobian J e w M)) (fisherForm J)) := by
  have h : rippleEmulator f 0 e w η M
      = fun u => f u + (η * Real.sin (M * ⟪e, u⟫_ℝ / η)) • w := by
    funext u
    simp [rippleEmulator_apply]
  obtain ⟨h1, h2, h3, h4⟩ := rippleEmulator_spec hf hJe he hw hη M
  rw [h] at h1 h2
  exact ⟨h1, h2, h3, h4⟩

/-- **T1 (part 3, pre-registered instance).** With the pre-registered `c = 0.64` and
`τ = ln 1.5 ≈ 0.405`, slope `M = 3 > 1/τ ≈ 2.47` is enough: for a box flat along the unit
direction `e` and a unit output direction `w`, the ripple Jacobian with `M = 3` is INVENTED,
whatever the amplitude `η > 0` of the ripple (the amplitude does not enter the Jacobian).

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem invented_rippleJacobian_pre {J : V →L[ℝ] W} {e : V} (hJe : J e = 0) (he : ‖e‖ = 1)
    {w : W} (hw : ‖w‖ = 1) :
    Invented cPre τPre (fisherForm (rippleJacobian J e w 3)) (fisherForm J) :=
  invented_rippleJacobian hJe he hw cPre τPre_pos one_div_τPre_lt_three

/-! ## Headline: for every tolerance there is an INVENTED emulator within it -/

/-- A nontrivial real normed space has a unit vector. -/
theorem exists_norm_eq_one (W : Type*) [NormedAddCommGroup W] [NormedSpace ℝ W] [Nontrivial W] :
    ∃ w : W, ‖w‖ = 1 := by
  obtain ⟨w, hw⟩ := exists_ne (0 : W)
  exact ⟨(‖w‖⁻¹ : ℝ) • w, norm_smul_inv_norm hw⟩

/-- **T1 (headline: forward accuracy does not prevent invention).** For every tolerance
`η > 0`, however small, there is an emulator within `η` of the box everywhere that is
INVENTED at the point.

Precisely: let the box `f : V → W` (`V` a real inner-product space, `W` a real normed space
with at least one nonzero vector) have derivative `J` at `u₀`, exactly flat in some nonzero
direction `e` (`J e = 0`: Fisher `0` along `e`, an exact null). Let `τ > 0` and let `c` be
any real number. Then for every `η > 0` — `η` is given first, the emulator is chosen after
it — there are an emulator `fe : V → W` and a continuous linear map `Je` with

* `‖fe u − f u‖ ≤ η` for all `u` (output error at most `η` everywhere);
* `HasFDerivAt fe Je u₀` (`Je` is the emulator's Jacobian at the point);
* `Invented c τ (fisherForm Je) (fisherForm J)`.

The witness is the ripple emulator along `e/‖e‖` with slope `M = 2/τ > 1/τ`, see
`rippleEmulator_spec`. `c` plays no role because the box term of the rule vanishes in
direction `e` (for `c = 0`, which the rule never uses, Lean reads `0 / 0` as `0`).

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem exists_invented_within [Nontrivial W] {f : V → W} {J : V →L[ℝ] W} {u₀ e : V}
    (hf : HasFDerivAt f J u₀) (he : e ≠ 0) (hJe : J e = 0) (c : ℝ) {τ : ℝ} (hτ : 0 < τ)
    {η : ℝ} (hη : 0 < η) :
    ∃ (fe : V → W) (Je : V →L[ℝ] W),
      (∀ u, ‖fe u - f u‖ ≤ η) ∧ HasFDerivAt fe Je u₀ ∧
        Invented c τ (fisherForm Je) (fisherForm J) := by
  obtain ⟨w, hw⟩ := exists_norm_eq_one W
  have he' : ‖(‖e‖⁻¹ : ℝ) • e‖ = 1 := norm_smul_inv_norm he
  have hJe' : J ((‖e‖⁻¹ : ℝ) • e) = 0 := by rw [map_smul, hJe, smul_zero]
  have hM : 1 / τ < 2 / τ := div_lt_div_of_pos_right one_lt_two hτ
  exact ⟨rippleEmulator f u₀ ((‖e‖⁻¹ : ℝ) • e) w η (2 / τ),
    rippleJacobian J ((‖e‖⁻¹ : ℝ) • e) w (2 / τ),
    norm_rippleEmulator_sub_le f u₀ _ hw hη.le _, hasFDerivAt_rippleEmulator hf _ w hη.ne' _,
    invented_rippleJacobian hJe' he' hw c hτ hM⟩

/-- **T1 (headline, pre-registered instance).** With the pre-registered `c = 0.64` and
`τ = ln 1.5`: if the box is exactly flat in some nonzero direction at `u₀`, then for every
tolerance `η > 0` there is an emulator within `η` of the box everywhere that is INVENTED at
`u₀`.

Formalises: "Forward accuracy (a) and gradient accuracy (b) are reported and gate nothing:
forward accuracy does not certify invertibility." -/
theorem exists_invented_within_pre [Nontrivial W] {f : V → W} {J : V →L[ℝ] W} {u₀ e : V}
    (hf : HasFDerivAt f J u₀) (he : e ≠ 0) (hJe : J e = 0) {η : ℝ} (hη : 0 < η) :
    ∃ (fe : V → W) (Je : V →L[ℝ] W),
      (∀ u, ‖fe u - f u‖ ≤ η) ∧ HasFDerivAt fe Je u₀ ∧
        Invented cPre τPre (fisherForm Je) (fisherForm J) :=
  exists_invented_within hf he hJe cPre τPre_pos hη

end Dim

/-! ## Non-vacuity in two dimensions

A box on `ℝ²` (Euclidean norm) whose single output is the first coordinate: it is exactly flat
along the second coordinate, like an output that does not depend on one of the parameters. -/

/-- The example box `u ↦ u 0` on Euclidean `ℝ²` has derivative `proj 0` at every point. -/
theorem hasFDerivAt_coord_zero (u : EuclideanSpace ℝ (Fin 2)) :
    HasFDerivAt (fun u : EuclideanSpace ℝ (Fin 2) => u 0)
      (EuclideanSpace.proj (0 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ) u :=
  (EuclideanSpace.proj (0 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ).hasFDerivAt

/-- Non-vacuity of the headline: the box `u ↦ u 0` on Euclidean `ℝ²`, flat along the second
basis vector, tolerance one thousandth, pre-registered constants. -/
example : ∃ (fe : EuclideanSpace ℝ (Fin 2) → ℝ) (Je : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ),
    (∀ u, ‖fe u - u 0‖ ≤ 1 / 1000) ∧ HasFDerivAt fe Je 0 ∧
      Invented cPre τPre (fisherForm Je)
        (fisherForm (EuclideanSpace.proj (0 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)) :=
  exists_invented_within_pre (e := EuclideanSpace.single (1 : Fin 2) (1 : ℝ))
    (hasFDerivAt_coord_zero 0) (by simp) (by simp) (by norm_num)

/-- Non-vacuity of the explicit form at `0`: same box, `e` the second basis vector, `w = 1`,
`η = 1/100`, slope `3`. The emulator is within `1/100` of the box everywhere, its Fisher form
along `e` is `3² = 9`, and it is INVENTED for the pre-registered constants. -/
example :
    (∀ u : EuclideanSpace ℝ (Fin 2),
        ‖(u 0 + ((1 / 100 : ℝ) * Real.sin (3 * ⟪EuclideanSpace.single (1 : Fin 2) (1 : ℝ), u⟫_ℝ
          / (1 / 100))) • (1 : ℝ)) - u 0‖ ≤ 1 / 100) ∧
      fisherForm (rippleJacobian (EuclideanSpace.proj (0 : Fin 2))
        (EuclideanSpace.single (1 : Fin 2) (1 : ℝ)) (1 : ℝ) 3)
        (EuclideanSpace.single (1 : Fin 2) (1 : ℝ)) = 3 ^ 2 ∧
      Invented cPre τPre
        (fisherForm (rippleJacobian (EuclideanSpace.proj (0 : Fin 2))
          (EuclideanSpace.single (1 : Fin 2) (1 : ℝ)) (1 : ℝ) 3))
        (fisherForm (EuclideanSpace.proj (0 : Fin 2) : EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)) := by
  obtain ⟨h1, -, h3, h4⟩ := rippleEmulator_spec_zero
    (e := EuclideanSpace.single (1 : Fin 2) (1 : ℝ)) (w := (1 : ℝ))
    (hasFDerivAt_coord_zero 0) (by simp) (by simp) (by simp)
    (show (0 : ℝ) < 1 / 100 by norm_num) 3
  exact ⟨h1, h3, h4 cPre τPre τPre_pos one_div_τPre_lt_three⟩

end EmuGates.Counterexample
