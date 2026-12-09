/-
# EmuGates.Gauge — T8: a gauge direction cannot be resolved by stacking observables

Target claim (T8). "If r = g ∘ L with L linear and L v = 0, then Dr(u) v = 0 for all u, the
Fisher form vanishes on v, and this stays true for any finite stack of observables factoring
through the same L. Instance: L(u_a, u_s, rest) = (u_a − u_s, rest), v = (1, 1, 0, …): scaling
alpfe and scav_rat together is unobservable when every observable sees them only through their
ratio. Approximate form: ‖Dr(u) v‖ ≤ γ gives Fisher form ≤ γ² on v."

Everything below is conditional on its stated hypotheses. Nothing in this file says that the
shipped box model, the full model, or any emulator satisfies them. The note this file follows
(`docs/findings/2026-07-30_iron_closure_ude_is_a_gauge_symmetry.md`) says of the shipped box:
"It is sloppy, not structural. [...] So the orbit is nearly flat, not flat". For that reason the
EXACT statements (Part A) and the APPROXIMATE statements (Part B) are kept in separate parts, and
Part A is never applied to the shipped box.

The symmetry of the note is multiplicative, on raw parameters: "the map
(alpfe, r0) -> (lambda * alpfe, lambda * r0) leaves the predicted dissolved-iron field
unchanged". In log-parameters this is the translation along `v = (1, 1, 0, …)`, which is the
instance of the claim; both forms are proved here together with the bridge between them
(`expParam_add_smul_gaugeDir`, `ratio_only_factors`, `ratio_factors_iff_invariant`).

## Part A — exact (hypothesis: the residual factors through a linear map `L` with `L v = 0`)

* A1 `orbit_invariant`, `chiSq_orbit_invariant`, `p1Excess_orbit_invariant`: the residual, χ² and
  the P1 excess are constant along `u + t • v` (algebra only; nothing is differentiated).
  `factors_iff_invariant`: factoring through `L` is the same as translation invariance along `v`
  whenever `ker L` is the line through `v`.
* A2 **T8(a)** `gauge_jacobian_eq_zero`: every Fréchet derivative `J` of `r`, at every point
  where one exists, has `J v = 0`, hence `fisherForm J v = 0`. No regularity of `g`, no
  continuity of `L`.
* A3 **T8(b)** `stack_gauge_jacobian_eq_zero`, `sum_fisherForm_gauge_eq_zero`: the same for any
  finite stack; `chiSq_stack`, `fisherForm_stackCLM`: stacking adds χ² and adds Fisher forms.
* A4 `profile_flat`: the profile misfit of any scalar parameter that moves along the gauge
  direction is exactly flat (note §3: "flat by theorem rather than by measurement").
* A5 consequences for the gates: `gauge_invented_witness_iff`, `invented_of_box_gauge`,
  `gauge_invented_witness_iff_sigma`, `lost_of_emu_gauge`, `regForm_gauge`.
* A6 **T8(c)** the instance: `ratioMap`, `gaugeDir`, `ratioMap_gaugeDir`, `ratio_gauge`; and the
  multiplicative form of the note: `coScale_invariant_of_ratio_only`,
  `logParam_invariant_of_coScale_invariant`, `coScale_gauge`, `alpfe_scav_gauge`,
  `alpfe_scav_gauge_stack`.
* A7 the second redundancy of the note (§3), a level entering only through a product:
  `prodMap`, `antiDir`, `level_gauge`, `level_profile_flat`.
* A8 the coordinate case (the "exact nulls" of the pre-registration): `dropMap`,
  `coordinate_null`, `coordinate_null_invented`; and sharpness: `anchor_resolves_gauge`.

## Part B — approximate (hypothesis: a bound `‖J v‖ ≤ γ`; nothing vanishes)

* B1 **T8(d)** `fisherForm_le_sq_of_leak`: `‖J v‖ ≤ γ` gives `fisherForm J v ≤ γ²`;
  `sigma_ge_of_leak`: the conditional σ is at least `1/γ`.
* B2 `norm_sub_le_of_leak`, `chiSq_le_of_leak`, `chiSq_rise_le_of_leak`: a finite,
  non-infinitesimal form (mean value inequality): the orbit is nearly flat.
* B3 `fisherForm_stackCLM_le_of_leak`, `sloppy_resolved_by_stacking`: unlike an exact gauge
  direction, a leak accumulates under stacking and is eventually resolved.
* B4 `invented_of_box_leak`: the INVENTED test on a nearly null direction of the box.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.Gauge

open Filter Topology

/-- Notation used only in the examples of this file: the plane `ℝ²` with its Euclidean norm. -/
local notation "E2" => EuclideanSpace ℝ (Fin 2)

/-- Notation used only in the examples of this file: `u ↦ u₀ − u₁` on `ℝ²`, as a continuous
linear map. It kills the vector `(1, 1)`. -/
local notation "D2" => (EuclideanSpace.proj 0 - EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ)

/-- Notation used only in the examples of this file: `ℝ⁶` with its Euclidean norm (six
log-parameters). -/
local notation "E6" => EuclideanSpace ℝ (Fin 6)

/-- Notation used only in the examples of this file: `u ↦ u₀ − u₁` on `ℝ⁶`. -/
local notation "D6" => (EuclideanSpace.proj 0 - EuclideanSpace.proj 1 : E6 →L[ℝ] ℝ)

/-! # Part A — EXACT statements

Standing hypothesis of Part A: the residual map factors, `r u = g (L u)` for all `u`, with `L`
linear and `L v = 0`. `g` is an arbitrary function (not assumed differentiable, continuous or
linear) and the target space `Z` of `L` carries no norm. -/

/-! ## A1. The gauge orbit is exactly flat (algebra only) -/

section Orbit

variable {V Z : Type*} [AddCommGroup V] [Module ℝ V] [AddCommGroup Z] [Module ℝ Z]

/-- **T8, orbit form (exact, finite).** If `r = g ∘ L` with `L` linear and `L v = 0`, then
`r (u + t • v) = r u` for every point `u` and every real `t`: the residual is constant along the
whole line through `u` in the direction `v`. Nothing is differentiated and `g` is arbitrary.

Claim T8: "If r = g ∘ L with L linear and L v = 0 [...]". Note §1: "the map
(alpfe, r0) -> (lambda * alpfe, lambda * r0) leaves the predicted dissolved-iron field
unchanged" (in log-parameters that map is `u ↦ u + t • v` with `t = ln lambda`, see
`expParam_add_smul_gaugeDir`). -/
theorem orbit_invariant {W : Type*} {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) (u : V) (t : ℝ) :
    r (u + t • v) = r u := by
  rw [hr, hr, map_add, map_smul, hv, smul_zero, add_zero]

/- Non-vacuity: the observable `exp(u₀ − u₁)` (the ratio of two raw parameters, in
log-parameters) on `ℝ²`, with `L u = u₀ − u₁` and `v = (1, 1)`. -/
example (u : E2) (t : ℝ) :
    Real.exp ((u + t • !₂[(1 : ℝ), 1]) 0 - (u + t • !₂[(1 : ℝ), 1]) 1) = Real.exp (u 0 - u 1) :=
  orbit_invariant (L := (D2 : E2 →ₗ[ℝ] ℝ)) (g := Real.exp)
    (r := fun w : E2 => Real.exp (w 0 - w 1)) (fun w => by simp) (by simp) u t

/-- **T8, misfit form (exact, finite).** Under the same hypotheses `χ²(u + t • v) = χ²(u)` for
all `u`, `t`: a sweep of the misfit along the gauge direction is exactly flat, its rise is `0`.

Pre-registration: "χ²(u) = ‖r(u)‖²"; "Profile along the null. [...] Flag if the emulator's own χ²
rises by more than 1." (a sweep along an exact gauge direction of the swept residual never
rises). -/
theorem chiSq_orbit_invariant {W : Type*} [NormedAddCommGroup W] {L : V →ₗ[ℝ] Z} {g : Z → W}
    {r : V → W} (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) (u : V) (t : ℝ) :
    chiSq r (u + t • v) = chiSq r u := by
  simp only [chiSq, orbit_invariant hr hv u t]

/-- **T8, P1 form (exact, finite).** If the box residual `r` has the gauge direction `v`, the P1
excess `χ²_box(û_emu) − χ²_box(û_box)` does not change when the emulator's answer is displaced by
any amount along `v`: P1 cannot see a displacement along a gauge direction of the box.

Pre-registration: "P1, misfit contour: [χ²_box(û_emu) − χ²_box(û_box)] ≤ 0.25. [...] It is
evaluated in the box." -/
theorem p1Excess_orbit_invariant {W : Type*} [NormedAddCommGroup W] {L : V →ₗ[ℝ] Z} {g : Z → W}
    {r : V → W} (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) (uEmu uBox : V) (t : ℝ) :
    p1Excess r (uEmu + t • v) uBox = p1Excess r uEmu uBox := by
  simp only [p1Excess, chiSq_orbit_invariant hr hv uEmu t]

/-- Converse of `orbit_invariant`. If every vector killed by `L` is a multiple of `v` and `r` is
invariant under all translations along `v`, then `r` factors through `L`. -/
theorem exists_factor_of_invariant {W : Type*} (L : V →ₗ[ℝ] Z) {v : V}
    (hker : ∀ w, L w = 0 → ∃ t : ℝ, w = t • v) {r : V → W}
    (hinv : ∀ (u : V) (t : ℝ), r (u + t • v) = r u) : ∃ g : Z → W, ∀ u, r u = g (L u) := by
  have hft : Function.FactorsThrough r L := by
    intro x y hxy
    obtain ⟨t, ht⟩ := hker (x - y) (by rw [map_sub, hxy, sub_self])
    have hx : x = y + t • v := by rw [← ht]; abel
    rw [hx, hinv]
  have : Nonempty W := ⟨r 0⟩
  obtain ⟨g, hg⟩ := (Function.factorsThrough_iff r).mp hft
  exact ⟨g, fun u => congrFun hg u⟩

/-- The two ways of stating the hypothesis of T8 agree. When the kernel of `L` is exactly the line
through `v`, "`r` factors through `L`" (the form of claim T8) is equivalent to "`r` is invariant
under translation along `v`" (the form of the note, in log-parameters). -/
theorem factors_iff_invariant {W : Type*} (L : V →ₗ[ℝ] Z) {v : V} (hv : L v = 0)
    (hker : ∀ w, L w = 0 → ∃ t : ℝ, w = t • v) (r : V → W) :
    (∃ g : Z → W, ∀ u, r u = g (L u)) ↔ ∀ (u : V) (t : ℝ), r (u + t • v) = r u :=
  ⟨fun ⟨_, hg⟩ u t => orbit_invariant hg hv u t, exists_factor_of_invariant L hker⟩

end Orbit

/-! ## A2. The Jacobian kills the gauge direction; the Fisher form vanishes on it -/

section Jacobian

variable {V Z W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [AddCommGroup Z] [Module ℝ Z]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- Core lemma. If `r` has Fréchet derivative `J` at `u` and `r` is constant on a small piece of
the line `t ↦ u + t • v` around `t = 0`, then `J v = 0`. -/
theorem apply_eq_zero_of_eventually_const {r : V → W} {u v : V} {J : V →L[ℝ] W}
    (hJ : HasFDerivAt r J u) (hinv : ∀ᶠ t : ℝ in 𝓝 0, r (u + t • v) = r u) : J v = 0 := by
  have h1 : HasDerivAt (fun t : ℝ => r (u + t • v)) (J v) 0 := hJ.hasLineDerivAt v
  have h2 : HasDerivAt (fun t : ℝ => r (u + t • v)) 0 0 :=
    (hasDerivAt_const (0 : ℝ) (r u)).congr_of_eventuallyEq hinv
  exact h1.unique h2

/-- If `J v = 0` then the Fisher form of `J` vanishes on `v`. -/
theorem fisherForm_eq_zero_of_apply_eq_zero {J : V →L[ℝ] W} {v : V} (h : J v = 0) :
    fisherForm J v = 0 := by
  simp [fisherForm, h]

/-- **T8(a) (gauge direction, exact).** Let the residual factor as `r u = g (L u)` for all `u`,
with `L` linear and `L v = 0`. Then at every point `u`, every Fréchet derivative `J` of `r` at `u`
satisfies `J v = 0`, and the Fisher form `xᵀ(JᵀJ)x = ‖J x‖²` vanishes at `x = v`.

`g` is an arbitrary function: it is not assumed differentiable (only `r` is, at the one point
`u`), and `L` is not assumed continuous.

Claim T8: "If r = g ∘ L with L linear and L v = 0, then Dr(u) v = 0 for all u, the Fisher form
vanishes on v". Pre-registration (setting): "J = Dr; the Fisher matrix is F = JᵀJ".

Changed vs target: none in content. "Dr(u)" is read as "any `J` with `HasFDerivAt r J u`", so the
statement is made at every `u` where `r` is differentiable and says nothing where it is not. -/
theorem gauge_jacobian_eq_zero {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) {u : V} {J : V →L[ℝ] W}
    (hJ : HasFDerivAt r J u) : J v = 0 ∧ fisherForm J v = 0 := by
  have h : J v = 0 :=
    apply_eq_zero_of_eventually_const hJ (Eventually.of_forall fun t => orbit_invariant hr hv u t)
  exact ⟨h, fisherForm_eq_zero_of_apply_eq_zero h⟩

/- Non-vacuity of T8(a): the observable `r u = exp(u₀ − u₁)` on `ℝ²` factors through
`L u = u₀ − u₁`, which kills `v = (1, 1)`. Its derivative at `u` is `exp(u₀ − u₁) • (e₀* − e₁*)`,
and the theorem says that this derivative kills `(1, 1)`. -/
example (u : E2) : (Real.exp (u 0 - u 1) • D2 : E2 →L[ℝ] ℝ) !₂[(1 : ℝ), 1] = 0 :=
  (gauge_jacobian_eq_zero (L := (D2 : E2 →ₗ[ℝ] ℝ)) (g := Real.exp)
    (r := fun w : E2 => Real.exp (w 0 - w 1)) (fun w => by simp) (by simp)
    (((EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ).hasFDerivAt.sub
      (EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ).hasFDerivAt).exp)).1

/-- **T8(a), "for all u" form.** If `r` is differentiable everywhere with Jacobian field `J`
(`J u` is the Fréchet derivative at `u`), then `J u v = 0` and `fisherForm (J u) v = 0` for all
`u`.

Claim T8: "then Dr(u) v = 0 for all u, the Fisher form vanishes on v". -/
theorem gauge_jacobian_eq_zero_forall {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) {J : V → V →L[ℝ] W}
    (hJ : ∀ u, HasFDerivAt r (J u) u) : ∀ u, J u v = 0 ∧ fisherForm (J u) v = 0 :=
  fun u => gauge_jacobian_eq_zero hr hv (hJ u)

/-- **T8(a), local form.** The same conclusion when the factorisation `r w = g (L w)` is only
known for `w` in a neighbourhood of the point `u` (for instance inside the parameter box
`|u_j| ≤ τ`, at an interior point). -/
theorem gauge_jacobian_eq_zero_of_eventually {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W} {u : V}
    (hr : ∀ᶠ w in 𝓝 u, r w = g (L w)) {v : V} (hv : L v = 0) {J : V →L[ℝ] W}
    (hJ : HasFDerivAt r J u) : J v = 0 ∧ fisherForm J v = 0 := by
  have hcont : Tendsto (fun t : ℝ => u + t • v) (𝓝 0) (𝓝 u) := by
    have hc : Continuous fun t : ℝ => u + t • v := by fun_prop
    simpa using hc.tendsto 0
  have hu : r u = g (L u) := hr.self_of_nhds
  have hinv : ∀ᶠ t : ℝ in 𝓝 0, r (u + t • v) = r u := by
    filter_upwards [hcont.eventually hr] with t ht
    rw [ht, hu, map_add, map_smul, hv, smul_zero, add_zero]
  have h : J v = 0 := apply_eq_zero_of_eventually_const hJ hinv
  exact ⟨h, fisherForm_eq_zero_of_apply_eq_zero h⟩

/-- **T8(a), `fderiv` form.** If moreover `r` is differentiable everywhere, then for all `u` the
derivative `fderiv ℝ r u` kills `v` and its Fisher form vanishes on `v`. (Differentiability is a
hypothesis, so `fderiv` is the true derivative here and not a default value.) -/
theorem gauge_fderiv_eq_zero {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) (hd : Differentiable ℝ r) (u : V) :
    fderiv ℝ r u v = 0 ∧ fisherForm (fderiv ℝ r u) v = 0 :=
  gauge_jacobian_eq_zero hr hv (hd u).hasFDerivAt

/-- **T8(a), kernel form.** The whole kernel of `L` lies in the kernel of every derivative of
`r`: every direction killed by `L` is a gauge direction. -/
theorem gauge_ker_le {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W} (hr : ∀ u, r u = g (L u))
    {u : V} {J : V →L[ℝ] W} (hJ : HasFDerivAt r J u) :
    LinearMap.ker L ≤ LinearMap.ker (J : V →ₗ[ℝ] W) := fun _ hv =>
  LinearMap.mem_ker.mpr (gauge_jacobian_eq_zero hr (LinearMap.mem_ker.mp hv) hJ).1

/-- If `J v = 0` the Fisher form does not change when any multiple of `v` is added to its
argument: its level sets are cylinders along `v`. -/
theorem fisherForm_add_smul_of_apply_eq_zero {J : V →L[ℝ] W} {v : V} (h : J v = 0) (x : V)
    (t : ℝ) : fisherForm J (x + t • v) = fisherForm J x := by
  simp [fisherForm, h]

end Jacobian

section FisherMatrix

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [InnerProductSpace ℝ W]

/-- If `J v = 0` then `v` is in the kernel of the Fisher matrix `F = JᵀJ` itself, not only of its
quadratic form: `xᵀ F v = ⟨J x, J v⟩ = 0` for every `x`. -/
theorem fisher_bilin_eq_zero_of_apply_eq_zero {J : V →L[ℝ] W} {v : V} (h : J v = 0) (x : V) :
    inner ℝ (J x) (J v) = 0 := by
  rw [h, inner_zero_right]

end FisherMatrix

/-! ## A3. Stacking observables -/

section StackDefs

variable {ι : Type*} {W : ι → Type*}

/-- The stack of a family of residual maps `r i : U → W i`: the single residual map into the
`ℓ²` product whose `i`-th block is `r i`. -/
def stack {U : Type*} (r : ∀ i, U → W i) : U → PiLp 2 W :=
  fun u => WithLp.toLp 2 (fun i => r i u)

@[simp] theorem stack_apply {U : Type*} (r : ∀ i, U → W i) (u : U) (i : ι) :
    stack r u i = r i u := rfl

/-- A stack of observables that all factor through the same `L` factors through `L`. -/
theorem stack_factor {V Z : Type*} [AddCommGroup V] [Module ℝ V] [AddCommGroup Z] [Module ℝ Z]
    {L : V →ₗ[ℝ] Z} {g : ∀ i, Z → W i} {r : ∀ i, V → W i} (hr : ∀ i u, r i u = g i (L u))
    (u : V) : stack r u = WithLp.toLp 2 (fun i => g i (L u)) := by
  simp only [stack, hr]

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [∀ i, NormedAddCommGroup (W i)] [∀ i, NormedSpace ℝ (W i)]

/-- The stack of a family of Jacobians `J i : V →L[ℝ] W i`, as one continuous linear map into
the `ℓ²` product: `(stackCLM J x) i = J i x`. -/
def stackCLM (J : ∀ i, V →L[ℝ] W i) : V →L[ℝ] PiLp 2 W :=
  (PiLp.continuousLinearEquiv 2 ℝ W).symm.toContinuousLinearMap.comp (ContinuousLinearMap.pi J)

@[simp] theorem stackCLM_apply (J : ∀ i, V →L[ℝ] W i) (x : V) (i : ι) :
    stackCLM J x i = J i x := rfl

end StackDefs

section Stack

variable {ι : Type*} [Fintype ι] {W : ι → Type*} [∀ i, NormedAddCommGroup (W i)]

/-- Stacking adds misfits: `χ²` of the stack is the sum of the `χ²` of the blocks. -/
theorem chiSq_stack {U : Type*} (r : ∀ i, U → W i) (u : U) :
    chiSq (stack r) u = ∑ i, chiSq (r i) u := by
  simp only [chiSq]
  rw [PiLp.norm_sq_eq_of_L2]
  rfl

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [∀ i, NormedSpace ℝ (W i)]

/-- The Jacobian of a stack is the stack of the Jacobians. -/
theorem hasFDerivAt_stack {r : ∀ i, V → W i} {J : ∀ i, V →L[ℝ] W i} {u : V}
    (h : ∀ i, HasFDerivAt (r i) (J i) u) : HasFDerivAt (stack r) (stackCLM J) u :=
  (PiLp.hasFDerivAt_toLp (𝕜 := ℝ) 2 (fun i => r i u)).comp u (hasFDerivAt_pi.2 h)

/-- Stacking adds Fisher matrices: the Fisher form of the stacked Jacobian is the sum of the
Fisher forms of the blocks, at every `x`. -/
theorem fisherForm_stackCLM (J : ∀ i, V →L[ℝ] W i) (x : V) :
    fisherForm (stackCLM J) x = ∑ i, fisherForm (J i) x := by
  simp only [fisherForm]
  rw [PiLp.norm_sq_eq_of_L2]
  rfl

variable {Z : Type*} [AddCommGroup Z] [Module ℝ Z]

omit [∀ i, NormedSpace ℝ (W i)] in
/-- **T8(b), orbit form.** For a finite stack of observables that all factor through the same
`L` with `L v = 0`, the stacked residual and the total misfit `∑ i, χ²ᵢ` are constant along
`u + t • v`. -/
theorem stack_orbit_invariant {L : V →ₗ[ℝ] Z} {g : ∀ i, Z → W i} {r : ∀ i, V → W i}
    (hr : ∀ i u, r i u = g i (L u)) {v : V} (hv : L v = 0) (u : V) (t : ℝ) :
    stack r (u + t • v) = stack r u ∧ ∑ i, chiSq (r i) (u + t • v) = ∑ i, chiSq (r i) u := by
  have h := orbit_invariant (g := fun z => WithLp.toLp 2 fun i => g i z) (stack_factor hr) hv
    u t
  refine ⟨h, ?_⟩
  rw [← chiSq_stack, ← chiSq_stack]
  simp only [chiSq, h]

/-- **T8(b) (stacking, exact).** Let `r i` (`i` in a finite index set) be observables that all
factor through the same linear `L`, `r i u = g i (L u)`, with `L v = 0`. Then every Fréchet
derivative `J` of the stacked residual, at every point `u`, satisfies `J v = 0` and its Fisher
form vanishes on `v`. The number of observables, their target spaces and the functions `g i` are
arbitrary.

Claim T8: "a gauge direction cannot be resolved by stacking observables [...] this stays true for
any finite stack of observables factoring through the same L". Note §1: "It does not remove a
dimension from the orbit." -/
theorem stack_gauge_jacobian_eq_zero {L : V →ₗ[ℝ] Z} {g : ∀ i, Z → W i} {r : ∀ i, V → W i}
    (hr : ∀ i u, r i u = g i (L u)) {v : V} (hv : L v = 0) {u : V} {J : V →L[ℝ] PiLp 2 W}
    (hJ : HasFDerivAt (stack r) J u) : J v = 0 ∧ fisherForm J v = 0 :=
  gauge_jacobian_eq_zero (g := fun z => WithLp.toLp 2 fun i => g i z) (stack_factor hr) hv hJ

/-- **T8(b), sum form (stacking adds Fisher matrices, and the sum still vanishes on `v`).** With
the hypotheses of `stack_gauge_jacobian_eq_zero` and a derivative `J i` of each observable at
`u`: each `J i v = 0`, the summed Fisher form `∑ i, ‖J i v‖²` is `0`, and so is the Fisher form
of the stacked Jacobian `stackCLM J` (which is the derivative of the stacked residual by
`hasFDerivAt_stack`, and whose Fisher form is that sum by `fisherForm_stackCLM`).

Claim T8: "this stays true for any finite stack of observables factoring through the same L". -/
theorem sum_fisherForm_gauge_eq_zero {L : V →ₗ[ℝ] Z} {g : ∀ i, Z → W i} {r : ∀ i, V → W i}
    (hr : ∀ i u, r i u = g i (L u)) {v : V} (hv : L v = 0) {u : V} {J : ∀ i, V →L[ℝ] W i}
    (hJ : ∀ i, HasFDerivAt (r i) (J i) u) :
    (∀ i, J i v = 0) ∧ ∑ i, fisherForm (J i) v = 0 ∧ fisherForm (stackCLM J) v = 0 := by
  have h1 : ∀ i, J i v = 0 := fun i => (gauge_jacobian_eq_zero (hr i) hv (hJ i)).1
  have h2 : ∑ i, fisherForm (J i) v = 0 :=
    Finset.sum_eq_zero fun i _ => fisherForm_eq_zero_of_apply_eq_zero (h1 i)
  exact ⟨h1, h2, by rw [fisherForm_stackCLM, h2]⟩

end Stack

/- Non-vacuity of T8(b): `m` measurements of the log-ratio `u₀ − u₁` with arbitrary weights `c i`
(`r i u = c i · (u₀ − u₁)`, any `m`, any weights). Their summed Fisher form on `(1, 1)` is `0`. -/
example (m : ℕ) (c : Fin m → ℝ) : ∑ i, fisherForm (c i • D2) !₂[(1 : ℝ), 1] = 0 :=
  (sum_fisherForm_gauge_eq_zero (L := (D2 : E2 →ₗ[ℝ] ℝ)) (g := fun i z => c i * z)
    (r := fun i (w : E2) => c i * (w 0 - w 1)) (fun _ _ => rfl) (by simp) (u := 0)
    (fun i => (D2).hasFDerivAt.const_smul (c i))).2.1

/-! ## A4. The profile misfit along a gauge direction is flat -/

section Profile

/-- The profile misfit of a scalar parameter `φ` at the value `c`: the infimum of `χ²(u)` over all
parameter vectors `u` with `φ u = c` (every other degree of freedom is minimised out, without
bounds). The set of values is bounded below by `0`; whenever some `u` has `φ u = c` this is a
true greatest lower bound (`profile_le`, `le_profile`). -/
def profile {V W : Type*} [NormedAddCommGroup W] (r : V → W) (φ : V → ℝ) (c : ℝ) : ℝ :=
  sInf (chiSq r '' {u | φ u = c})

theorem profile_le {V W : Type*} [NormedAddCommGroup W] (r : V → W) (φ : V → ℝ) (u : V) :
    profile r φ (φ u) ≤ chiSq r u := by
  refine csInf_le ⟨0, ?_⟩ ⟨u, rfl, rfl⟩
  rintro _ ⟨w, -, rfl⟩
  exact sq_nonneg _

theorem le_profile {V W : Type*} [NormedAddCommGroup W] {r : V → W} {φ : V → ℝ} {c m : ℝ}
    (hne : ∃ u, φ u = c) (hm : ∀ u, φ u = c → m ≤ chiSq r u) : m ≤ profile r φ c := by
  obtain ⟨u0, hu0⟩ := hne
  refine le_csInf ⟨chiSq r u0, u0, hu0, rfl⟩ ?_
  rintro _ ⟨u, hu, rfl⟩
  exact hm u hu

theorem profile_nonneg {V W : Type*} [NormedAddCommGroup W] (r : V → W) (φ : V → ℝ) (c : ℝ) :
    0 ≤ profile r φ c := by
  refine Real.sInf_nonneg ?_
  rintro _ ⟨w, -, rfl⟩
  exact sq_nonneg _

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- A linear functional that does not vanish on `v` takes every real value (so the sets over
which `profile` takes its infimum are nonempty in `profile_flat`). -/
theorem exists_apply_eq_of_apply_ne_zero (φ : V →ₗ[ℝ] ℝ) {v : V} (hφ : φ v ≠ 0) (c : ℝ) :
    ∃ u : V, φ u = c :=
  ⟨(c / φ v) • v, by rw [map_smul, smul_eq_mul, div_mul_cancel₀ _ hφ]⟩

/-- Pointwise core of profile flatness. If `r` is invariant along `v` and the linear functional
`φ` moves along `v` (`φ v ≠ 0`), then from any point `u` one can reach any prescribed value `c'`
of `φ` without changing the residual at all. -/
theorem exists_same_residual_at_value {W : Type*} {r : V → W} {v : V}
    (hinv : ∀ (u : V) (t : ℝ), r (u + t • v) = r u) (φ : V →ₗ[ℝ] ℝ) (hφ : φ v ≠ 0) (u : V)
    (c' : ℝ) : ∃ u' : V, φ u' = c' ∧ r u' = r u := by
  refine ⟨u + ((c' - φ u) / φ v) • v, ?_, hinv u _⟩
  rw [map_add, map_smul, smul_eq_mul, div_mul_cancel₀ _ hφ]
  ring

/-- The set of misfit values attainable at `φ = c` is the same for every `c`. -/
theorem chiSq_values_eq {W : Type*} [NormedAddCommGroup W] {r : V → W} {v : V}
    (hinv : ∀ (u : V) (t : ℝ), r (u + t • v) = r u) (φ : V →ₗ[ℝ] ℝ) (hφ : φ v ≠ 0) (c c' : ℝ) :
    chiSq r '' {u | φ u = c} = chiSq r '' {u | φ u = c'} := by
  have key : ∀ a b : ℝ, chiSq r '' {u | φ u = a} ⊆ chiSq r '' {u | φ u = b} := by
    rintro a b _ ⟨u, -, rfl⟩
    obtain ⟨u', hu', hru'⟩ := exists_same_residual_at_value hinv φ hφ u b
    exact ⟨u', hu', by simp only [chiSq, hru']⟩
  exact Set.Subset.antisymm (key c c') (key c' c)

/-- **T8, profile form (exact).** If the residual is invariant along `v` and the scalar parameter
`φ` (a linear functional of the log-parameters, for instance one coordinate) moves along `v`,
then the profile misfit of `φ` takes the same value at every `c`: it is exactly flat. The
infimum runs over all `u` with `φ u = c`, without bounds on the other coordinates.

Note §3: "Any profile likelihood of `scav_rat` computed against this closure is flat by theorem
rather than by measurement." -/
theorem profile_flat {W : Type*} [NormedAddCommGroup W] {r : V → W} {v : V}
    (hinv : ∀ (u : V) (t : ℝ), r (u + t • v) = r u) (φ : V →ₗ[ℝ] ℝ) (hφ : φ v ≠ 0) (c c' : ℝ) :
    profile r φ c = profile r φ c' := by
  unfold profile
  rw [chiSq_values_eq hinv φ hφ c c']

end Profile

/- Non-vacuity of `profile_flat`: the residual `u₀ − u₁` on `ℝ²` and the parameter `φ u = u₀`. -/
example (c c' : ℝ) :
    profile (fun w : E2 => w 0 - w 1) (fun w : E2 => w 0) c =
      profile (fun w : E2 => w 0 - w 1) (fun w : E2 => w 0) c' :=
  profile_flat (v := !₂[(1 : ℝ), 1])
    (fun u t => orbit_invariant (L := (D2 : E2 →ₗ[ℝ] ℝ)) (g := id)
      (r := fun w : E2 => w 0 - w 1) (fun _ => rfl) (by simp) u t)
    (EuclideanSpace.projₗ 0) (by simp) c c'

/-! ## A5. Consequences for the gates (INVENTED / LOST on a gauge direction) -/

section Gate

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- On a gauge direction the regularised Fisher form `F + I/τ²` is exactly the prior term: the
data add nothing to one range-width's worth. -/
theorem regForm_gauge {J : V →L[ℝ] W} {v : V} (h : J v = 0) (τ : ℝ) :
    regForm τ (fisherForm J) v = ‖v‖ ^ 2 / τ ^ 2 := by
  simp [regForm, fisherForm, h]

/-- "σ infinite", stated without dividing by zero. For `v ≠ 0`, the Fisher form vanishes on `v`
if and only if it is below `‖v‖²/σ²` for every finite `σ > 0`, that is, if and only if the
conditional standard deviation along `v` (which is `1/sqrt(eᵀFe)` for the unit vector `e = v/‖v‖`
when `eᵀFe > 0`) exceeds every finite `σ`.

Pre-registration: "Conditional σ along a unit direction e is 1/sqrt(eᵀFe)"; "On an exact null
(σ_box infinite)". -/
theorem fisherForm_eq_zero_iff_sigma_unbounded {J : V →L[ℝ] W} {v : V} (hv : v ≠ 0) :
    fisherForm J v = 0 ↔ ∀ σ : ℝ, 0 < σ → fisherForm J v < ‖v‖ ^ 2 / σ ^ 2 := by
  have hn : 0 < ‖v‖ := norm_pos_iff.mpr hv
  constructor
  · intro h σ hσ
    rw [h]
    positivity
  · intro h
    by_contra hne
    have hJ : 0 < ‖J v‖ := by
      rcases (norm_nonneg (J v)).lt_or_eq with hlt | heq
      · exact hlt
      · exact absurd (by simp [fisherForm, ← heq]) hne
    have hlt := h (‖v‖ / ‖J v‖) (by positivity)
    have heq : ‖v‖ ^ 2 / (‖v‖ / ‖J v‖) ^ 2 = fisherForm J v := by
      simp only [fisherForm]
      field_simp
    rw [heq] at hlt
    exact lt_irrefl _ hlt

/-- On a gauge direction `v` of the box (`J v = 0`) the INVENTED inequality at `x = v` does not
involve the structural factor `c` at all: it holds exactly when the emulator's form on `v`
exceeds one range-width's worth, `‖v‖²/τ²`. -/
theorem gauge_invented_witness_iff {J : V →L[ℝ] W} {v : V} (h : J v = 0) (c τ : ℝ)
    (qe : V → ℝ) :
    qe v > fisherForm J v / c + ‖v‖ ^ 2 / τ ^ 2 ↔ ‖v‖ ^ 2 / τ ^ 2 < qe v := by
  rw [fisherForm_eq_zero_of_apply_eq_zero h, zero_div, zero_add]

/-- If the box Jacobian kills `v` and the emulator's form on `v` exceeds `‖v‖²/τ²`, the pair is
INVENTED (witness `x = v`). -/
theorem invented_of_gauge {J : V →L[ℝ] W} {v : V} (h : J v = 0) {c τ : ℝ} {qe : V → ℝ}
    (hqe : ‖v‖ ^ 2 / τ ^ 2 < qe v) : Invented c τ qe (fisherForm J) :=
  ⟨v, (gauge_invented_witness_iff h c τ qe).mpr hqe⟩

/-- The exact-null rule in σ-language, on a gauge direction. Let `v` be a unit gauge direction of
the box (`J v = 0`) and let the emulator's conditional standard deviation along `v` be `σe > 0`
(that is, `qe v = 1/σe²`). Then, for `τ > 0`, the INVENTED inequality holds at `v` if and only if
`σe < τ`.

Pre-registration: "On an exact null (σ_box infinite) it is σ_emu ≥ σ_f."; "Exact nulls, checked
individually: INVENTED if σ_emu(e_R) < σ_f." -/
theorem gauge_invented_witness_iff_sigma {J : V →L[ℝ] W} {v : V} (h : J v = 0) (hv : ‖v‖ = 1)
    (c : ℝ) {τ σe : ℝ} (hτ : 0 < τ) (hσe : 0 < σe) {qe : V → ℝ} (hqe : qe v = 1 / σe ^ 2) :
    qe v > fisherForm J v / c + ‖v‖ ^ 2 / τ ^ 2 ↔ σe < τ := by
  rw [gauge_invented_witness_iff h, hv, hqe, one_pow]
  rw [one_div_lt_one_div (by positivity) (by positivity)]
  exact pow_lt_pow_iff_left₀ hσe.le hτ.le (by norm_num)

end Gate

section GateFactor

variable {V Z W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [AddCommGroup Z] [Module ℝ Z]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T8 ⇒ exact null.** Under the hypotheses of T8(a) and `v ≠ 0`, the box's Fisher form on `v`
is below `‖v‖²/σ²` for every finite `σ > 0`: the conditional σ of the box along `v` exceeds every
finite bound. This is the "exact null (σ_box infinite)" situation of the pre-registration. -/
theorem box_gauge_sigma_unbounded {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) (hv0 : v ≠ 0) {u : V} {J : V →L[ℝ] W}
    (hJ : HasFDerivAt r J u) {σ : ℝ} (hσ : 0 < σ) : fisherForm J v < ‖v‖ ^ 2 / σ ^ 2 :=
  (fisherForm_eq_zero_iff_sigma_unbounded hv0).mp (gauge_jacobian_eq_zero hr hv hJ).2 σ hσ

/-- **T8 ⇒ INVENTED (a gauge direction of the box is an exact null).** Let the box residual
factor as `r u = g (L u)` with `L` linear and `L v = 0`, and let `J` be its derivative at `u`. If
the emulator's quadratic form `qe` (for instance `fisherForm` of the emulator's Jacobian at the
same point) exceeds one range-width's worth on `v`, `qe v > ‖v‖²/τ²`, then the pair is INVENTED,
whatever the structural factor `c`. For a unit `v` the hypothesis reads `qe v > 1/τ²`.

The proof uses no sign condition on `c` or `τ`; the pre-registered values are positive
(`invented_of_box_gauge_pre`).

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²."; "On an exact null (σ_box infinite) it
is σ_emu ≥ σ_f. An emulator may not put R_PICPOC's ±40% band inside 1σ from iron data." -/
theorem invented_of_box_gauge {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) {u : V} {J : V →L[ℝ] W}
    (hJ : HasFDerivAt r J u) {c τ : ℝ} {qe : V → ℝ} (hqe : ‖v‖ ^ 2 / τ ^ 2 < qe v) :
    Invented c τ qe (fisherForm J) :=
  invented_of_gauge (gauge_jacobian_eq_zero hr hv hJ).1 hqe

/-- Pre-registered instance of `invented_of_box_gauge`: `c = 0.64`, `τ = σ_f = ln 1.5`. -/
theorem invented_of_box_gauge_pre {L : V →ₗ[ℝ] Z} {g : Z → W} {r : V → W}
    (hr : ∀ u, r u = g (L u)) {v : V} (hv : L v = 0) {u : V} {J : V →L[ℝ] W}
    (hJ : HasFDerivAt r J u) {qe : V → ℝ} (hqe : ‖v‖ ^ 2 / τPre ^ 2 < qe v) :
    Invented cPre τPre qe (fisherForm J) :=
  invented_of_box_gauge hr hv hJ hqe

/-- The mirror image. If the EMULATOR residual has the exact gauge direction `v` (its derivative
`Je` kills `v`) while the box's form on `v` exceeds `‖v‖²/τ²`, the pair is LOST. An emulator
that hard-codes a symmetry which the box only has approximately is flagged as soon as the box
holds more than one range-width's worth of information along it.

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem lost_of_emu_gauge {L : V →ₗ[ℝ] Z} {g : Z → W} {re : V → W}
    (hr : ∀ u, re u = g (L u)) {v : V} (hv : L v = 0) {u : V} {Je : V →L[ℝ] W}
    (hJ : HasFDerivAt re Je u) {c τ : ℝ} {qb : V → ℝ} (hqb : ‖v‖ ^ 2 / τ ^ 2 < qb v) :
    Lost c τ (fisherForm Je) qb :=
  invented_of_box_gauge hr hv hJ hqb

end GateFactor

/-- A crude lower bound on the pre-registered range width, `1/3 ≤ ln 1.5` (from
`1 − 1/x ≤ ln x`); enough for the numerical examples of this file. -/
theorem one_third_le_τPre : 1 / 3 ≤ τPre := by
  have h := Real.one_sub_inv_le_log_of_pos (show (0 : ℝ) < 3 / 2 by norm_num)
  have h2 : (1 : ℝ) - (3 / 2 : ℝ)⁻¹ = 1 / 3 := by norm_num
  unfold τPre
  linarith

/- Non-vacuity of `invented_of_box_gauge` at the pre-registered constants: a box that sees only
the log-ratio `u₀ − u₁` (Jacobian `e₀* − e₁*`, gauge direction `(1, 1)`, `‖(1, 1)‖² = 2`) and an
emulator whose Jacobian is `5 • e₀*` (Fisher form `25` on `(1, 1)`, and `25 > 2/τ²` because
`τ ≥ 1/3`). The pair is INVENTED. -/
example : Invented cPre τPre (fisherForm ((5 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ)))
    (fisherForm D2) := by
  refine invented_of_box_gauge_pre (L := (D2 : E2 →ₗ[ℝ] ℝ)) (g := id)
    (r := fun w : E2 => w 0 - w 1) (fun _ => rfl) (v := !₂[(1 : ℝ), 1]) (by simp) (u := 0)
    (D2).hasFDerivAt ?_
  have h3 := one_third_le_τPre
  have hn : ‖(!₂[(1 : ℝ), 1] : E2)‖ ^ 2 = 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp [Fin.sum_univ_two]
    norm_num
  have hq : fisherForm ((5 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ)) !₂[(1 : ℝ), 1] = 25 := by
    simp [fisherForm]
    norm_num
  rw [hn, hq, div_lt_iff₀ (by positivity)]
  nlinarith

/-! ## A6. Instance: `L (u_a, u_s, rest) = (u_a − u_s, rest)`, `v = (1, 1, 0, …)`

`ι` is the index set of the parameters, `a` and `s` two distinct indices (`a`: the iron source
scalar `alpfe`; `s`: the sink level, `scav_rat`, written `r0` in §1 of the note). Vectors
`u : EuclideanSpace ℝ ι` are log-parameters relative to a reference. -/

section Ratio

/-- The index set of the remaining coordinates ("rest"): everything except `a` and `s`. -/
abbrev Rest {ι : Type*} (a s : ι) : Type _ := {j : ι // j ≠ a ∧ j ≠ s}

/-- The linear map of the instance, `L (u_a, u_s, rest) = (u_a − u_s, rest)`: the two
log-parameters `u_a`, `u_s` are seen only through their difference (the log of the ratio), all
other coordinates are passed through unchanged. -/
def ratioMap {ι : Type*} (a s : ι) : EuclideanSpace ℝ ι →ₗ[ℝ] ℝ × (Rest a s → ℝ) where
  toFun u := (u a - u s, fun j => u j.1)
  map_add' u w := by
    refine Prod.ext ?_ (funext fun j => ?_)
    · simp only [PiLp.add_apply, Prod.fst_add]; ring
    · simp only [PiLp.add_apply, Prod.snd_add, Pi.add_apply]
  map_smul' k u := by
    refine Prod.ext ?_ (funext fun j => ?_)
    · simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply, Prod.smul_fst]; ring
    · simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply, Prod.smul_snd, Pi.smul_apply]

@[simp] theorem ratioMap_fst {ι : Type*} (a s : ι) (u : EuclideanSpace ℝ ι) :
    (ratioMap a s u).1 = u a - u s := rfl

@[simp] theorem ratioMap_snd {ι : Type*} (a s : ι) (u : EuclideanSpace ℝ ι) (j : Rest a s) :
    (ratioMap a s u).2 j = u j.1 := rfl

/-- The gauge direction of the instance, `v = (1, 1, 0, …)`: `1` in the coordinates `a` and `s`,
`0` in every other coordinate. -/
def gaugeDir {ι : Type*} [DecidableEq ι] (a s : ι) : EuclideanSpace ℝ ι :=
  EuclideanSpace.single a 1 + EuclideanSpace.single s 1

theorem gaugeDir_apply {ι : Type*} [DecidableEq ι] (a s j : ι) :
    gaugeDir a s j = (if j = a then 1 else 0) + (if j = s then 1 else 0) := by
  simp [gaugeDir]

theorem gaugeDir_apply_left {ι : Type*} [DecidableEq ι] {a s : ι} (has : a ≠ s) :
    gaugeDir a s a = 1 := by
  simp [gaugeDir_apply, has]

theorem gaugeDir_apply_right {ι : Type*} [DecidableEq ι] {a s : ι} (has : a ≠ s) :
    gaugeDir a s s = 1 := by
  simp [gaugeDir_apply, has.symm]

theorem gaugeDir_apply_rest {ι : Type*} [DecidableEq ι] {a s j : ι} (hja : j ≠ a)
    (hjs : j ≠ s) : gaugeDir a s j = 0 := by
  simp [gaugeDir_apply, hja, hjs]

/-- `L v = 0` for the instance: `(1 − 1, 0, …) = 0`. -/
theorem ratioMap_gaugeDir {ι : Type*} [DecidableEq ι] {a s : ι} (has : a ≠ s) :
    ratioMap a s (gaugeDir a s) = 0 := by
  refine Prod.ext ?_ (funext fun j => ?_)
  · simp [gaugeDir_apply_left has, gaugeDir_apply_right has]
  · simp [gaugeDir_apply_rest j.2.1 j.2.2]

/-- The kernel of `ratioMap` is exactly the line through `gaugeDir`: the symmetry is
one-parameter. (Note §5: "a one-parameter multiplicative gauge symmetry".) -/
theorem ratioMap_ker {ι : Type*} [DecidableEq ι] {a s : ι} (has : a ≠ s)
    (w : EuclideanSpace ℝ ι) (hw : ratioMap a s w = 0) : ∃ t : ℝ, w = t • gaugeDir a s := by
  refine ⟨w s, ?_⟩
  have h1 : w a - w s = 0 := congrArg Prod.fst hw
  have h2 : ∀ j : Rest a s, w j.1 = 0 := fun j => congrFun (congrArg Prod.snd hw) j
  ext j
  by_cases hja : j = a
  · subst hja
    simp only [PiLp.smul_apply, smul_eq_mul, gaugeDir_apply_left has]
    linarith
  · by_cases hjs : j = s
    · subst hjs
      simp only [PiLp.smul_apply, smul_eq_mul, gaugeDir_apply_right has, mul_one]
    · simp only [PiLp.smul_apply, smul_eq_mul, gaugeDir_apply_rest hja hjs, mul_zero]
      exact h2 ⟨j, hja, hjs⟩

/-- `‖(1, 1, 0, …)‖² = 2` in the Euclidean norm (the unit gauge direction is `v/√2`). -/
theorem norm_sq_gaugeDir {ι : Type*} [Fintype ι] [DecidableEq ι] {a s : ι} (has : a ≠ s) :
    ‖gaugeDir a s‖ ^ 2 = 2 := by
  rw [EuclideanSpace.norm_sq_eq]
  have key : ∀ j : ι,
      ‖gaugeDir a s j‖ ^ 2 = (if j = a then 1 else 0) + (if j = s then 1 else 0) := by
    intro j
    by_cases hja : j = a
    · subst hja
      simp [gaugeDir_apply_left has, has]
    · by_cases hjs : j = s
      · subst hjs
        simp [gaugeDir_apply_right has, hja]
      · simp [gaugeDir_apply_rest hja hjs, hja, hjs]
  simp only [key, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  norm_num

/-- For the instance, "factors through `ratioMap`" and "invariant along `(1, 1, 0, …)`" are the
same hypothesis. -/
theorem ratio_factors_iff_invariant {ι W : Type*} [DecidableEq ι] {a s : ι} (has : a ≠ s)
    (r : EuclideanSpace ℝ ι → W) :
    (∃ g : ℝ × (Rest a s → ℝ) → W, ∀ u, r u = g (ratioMap a s u)) ↔
      ∀ (u : EuclideanSpace ℝ ι) (t : ℝ), r (u + t • gaugeDir a s) = r u :=
  factors_iff_invariant (ratioMap a s) (ratioMap_gaugeDir has) (ratioMap_ker has) r

/-- **T8(c) (the instance, log-parameter form).** Let `a ≠ s` be two parameter indices and let
the residual see the log-parameters `u_a`, `u_s` only through `u_a − u_s`:
`r u = g (u_a − u_s, rest)` for an arbitrary function `g`. Then with `v = (1, 1, 0, …)`:
`r (u + t • v) = r u` for all `u`, `t`, and every Fréchet derivative `J` of `r` at any point has
`J v = 0` and Fisher form `0` on `v`.

Claim T8: "Instance: L(u_a, u_s, rest) = (u_a − u_s, rest), v = (1, 1, 0, …): scaling alpfe and
scav_rat together is unobservable when every observable sees them only through their ratio."

Changed vs target: none in content. The parameters are indexed by an arbitrary finite set `ι`
with two distinct indices `a`, `s` (instead of "the first two coordinates"), and the target of
`L` is the plain product `ℝ × (rest → ℝ)`, on which no norm is used. -/
theorem ratio_gauge {ι W : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup W]
    [NormedSpace ℝ W] {a s : ι} (has : a ≠ s) {g : ℝ × (Rest a s → ℝ) → W}
    {r : EuclideanSpace ℝ ι → W} (hr : ∀ u, r u = g (ratioMap a s u)) :
    (∀ (u : EuclideanSpace ℝ ι) (t : ℝ), r (u + t • gaugeDir a s) = r u) ∧
      ∀ (u : EuclideanSpace ℝ ι) (J : EuclideanSpace ℝ ι →L[ℝ] W), HasFDerivAt r J u →
        J (gaugeDir a s) = 0 ∧ fisherForm J (gaugeDir a s) = 0 :=
  ⟨fun u t => orbit_invariant hr (ratioMap_gaugeDir has) u t,
    fun _ _ hJ => gauge_jacobian_eq_zero hr (ratioMap_gaugeDir has) hJ⟩

/-- Under the hypothesis of `ratio_gauge` the profile misfits of BOTH log-parameters `u_a` and
`u_s` are exactly flat (`j` is `a` or `s`; all other coordinates free and unbounded). -/
theorem ratio_profile_flat {ι W : Type*} [DecidableEq ι] [NormedAddCommGroup W] {a s : ι}
    (has : a ≠ s) {g : ℝ × (Rest a s → ℝ) → W} {r : EuclideanSpace ℝ ι → W}
    (hr : ∀ u, r u = g (ratioMap a s u)) {j : ι} (hj : j = a ∨ j = s) (c c' : ℝ) :
    profile r (fun u : EuclideanSpace ℝ ι => u j) c =
      profile r (fun u : EuclideanSpace ℝ ι => u j) c' := by
  have hφ : (EuclideanSpace.projₗ j : EuclideanSpace ℝ ι →ₗ[ℝ] ℝ) (gaugeDir a s) ≠ 0 := by
    have h1 : (EuclideanSpace.projₗ j : EuclideanSpace ℝ ι →ₗ[ℝ] ℝ) (gaugeDir a s) = 1 := by
      rcases hj with rfl | rfl
      · exact gaugeDir_apply_left has
      · exact gaugeDir_apply_right has
    rw [h1]
    exact one_ne_zero
  exact profile_flat (fun u t => orbit_invariant hr (ratioMap_gaugeDir has) u t)
    (EuclideanSpace.projₗ j) hφ c c'

/-! ### The multiplicative form of the note (raw, positive parameters) -/

/-- The raw parameter vector of a log-parameter vector `u` relative to the reference `θ0`:
`θ_j = θ0_j · exp(u_j)`, i.e. `u_j = ln(θ_j / θ0_j)`. -/
def expParam {ι : Type*} (θ0 : ι → ℝ) (u : EuclideanSpace ℝ ι) : ι → ℝ :=
  fun j => θ0 j * Real.exp (u j)

theorem expParam_pos {ι : Type*} {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) (u : EuclideanSpace ℝ ι)
    (j : ι) : 0 < expParam θ0 u j :=
  mul_pos (hθ0 j) (Real.exp_pos _)

/-- The map of the note, `(alpfe, r0) -> (lambda * alpfe, lambda * r0)`: multiply the two raw
parameters `a` and `s` by `lam` and leave every other parameter unchanged. -/
def coScale {ι : Type*} [DecidableEq ι] (a s : ι) (lam : ℝ) (θ : ι → ℝ) : ι → ℝ :=
  fun j => if j = a ∨ j = s then lam * θ j else θ j

/-- In log-parameters the co-scaling by `lambda = exp t` is the translation by
`t • (1, 1, 0, …)`. -/
theorem expParam_add_smul_gaugeDir {ι : Type*} [DecidableEq ι] {a s : ι} (has : a ≠ s)
    (θ0 : ι → ℝ) (u : EuclideanSpace ℝ ι) (t : ℝ) :
    expParam θ0 (u + t • gaugeDir a s) = coScale a s (Real.exp t) (expParam θ0 u) := by
  funext j
  by_cases hja : j = a
  · subst hja
    simp only [expParam, coScale, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul,
      gaugeDir_apply_left has, mul_one, true_or, ite_true, Real.exp_add]
    ring
  · by_cases hjs : j = s
    · subst hjs
      simp only [expParam, coScale, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul,
        gaugeDir_apply_right has, mul_one, or_true, ite_true, Real.exp_add]
      ring
    · simp only [expParam, coScale, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul,
        gaugeDir_apply_rest hja hjs, mul_zero, add_zero, hja, hjs, or_self, ite_false]

/-- **T8(c), raw form (scaling together is unobservable).** If a quantity `f` of the raw
parameters sees `θ_a` and `θ_s` only through their ratio, `f θ = h (θ_a / θ_s, rest)` for all
positive `θ`, then multiplying `θ_a` and `θ_s` by the same `lam > 0` does not change `f`.

Claim T8: "scaling alpfe and scav_rat together is unobservable when every observable sees them
only through their ratio." Note §1: "the map (alpfe, r0) -> (lambda * alpfe, lambda * r0) leaves
the predicted dissolved-iron field unchanged." -/
theorem coScale_invariant_of_ratio_only {ι W : Type*} [DecidableEq ι] {a s : ι}
    {f : (ι → ℝ) → W} {h : ℝ → (Rest a s → ℝ) → W}
    (hf : ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f θ = h (θ a / θ s) (fun j => θ j.1))
    {lam : ℝ} (hlam : 0 < lam) {θ : ι → ℝ} (hθ : ∀ j, 0 < θ j) :
    f (coScale a s lam θ) = f θ := by
  have hpos : ∀ j, 0 < coScale a s lam θ j := by
    intro j
    unfold coScale
    split_ifs
    · exact mul_pos hlam (hθ j)
    · exact hθ j
  rw [hf _ hpos, hf _ hθ]
  have h1 : coScale a s lam θ a / coScale a s lam θ s = θ a / θ s := by
    simp only [coScale, true_or, or_true, ite_true]
    have := (hθ s).ne'
    field_simp
  have h2 : (fun j : Rest a s => coScale a s lam θ j.1) = fun j : Rest a s => θ j.1 := by
    funext j
    simp [coScale, j.2.1, j.2.2]
  rw [h1, h2]

/-- **Note §1, log-parameter form.** If `f` is invariant under the co-scaling of the raw
parameters `a`, `s` by every `lam > 0` (on positive parameter vectors), then the log-parametrised
map `u ↦ f (θ0 · exp u)` is invariant under translation along `(1, 1, 0, …)`.

Note §1: "the map (alpfe, r0) -> (lambda * alpfe, lambda * r0) leaves the predicted
dissolved-iron field unchanged." -/
theorem logParam_invariant_of_coScale_invariant {ι W : Type*} [DecidableEq ι] {a s : ι}
    (has : a ≠ s) {f : (ι → ℝ) → W}
    (hf : ∀ lam : ℝ, 0 < lam → ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f (coScale a s lam θ) = f θ)
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) (u : EuclideanSpace ℝ ι) (t : ℝ) :
    f (expParam θ0 (u + t • gaugeDir a s)) = f (expParam θ0 u) := by
  rw [expParam_add_smul_gaugeDir has]
  exact hf _ (Real.exp_pos t) _ (expParam_pos hθ0 u)

/-- If `f` sees `θ_a`, `θ_s` only through their ratio, the log-parametrised map factors through
`ratioMap`: `f (θ0 · exp u) = g (L u)` with the explicit
`g (d, ρ) = h ((θ0_a / θ0_s) · exp d, (θ0_j · exp ρ_j)_j)`. This is the bridge from the raw
statement ("only through their ratio") to the hypothesis `r = g ∘ L` of claim T8. -/
theorem ratio_only_factors {ι W : Type*} {a s : ι} {f : (ι → ℝ) → W}
    {h : ℝ → (Rest a s → ℝ) → W}
    (hf : ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f θ = h (θ a / θ s) (fun j => θ j.1))
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) (u : EuclideanSpace ℝ ι) :
    f (expParam θ0 u) =
      h (θ0 a / θ0 s * Real.exp (ratioMap a s u).1)
        (fun j => θ0 j.1 * Real.exp ((ratioMap a s u).2 j)) := by
  rw [hf _ (expParam_pos hθ0 u)]
  have h1 : expParam θ0 u a / expParam θ0 u s = θ0 a / θ0 s * Real.exp (ratioMap a s u).1 := by
    simp only [expParam, ratioMap_fst, Real.exp_sub]
    have := (hθ0 s).ne'
    have := (Real.exp_pos (u s)).ne'
    field_simp
  rw [h1]
  rfl

/-- **Note §1 ⇒ gauge (multiplicative form).** Let `f` be the whitened residual as a function of
the raw parameters and assume the symmetry of the note: `f` is unchanged when the raw parameters
`a` and `s` are multiplied by the same `lam > 0`. Then the residual in log-parameters,
`u ↦ f (θ0 · exp u)`, has the gauge direction `v = (1, 1, 0, …)`: every Fréchet derivative `J`
of it, at every point, has `J v = 0` and Fisher form `0` on `v`. The number of other parameters
and the way `f` depends on them are arbitrary (note §1: "for **any** function `g` and any weights
inside it").

Note §1: "the map (alpfe, r0) -> (lambda * alpfe, lambda * r0) leaves the predicted
dissolved-iron field unchanged. [...] It does not remove a dimension from the orbit." -/
theorem coScale_gauge {ι W : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup W]
    [NormedSpace ℝ W] {a s : ι} (has : a ≠ s) {f : (ι → ℝ) → W}
    (hf : ∀ lam : ℝ, 0 < lam → ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f (coScale a s lam θ) = f θ)
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) {u : EuclideanSpace ℝ ι}
    {J : EuclideanSpace ℝ ι →L[ℝ] W} (hJ : HasFDerivAt (fun w => f (expParam θ0 w)) J u) :
    J (gaugeDir a s) = 0 ∧ fisherForm J (gaugeDir a s) = 0 := by
  have h : J (gaugeDir a s) = 0 :=
    apply_eq_zero_of_eventually_const hJ
      (Eventually.of_forall fun t => logParam_invariant_of_coScale_invariant has hf hθ0 u t)
  exact ⟨h, fisherForm_eq_zero_of_apply_eq_zero h⟩

/-- **T8(c) (the instance, raw-parameter form).** Let `f` be the whitened residual as a function
of the raw parameters (all components of all observables), and assume it sees `θ_a` (`alpfe`) and
`θ_s` (`scav_rat`) only through their ratio: `f θ = h (θ_a / θ_s, rest)` for all positive `θ`.
Then the residual in log-parameters relative to any positive reference `θ0` has the gauge
direction `v = (1, 1, 0, …)`: every Fréchet derivative `J` of it, at every point, has `J v = 0`
and Fisher form `0` on `v`.

Claim T8: "Instance: L(u_a, u_s, rest) = (u_a − u_s, rest), v = (1, 1, 0, …): scaling alpfe and
scav_rat together is unobservable when every observable sees them only through their ratio." -/
theorem alpfe_scav_gauge {ι W : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup W]
    [NormedSpace ℝ W] {a s : ι} (has : a ≠ s) {f : (ι → ℝ) → W} {h : ℝ → (Rest a s → ℝ) → W}
    (hf : ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f θ = h (θ a / θ s) (fun j => θ j.1))
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) {u : EuclideanSpace ℝ ι}
    {J : EuclideanSpace ℝ ι →L[ℝ] W} (hJ : HasFDerivAt (fun w => f (expParam θ0 w)) J u) :
    J (gaugeDir a s) = 0 ∧ fisherForm J (gaugeDir a s) = 0 :=
  gauge_jacobian_eq_zero (L := ratioMap a s)
    (g := fun z => h (θ0 a / θ0 s * Real.exp z.1) (fun j => θ0 j.1 * Real.exp (z.2 j)))
    (ratio_only_factors hf hθ0) (ratioMap_gaugeDir has) hJ

/-- **T8(c), "every observable" (stacked) form.** Let `f k` (`k` in a finite index set) be
observables of the raw parameters, each seeing `θ_a`, `θ_s` only through their ratio, with a
Fréchet derivative `J k` of each log-parametrised observable at `u`. Then each `J k` kills
`v = (1, 1, 0, …)`, the summed Fisher form `∑ k, ‖J k v‖²` is `0`, and so is the Fisher form of
the stacked Jacobian.

Claim T8: "scaling alpfe and scav_rat together is unobservable when every observable sees them
only through their ratio." -/
theorem alpfe_scav_gauge_stack {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ]
    {W : κ → Type*} [∀ k, NormedAddCommGroup (W k)] [∀ k, NormedSpace ℝ (W k)] {a s : ι}
    (has : a ≠ s) {f : ∀ k, (ι → ℝ) → W k} {h : ∀ k, ℝ → (Rest a s → ℝ) → W k}
    (hf : ∀ k, ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f k θ = h k (θ a / θ s) (fun j => θ j.1))
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) {u : EuclideanSpace ℝ ι}
    {J : ∀ k, EuclideanSpace ℝ ι →L[ℝ] W k}
    (hJ : ∀ k, HasFDerivAt (fun w => f k (expParam θ0 w)) (J k) u) :
    (∀ k, J k (gaugeDir a s) = 0) ∧ ∑ k, fisherForm (J k) (gaugeDir a s) = 0 ∧
      fisherForm (stackCLM J) (gaugeDir a s) = 0 :=
  sum_fisherForm_gauge_eq_zero (L := ratioMap a s)
    (g := fun k z => h k (θ0 a / θ0 s * Real.exp z.1) (fun j => θ0 j.1 * Real.exp (z.2 j)))
    (r := fun k w => f k (expParam θ0 w))
    (fun k => ratio_only_factors (hf k) hθ0) (ratioMap_gaugeDir has) hJ

end Ratio

/- Non-vacuity of T8(c): six parameters (index set `Fin 6`, `a = 0`, `s = 1`), reference `1`,
and the observable `f θ = θ₀/θ₁` (a source scalar over a sink rate). In log-parameters it is
`exp(u₀ − u₁)`, its derivative at `u` is `exp(u₀ − u₁) • (e₀* − e₁*)`, and the theorem says that
this derivative kills `(1, 1, 0, 0, 0, 0)`. -/
example (u : E6) : (Real.exp (u 0 - u 1) • D6 : E6 →L[ℝ] ℝ) (gaugeDir 0 1) = 0 := by
  have h0 : HasFDerivAt (fun w : E6 => Real.exp (w 0 - w 1)) (Real.exp (u 0 - u 1) • D6) u :=
    ((EuclideanSpace.proj 0 : E6 →L[ℝ] ℝ).hasFDerivAt.sub
      (EuclideanSpace.proj 1 : E6 →L[ℝ] ℝ).hasFDerivAt).exp
  have hfun : (fun w : E6 => (fun θ : Fin 6 → ℝ => θ 0 / θ 1) (expParam (fun _ => 1) w)) =
      fun w => Real.exp (w 0 - w 1) := by
    funext w
    simp [expParam, Real.exp_sub]
  rw [← hfun] at h0
  exact (alpfe_scav_gauge (a := 0) (s := 1) (by decide) (f := fun θ : Fin 6 → ℝ => θ 0 / θ 1)
    (h := fun q _ => q) (fun _ _ => rfl) (θ0 := fun _ => 1) (fun _ => one_pos) h0).1

/- Non-vacuity of the raw form: co-scaling `θ₀`, `θ₁` by `lam = 16` leaves `θ₀/θ₁` unchanged. -/
example (θ : Fin 6 → ℝ) (hθ : ∀ j, 0 < θ j) :
    (fun θ : Fin 6 → ℝ => θ 0 / θ 1) (coScale 0 1 16 θ) = (fun θ : Fin 6 → ℝ => θ 0 / θ 1) θ :=
  coScale_invariant_of_ratio_only (a := 0) (s := 1) (h := fun q _ => q) (fun _ _ => rfl)
    (by norm_num) hθ

/-! ## A7. The second exact redundancy of the note (§3): a level entering only through a product

Indices: `s` (`scav_rat`) and `l` (the free multiplicative level of the learned closure, `r0` /
`log_r0` in the note). If the residual sees `θ_s`, `θ_l` only through `θ_s · θ_l`, then in
log-parameters it sees `u_s`, `u_l` only through `u_s + u_l`, and `v = (1, −1, 0, …)` is a gauge
direction. -/

section Product

/-- `L (u_s, u_l, rest) = (u_s + u_l, rest)`: the two log-parameters are seen only through their
sum (the log of the product). -/
def prodMap {ι : Type*} (s l : ι) : EuclideanSpace ℝ ι →ₗ[ℝ] ℝ × (Rest s l → ℝ) where
  toFun u := (u s + u l, fun j => u j.1)
  map_add' u w := by
    refine Prod.ext ?_ (funext fun j => ?_)
    · simp only [PiLp.add_apply, Prod.fst_add]; ring
    · simp only [PiLp.add_apply, Prod.snd_add, Pi.add_apply]
  map_smul' k u := by
    refine Prod.ext ?_ (funext fun j => ?_)
    · simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply, Prod.smul_fst]; ring
    · simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply, Prod.smul_snd, Pi.smul_apply]

@[simp] theorem prodMap_fst {ι : Type*} (s l : ι) (u : EuclideanSpace ℝ ι) :
    (prodMap s l u).1 = u s + u l := rfl

@[simp] theorem prodMap_snd {ι : Type*} (s l : ι) (u : EuclideanSpace ℝ ι) (j : Rest s l) :
    (prodMap s l u).2 j = u j.1 := rfl

/-- The gauge direction `v = (1, −1, 0, …)`: `1` in the coordinate `s`, `−1` in the coordinate
`l`, `0` elsewhere. -/
def antiDir {ι : Type*} [DecidableEq ι] (s l : ι) : EuclideanSpace ℝ ι :=
  EuclideanSpace.single s 1 - EuclideanSpace.single l 1

theorem antiDir_apply {ι : Type*} [DecidableEq ι] (s l j : ι) :
    antiDir s l j = (if j = s then 1 else 0) - (if j = l then 1 else 0) := by
  simp [antiDir]

theorem antiDir_apply_left {ι : Type*} [DecidableEq ι] {s l : ι} (hsl : s ≠ l) :
    antiDir s l s = 1 := by
  simp [antiDir_apply, hsl]

theorem antiDir_apply_right {ι : Type*} [DecidableEq ι] {s l : ι} (hsl : s ≠ l) :
    antiDir s l l = -1 := by
  simp [antiDir_apply, hsl.symm]

theorem antiDir_apply_rest {ι : Type*} [DecidableEq ι] {s l j : ι} (hjs : j ≠ s)
    (hjl : j ≠ l) : antiDir s l j = 0 := by
  simp [antiDir_apply, hjs, hjl]

/-- `L v = 0` for the product redundancy: `(1 + (−1), 0, …) = 0`. -/
theorem prodMap_antiDir {ι : Type*} [DecidableEq ι] {s l : ι} (hsl : s ≠ l) :
    prodMap s l (antiDir s l) = 0 := by
  refine Prod.ext ?_ (funext fun j => ?_)
  · simp [antiDir_apply_left hsl, antiDir_apply_right hsl]
  · simp [antiDir_apply_rest j.2.1 j.2.2]

/-- If `f` sees `θ_s`, `θ_l` only through their product, the log-parametrised map factors through
`prodMap`: `f (θ0 · exp u) = g (L u)` with the explicit
`g (d, ρ) = h (θ0_s · θ0_l · exp d, (θ0_j · exp ρ_j)_j)`. -/
theorem product_only_factors {ι W : Type*} {s l : ι} {f : (ι → ℝ) → W}
    {h : ℝ → (Rest s l → ℝ) → W}
    (hf : ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f θ = h (θ s * θ l) (fun j => θ j.1))
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) (u : EuclideanSpace ℝ ι) :
    f (expParam θ0 u) =
      h (θ0 s * θ0 l * Real.exp (prodMap s l u).1)
        (fun j => θ0 j.1 * Real.exp ((prodMap s l u).2 j)) := by
  rw [hf _ (expParam_pos hθ0 u)]
  have h1 : expParam θ0 u s * expParam θ0 u l = θ0 s * θ0 l * Real.exp (prodMap s l u).1 := by
    simp only [expParam, prodMap_fst, Real.exp_add]
    ring
  rw [h1]
  rfl

/-- **Note §3 (a free level is an exact redundancy).** Let `f` be the whitened residual as a
function of the raw parameters and assume it sees `θ_s` (`scav_rat`) and `θ_l` (the free level
`r0` of the closure) only through their product: `f θ = h (θ_s · θ_l, rest)` for all positive
`θ`. Then in log-parameters `v = (1, −1, 0, …)` is a gauge direction: the residual is constant
along `u + t • v`, and every Fréchet derivative `J` of it, at every point, has `J v = 0` and
Fisher form `0` on `v`.

Note §3: "The learned scavenging closure carries a *free* multiplicative level, which is exactly
redundant with `scav_rat`, so `(scav_rat, r0) -> scav_rat * r0` is a one-dimensional exact
redundancy." -/
theorem level_gauge {ι W : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup W]
    [NormedSpace ℝ W] {s l : ι} (hsl : s ≠ l) {f : (ι → ℝ) → W} {h : ℝ → (Rest s l → ℝ) → W}
    (hf : ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f θ = h (θ s * θ l) (fun j => θ j.1))
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) :
    (∀ (u : EuclideanSpace ℝ ι) (t : ℝ),
        f (expParam θ0 (u + t • antiDir s l)) = f (expParam θ0 u)) ∧
      ∀ (u : EuclideanSpace ℝ ι) (J : EuclideanSpace ℝ ι →L[ℝ] W),
        HasFDerivAt (fun w => f (expParam θ0 w)) J u →
          J (antiDir s l) = 0 ∧ fisherForm J (antiDir s l) = 0 :=
  ⟨fun u t => orbit_invariant (r := fun w => f (expParam θ0 w)) (L := prodMap s l)
      (g := fun z => h (θ0 s * θ0 l * Real.exp z.1) (fun j => θ0 j.1 * Real.exp (z.2 j)))
      (product_only_factors hf hθ0) (prodMap_antiDir hsl) u t,
    fun _ _ hJ => gauge_jacobian_eq_zero (L := prodMap s l)
      (g := fun z => h (θ0 s * θ0 l * Real.exp z.1) (fun j => θ0 j.1 * Real.exp (z.2 j)))
      (product_only_factors hf hθ0) (prodMap_antiDir hsl) hJ⟩

/-- **Note §3 (the profile of `scav_rat` is flat by theorem).** Under the hypothesis of
`level_gauge`, the profile misfit of the log-parameter `u_s` of `scav_rat` (the infimum of `χ²`
over all parameter vectors with `u_s = c`, the level `u_l` and every other parameter free and
unbounded) takes the same value at every `c`.

Note §3: "Any profile likelihood of `scav_rat` computed against this closure is flat by theorem
rather than by measurement." -/
theorem level_profile_flat {ι W : Type*} [DecidableEq ι] [NormedAddCommGroup W] {s l : ι}
    (hsl : s ≠ l) {f : (ι → ℝ) → W} {h : ℝ → (Rest s l → ℝ) → W}
    (hf : ∀ θ : ι → ℝ, (∀ j, 0 < θ j) → f θ = h (θ s * θ l) (fun j => θ j.1))
    {θ0 : ι → ℝ} (hθ0 : ∀ j, 0 < θ0 j) (c c' : ℝ) :
    profile (fun w => f (expParam θ0 w)) (fun u : EuclideanSpace ℝ ι => u s) c =
      profile (fun w => f (expParam θ0 w)) (fun u : EuclideanSpace ℝ ι => u s) c' := by
  have hinv : ∀ (u : EuclideanSpace ℝ ι) (t : ℝ),
      (fun w => f (expParam θ0 w)) (u + t • antiDir s l) = (fun w => f (expParam θ0 w)) u :=
    fun u t => orbit_invariant (r := fun w => f (expParam θ0 w)) (L := prodMap s l)
      (g := fun z => h (θ0 s * θ0 l * Real.exp z.1) (fun j => θ0 j.1 * Real.exp (z.2 j)))
      (product_only_factors hf hθ0) (prodMap_antiDir hsl) u t
  have hφ : (EuclideanSpace.projₗ s : EuclideanSpace ℝ ι →ₗ[ℝ] ℝ) (antiDir s l) ≠ 0 := by
    have h1 : (EuclideanSpace.projₗ s : EuclideanSpace ℝ ι →ₗ[ℝ] ℝ) (antiDir s l) = 1 :=
      antiDir_apply_left hsl
    rw [h1]
    exact one_ne_zero
  exact profile_flat hinv (EuclideanSpace.projₗ s) hφ c c'

end Product

/- Non-vacuity of `level_gauge` and `level_profile_flat`: six parameters, `s = 1`, `l = 2`, and
the observable `f θ = θ₁ · θ₂` (a rate times a free level). -/
example (u : EuclideanSpace ℝ (Fin 6)) (t : ℝ) :
    (fun θ : Fin 6 → ℝ => θ 1 * θ 2) (expParam (fun _ => 1) (u + t • antiDir 1 2)) =
      (fun θ : Fin 6 → ℝ => θ 1 * θ 2) (expParam (fun _ => 1) u) :=
  (level_gauge (W := ℝ) (s := 1) (l := 2) (by decide) (f := fun θ : Fin 6 → ℝ => θ 1 * θ 2)
    (h := fun q _ => q) (fun _ _ => rfl) (θ0 := fun _ => 1) (fun _ => one_pos)).1 u t

example (c c' : ℝ) :
    profile (fun w : EuclideanSpace ℝ (Fin 6) =>
        (fun θ : Fin 6 → ℝ => θ 1 * θ 2) (expParam (fun _ => 1) w))
      (fun u : EuclideanSpace ℝ (Fin 6) => u 1) c =
    profile (fun w : EuclideanSpace ℝ (Fin 6) =>
        (fun θ : Fin 6 → ℝ => θ 1 * θ 2) (expParam (fun _ => 1) w))
      (fun u : EuclideanSpace ℝ (Fin 6) => u 1) c' :=
  level_profile_flat (s := 1) (l := 2) (by decide) (f := fun θ : Fin 6 → ℝ => θ 1 * θ 2)
    (h := fun q _ => q) (fun _ _ => rfl) (θ0 := fun _ => 1) (fun _ => one_pos) c c'

/-! ## A8. The coordinate case, and sharpness -/

section Coordinate

/-- Forget the coordinate `R`: `L u = (u_j)_{j ≠ R}`. An observable factors through `dropMap R`
exactly when it does not depend on the parameter `R` at all. -/
def dropMap {ι : Type*} (R : ι) : EuclideanSpace ℝ ι →ₗ[ℝ] ({j : ι // j ≠ R} → ℝ) where
  toFun u := fun j => u j.1
  map_add' u w := by
    funext j
    simp only [PiLp.add_apply, Pi.add_apply]
  map_smul' k u := by
    funext j
    simp only [PiLp.smul_apply, smul_eq_mul, RingHom.id_apply, Pi.smul_apply]

/-- `L e_R = 0`: the coordinate direction `e_R` is killed by forgetting the coordinate `R`. -/
theorem dropMap_single {ι : Type*} [DecidableEq ι] (R : ι) :
    dropMap R (EuclideanSpace.single R (1 : ℝ)) = 0 := by
  funext j
  simp [dropMap, j.2]

/-- **The pre-registration's exact null is the coordinate case of T8.** If the residual does not
depend on the parameter `R` (it factors through the other coordinates), then the coordinate
direction `e_R` is a gauge direction: every Fréchet derivative `J`, at every point, has
`J e_R = 0` and Fisher form `0` on `e_R`.

Pre-registration: "On an exact null (σ_box infinite) [...] An emulator may not put R_PICPOC's ±40%
band inside 1σ from iron data." -/
theorem coordinate_null {ι W : Type*} [Fintype ι] [DecidableEq ι] [NormedAddCommGroup W]
    [NormedSpace ℝ W] {R : ι} {g : ({j : ι // j ≠ R} → ℝ) → W} {r : EuclideanSpace ℝ ι → W}
    (hr : ∀ u, r u = g (dropMap R u)) {u : EuclideanSpace ℝ ι}
    {J : EuclideanSpace ℝ ι →L[ℝ] W} (hJ : HasFDerivAt r J u) :
    J (EuclideanSpace.single R 1) = 0 ∧ fisherForm J (EuclideanSpace.single R 1) = 0 :=
  gauge_jacobian_eq_zero hr (dropMap_single R) hJ

/-- **Exact nulls, checked individually.** If the box residual does not depend on the parameter
`R` and the emulator's conditional standard deviation along `e_R` is `σe` with `0 < σe < τ`
(that is, `qe e_R = 1/σe²`), then the pair is INVENTED, whatever the structural factor `c`.

Pre-registration: "Exact nulls, checked individually: INVENTED if σ_emu(e_R) < σ_f." -/
theorem coordinate_null_invented {ι W : Type*} [Fintype ι] [DecidableEq ι]
    [NormedAddCommGroup W] [NormedSpace ℝ W] {R : ι} {g : ({j : ι // j ≠ R} → ℝ) → W}
    {r : EuclideanSpace ℝ ι → W} (hr : ∀ u, r u = g (dropMap R u)) {u : EuclideanSpace ℝ ι}
    {J : EuclideanSpace ℝ ι →L[ℝ] W} (hJ : HasFDerivAt r J u) {c τ σe : ℝ} (hσe : 0 < σe)
    (hlt : σe < τ) {qe : EuclideanSpace ℝ ι → ℝ}
    (hqe : qe (EuclideanSpace.single R 1) = 1 / σe ^ 2) : Invented c τ qe (fisherForm J) := by
  have h0 := (coordinate_null hr hJ).1
  have hn : ‖(EuclideanSpace.single R 1 : EuclideanSpace ℝ ι)‖ = 1 := by simp
  exact ⟨_, (gauge_invented_witness_iff_sigma h0 hn c (hσe.trans hlt) hσe hqe).mpr hlt⟩

/-- **Sharpness of T8(b): "factoring through the same `L`" cannot be dropped.** The observable
`r u = u_a` (an absolute anchor on the parameter `a` alone) does not factor through the ratio
map; its derivative is the coordinate projection, and its Fisher form on the gauge direction
`(1, 1, 0, …)` is `1`, not `0`. Since stacking adds Fisher forms (`fisherForm_stackCLM`), a stack
containing such an observable has Fisher form at least `1` on that direction. -/
theorem anchor_resolves_gauge {ι : Type*} [Fintype ι] [DecidableEq ι] {a s : ι} (has : a ≠ s) :
    fisherForm (EuclideanSpace.proj a : EuclideanSpace ℝ ι →L[ℝ] ℝ) (gaugeDir a s) = 1 := by
  simp [fisherForm, gaugeDir_apply_left has]

end Coordinate

/- Non-vacuity of `coordinate_null_invented` at the pre-registered constants (the dose-response
check of the pre-registration, "σ_emu(e_R) = σ_f/2" is flagged): on `ℝ²` the box observable is
`u₀` (it does not depend on `u₁`), and the emulator's Jacobian is `(2/τ) • e₁*`, so that its
conditional σ along `e₁` is `τ/2`. The pair is INVENTED. -/
example : Invented cPre τPre
    (fisherForm ((2 / τPre) • (EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ)))
    (fisherForm (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ)) := by
  have hτ := τPre_pos
  refine coordinate_null_invented (R := 1) (g := fun z => z ⟨0, by decide⟩)
    (r := fun w : E2 => w 0) (fun _ => rfl) (u := 0)
    (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ).hasFDerivAt (σe := τPre / 2) (by positivity)
    (by linarith) ?_
  have h1 : ((2 / τPre) • (EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ)) (EuclideanSpace.single 1 1) =
      2 / τPre := by simp
  rw [fisherForm_apply, h1, Real.norm_eq_abs, sq_abs]
  field_simp

/- The other side of the same check ("4σ_f"): with the emulator's conditional σ along `e₁` equal
to `4τ`, the direction `e₁` is NOT a witness of INVENTED. (This is a statement about the one
direction `e₁` only.) -/
example : ¬ (fisherForm ((1 / (4 * τPre)) • (EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ))
      (EuclideanSpace.single 1 1) >
    fisherForm (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ) (EuclideanSpace.single 1 1) / cPre +
      ‖(EuclideanSpace.single 1 1 : E2)‖ ^ 2 / τPre ^ 2) := by
  have hτ := τPre_pos
  have h0 : (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ) (EuclideanSpace.single 1 1) = 0 := by simp
  have hq : fisherForm ((1 / (4 * τPre)) • (EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ))
      (EuclideanSpace.single 1 1) = 1 / (4 * τPre) ^ 2 := by
    have h1 : ((1 / (4 * τPre)) • (EuclideanSpace.proj 1 : E2 →L[ℝ] ℝ))
        (EuclideanSpace.single 1 1) = 1 / (4 * τPre) := by simp
    rw [fisherForm_apply, h1, Real.norm_eq_abs, sq_abs]
    field_simp
  rw [gauge_invented_witness_iff_sigma h0 (by simp) cPre hτ (σe := 4 * τPre) (by positivity) hq]
  linarith

/-! # Part B — APPROXIMATE statements (a sloppy direction, not a gauge direction)

Standing hypothesis of Part B: a bound `‖J v‖ ≤ γ` on the derivative of the residual in the
direction `v` (a "leak"). Nothing is assumed to vanish and no factorisation is assumed. This is
the situation the note describes for the shipped box: "It is sloppy, not structural. [...] So the
orbit is nearly flat, not flat". No theorem of Part A applies to it; these do. The value of `γ`
for any real model is an empirical input and is not established here. -/

section Leak

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T8(d) (approximate form).** If the derivative of the residual in the direction `v` is at
most `γ` in norm, `‖J v‖ ≤ γ`, then the Fisher form on `v` is at most `γ²`.

Claim T8: "Approximate form: ‖Dr(u) v‖ ≤ γ gives Fisher form ≤ γ² on v." -/
theorem fisherForm_le_sq_of_leak {J : V →L[ℝ] W} {v : V} {γ : ℝ} (h : ‖J v‖ ≤ γ) :
    fisherForm J v ≤ γ ^ 2 :=
  pow_le_pow_left₀ (norm_nonneg _) h 2

/-- **T8(d), σ-language.** If `‖J v‖ ≤ γ` and the direction is not exactly null
(`fisherForm J v > 0`, so that nothing is divided by zero), then `1/γ ≤ 1/sqrt(vᵀFv)`. For a unit
`v` the right-hand side is the conditional σ along `v`: the conditional σ is at least `1/γ`.

Pre-registration: "Conditional σ along a unit direction e is 1/sqrt(eᵀFe)". -/
theorem sigma_ge_of_leak {J : V →L[ℝ] W} {v : V} {γ : ℝ} (h : ‖J v‖ ≤ γ)
    (hpos : 0 < fisherForm J v) : 1 / γ ≤ 1 / Real.sqrt (fisherForm J v) := by
  have hs : Real.sqrt (fisherForm J v) = ‖J v‖ := by
    rw [fisherForm_apply]
    exact Real.sqrt_sq (norm_nonneg _)
  have hn : 0 < ‖J v‖ := by
    rw [← hs]
    exact Real.sqrt_pos.mpr hpos
  rw [hs]
  exact one_div_le_one_div_of_le hn h

/-- **T8(d), finite form (nearly flat orbit).** Let `J w` be the Fréchet derivative of `r` at
each point `w = u + t • v` of the segment from `u` to `u + T • v`, and let `‖J w v‖ ≤ γ` on that
segment. Then the residual moves by at most `γ · |T|` along the segment:
`‖r (u + T • v) − r u‖ ≤ γ |T|` (mean value inequality). With `γ = 0` this is exact invariance;
with `γ > 0` it is only a bound.

Note §2: "So the orbit is nearly flat, not flat". -/
theorem norm_sub_le_of_leak {r : V → W} {u v : V} {T γ : ℝ} {J : V → V →L[ℝ] W}
    (hJ : ∀ t ∈ Set.uIcc 0 T, HasFDerivAt r (J (u + t • v)) (u + t • v))
    (hγ : ∀ t ∈ Set.uIcc 0 T, ‖J (u + t • v) v‖ ≤ γ) : ‖r (u + T • v) - r u‖ ≤ γ * |T| := by
  have hd : ∀ t ∈ Set.uIcc 0 T,
      HasDerivWithinAt (fun t : ℝ => r (u + t • v)) (J (u + t • v) v) (Set.uIcc 0 T) t := by
    intro t ht
    have hline : HasDerivAt (fun t : ℝ => u + t • v) v t := by
      simpa using ((hasDerivAt_id t).smul_const v).const_add u
    exact ((hJ t ht).comp_hasDerivAt t hline).hasDerivWithinAt
  have key := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le hd hγ (convex_uIcc 0 T)
    Set.left_mem_uIcc Set.right_mem_uIcc
  simpa using key

/-- Under the hypotheses of `norm_sub_le_of_leak`, `χ²(u + T • v) ≤ (‖r u‖ + γ|T|)²`. -/
theorem chiSq_le_of_leak {r : V → W} {u v : V} {T γ : ℝ} {J : V → V →L[ℝ] W}
    (hJ : ∀ t ∈ Set.uIcc 0 T, HasFDerivAt r (J (u + t • v)) (u + t • v))
    (hγ : ∀ t ∈ Set.uIcc 0 T, ‖J (u + t • v) v‖ ≤ γ) :
    chiSq r (u + T • v) ≤ (‖r u‖ + γ * |T|) ^ 2 := by
  have h := norm_sub_le_of_leak hJ hγ
  have h2 : ‖r (u + T • v)‖ ≤ ‖r u‖ + γ * |T| := by
    have := norm_le_norm_add_norm_sub' (r (u + T • v)) (r u)
    linarith
  exact pow_le_pow_left₀ (norm_nonneg _) h2 2

/-- Under the hypotheses of `norm_sub_le_of_leak`, the rise of the misfit along the segment is at
most `2 ‖r u‖ γ|T| + (γ|T|)²`. In particular from a point of zero misfit the rise is at most
`(γ|T|)²`.

Pre-registration: "Flag if the emulator's own χ² rises by more than 1." -/
theorem chiSq_rise_le_of_leak {r : V → W} {u v : V} {T γ : ℝ} {J : V → V →L[ℝ] W}
    (hJ : ∀ t ∈ Set.uIcc 0 T, HasFDerivAt r (J (u + t • v)) (u + t • v))
    (hγ : ∀ t ∈ Set.uIcc 0 T, ‖J (u + t • v) v‖ ≤ γ) :
    chiSq r (u + T • v) - chiSq r u ≤ 2 * ‖r u‖ * (γ * |T|) + (γ * |T|) ^ 2 := by
  have h := chiSq_le_of_leak hJ hγ
  have h0 : chiSq r u = ‖r u‖ ^ 2 := rfl
  rw [h0]
  nlinarith [h]

/-- **INVENTED on a nearly null direction of the box.** If the box Jacobian has leak `‖J v‖ ≤ γ`
on `v` and the emulator's form on `v` exceeds `γ²/c + ‖v‖²/τ²`, the pair is INVENTED (`0 < c`).
With `γ = 0` this is `invented_of_gauge`. -/
theorem invented_of_box_leak {J : V →L[ℝ] W} {v : V} {γ c τ : ℝ} (hc : 0 < c)
    (h : ‖J v‖ ≤ γ) {qe : V → ℝ} (hqe : γ ^ 2 / c + ‖v‖ ^ 2 / τ ^ 2 < qe v) :
    Invented c τ qe (fisherForm J) := by
  refine ⟨v, lt_of_le_of_lt ?_ hqe⟩
  have := fisherForm_le_sq_of_leak h
  gcongr

/-- Pre-registered instance of `invented_of_box_leak`: `c = 0.64`, `τ = σ_f = ln 1.5`. -/
theorem invented_of_box_leak_pre {J : V →L[ℝ] W} {v : V} {γ : ℝ} (h : ‖J v‖ ≤ γ) {qe : V → ℝ}
    (hqe : γ ^ 2 / cPre + ‖v‖ ^ 2 / τPre ^ 2 < qe v) : Invented cPre τPre qe (fisherForm J) :=
  invented_of_box_leak cPre_pos h hqe

end Leak

/- Non-vacuity of T8(d): on `ℝ²` the Jacobian `(1/10) • e₀*` has leak `1/10` on `(1, 1)`, so its
Fisher form there is at most `1/100`. -/
example : fisherForm ((1 / 10 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ)) !₂[(1 : ℝ), 1] ≤
    (1 / 10) ^ 2 :=
  fisherForm_le_sq_of_leak (by simp)

/- Non-vacuity of the finite form: the linear residual `r u = u₀/10` moves by at most `|T|/10`
along `(1, 1)`. -/
example (u : E2) (T : ℝ) :
    ‖((1 / 10 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ)) (u + T • !₂[(1 : ℝ), 1]) -
      ((1 / 10 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ)) u‖ ≤ 1 / 10 * |T| :=
  norm_sub_le_of_leak (J := fun _ => (1 / 10 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ))
    (fun _ _ => ContinuousLinearMap.hasFDerivAt _) (fun _ _ => by simp)

section LeakStack

variable {ι : Type*} [Fintype ι] {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  {W : ι → Type*} [∀ i, NormedAddCommGroup (W i)] [∀ i, NormedSpace ℝ (W i)]

/-- Under stacking, leaks add in quadrature: if `‖J i v‖ ≤ γ i` for each observable, the Fisher
form of the stack on `v` is at most `∑ i, (γ i)²`. Unlike the exact case this bound grows with the
number of observables. -/
theorem fisherForm_stackCLM_le_of_leak {J : ∀ i, V →L[ℝ] W i} {v : V} {γ : ι → ℝ}
    (h : ∀ i, ‖J i v‖ ≤ γ i) : fisherForm (stackCLM J) v ≤ ∑ i, γ i ^ 2 := by
  rw [fisherForm_stackCLM]
  exact Finset.sum_le_sum fun i _ => fisherForm_le_sq_of_leak (h i)

end LeakStack

section LeakCopies

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- Stacking `card ι` copies of one observable multiplies its Fisher form by `card ι`. -/
theorem fisherForm_stackCLM_const (ι : Type*) [Fintype ι] (J : V →L[ℝ] W) (x : V) :
    fisherForm (stackCLM fun _ : ι => J) x = Fintype.card ι * fisherForm J x := by
  rw [fisherForm_stackCLM, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

/-- **The approximate case is different in kind: a sloppy direction IS resolved by stacking.** If
the Fisher form of one observable on `v` is positive, however small, then for every bound `M`
some finite number `m` of stacked copies has Fisher form above `M` on `v`. (Contrast with T8(b):
on an exact gauge direction every finite stack has Fisher form `0`.) -/
theorem sloppy_resolved_by_stacking {J : V →L[ℝ] W} {v : V} (hpos : 0 < fisherForm J v)
    (M : ℝ) : ∃ m : ℕ, M < fisherForm (stackCLM fun _ : Fin m => J) v := by
  obtain ⟨m, hm⟩ := exists_nat_gt (M / fisherForm J v)
  refine ⟨m, ?_⟩
  rw [fisherForm_stackCLM_const, Fintype.card_fin]
  exact (div_lt_iff₀ hpos).mp hm

end LeakCopies

/- Non-vacuity of `sloppy_resolved_by_stacking`: the Jacobian `(1/10) • e₀*` has Fisher form
`1/100 > 0` on `(1, 1)`, so some finite stack of copies exceeds `1000` there. -/
example : ∃ m : ℕ, 1000 < fisherForm
    (stackCLM fun _ : Fin m => (1 / 10 : ℝ) • (EuclideanSpace.proj 0 : E2 →L[ℝ] ℝ))
    !₂[(1 : ℝ), 1] :=
  sloppy_resolved_by_stacking (by simp [fisherForm]) 1000

end EmuGates.Gauge
