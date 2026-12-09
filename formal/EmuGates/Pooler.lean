/-
# EmuGates.Pooler — T9: the arithmetic pooler versus the geometric pooler

Context.  A recovered per-cell field (one positive number per grid cell of a basin, for
instance the recovered `scav_rat` field) is collapsed to one number per basin by a *pooler*,
and that number is graded against the pass band `[C(1−b), C(1+b)]` around the reference
value `C` (the project's band is ±40%, `b = 2/5`).  Two poolers are compared:

* geometric:  `G = exp (mean of log x)`  (`geoPool`),
* arithmetic: `A = mean of x`            (`arithPool`).

This file machine-checks the three elementary facts of claim T9.

* **T9 (i)**  `G ≤ A` for every positive field, with equality exactly when the field is
  constant: `geoPool_le_arithPool`, `geoPool_lt_arithPool`, `geoPool_eq_arithPool_iff`.  The
  inequality also holds with any normalised cell weights (`weighted_geo_le_arith`).
* **T9 (ii)** For `σ ≥ 0`, `exp(σ²/2) = 1.4` exactly when `σ = √(2 ln 1.4)`:
  `exp_half_sq_eq_seven_fifths_iff`; the monotone reading `exp_half_sq_le_seven_fifths_iff`;
  the enclosure `0.8203 < √(2 ln 1.4) < 0.8204` (`sqrt_two_log_seven_fifths_gt`, `..._lt`).
* **T9 (iii)** With `A = k·G`, `k > 1`: `A > G` always (`lt_inflated`), yet for every band and
  every `k > 1` there is a geometric centre whose pass is *manufactured* (`G` below the band,
  `A` inside) and one whose pass is *destroyed* (`G` inside, `A` above):
  `pass_fail_effect_not_one_directional`.  What the inflation can and cannot do to a verdict
  is classified completely (`inflation_table`, `verdicts_differ_iff`,
  `verdicts_differ_iff_strips`, `above_band_stays_above`, `below_band_of_arith_below`,
  `pass_can_survive_iff`, `overshoot_possible_iff`), also for the two poolers of an actual
  field (`pooler_pass_fail_effect`, `pooler_verdicts_differ_iff`, `manufactured_pass_field`,
  `destroyed_pass_field`), and in terms of the dispersion `σ` when `k = exp(σ²/2)`
  (`arith_inBand_iff_of_geo_le`, `arith_inBand_iff_of_geo_inBand`, `centred_arith_inBand_iff`,
  `pass_can_survive_sigma_iff`, `every_pass_destroyed_sigma`).
  Pre-registered ±40% instance: `pass_fail_effect_pre`; `centred_arith_inBand_pre_iff` (a
  perfectly centred field passes arithmetically iff `σ ≤ √(2 ln 1.4)`; for the poolers of an
  actual field, `centred_field_arithPool_inBand_pre_iff`); `pass_can_survive_sigma_pre_iff`
  (some geometric pass survives the arithmetic collapse iff `σ ≤ √(2 ln (7/3))`, and
  `1.301 < √(2 ln (7/3)) < 1.302`).

Scope.  The identity `arithmetic mean = geometric mean × exp(σ²/2)` with `σ` the standard
deviation of the logs is a probabilistic statement about log-normal fields and is NOT proved
in this file.  Here `k` is an abstract inflation factor `A / G`; part (i) shows that for every
positive field it is `≥ 1`, and `> 1` exactly when the field is not constant
(`one_le_inflation`, `one_lt_inflation_iff`), and every pair `0 < G`, `A = k·G` with `k ≥ 1`
is the pair of poolers of a positive two-cell field (`exists_two_cell_field`).  The form
`A = exp(σ²/2)·G` itself needs no assumption: every positive field satisfies it with exactly
one `σ ≥ 0`, its effective dispersion `√(2 ln (A/G))` (`arithPool_eq_exp_mul_geoPool`,
`effDispersion_unique`); the log-normal identity would identify that `σ` with the standard
deviation of the logs.  Claim T9 does not involve the structural factor `c` or the range
width `τ` of the gate rule, so there is no `cPre`/`τPre` instance in this file; the
pre-registered numbers here are the ±40% band (`bPre = 2/5`) and the inflation `7/5 = 1.4`.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.Pooler

/-! ## (i) The two poolers and the AM–GM inequality -/

section Poolers

variable {ι : Type*} [Fintype ι]

/-- The **geometric pooler** (geometric collapse) of a per-cell field `x`: the exponential of
the mean of the logarithms, `exp ((∑ i, log (x i)) / n)`, `n` the number of cells.  For a
positive field this is the usual geometric mean `(∏ i, x i) ^ (1/n)`
(`geoPool_eq_prod_rpow`); it is the arithmetic pooler taken on the log scale
(`geoPool_eq_exp_arithPool_log`).  It is meaningful only for a positive field over a nonempty
index type (otherwise `Real.log` and the division by `n = 0` return conventional values);
every theorem below that needs those hypotheses states them. -/
def geoPool (x : ι → ℝ) : ℝ :=
  Real.exp ((∑ i, Real.log (x i)) / (Fintype.card ι : ℝ))

/-- The **arithmetic pooler** (arithmetic collapse) of a per-cell field `x`: the plain mean
`(∑ i, x i) / n`, `n` the number of cells. -/
def arithPool (x : ι → ℝ) : ℝ :=
  (∑ i, x i) / (Fintype.card ι : ℝ)

/-- The number of cells of a nonempty index type is a positive real. -/
theorem card_pos_real [Nonempty ι] : (0 : ℝ) < (Fintype.card ι : ℝ) := by
  exact_mod_cast Fintype.card_pos

/-- The geometric pooler is positive (it is an exponential). -/
theorem geoPool_pos (x : ι → ℝ) : 0 < geoPool x :=
  Real.exp_pos _

/-- The arithmetic pooler of a positive field over a nonempty index type is positive. -/
theorem arithPool_pos [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) : 0 < arithPool x :=
  div_pos (Finset.sum_pos (fun i _ => hx i) Finset.univ_nonempty) card_pos_real

/-- The sum of the cells is `n` times the arithmetic pooler. -/
theorem sum_eq_card_mul_arithPool [Nonempty ι] (x : ι → ℝ) :
    ∑ i, x i = (Fintype.card ι : ℝ) * arithPool x := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := (card_pos_real (ι := ι)).ne'
  unfold arithPool
  field_simp

/-- The geometric pooler is the usual geometric mean: for a positive field over a nonempty
index type, `geoPool x = (∏ i, x i) ^ (1/n)`. -/
theorem geoPool_eq_prod_rpow [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    geoPool x = (∏ i, x i) ^ ((Fintype.card ι : ℝ)⁻¹) := by
  rw [Real.rpow_def_of_pos (Finset.prod_pos fun i _ => hx i),
    Real.log_prod (fun i _ => (hx i).ne'), geoPool, div_eq_mul_inv]

/-- The geometric pooler is the arithmetic pooler taken on the log scale: by definition,
`geoPool x = exp (arithPool (log ∘ x))`. -/
theorem geoPool_eq_exp_arithPool_log (x : ι → ℝ) :
    geoPool x = Real.exp (arithPool fun i => Real.log (x i)) :=
  rfl

/-- The log of the geometric pooler is the arithmetic pooler of the logs. -/
theorem log_geoPool (x : ι → ℝ) :
    Real.log (geoPool x) = arithPool fun i => Real.log (x i) := by
  rw [geoPool_eq_exp_arithPool_log, Real.log_exp]

/-- The arithmetic pooler of a constant field is that constant. -/
theorem arithPool_const [Nonempty ι] (c : ℝ) : arithPool (fun _ : ι => c) = c := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := (card_pos_real (ι := ι)).ne'
  simp only [arithPool, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  field_simp

/-- The geometric pooler of a positive constant field is that constant. -/
theorem geoPool_const [Nonempty ι] {c : ℝ} (hc : 0 < c) : geoPool (fun _ : ι => c) = c := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := (card_pos_real (ι := ι)).ne'
  simp only [geoPool, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  rw [mul_div_cancel_left₀ _ hn, Real.exp_log hc]

/-- Rescaling the field by a constant `c` rescales the arithmetic pooler by `c`. -/
theorem arithPool_const_mul (c : ℝ) (x : ι → ℝ) :
    arithPool (fun i => c * x i) = c * arithPool x := by
  simp only [arithPool, ← Finset.mul_sum, mul_div_assoc]

/-- Rescaling a positive field by a constant `c > 0` rescales the geometric pooler by `c`. -/
theorem geoPool_const_mul [Nonempty ι] {c : ℝ} (hc : 0 < c) {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    geoPool (fun i => c * x i) = c * geoPool x := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := (card_pos_real (ι := ι)).ne'
  have hsum : ∑ i, Real.log (c * x i)
      = (Fintype.card ι : ℝ) * Real.log c + ∑ i, Real.log (x i) := by
    rw [Finset.sum_congr rfl fun i _ => Real.log_mul hc.ne' (hx i).ne', Finset.sum_add_distrib]
    simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  unfold geoPool
  rw [hsum, add_div, mul_div_cancel_left₀ _ hn, Real.exp_add, Real.exp_log hc]

/-- Tangent-line bound for one cell: `log (x i) ≤ log A + (x i / A − 1)`, `A` the arithmetic
pooler (from `log t ≤ t − 1` at `t = x i / A`). -/
theorem log_le_log_arithPool_add [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) (i : ι) :
    Real.log (x i) ≤ Real.log (arithPool x) + (x i / arithPool x - 1) := by
  have hA : 0 < arithPool x := arithPool_pos hx
  have h1 := Real.log_le_sub_one_of_pos (div_pos (hx i) hA)
  rw [Real.log_div (hx i).ne' hA.ne'] at h1
  linarith

/-- The tangent-line bounds add up to `n · log A`: the linear corrections cancel. -/
theorem sum_tangent_eq [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    ∑ i : ι, (Real.log (arithPool x) + (x i / arithPool x - 1))
      = (Fintype.card ι : ℝ) * Real.log (arithPool x) := by
  have hA : 0 < arithPool x := arithPool_pos hx
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_div,
    sum_eq_card_mul_arithPool x]
  simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one]
  rw [mul_div_cancel_right₀ _ hA.ne']
  ring

/-- Jensen's inequality for the logarithm, in pooler terms: the mean of the logs is at most
the log of the arithmetic pooler. -/
theorem mean_log_le_log_arithPool [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    (∑ i, Real.log (x i)) / (Fintype.card ι : ℝ) ≤ Real.log (arithPool x) := by
  have hn : (0 : ℝ) < (Fintype.card ι : ℝ) := card_pos_real
  have hle : ∑ i, Real.log (x i)
      ≤ ∑ i : ι, (Real.log (arithPool x) + (x i / arithPool x - 1)) :=
    Finset.sum_le_sum fun i _ => log_le_log_arithPool_add hx i
  rw [sum_tangent_eq hx] at hle
  rw [div_le_iff₀ hn]
  linarith

/-- **T9 (i) (geometric pooler ≤ arithmetic pooler).**
For every positive per-cell field `x` over a nonempty finite index type, the geometric pooler
`exp (mean of log x)` is at most the arithmetic pooler `mean of x`.

Formalises claim T9 (i): "Geometric mean ≤ arithmetic mean for positive reals (Mathlib has
it; restate in our terms)", and the clause "while A ≥ G always" of T9 (iii).

Changed vs target: nothing.  Positivity is in the claim ("for positive reals"); a nonempty
index type is implicit in "mean".  Both hypotheses are needed for this formulation: on an
empty index type, or on a field with a non-positive cell, `geoPool` is a conventional value
(not the geometric mean) and the inequality can fail; see the two convention checks that
follow the first example. -/
theorem geoPool_le_arithPool [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    geoPool x ≤ arithPool x :=
  calc geoPool x ≤ Real.exp (Real.log (arithPool x)) :=
        Real.exp_le_exp.mpr (mean_log_le_log_arithPool hx)
    _ = arithPool x := Real.exp_log (arithPool_pos hx)

/-- Non-vacuity of T9 (i): the theorem applied to the two-cell field `(1, 4)`, hypothesis
discharged.  (Its poolers are `2` and `5/2`; see the examples after `geoPool_two`.) -/
example : geoPool ![(1 : ℝ), 4] ≤ arithPool ![(1 : ℝ), 4] :=
  geoPool_le_arithPool (by intro i; fin_cases i <;> simp)

/-- Why `[Nonempty ι]` is assumed (a check of Lean's conventions, not a mathematical
statement): on an empty index type the empty sums and the division by `n = 0` give
`geoPool = 1` and `arithPool = 0`, so the inequality would fail. -/
example (x : Fin 0 → ℝ) : geoPool x = 1 ∧ arithPool x = 0 := by
  simp [geoPool, arithPool]

/-- Why positivity is assumed (a check of Lean's conventions, not a mathematical statement):
for the zero field the convention `Real.log 0 = 0` gives `geoPool = 1` and `arithPool = 0`,
so the inequality would fail. -/
example : geoPool (fun _ : Fin 2 => (0 : ℝ)) = 1 ∧ arithPool (fun _ : Fin 2 => (0 : ℝ)) = 0 := by
  simp [geoPool, arithPool]

/-- T9 (i) in the textbook product form: `(∏ i, x i) ^ (1/n) ≤ (∑ i, x i) / n` for a positive
field over a nonempty finite index type. -/
theorem prod_rpow_le_mean [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    (∏ i, x i) ^ ((Fintype.card ι : ℝ)⁻¹) ≤ (∑ i, x i) / (Fintype.card ι : ℝ) := by
  rw [← geoPool_eq_prod_rpow hx]
  exact geoPool_le_arithPool hx

/-- **T9 (i), strict case.** If the positive field is not constant (two cells differ), the
geometric pooler is strictly below the arithmetic pooler. -/
theorem geoPool_lt_arithPool [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    (hne : ∃ i j, x i ≠ x j) : geoPool x < arithPool x := by
  have hn : (0 : ℝ) < (Fintype.card ι : ℝ) := card_pos_real
  have hA : 0 < arithPool x := arithPool_pos hx
  -- some cell differs from the arithmetic pooler
  obtain ⟨i₀, hi₀⟩ : ∃ i, x i ≠ arithPool x := by
    obtain ⟨i, j, hij⟩ := hne
    by_cases h : x i = arithPool x
    · exact ⟨j, fun hj => hij (h.trans hj.symm)⟩
    · exact ⟨i, h⟩
  have hstrict : Real.log (x i₀) < Real.log (arithPool x) + (x i₀ / arithPool x - 1) := by
    have hne1 : x i₀ / arithPool x ≠ 1 := fun h => hi₀ ((div_eq_one_iff_eq hA.ne').mp h)
    have h1 := Real.log_lt_sub_one_of_pos (div_pos (hx i₀) hA) hne1
    rw [Real.log_div (hx i₀).ne' hA.ne'] at h1
    linarith
  have hlt : ∑ i, Real.log (x i)
      < ∑ i : ι, (Real.log (arithPool x) + (x i / arithPool x - 1)) :=
    Finset.sum_lt_sum (fun i _ => log_le_log_arithPool_add hx i)
      ⟨i₀, Finset.mem_univ _, hstrict⟩
  rw [sum_tangent_eq hx] at hlt
  have hmean : (∑ i, Real.log (x i)) / (Fintype.card ι : ℝ) < Real.log (arithPool x) := by
    rw [div_lt_iff₀ hn]
    linarith
  calc geoPool x < Real.exp (Real.log (arithPool x)) := Real.exp_lt_exp.mpr hmean
    _ = arithPool x := Real.exp_log hA

/-- **T9 (i), equality case.** For a constant positive field the two poolers agree. -/
theorem geoPool_eq_arithPool_of_const [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    (hconst : ∀ i j, x i = x j) : geoPool x = arithPool x := by
  obtain ⟨i₀⟩ := ‹Nonempty ι›
  have hx' : x = fun _ : ι => x i₀ := funext fun i => hconst i i₀
  rw [hx', geoPool_const (hx i₀), arithPool_const]

/-- **T9 (i), equality exactly for constant fields.** For a positive field over a nonempty
finite index type, the two poolers agree if and only if the field is constant. -/
theorem geoPool_eq_arithPool_iff [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    geoPool x = arithPool x ↔ ∀ i j, x i = x j := by
  constructor
  · intro h
    by_contra! hne
    exact (geoPool_lt_arithPool hx hne).ne h
  · exact geoPool_eq_arithPool_of_const hx

/-- **T9 (i) with cell weights.** For any nonnegative cell weights `w` summing to `1` (for
instance area fractions) and any positive field, the weighted geometric pooler
`exp (∑ i, w i · log (x i))` is at most the weighted arithmetic pooler `∑ i, w i · x i`.

This is Mathlib's weighted AM–GM inequality (`Real.geom_mean_le_arith_mean_weighted`)
restated in pooler terms ("Mathlib has it; restate in our terms"); `geoPool_le_arithPool` is
the case of uniform weights `w i = 1/n` (checked in the example below).  So the value bias of
the arithmetic collapse is one-directional under any nonnegative normalised weighting, and
`verdicts_differ_iff_of_le` applies to weighted poolers as well.  (The weights summing to `1`
force the index type to be nonempty.) -/
theorem weighted_geo_le_arith {w x : ι → ℝ} (hw : ∀ i, 0 ≤ w i) (hw1 : ∑ i, w i = 1)
    (hx : ∀ i, 0 < x i) :
    Real.exp (∑ i, w i * Real.log (x i)) ≤ ∑ i, w i * x i := by
  have h := Real.geom_mean_le_arith_mean_weighted Finset.univ w x (fun i _ => hw i) hw1
    (fun i _ => (hx i).le)
  have e : ∏ i, x i ^ w i = Real.exp (∑ i, w i * Real.log (x i)) := by
    rw [Real.exp_sum]
    refine Finset.prod_congr rfl fun i _ => ?_
    rw [Real.rpow_def_of_pos (hx i), mul_comm]
  rwa [e] at h

/-- Consistency check and non-vacuity of the weighted statement: with uniform weights
`w i = 1/n` it is exactly the unweighted T9 (i). -/
example [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) : geoPool x ≤ arithPool x := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := (card_pos_real (ι := ι)).ne'
  have hw1 : ∑ _i : ι, (Fintype.card ι : ℝ)⁻¹ = 1 := by
    rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_inv_cancel₀ hn]
  have h := weighted_geo_le_arith (w := fun _ : ι => (Fintype.card ι : ℝ)⁻¹)
    (fun _ => inv_nonneg.mpr (Nat.cast_nonneg _)) hw1 hx
  rw [← Finset.mul_sum, ← Finset.mul_sum, ← div_eq_inv_mul, ← div_eq_inv_mul] at h
  exact h

/-- The **inflation factor** `k = A / G` of a field: arithmetic pooler over geometric pooler.
(The denominator is an exponential, hence never zero.) -/
def inflation (x : ι → ℝ) : ℝ :=
  arithPool x / geoPool x

/-- `A = k · G` with `k` the inflation factor of the field. -/
theorem arithPool_eq_inflation_mul_geoPool (x : ι → ℝ) :
    arithPool x = inflation x * geoPool x := by
  have hG : geoPool x ≠ 0 := (geoPool_pos x).ne'
  unfold inflation
  field_simp

/-- The inflation factor of a positive field is at least `1`. -/
theorem one_le_inflation [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) : 1 ≤ inflation x := by
  rw [inflation, le_div_iff₀ (geoPool_pos x), one_mul]
  exact geoPool_le_arithPool hx

/-- The inflation factor of a positive field exceeds `1` exactly when the field is not
constant.  So the hypothesis `k > 1` of T9 (iii) is the generic case for a real field. -/
theorem one_lt_inflation_iff [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    1 < inflation x ↔ ∃ i j, x i ≠ x j := by
  rw [inflation, lt_div_iff₀ (geoPool_pos x), one_mul]
  constructor
  · intro h
    by_contra! hcon
    exact h.ne (geoPool_eq_arithPool_of_const hx hcon)
  · exact geoPool_lt_arithPool hx

/-- Rescaling a positive field by a constant `c > 0` does not change its inflation factor:
the inflation depends on the shape of the field only, not on its level. -/
theorem inflation_const_mul [Nonempty ι] {c : ℝ} (hc : 0 < c) {x : ι → ℝ}
    (hx : ∀ i, 0 < x i) : inflation (fun i => c * x i) = inflation x := by
  have hg : geoPool x ≠ 0 := (geoPool_pos x).ne'
  unfold inflation
  rw [arithPool_const_mul, geoPool_const_mul hc hx]
  field_simp

end Poolers

/-! ### Two-cell fields -/

/-- The arithmetic pooler of a two-cell field is `(a + b) / 2`. -/
theorem arithPool_two (a b : ℝ) : arithPool ![a, b] = (a + b) / 2 := by
  simp [arithPool, Fin.sum_univ_two]

/-- The geometric pooler of a positive two-cell field is `√(a b)`. -/
theorem geoPool_two {a b : ℝ} (ha : 0 < a) (hb : 0 < b) :
    geoPool ![a, b] = Real.sqrt (a * b) := by
  have hab : 0 < a * b := mul_pos ha hb
  have h : Real.log (Real.sqrt (a * b)) = (Real.log a + Real.log b) / 2 := by
    rw [Real.log_sqrt hab.le, Real.log_mul ha.ne' hb.ne']
  rw [← Real.exp_log (Real.sqrt_pos.mpr hab), h]
  simp [geoPool, Fin.sum_univ_two]

/-- Every pair `0 < G`, `A = k·G` with `k ≥ 1` is realised by a field: there is a positive
two-cell field whose geometric pooler is `G` and whose arithmetic pooler is `k·G`.  So the
abstract pairs `(G, k·G)` of T9 (iii) are exactly pooler pairs of actual fields. -/
theorem exists_two_cell_field {G k : ℝ} (hG : 0 < G) (hk : 1 ≤ k) :
    ∃ x : Fin 2 → ℝ, (∀ i, 0 < x i) ∧ geoPool x = G ∧ arithPool x = k * G := by
  have hs0 : 0 ≤ Real.sqrt (k ^ 2 - 1) := Real.sqrt_nonneg _
  have hs2 : Real.sqrt (k ^ 2 - 1) ^ 2 = k ^ 2 - 1 := Real.sq_sqrt (by nlinarith)
  set s := Real.sqrt (k ^ 2 - 1) with hs
  have hprod : (k + s) * (k - s) = 1 := by nlinarith
  have ht : 0 < k + s := by linarith
  have ht' : 0 < k - s := by
    by_contra! hneg
    nlinarith
  have h0 : 0 < G * (k + s) := mul_pos hG ht
  have h1 : 0 < G * (k - s) := mul_pos hG ht'
  refine ⟨![G * (k + s), G * (k - s)], ?_, ?_, ?_⟩
  · intro i
    fin_cases i
    · simpa using h0
    · simpa using h1
  · rw [geoPool_two h0 h1,
      show G * (k + s) * (G * (k - s)) = G ^ 2 * ((k + s) * (k - s)) by ring, hprod, mul_one,
      Real.sqrt_sq hG.le]
  · rw [arithPool_two]
    ring

/-- The numbers behind the non-vacuity example of T9 (i): the two-cell field `(1, 4)` has
geometric pooler `2` and arithmetic pooler `5/2`. -/
example : geoPool ![(1 : ℝ), 4] = 2 ∧ arithPool ![(1 : ℝ), 4] = 5 / 2 := by
  refine ⟨?_, ?_⟩
  · rw [geoPool_two (by norm_num) (by norm_num), show (1 : ℝ) * 4 = 2 ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
  · rw [arithPool_two]
    norm_num

/-- Non-vacuity of the weighted statement with unequal weights: weights `(1/4, 3/4)` on the
field `(1, 4)`. -/
example :
    Real.exp ((1 / 4 : ℝ) * Real.log 1 + 3 / 4 * Real.log 4) ≤ 1 / 4 * 1 + 3 / 4 * 4 := by
  have h := weighted_geo_le_arith (w := ![(1 / 4 : ℝ), 3 / 4]) (x := ![(1 : ℝ), 4])
    (by intro i; fin_cases i <;> norm_num) (by norm_num [Fin.sum_univ_two])
    (by intro i; fin_cases i <;> norm_num)
  simpa [Fin.sum_univ_two] using h

/-- Non-vacuity of the strict case: the field `(1, 4)` is not constant. -/
example : geoPool ![(1 : ℝ), 4] < arithPool ![(1 : ℝ), 4] :=
  geoPool_lt_arithPool (by intro i; fin_cases i <;> simp) ⟨0, 1, by simp⟩

/-- Non-vacuity of the equality case: a constant positive field over three cells. -/
example : geoPool (fun _ : Fin 3 => (2 : ℝ)) = arithPool (fun _ : Fin 3 => (2 : ℝ)) :=
  geoPool_eq_arithPool_of_const (fun _ => by norm_num) (fun _ _ => rfl)

/-- Non-vacuity of the equality characterisation: the poolers of the non-constant field
`(1, 4)` are different. -/
example : geoPool ![(1 : ℝ), 4] ≠ arithPool ![(1 : ℝ), 4] := fun h =>
  absurd ((geoPool_eq_arithPool_iff (by intro i; fin_cases i <;> simp)).mp h 0 1)
    (by norm_num)

/-! ## (ii) The inflation `exp(σ²/2)` and the decisive dispersion `√(2 ln 1.4)` -/

/-- The inflation factor `exp(σ²/2)` is at least `1`. -/
theorem one_le_exp_half_sq (σ : ℝ) : 1 ≤ Real.exp (σ ^ 2 / 2) :=
  Real.one_le_exp_iff.mpr (by positivity)

/-- The inflation factor `exp(σ²/2)` exceeds `1` exactly when `σ ≠ 0`. -/
theorem one_lt_exp_half_sq_iff {σ : ℝ} : 1 < Real.exp (σ ^ 2 / 2) ↔ σ ≠ 0 := by
  rw [Real.one_lt_exp_iff]
  constructor
  · intro h hσ
    rw [hσ] at h
    norm_num at h
  · intro hσ
    positivity

/-- `k = exp(σ²/2) > 1` for `σ ≠ 0`. -/
theorem one_lt_exp_half_sq {σ : ℝ} (hσ : σ ≠ 0) : 1 < Real.exp (σ ^ 2 / 2) :=
  one_lt_exp_half_sq_iff.mpr hσ

/-- The inflation factor `exp(σ²/2)` is strictly increasing in the dispersion `σ ≥ 0`
(the note: "the arithmetic collapse inflates with `sigma` **at fixed geometric centre**"). -/
theorem exp_half_sq_strictMonoOn :
    StrictMonoOn (fun σ : ℝ => Real.exp (σ ^ 2 / 2)) (Set.Ici 0) := by
  intro a ha b _ hab
  have ha0 : (0 : ℝ) ≤ a := ha
  simp only
  rw [Real.exp_lt_exp]
  nlinarith

/-- For any real `σ` and `k ≥ 1`: `exp(σ²/2) = k` iff `|σ| = √(2 ln k)`. -/
theorem exp_half_sq_eq_iff_abs {σ k : ℝ} (hk : 1 ≤ k) :
    Real.exp (σ ^ 2 / 2) = k ↔ |σ| = Real.sqrt (2 * Real.log k) := by
  have hk0 : 0 < k := lt_of_lt_of_le one_pos hk
  have hlog : 0 ≤ 2 * Real.log k := by
    have := Real.log_nonneg hk
    linarith
  constructor
  · intro h
    have h2 : σ ^ 2 / 2 = Real.log k := by rw [← h, Real.log_exp]
    have h3 : 2 * Real.log k = σ ^ 2 := by linarith
    rw [h3, Real.sqrt_sq_eq_abs]
  · intro h
    have h2 : σ ^ 2 = 2 * Real.log k := by
      rw [← sq_abs, h, Real.sq_sqrt hlog]
    rw [show σ ^ 2 / 2 = Real.log k by linarith, Real.exp_log hk0]

/-- **T9 (ii), general inflation level.** For `σ ≥ 0` and `k ≥ 1`:
`exp(σ²/2) = k` if and only if `σ = √(2 ln k)`.
(`k ≥ 1` keeps `2 ln k ≥ 0`, so the square root is a genuine one; for `k < 1` the left side
has no solution.) -/
theorem exp_half_sq_eq_iff {σ k : ℝ} (hσ : 0 ≤ σ) (hk : 1 ≤ k) :
    Real.exp (σ ^ 2 / 2) = k ↔ σ = Real.sqrt (2 * Real.log k) := by
  rw [exp_half_sq_eq_iff_abs hk, abs_of_nonneg hσ]

/-- **T9 (ii), monotone reading, general level.** For `σ ≥ 0` and `k ≥ 1`:
`exp(σ²/2) ≤ k` if and only if `σ ≤ √(2 ln k)`. -/
theorem exp_half_sq_le_iff {σ k : ℝ} (hσ : 0 ≤ σ) (hk : 1 ≤ k) :
    Real.exp (σ ^ 2 / 2) ≤ k ↔ σ ≤ Real.sqrt (2 * Real.log k) := by
  have hk0 : 0 < k := lt_of_lt_of_le one_pos hk
  have hlog : 0 ≤ 2 * Real.log k := by
    have := Real.log_nonneg hk
    linarith
  rw [← Real.le_log_iff_exp_le hk0, Real.le_sqrt hσ hlog]
  constructor <;> intro h <;> linarith

/-- Strict monotone reading: for `σ ≥ 0` and `k ≥ 1`, `exp(σ²/2) < k` iff `σ < √(2 ln k)`. -/
theorem exp_half_sq_lt_iff {σ k : ℝ} (hσ : 0 ≤ σ) (hk : 1 ≤ k) :
    Real.exp (σ ^ 2 / 2) < k ↔ σ < Real.sqrt (2 * Real.log k) := by
  have hk0 : 0 < k := lt_of_lt_of_le one_pos hk
  rw [← Real.lt_log_iff_exp_lt hk0, Real.lt_sqrt hσ]
  constructor <;> intro h <;> linarith

/-- **T9 (ii) (the inflation is `1.4` exactly at `σ = √(2 ln 1.4)`).**
For `σ ≥ 0`: `exp(σ²/2) = 7/5` if and only if `σ = √(2·ln(7/5))`.

Formalises claim T9 (ii): "exp(σ²/2) = 1.4 exactly when σ = √(2·ln 1.4) for σ ≥ 0", i.e. the
project's "decisive threshold of σ = √(2 ln 1.4) = 0.820".

Changed vs target: nothing.  `1.4` is written as the rational `7/5`; the same statement with
the decimal literal is `exp_half_sq_eq_one_point_four_iff`, and the version for every real
`σ` (with `|σ|`) is `exp_half_sq_eq_iff_abs`. -/
theorem exp_half_sq_eq_seven_fifths_iff {σ : ℝ} (hσ : 0 ≤ σ) :
    Real.exp (σ ^ 2 / 2) = 7 / 5 ↔ σ = Real.sqrt (2 * Real.log (7 / 5)) :=
  exp_half_sq_eq_iff hσ (by norm_num)

/-- Non-vacuity of T9 (ii): the threshold itself is `≥ 0` and satisfies the equation. -/
example : Real.exp (Real.sqrt (2 * Real.log (7 / 5)) ^ 2 / 2) = 7 / 5 :=
  (exp_half_sq_eq_seven_fifths_iff (Real.sqrt_nonneg _)).mpr rfl

/-- T9 (ii) with the decimal literal `1.4`, verbatim as in the claim. -/
theorem exp_half_sq_eq_one_point_four_iff {σ : ℝ} (hσ : 0 ≤ σ) :
    Real.exp (σ ^ 2 / 2) = 1.4 ↔ σ = Real.sqrt (2 * Real.log 1.4) :=
  exp_half_sq_eq_iff hσ (by norm_num)

/-- **T9 (ii), monotone reading.** For `σ ≥ 0`: the inflation `exp(σ²/2)` is at most `1.4`
if and only if `σ ≤ √(2·ln(7/5))`. -/
theorem exp_half_sq_le_seven_fifths_iff {σ : ℝ} (hσ : 0 ≤ σ) :
    Real.exp (σ ^ 2 / 2) ≤ 7 / 5 ↔ σ ≤ Real.sqrt (2 * Real.log (7 / 5)) :=
  exp_half_sq_le_iff hσ (by norm_num)

/-- Strict monotone reading: for `σ ≥ 0`, `exp(σ²/2) < 1.4` iff `σ < √(2·ln(7/5))`. -/
theorem exp_half_sq_lt_seven_fifths_iff {σ : ℝ} (hσ : 0 ≤ σ) :
    Real.exp (σ ^ 2 / 2) < 7 / 5 ↔ σ < Real.sqrt (2 * Real.log (7 / 5)) :=
  exp_half_sq_lt_iff hσ (by norm_num)

/-- `0.33645 < ln 1.4` (from the Taylor polynomial of `exp` of degree 6 with remainder). -/
theorem log_seven_fifths_gt : (6729 / 20000 : ℝ) < Real.log (7 / 5) := by
  rw [Real.lt_log_iff_exp_lt (by norm_num)]
  have h := Real.exp_bound' (x := (6729 / 20000 : ℝ)) (by norm_num) (by norm_num)
    (n := 7) (by norm_num)
  refine lt_of_le_of_lt h ?_
  norm_num [Finset.sum_range_succ, Nat.factorial]

/-- `ln 1.4 < 0.3365` (from the Taylor polynomial of `exp` of degree 6). -/
theorem log_seven_fifths_lt : Real.log (7 / 5) < (673 / 2000 : ℝ) := by
  rw [Real.log_lt_iff_lt_exp (by norm_num)]
  have h := Real.sum_le_exp_of_nonneg (x := (673 / 2000 : ℝ)) (by norm_num) 7
  refine lt_of_lt_of_le ?_ h
  norm_num [Finset.sum_range_succ, Nat.factorial]

/-- `0.8203 < √(2 ln 1.4)`. -/
theorem sqrt_two_log_seven_fifths_gt : (0.8203 : ℝ) < Real.sqrt (2 * Real.log (7 / 5)) := by
  rw [Real.lt_sqrt (by norm_num)]
  have := log_seven_fifths_gt
  norm_num at this ⊢
  linarith

/-- `√(2 ln 1.4) < 0.8204`. -/
theorem sqrt_two_log_seven_fifths_lt : Real.sqrt (2 * Real.log (7 / 5)) < (0.8204 : ℝ) := by
  rw [Real.sqrt_lt' (by norm_num)]
  have := log_seven_fifths_lt
  norm_num at this ⊢
  linarith

/-- **T9 (ii), numeric value.** `0.82 < √(2 ln 1.4) < 0.821`. -/
theorem sqrt_two_log_seven_fifths_enclosure :
    (0.82 : ℝ) < Real.sqrt (2 * Real.log (7 / 5)) ∧
      Real.sqrt (2 * Real.log (7 / 5)) < (0.821 : ℝ) :=
  ⟨lt_trans (by norm_num) sqrt_two_log_seven_fifths_gt,
    lt_trans sqrt_two_log_seven_fifths_lt (by norm_num)⟩

/-- The quoted value "σ = √(2 ln 1.4) = 0.820" is correct to three decimals:
`|√(2 ln 1.4) − 0.820| < 0.0005`. -/
theorem sqrt_two_log_seven_fifths_approx :
    |Real.sqrt (2 * Real.log (7 / 5)) - (0.820 : ℝ)| < (0.0005 : ℝ) := by
  have h1 := sqrt_two_log_seven_fifths_gt
  have h2 := sqrt_two_log_seven_fifths_lt
  generalize Real.sqrt (2 * Real.log (7 / 5)) = s at h1 h2 ⊢
  rw [abs_lt]
  constructor <;> norm_num at h1 h2 ⊢ <;> linarith

/-- Non-vacuity of the monotone reading, below the threshold: at `σ = 0.21` the inflation is
below `1.4`. -/
example : Real.exp ((0.21 : ℝ) ^ 2 / 2) < 7 / 5 :=
  (exp_half_sq_lt_seven_fifths_iff (by norm_num)).mpr
    (lt_trans (by norm_num) sqrt_two_log_seven_fifths_gt)

/-- Non-vacuity of the monotone reading, above the threshold: at `σ = 1` the inflation
exceeds `1.4`. -/
example : (7 / 5 : ℝ) < Real.exp ((1 : ℝ) ^ 2 / 2) := by
  have h : Real.sqrt (2 * Real.log (7 / 5)) < 1 :=
    lt_trans sqrt_two_log_seven_fifths_lt (by norm_num)
  refine not_le.mp fun hle => ?_
  have h1 := (exp_half_sq_le_seven_fifths_iff zero_le_one).mp hle
  linarith

/-! ## (iii) What the inflation does to a pass/fail verdict

The band is `[C(1−b), C(1+b)]`.  A value is *below* the band if it is `< C(1−b)`, *inside*
(`InBand`) if it lies in the closed interval, *above* if it is `> C(1+b)`.  The geometric
centre is `G > 0` and the arithmetic value is `A = k·G` with inflation `k > 1`.  For a band
with `0 < C`, `0 ≤ b < 1` the complete table of what can happen is (`inflation_table`):

| `G` \ `A` | below      | inside                         | above                        |
|-----------|------------|--------------------------------|------------------------------|
| below     | possible   | **manufactured**: every `k`    | iff `1 + b < k(1 − b)`       |
| inside    | impossible | iff `k(1 − b) ≤ 1 + b`         | **destroyed**: every `k`     |
| above     | impossible | impossible                     | possible (and forced)        |

("every `k`": possible for every `k > 1`; "iff ...": possible exactly for those `k`.)

Row "below": `below_below_possible`, `manufactured_pass_possible`, `overshoot_possible_iff`.
Row "inside": `below_band_of_arith_below`, `pass_can_survive_iff`, `destroyed_pass_possible`.
Row "above": `above_band_stays_above`, `above_above_possible`.  The verdicts of the two values
therefore differ in exactly two ways (`verdicts_differ_iff`), and exactly for the geometric
centres in two strips, one below each edge of the band (`verdicts_differ_iff_strips`). -/

/-- `InBand C b v`: the value `v` passes, i.e. lies in the closed band `[C(1−b), C(1+b)]`. -/
def InBand (C b v : ℝ) : Prop :=
  C * (1 - b) ≤ v ∧ v ≤ C * (1 + b)

/-- `InBand` unfolded. -/
theorem inBand_iff {C b v : ℝ} : InBand C b v ↔ C * (1 - b) ≤ v ∧ v ≤ C * (1 + b) :=
  Iff.rfl

/-- For a positive reference value, "inside the band" is "relative error at most `b`":
`InBand C b v ↔ |v / C − 1| ≤ b`. -/
theorem inBand_iff_abs_rel_err {C b v : ℝ} (hC : 0 < C) : InBand C b v ↔ |v / C - 1| ≤ b := by
  rw [abs_le, InBand]
  constructor
  · rintro ⟨h1, h2⟩
    constructor
    · rw [le_sub_iff_add_le, le_div_iff₀ hC]
      linarith
    · rw [sub_le_iff_le_add, div_le_iff₀ hC]
      linarith
  · rintro ⟨h1, h2⟩
    rw [le_sub_iff_add_le, le_div_iff₀ hC] at h1
    rw [sub_le_iff_le_add, div_le_iff₀ hC] at h2
    constructor <;> linarith

/-- **T9 (iii) (the value bias is one-directional).** With `G > 0` and `k > 1` the arithmetic
value `A = k·G` is strictly above the geometric centre `G`.

Formalises "while A ≥ G always; so the value bias is one-directional".  (Under the claim's
`k > 1` the inequality is strict; for the poolers of an actual field, where `k ≥ 1`, it is
`geoPool_le_arithPool`.) -/
theorem lt_inflated {G k : ℝ} (hG : 0 < G) (hk : 1 < k) : G < k * G :=
  lt_mul_of_one_lt_left hG hk

/-- Non-vacuity: `G = 2`, `k = 3/2`. -/
example : (2 : ℝ) < 3 / 2 * 2 :=
  lt_inflated (by norm_num) (by norm_num)

/-- Exact condition for a manufactured pass.  For an inflation `k > 1`, a geometric centre
`G > 0` below the band with `k·G` inside the band exists if and only if the band is nonempty
and its lower edge is positive.  (No other assumption on `C` and `b`.) -/
theorem manufactured_pass_possible_iff {C b k : ℝ} (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 - b) ≤ k * G ∧ k * G ≤ C * (1 + b)) ↔
      0 < C * (1 - b) ∧ C * (1 - b) ≤ C * (1 + b) := by
  have hk0 : 0 < k := by linarith
  constructor
  · rintro ⟨G, hG, h1, h2, h3⟩
    exact ⟨hG.trans h1, h2.trans h3⟩
  · rintro ⟨hl, hlu⟩
    have e : k * (C * (1 - b) / k) = C * (1 - b) := by field_simp
    exact ⟨C * (1 - b) / k, div_pos hl hk0, div_lt_self hl hk, e.ge, e.le.trans hlu⟩

/-- Exact condition for a destroyed pass.  For an inflation `k > 1`, a geometric centre
`G > 0` inside the band with `k·G` above the band exists if and only if the band is nonempty
and its upper edge is positive.  (No other assumption on `C` and `b`.) -/
theorem destroyed_pass_possible_iff {C b k : ℝ} (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ C * (1 - b) ≤ G ∧ G ≤ C * (1 + b) ∧ C * (1 + b) < k * G) ↔
      0 < C * (1 + b) ∧ C * (1 - b) ≤ C * (1 + b) := by
  constructor
  · rintro ⟨G, hG, h1, h2, _⟩
    exact ⟨hG.trans_le h2, h1.trans h2⟩
  · rintro ⟨hu, hlu⟩
    exact ⟨C * (1 + b), hu, hlu, le_rfl, lt_inflated hu hk⟩

/-- Why a band narrower than ±100% (a positive lower edge) is assumed for the manufactured
half: for `C = 1`, `b = 1` the band is `[0, 2]`, no positive geometric centre lies below it,
and no inflation `k > 1` can manufacture a pass.  So the claim's sentence, read without any
restriction on `b`, would be false. -/
example (k : ℝ) (hk : 1 < k) :
    ¬ ∃ G : ℝ, 0 < G ∧ G < 1 * (1 - 1) ∧ 1 * (1 - 1) ≤ k * G ∧ k * G ≤ 1 * (1 + 1) := by
  rw [manufactured_pass_possible_iff hk]
  norm_num

/-- Why a nonempty band (`b ≥ 0` for `C > 0`) is assumed for the destroyed half: for `C = 1`,
`b = -1/2` the "band" `[3/2, 1/2]` is empty, so there is no pass to destroy. -/
example (k : ℝ) (hk : 1 < k) :
    ¬ ∃ G : ℝ, 0 < G ∧ 1 * (1 - (-1 / 2)) ≤ G ∧ G ≤ 1 * (1 + (-1 / 2)) ∧
      1 * (1 + (-1 / 2)) < k * G := by
  rw [destroyed_pass_possible_iff hk]
  norm_num

/-- **T9 (iii) (a manufactured pass is possible for every `k > 1`).**
For a band with `0 < C`, `0 ≤ b < 1` and every inflation `k > 1` there is a geometric centre
`G > 0` *below* the band whose arithmetic value `k·G` is *inside* the band.

Formalises "a "manufactured pass" (G below the band, A inside) ... possible for every k > 1"
and the note's "below the band that inflation manufactures passes".

Changed vs target: the claim's sentence leaves the ranges of `C` and `b` implicit; `0 < C`
and `0 ≤ b < 1` are assumed here.  `0 < C` and `b < 1` make the lower edge `C(1−b)` positive;
without a positive lower edge no positive centre lies below the band and the statement is
false (`manufactured_pass_possible_iff` is the exact condition). -/
theorem manufactured_pass_possible {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1)
    (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 - b) ≤ k * G ∧ k * G ≤ C * (1 + b) :=
  (manufactured_pass_possible_iff hk).mpr ⟨mul_pos hC (by linarith), by nlinarith⟩

/-- Non-vacuity: `C = 1`, `b = 2/5`, `k = 3/2`, every hypothesis discharged. -/
example :
    ∃ G : ℝ, 0 < G ∧ G < 1 * (1 - 2 / 5) ∧ 1 * (1 - 2 / 5) ≤ 3 / 2 * G ∧
      3 / 2 * G ≤ 1 * (1 + 2 / 5) :=
  manufactured_pass_possible one_pos (by norm_num) (by norm_num) (by norm_num)

/-- **T9 (iii) (a destroyed pass is possible for every `k > 1`).**
For a band with `0 < C`, `0 ≤ b` and every inflation `k > 1` there is a geometric centre
`G > 0` *inside* the band whose arithmetic value `k·G` is *above* the band.

Formalises "a "destroyed pass" (G inside, A above) ... possible for every k > 1" and the
note's "*inside* it the same inflation carries the estimate out the top and **destroys**
them".

Changed vs target: the claim's sentence leaves the ranges of `C` and `b` implicit; `0 < C`
and `0 ≤ b` are assumed here (`b < 1` is not needed for this half).  The exact condition is
`destroyed_pass_possible_iff`: the band must be nonempty with a positive upper edge. -/
theorem destroyed_pass_possible {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ C * (1 - b) ≤ G ∧ G ≤ C * (1 + b) ∧ C * (1 + b) < k * G :=
  (destroyed_pass_possible_iff hk).mpr ⟨mul_pos hC (by linarith), by nlinarith⟩

/-- Non-vacuity: `C = 1`, `b = 2/5`, `k = 3/2`, every hypothesis discharged. -/
example :
    ∃ G : ℝ, 0 < G ∧ 1 * (1 - 2 / 5) ≤ G ∧ G ≤ 1 * (1 + 2 / 5) ∧
      1 * (1 + 2 / 5) < 3 / 2 * G :=
  destroyed_pass_possible one_pos (by norm_num) (by norm_num)

/-- A manufactured pass with nothing on an edge: for `0 < C`, `0 < b < 1`, `k > 1` there is
`G > 0` strictly below the band with `k·G` strictly inside it.  (So the existence in
`manufactured_pass_possible` does not rely on the band being closed.) -/
theorem manufactured_pass_interior {C b k : ℝ} (hC : 0 < C) (hb0 : 0 < b) (hb1 : b < 1)
    (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 - b) < k * G ∧ k * G < C * (1 + b) := by
  have hk0 : 0 < k := by linarith
  have hl : 0 < C * (1 - b) := mul_pos hC (by linarith)
  have hlu : C * (1 - b) < C * (1 + b) := by nlinarith
  obtain ⟨G, hG1, hG2⟩ := exists_between
    (lt_min (div_lt_self hl hk) (div_lt_div_of_pos_right hlu hk0))
  refine ⟨G, (div_pos hl hk0).trans hG1, hG2.trans_le (min_le_left _ _), ?_, ?_⟩
  · exact (div_lt_iff₀' hk0).mp hG1
  · exact (lt_div_iff₀' hk0).mp (hG2.trans_le (min_le_right _ _))

/-- A destroyed pass with nothing on an edge: for `0 < C`, `0 < b`, `k > 1` there is `G > 0`
strictly inside the band with `k·G` strictly above it (witness `G = C(1 + b/k)`). -/
theorem destroyed_pass_interior {C b k : ℝ} (hC : 0 < C) (hb0 : 0 < b) (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ C * (1 - b) < G ∧ G < C * (1 + b) ∧ C * (1 + b) < k * G := by
  have hk0 : 0 < k := by linarith
  have hbk : b / k < b := div_lt_self hb0 hk
  have hbk0 : 0 < b / k := div_pos hb0 hk0
  have e : k * (C * (1 + b / k)) = C * (k + b) := by field_simp
  refine ⟨C * (1 + b / k), mul_pos hC (by linarith), ?_, ?_, ?_⟩
  · nlinarith
  · nlinarith
  · rw [e]
    nlinarith

/-- **T9 (iii) (the value bias is one-directional, the pass/fail effect is not).**
Band `[C(1−b), C(1+b)]` with `0 < C`, `0 < b < 1`; inflation `k > 1`; arithmetic value
`A = k·G`.  Then
1. some geometric centre `G > 0` lies below the band while `A` is inside (a manufactured
   pass),
2. some geometric centre `G > 0` lies inside the band while `A` is above (a destroyed pass),
3. and `A > G` for every `G > 0`.

Formalises claim T9 (iii): "With band [C(1−b), C(1+b)], geometric centre G > 0 and arithmetic
value A = k·G, k > 1: a "manufactured pass" (G below the band, A inside) and a "destroyed
pass" (G inside, A above) are both possible for every k > 1, while A ≥ G always; so the value
bias is one-directional and the pass/fail effect is not."  It is the deductive content of the
note's corrected headline: "The arithmetic collapse multiplies by `exp(σ²/2)`; below the band
that inflation manufactures passes, but *inside* it the same inflation carries the estimate
out the top and **destroys** them."

Changed vs target: the claim's sentence leaves the ranges of `C` and `b` implicit; `0 < C`
and `0 < b < 1` (a positive reference value and a band narrower than ±100%) are assumed here.
Some such assumption is needed: part 1 holds exactly when the band is nonempty with a positive
lower edge (`manufactured_pass_possible_iff`), part 2 exactly when it is nonempty with a
positive upper edge (`destroyed_pass_possible_iff`).  The witnesses may be taken with nothing
on an edge of the band (`manufactured_pass_interior`, `destroyed_pass_interior`), so the
statement does not depend on the band being closed. -/
theorem pass_fail_effect_not_one_directional {C b k : ℝ} (hC : 0 < C) (hb0 : 0 < b)
    (hb1 : b < 1) (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 - b) ≤ k * G ∧ k * G ≤ C * (1 + b)) ∧
    (∃ G : ℝ, 0 < G ∧ C * (1 - b) ≤ G ∧ G ≤ C * (1 + b) ∧ C * (1 + b) < k * G) ∧
    (∀ G : ℝ, 0 < G → G < k * G) :=
  ⟨manufactured_pass_possible hC hb0.le hb1 hk, destroyed_pass_possible hC hb0.le hk,
    fun _ hG => lt_inflated hG hk⟩

/-- Non-vacuity of T9 (iii): the theorem at `C = 1`, `b = 2/5`, `k = 3/2`, every hypothesis
discharged. -/
example :
    (∃ G : ℝ, 0 < G ∧ G < 1 * (1 - 2 / 5) ∧ 1 * (1 - 2 / 5) ≤ 3 / 2 * G ∧
        3 / 2 * G ≤ 1 * (1 + 2 / 5)) ∧
    (∃ G : ℝ, 0 < G ∧ 1 * (1 - 2 / 5) ≤ G ∧ G ≤ 1 * (1 + 2 / 5) ∧
        1 * (1 + 2 / 5) < 3 / 2 * G) ∧
    (∀ G : ℝ, 0 < G → G < 3 / 2 * G) :=
  pass_fail_effect_not_one_directional one_pos (by norm_num) (by norm_num) (by norm_num)

/-- Explicit numbers behind the previous example (`C = 1`, `b = 2/5`, `k = 3/2`): the centre
`G = 1/2` is below `0.6` and `A = 3/4` is inside `[0.6, 1.4]` (manufactured); the centre
`G = 1` is inside and `A = 3/2` is above `1.4` (destroyed). -/
example :
    ((1 / 2 : ℝ) < 1 * (1 - 2 / 5) ∧ InBand 1 (2 / 5) (3 / 2 * (1 / 2 : ℝ))) ∧
    (InBand 1 (2 / 5) (1 : ℝ) ∧ (1 : ℝ) * (1 + 2 / 5) < 3 / 2 * 1) := by
  unfold InBand
  norm_num

/-! ### The impossible directions -/

/-- **T9 (iii), impossible direction 1.** The inflation never turns an above-the-band
geometric centre into a pass: if `G` is above the band then so is `A = k·G`. -/
theorem above_band_stays_above {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k)
    (h : C * (1 + b) < G) : C * (1 + b) < k * G :=
  h.trans (lt_inflated hG hk)

/-- Non-vacuity: `C = 1`, `b = 2/5`, `G = 2` (above `1.4`), `k = 3/2`. -/
example : (1 : ℝ) * (1 + 2 / 5) < 3 / 2 * 2 :=
  above_band_stays_above (by norm_num) (by norm_num) (by norm_num)

/-- Impossible direction 1, as a verdict: an above-the-band centre is failed by the
arithmetic value too. -/
theorem not_inBand_of_above_band {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k)
    (h : C * (1 + b) < G) : ¬ InBand C b (k * G) :=
  fun hA => absurd hA.2 (not_le.mpr (above_band_stays_above hG hk h))

/-- **T9 (iii), impossible direction 2.** The inflation never pushes a value below the band:
if `A = k·G` is below the band then so is `G`. -/
theorem below_band_of_arith_below {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k)
    (h : k * G < C * (1 - b)) : G < C * (1 - b) :=
  (lt_inflated hG hk).trans h

/-- Non-vacuity: `C = 1`, `b = 2/5`, `G = 1/3`, `k = 3/2` (`A = 1/2` is below `0.6`). -/
example : (1 / 3 : ℝ) < 1 * (1 - 2 / 5) :=
  below_band_of_arith_below (k := 3 / 2) (by norm_num) (by norm_num) (by norm_num)

/-- The comparison of two verdicts when one value is at most the other (`G ≤ A`): the
verdicts differ exactly when `G` is below the band and `A` inside, or `G` inside and `A`
above. -/
theorem verdicts_differ_iff_of_le {C b G A : ℝ} (hGA : G ≤ A) :
    ¬ (InBand C b G ↔ InBand C b A) ↔
      (G < C * (1 - b) ∧ InBand C b A) ∨ (InBand C b G ∧ C * (1 + b) < A) := by
  constructor
  · intro h
    by_cases hG : InBand C b G
    · right
      refine ⟨hG, ?_⟩
      by_contra! hA
      exact h ⟨fun _ => ⟨hG.1.trans hGA, hA⟩, fun _ => hG⟩
    · left
      have hA : InBand C b A := by
        by_contra hA
        exact h ⟨fun g => absurd g hG, fun a => absurd a hA⟩
      refine ⟨?_, hA⟩
      by_contra! hl
      exact hG ⟨hl, hGA.trans hA.2⟩
  · rintro (⟨hl, hA⟩ | ⟨hG, hu⟩) hiff
    · exact absurd (hiff.mpr hA).1 (not_le.mpr hl)
    · exact absurd (hiff.mp hG).2 (not_le.mpr hu)

/-- **T9 (iii), classification.** With `G > 0` and `k > 1`, the geometric verdict and the
arithmetic verdict differ in exactly two ways: a manufactured pass (`G` below the band,
`A = k·G` inside) or a destroyed pass (`G` inside, `A` above).  In particular a pass is never
destroyed downward and never manufactured from above. -/
theorem verdicts_differ_iff {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k) :
    ¬ (InBand C b G ↔ InBand C b (k * G)) ↔
      (G < C * (1 - b) ∧ InBand C b (k * G)) ∨ (InBand C b G ∧ C * (1 + b) < k * G) :=
  verdicts_differ_iff_of_le (lt_inflated hG hk).le

/-- Non-vacuity of the classification: at `C = 1`, `b = 2/5`, `k = 3/2`, `G = 1/2` the two
verdicts differ (a manufactured pass: `1/2 < 0.6` and `3/4 ∈ [0.6, 1.4]`). -/
example : ¬ (InBand 1 (2 / 5) (1 / 2 : ℝ) ↔ InBand 1 (2 / 5) (3 / 2 * (1 / 2 : ℝ))) :=
  (verdicts_differ_iff (by norm_num) (by norm_num)).mpr
    (Or.inl ⟨by norm_num, by unfold InBand; norm_num⟩)

/-- The arithmetic value `A = k·G` of a geometric centre `G > 0` passes exactly when the
inflation lies in the window `C(1−b)/G ≤ k ≤ C(1+b)/G`. -/
theorem arith_inBand_iff_inflation_window {C b G k : ℝ} (hG : 0 < G) :
    InBand C b (k * G) ↔ C * (1 - b) / G ≤ k ∧ k ≤ C * (1 + b) / G := by
  rw [InBand, div_le_iff₀ hG, le_div_iff₀ hG]

/-- Non-vacuity: `C = 1`, `b = 2/5`, `G = 1/2`, `k = 3/2` (the window is `[1.2, 2.8]`). -/
example :
    InBand 1 (2 / 5) (3 / 2 * (1 / 2 : ℝ)) ↔
      (1 : ℝ) * (1 - 2 / 5) / (1 / 2) ≤ 3 / 2 ∧ (3 / 2 : ℝ) ≤ 1 * (1 + 2 / 5) / (1 / 2) :=
  arith_inBand_iff_inflation_window (by norm_num)

/-- **T9 (iii), which centres are affected.** With `G > 0` and `k > 1`, the two verdicts
differ exactly for the geometric centres in two strips, one hanging below each edge of the
band:
* manufactured pass: `C(1−b)/k ≤ G < C(1−b)`, together with `G ≤ C(1+b)/k`,
* destroyed pass: `C(1+b)/k < G ≤ C(1+b)`, together with `C(1−b) ≤ G`.

Every other geometric centre keeps its verdict.  (For `C > 0` the two "together with"
conditions are automatic as long as the inflation does not exceed the ratio of the band
edges, `k(1−b) ≤ 1+b`; beyond it the destroyed strip is the whole band,
`every_pass_destroyed`.) -/
theorem verdicts_differ_iff_strips {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k) :
    ¬ (InBand C b G ↔ InBand C b (k * G)) ↔
      (C * (1 - b) / k ≤ G ∧ G < C * (1 - b) ∧ G ≤ C * (1 + b) / k) ∨
        (C * (1 - b) ≤ G ∧ C * (1 + b) / k < G ∧ G ≤ C * (1 + b)) := by
  have hk0 : 0 < k := by linarith
  rw [verdicts_differ_iff hG hk, InBand, InBand, div_le_iff₀' hk0, le_div_iff₀' hk0,
    div_lt_iff₀' hk0]
  constructor
  · rintro (⟨h1, h2, h3⟩ | ⟨⟨h1, h2⟩, h3⟩)
    · exact Or.inl ⟨h2, h1, h3⟩
    · exact Or.inr ⟨h1, h3, h2⟩
  · rintro (⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩)
    · exact Or.inl ⟨h2, h1, h3⟩
    · exact Or.inr ⟨⟨h1, h3⟩, h2⟩

/-- Non-vacuity of the strips: at `C = 1`, `b = 2/5`, `k = 3/2` the centre `G = 1` lies in the
destroyed strip `(14/15, 7/5]`, so its two verdicts differ. -/
example : ¬ (InBand 1 (2 / 5) (1 : ℝ) ↔ InBand 1 (2 / 5) (3 / 2 * (1 : ℝ))) :=
  (verdicts_differ_iff_strips one_pos (by norm_num)).mpr
    (Or.inr ⟨by norm_num, by norm_num, by norm_num⟩)

/-- A destroyed pass is always destroyed out of the top of the band. -/
theorem destroyed_only_upward {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k)
    (hGin : InBand C b G) (hA : ¬ InBand C b (k * G)) : C * (1 + b) < k * G := by
  rcases (verdicts_differ_iff hG hk).mp (fun h => hA (h.mp hGin)) with ⟨hl, _⟩ | ⟨_, hu⟩
  · exact absurd hGin.1 (not_le.mpr hl)
  · exact hu

/-- A manufactured pass is always manufactured from below the band. -/
theorem manufactured_only_from_below {C b G k : ℝ} (hG : 0 < G) (hk : 1 < k)
    (hGout : ¬ InBand C b G) (hA : InBand C b (k * G)) : G < C * (1 - b) := by
  rcases (verdicts_differ_iff hG hk).mp (fun h => hGout (h.mpr hA)) with ⟨hl, _⟩ | ⟨hGin, _⟩
  · exact hl
  · exact absurd hGin hGout

/-- The pass/fail effect in verdict form: for `0 < C`, `0 < b < 1`, `k > 1` the inflation
turns some fail into a pass and some pass into a fail. -/
theorem verdict_changes_both_ways {C b k : ℝ} (hC : 0 < C) (hb0 : 0 < b) (hb1 : b < 1)
    (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ ¬ InBand C b G ∧ InBand C b (k * G)) ∧
    (∃ G : ℝ, 0 < G ∧ InBand C b G ∧ ¬ InBand C b (k * G)) := by
  obtain ⟨G₁, hG₁, h1, h2, h3⟩ := manufactured_pass_possible hC hb0.le hb1 hk
  obtain ⟨G₂, hG₂, h4, h5, h6⟩ := destroyed_pass_possible hC hb0.le hk
  exact ⟨⟨G₁, hG₁, fun h => absurd h.1 (not_le.mpr h1), h2, h3⟩,
    ⟨G₂, hG₂, ⟨h4, h5⟩, fun h => absurd h.2 (not_le.mpr h6)⟩⟩

/-! ### The entries of the table that depend on the size of `k`, and the complete table -/

/-- A geometric pass can survive the inflation `k ≥ 1` (some geometric centre `G > 0` inside
the band has `A = k·G` inside the band too) if and only if `k(1 − b) ≤ 1 + b`; for `b < 1`
this says that the inflation does not exceed the ratio `(1+b)/(1−b)` of the band edges. -/
theorem pass_can_survive_iff {C b k : ℝ} (hC : 0 < C) (hk : 1 ≤ k) :
    (∃ G : ℝ, 0 < G ∧ InBand C b G ∧ InBand C b (k * G)) ↔ k * (1 - b) ≤ 1 + b := by
  have hk0 : 0 < k := by linarith
  constructor
  · rintro ⟨G, _, ⟨h1, _⟩, ⟨_, h4⟩⟩
    have h5 : k * (C * (1 - b)) ≤ k * G := mul_le_mul_of_nonneg_left h1 hk0.le
    have h6 : C * (k * (1 - b)) ≤ C * (1 + b) := by linarith
    exact le_of_mul_le_mul_left h6 hC
  · intro h
    have hb : 0 ≤ b := by
      by_contra! hb
      nlinarith [mul_nonneg (sub_nonneg.mpr hk) (neg_nonneg.mpr hb.le)]
    have hu : 0 < C * (1 + b) := mul_pos hC (by linarith)
    have e : k * (C * (1 + b) / k) = C * (1 + b) := by field_simp
    have hlu : C * (1 - b) ≤ C * (1 + b) := by nlinarith
    refine ⟨C * (1 + b) / k, div_pos hu hk0, ⟨?_, div_le_self hu.le hk⟩, ?_⟩
    · rw [le_div_iff₀ hk0]
      have := mul_le_mul_of_nonneg_left h hC.le
      linarith
    · rw [e]
      exact ⟨hlu, le_rfl⟩

/-- If the inflation exceeds the ratio of the band edges, `1 + b < k(1 − b)`, then every
geometric pass is destroyed: `G` inside the band forces `A = k·G` above it. -/
theorem every_pass_destroyed {C b G k : ℝ} (hC : 0 < C) (hk : 1 < k)
    (hwide : 1 + b < k * (1 - b)) (hG : InBand C b G) : C * (1 + b) < k * G := by
  have hk0 : 0 < k := by linarith
  have h5 : k * (C * (1 - b)) ≤ k * G := mul_le_mul_of_nonneg_left hG.1 hk0.le
  have h6 : C * (1 + b) < C * (k * (1 - b)) := mul_lt_mul_of_pos_left hwide hC
  linarith

/-- Overshoot (`G` below the band, `A = k·G` above it: a fail that stays a fail but changes
side) is possible if and only if `1 + b < k(1 − b)`. -/
theorem overshoot_possible_iff {C b k : ℝ} (hC : 0 < C) (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 + b) < k * G) ↔ 1 + b < k * (1 - b) := by
  have hk0 : 0 < k := by linarith
  constructor
  · rintro ⟨G, _, h1, h2⟩
    have h3 : k * G < k * (C * (1 - b)) := mul_lt_mul_of_pos_left h1 hk0
    have h4 : C * (1 + b) < C * (k * (1 - b)) := by linarith
    exact lt_of_mul_lt_mul_left h4 hC.le
  · intro h
    have hb1 : 0 < 1 - b := by
      by_contra! hb1
      nlinarith [mul_nonneg hk0.le (neg_nonneg.mpr hb1)]
    have hlt : C * (1 + b) / k < C * (1 - b) := by
      rw [div_lt_iff₀' hk0]
      have := mul_lt_mul_of_pos_left h hC
      linarith
    obtain ⟨G, hG1, hG2⟩ := exists_between (max_lt (mul_pos hC hb1) hlt)
    refine ⟨G, (le_max_left _ _).trans_lt hG1, hG2, ?_⟩
    exact (div_lt_iff₀' hk0).mp ((le_max_right _ _).trans_lt hG1)

/-- Table entry below/below: if the lower edge of the band is positive, some geometric centre
`G > 0` below the band has `k·G` below the band as well. -/
theorem below_below_possible {C b k : ℝ} (hl : 0 < C * (1 - b)) (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ k * G < C * (1 - b) := by
  have hk0 : 0 < k := by linarith
  have e : k * (C * (1 - b) / (2 * k)) = C * (1 - b) / 2 := by field_simp
  refine ⟨C * (1 - b) / (2 * k), by positivity, div_lt_self hl (by linarith), ?_⟩
  rw [e]
  linarith

/-- Table entry above/above: some geometric centre `G > 0` above the band has `k·G` above the
band (and by `above_band_stays_above` every centre above the band does). -/
theorem above_above_possible (C b : ℝ) {k : ℝ} (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ C * (1 + b) < G ∧ C * (1 + b) < k * G := by
  have hG : 0 < max (C * (1 + b)) 0 + 1 := by
    have := le_max_right (C * (1 + b)) 0
    linarith
  have h : C * (1 + b) < max (C * (1 + b)) 0 + 1 := by
    have := le_max_left (C * (1 + b)) 0
    linarith
  exact ⟨_, hG, h, above_band_stays_above hG hk h⟩

/-- **T9 (iii), the complete table.** Band `[C(1−b), C(1+b)]` with `0 < C`, `0 ≤ b < 1`,
inflation `k > 1`, arithmetic value `A = k·G`.  For each position of the geometric centre
`G > 0` (below / inside / above the band) and each position of `A`, the nine statements say
whether some `G` realises that combination:

* `G` below:  `A` below — yes;  `A` inside — yes (manufactured pass);
  `A` above — exactly when `1 + b < k(1 − b)`.
* `G` inside: `A` below — never;  `A` inside — exactly when `k(1 − b) ≤ 1 + b`;
  `A` above — yes (destroyed pass).
* `G` above:  `A` below — never;  `A` inside — never;  `A` above — yes.

This states precisely what the inflation can and cannot do: it can turn a fail into a pass
only from below the band, and a pass into a fail only out of the top. -/
theorem inflation_table {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1) (hk : 1 < k) :
    -- row "G below the band"
    (∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ k * G < C * (1 - b)) ∧
    (∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ InBand C b (k * G)) ∧
    ((∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 + b) < k * G) ↔ 1 + b < k * (1 - b)) ∧
    -- row "G inside the band"
    (¬ ∃ G : ℝ, 0 < G ∧ InBand C b G ∧ k * G < C * (1 - b)) ∧
    ((∃ G : ℝ, 0 < G ∧ InBand C b G ∧ InBand C b (k * G)) ↔ k * (1 - b) ≤ 1 + b) ∧
    (∃ G : ℝ, 0 < G ∧ InBand C b G ∧ C * (1 + b) < k * G) ∧
    -- row "G above the band"
    (¬ ∃ G : ℝ, 0 < G ∧ C * (1 + b) < G ∧ k * G < C * (1 - b)) ∧
    (¬ ∃ G : ℝ, 0 < G ∧ C * (1 + b) < G ∧ InBand C b (k * G)) ∧
    (∃ G : ℝ, 0 < G ∧ C * (1 + b) < G ∧ C * (1 + b) < k * G) := by
  have hl : 0 < C * (1 - b) := mul_pos hC (by linarith)
  have hlu : C * (1 - b) ≤ C * (1 + b) := by nlinarith
  refine ⟨below_below_possible hl hk, ?_, overshoot_possible_iff hC hk, ?_,
    pass_can_survive_iff hC hk.le, ?_, ?_, ?_, above_above_possible C b hk⟩
  · obtain ⟨G, hG, h1, h2, h3⟩ := manufactured_pass_possible hC hb0 hb1 hk
    exact ⟨G, hG, h1, h2, h3⟩
  · rintro ⟨G, hG, hin, h⟩
    exact absurd hin.1 (not_le.mpr (below_band_of_arith_below hG hk h))
  · obtain ⟨G, hG, h1, h2, h3⟩ := destroyed_pass_possible hC hb0 hk
    exact ⟨G, hG, ⟨h1, h2⟩, h3⟩
  · rintro ⟨G, hG, habove, h⟩
    have := above_band_stays_above hG hk habove
    linarith
  · rintro ⟨G, hG, habove, hin⟩
    exact not_inBand_of_above_band hG hk habove hin

/-- Non-vacuity of the table: `C = 1`, `b = 2/5`, `k = 3/2`, every hypothesis discharged.
(Here `k(1−b) = 9/10 ≤ 7/5 = 1+b`: a pass can survive and overshoot is impossible.) -/
example :
    (∃ G : ℝ, 0 < G ∧ G < 1 * (1 - 2 / 5) ∧ 3 / 2 * G < 1 * (1 - 2 / 5)) ∧
    (∃ G : ℝ, 0 < G ∧ G < 1 * (1 - 2 / 5) ∧ InBand 1 (2 / 5) (3 / 2 * G)) ∧
    ((∃ G : ℝ, 0 < G ∧ G < 1 * (1 - 2 / 5) ∧ 1 * (1 + 2 / 5) < 3 / 2 * G) ↔
      1 + 2 / 5 < (3 / 2 : ℝ) * (1 - 2 / 5)) ∧
    (¬ ∃ G : ℝ, 0 < G ∧ InBand 1 (2 / 5) G ∧ 3 / 2 * G < 1 * (1 - 2 / 5)) ∧
    ((∃ G : ℝ, 0 < G ∧ InBand 1 (2 / 5) G ∧ InBand 1 (2 / 5) (3 / 2 * G)) ↔
      (3 / 2 : ℝ) * (1 - 2 / 5) ≤ 1 + 2 / 5) ∧
    (∃ G : ℝ, 0 < G ∧ InBand 1 (2 / 5) G ∧ 1 * (1 + 2 / 5) < 3 / 2 * G) ∧
    (¬ ∃ G : ℝ, 0 < G ∧ 1 * (1 + 2 / 5) < G ∧ 3 / 2 * G < 1 * (1 - 2 / 5)) ∧
    (¬ ∃ G : ℝ, 0 < G ∧ 1 * (1 + 2 / 5) < G ∧ InBand 1 (2 / 5) (3 / 2 * G)) ∧
    (∃ G : ℝ, 0 < G ∧ 1 * (1 + 2 / 5) < G ∧ 1 * (1 + 2 / 5) < 3 / 2 * G) :=
  inflation_table one_pos (by norm_num) (by norm_num) (by norm_num)

/-! ### The same statements for the two poolers of an actual field -/

section Fields

variable {ι : Type*} [Fintype ι]

/-- For a positive field: if the geometric pooler is above the band, so is the arithmetic
pooler (the arithmetic collapse never rescues an above-the-band centre). -/
theorem arithPool_above_of_geoPool_above [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    {C b : ℝ} (h : C * (1 + b) < geoPool x) : C * (1 + b) < arithPool x :=
  h.trans_le (geoPool_le_arithPool hx)

/-- For a positive field: if the arithmetic pooler is below the band, so is the geometric
pooler. -/
theorem geoPool_below_of_arithPool_below [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    {C b : ℝ} (h : arithPool x < C * (1 - b)) : geoPool x < C * (1 - b) :=
  (geoPool_le_arithPool hx).trans_lt h

/-- **T9 (iii) for the poolers of a field.** For every positive field over a nonempty finite
index type and every band, the geometric and the arithmetic verdict differ in exactly two
ways: a manufactured pass (geometric pooler below the band, arithmetic pooler inside) or a
destroyed pass (geometric pooler inside, arithmetic pooler above). -/
theorem pooler_verdicts_differ_iff [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) (C b : ℝ) :
    ¬ (InBand C b (geoPool x) ↔ InBand C b (arithPool x)) ↔
      (geoPool x < C * (1 - b) ∧ InBand C b (arithPool x)) ∨
        (InBand C b (geoPool x) ∧ C * (1 + b) < arithPool x) :=
  verdicts_differ_iff_of_le (geoPool_le_arithPool hx)

/-- Every non-constant positive field has a level at which its pass is manufactured: for a
band with `0 < C`, `0 ≤ b < 1` there is `c > 0` such that the rescaled field `c·x` (same
shape, same inflation factor, `inflation_const_mul`) has its geometric pooler below the band
and its arithmetic pooler inside. -/
theorem manufactured_pass_any_shape [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    (hne : ∃ i j, x i ≠ x j) {C b : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1) :
    ∃ c : ℝ, 0 < c ∧ geoPool (fun i => c * x i) < C * (1 - b) ∧
      InBand C b (arithPool (fun i => c * x i)) := by
  have hk : 1 < inflation x := (one_lt_inflation_iff hx).mpr hne
  obtain ⟨G, hG, h1, h2, h3⟩ := manufactured_pass_possible hC hb0 hb1 hk
  have hg := geoPool_pos x
  have hc : 0 < G / geoPool x := div_pos hG hg
  have e1 : G / geoPool x * geoPool x = G := by field_simp
  have e2 : G / geoPool x * (inflation x * geoPool x) = inflation x * G := by field_simp
  refine ⟨G / geoPool x, hc, ?_, ?_⟩
  · rw [geoPool_const_mul hc hx, e1]
    exact h1
  · rw [arithPool_const_mul, arithPool_eq_inflation_mul_geoPool x, e2]
    exact ⟨h2, h3⟩

/-- Every non-constant positive field has a level at which its pass is destroyed: for a band
with `0 < C`, `0 ≤ b` there is `c > 0` such that the rescaled field `c·x` has its geometric
pooler inside the band and its arithmetic pooler above. -/
theorem destroyed_pass_any_shape [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    (hne : ∃ i j, x i ≠ x j) {C b : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) :
    ∃ c : ℝ, 0 < c ∧ InBand C b (geoPool (fun i => c * x i)) ∧
      C * (1 + b) < arithPool (fun i => c * x i) := by
  have hk : 1 < inflation x := (one_lt_inflation_iff hx).mpr hne
  obtain ⟨G, hG, h1, h2, h3⟩ := destroyed_pass_possible hC hb0 hk
  have hg := geoPool_pos x
  have hc : 0 < G / geoPool x := div_pos hG hg
  have e1 : G / geoPool x * geoPool x = G := by field_simp
  have e2 : G / geoPool x * (inflation x * geoPool x) = inflation x * G := by field_simp
  refine ⟨G / geoPool x, hc, ?_, ?_⟩
  · rw [geoPool_const_mul hc hx, e1]
    exact ⟨h1, h2⟩
  · rw [arithPool_const_mul, arithPool_eq_inflation_mul_geoPool x, e2]
    exact h3

/-- **T9 (iii) in pooler terms: one-directional value bias, two-directional pass/fail
effect.**  Let `x` be any positive per-cell field that is not constant, over a nonempty
finite index type, and let the band have `0 < C`, `0 < b < 1`.  Among the rescalings `c·x`,
`c > 0`, of that one field shape:
1. at some level the geometric pooler is below the band and the arithmetic pooler is inside
   (the arithmetic pooler manufactures a pass),
2. at some level the geometric pooler is inside the band and the arithmetic pooler is above
   (the arithmetic pooler destroys a pass),
3. at every level the arithmetic pooler is strictly above the geometric pooler.

This is claim T9 (iii) with `G`, `A` and `k` instantiated by the two poolers and the
inflation factor of an actual field: "a "manufactured pass" (G below the band, A inside) and
a "destroyed pass" (G inside, A above) are both possible ..., while A ≥ G always; so the
value bias is one-directional and the pass/fail effect is not." -/
theorem pooler_pass_fail_effect [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    (hne : ∃ i j, x i ≠ x j) {C b : ℝ} (hC : 0 < C) (hb0 : 0 < b) (hb1 : b < 1) :
    (∃ c : ℝ, 0 < c ∧ geoPool (fun i => c * x i) < C * (1 - b) ∧
        InBand C b (arithPool (fun i => c * x i))) ∧
    (∃ c : ℝ, 0 < c ∧ InBand C b (geoPool (fun i => c * x i)) ∧
        C * (1 + b) < arithPool (fun i => c * x i)) ∧
    (∀ c : ℝ, 0 < c → geoPool (fun i => c * x i) < arithPool (fun i => c * x i)) := by
  refine ⟨manufactured_pass_any_shape hx hne hC hb0.le hb1,
    destroyed_pass_any_shape hx hne hC hb0.le, fun c hc => ?_⟩
  obtain ⟨i, j, hij⟩ := hne
  exact geoPool_lt_arithPool (fun i => mul_pos hc (hx i))
    ⟨i, j, fun h => hij (mul_left_cancel₀ hc.ne' h)⟩

end Fields

/-- Non-vacuity of T9 (iii) in pooler terms: the theorem applied to the two-cell field
`(1, 4)` and the band `[0.6, 1.4]` (`C = 1`, `b = 2/5`), every hypothesis discharged. -/
example :
    (∃ c : ℝ, 0 < c ∧ geoPool (fun i => c * ![(1 : ℝ), 4] i) < 1 * (1 - 2 / 5) ∧
        InBand 1 (2 / 5) (arithPool (fun i => c * ![(1 : ℝ), 4] i))) ∧
    (∃ c : ℝ, 0 < c ∧ InBand 1 (2 / 5) (geoPool (fun i => c * ![(1 : ℝ), 4] i)) ∧
        (1 : ℝ) * (1 + 2 / 5) < arithPool (fun i => c * ![(1 : ℝ), 4] i)) ∧
    (∀ c : ℝ, 0 < c →
        geoPool (fun i => c * ![(1 : ℝ), 4] i) < arithPool (fun i => c * ![(1 : ℝ), 4] i)) :=
  pooler_pass_fail_effect (by intro i; fin_cases i <;> simp) ⟨0, 1, by simp⟩ one_pos
    (by norm_num) (by norm_num)

/-- A manufactured pass is realised by an actual field, for every band (`0 < C`, `0 ≤ b < 1`)
and every inflation `k > 1`: a positive two-cell field with `A = k·G` whose geometric pooler
is below the band and whose arithmetic pooler is inside. -/
theorem manufactured_pass_field {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1)
    (hk : 1 < k) :
    ∃ x : Fin 2 → ℝ, (∀ i, 0 < x i) ∧ arithPool x = k * geoPool x ∧
      geoPool x < C * (1 - b) ∧ InBand C b (arithPool x) := by
  obtain ⟨G, hG, h1, h2, h3⟩ := manufactured_pass_possible hC hb0 hb1 hk
  obtain ⟨x, hx, hgeo, harith⟩ := exists_two_cell_field hG hk.le
  refine ⟨x, hx, by rw [harith, hgeo], by rw [hgeo]; exact h1, ?_⟩
  rw [harith]
  exact ⟨h2, h3⟩

/-- A destroyed pass is realised by an actual field, for every band (`0 < C`, `0 ≤ b`) and
every inflation `k > 1`: a positive two-cell field with `A = k·G` whose geometric pooler is
inside the band and whose arithmetic pooler is above. -/
theorem destroyed_pass_field {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hk : 1 < k) :
    ∃ x : Fin 2 → ℝ, (∀ i, 0 < x i) ∧ arithPool x = k * geoPool x ∧
      InBand C b (geoPool x) ∧ C * (1 + b) < arithPool x := by
  obtain ⟨G, hG, h1, h2, h3⟩ := destroyed_pass_possible hC hb0 hk
  obtain ⟨x, hx, hgeo, harith⟩ := exists_two_cell_field hG hk.le
  refine ⟨x, hx, by rw [harith, hgeo], by rw [hgeo]; exact ⟨h1, h2⟩, ?_⟩
  rw [harith]
  exact h3

/-- A manufactured pass by an explicit field, band `[0.6, 1.4]` (`C = 1`, `b = 2/5`): the
field `(1/4, 1)` has geometric pooler `1/2` (below) and arithmetic pooler `5/8` (inside). -/
example :
    geoPool ![(1 / 4 : ℝ), 1] < 1 * (1 - 2 / 5) ∧
      InBand 1 (2 / 5) (arithPool ![(1 / 4 : ℝ), 1]) := by
  have hg : geoPool ![(1 / 4 : ℝ), 1] = 1 / 2 := by
    rw [geoPool_two (by norm_num) (by norm_num), show (1 / 4 : ℝ) * 1 = (1 / 2) ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
  rw [hg, arithPool_two]
  unfold InBand
  norm_num

/-- A destroyed pass by an explicit field, band `[0.6, 1.4]` (`C = 1`, `b = 2/5`): the field
`(1/4, 4)` has geometric pooler `1` (inside) and arithmetic pooler `17/8` (above). -/
example :
    InBand 1 (2 / 5) (geoPool ![(1 / 4 : ℝ), 4]) ∧
      (1 : ℝ) * (1 + 2 / 5) < arithPool ![(1 / 4 : ℝ), 4] := by
  have hg : geoPool ![(1 / 4 : ℝ), 4] = 1 := by
    rw [geoPool_two (by norm_num) (by norm_num), show (1 / 4 : ℝ) * 4 = 1 by norm_num,
      Real.sqrt_one]
  rw [hg, arithPool_two]
  unfold InBand
  norm_num

/-- Non-vacuity of the field-level classification: for the field `(1/4, 4)` and the band
`[0.6, 1.4]` the two pooler verdicts differ, every hypothesis discharged. -/
example :
    ¬ (InBand 1 (2 / 5) (geoPool ![(1 / 4 : ℝ), 4]) ↔
        InBand 1 (2 / 5) (arithPool ![(1 / 4 : ℝ), 4])) := by
  have hpos : ∀ i, 0 < ![(1 / 4 : ℝ), 4] i := by
    intro i
    fin_cases i <;> norm_num
  have hg : geoPool ![(1 / 4 : ℝ), 4] = 1 := by
    rw [geoPool_two (by norm_num) (by norm_num), show (1 / 4 : ℝ) * 4 = 1 by norm_num,
      Real.sqrt_one]
  refine (pooler_verdicts_differ_iff hpos 1 (2 / 5)).mpr (Or.inr ?_)
  rw [hg, arithPool_two]
  unfold InBand
  norm_num

/-! ### In terms of the dispersion `σ`, with `k = exp(σ²/2)` -/

/-- At a fixed geometric centre `G > 0` the arithmetic value `exp(σ²/2)·G` is strictly
increasing in the dispersion `σ ≥ 0`: the note's "the arithmetic collapse inflates with
`sigma` **at fixed geometric centre**". -/
theorem arith_value_strictMonoOn {G : ℝ} (hG : 0 < G) :
    StrictMonoOn (fun σ : ℝ => Real.exp (σ ^ 2 / 2) * G) (Set.Ici 0) := by
  intro a ha b hb hab
  have h : Real.exp (a ^ 2 / 2) < Real.exp (b ^ 2 / 2) := exp_half_sq_strictMonoOn ha hb hab
  exact mul_lt_mul_of_pos_right h hG

/-- Non-vacuity: `G = 3`, dispersions `1 < 2`. -/
example : Real.exp ((1 : ℝ) ^ 2 / 2) * 3 < Real.exp ((2 : ℝ) ^ 2 / 2) * 3 :=
  arith_value_strictMonoOn (by norm_num) (show (1 : ℝ) ∈ Set.Ici 0 by norm_num)
    (show (2 : ℝ) ∈ Set.Ici 0 by norm_num) (by norm_num)

/-- A geometric centre above the band is failed by the arithmetic value at every dispersion. -/
theorem arith_not_inBand_of_geo_above {C b G : ℝ} (σ : ℝ) (hG : 0 < G)
    (h : C * (1 + b) < G) : ¬ InBand C b (Real.exp (σ ^ 2 / 2) * G) :=
  fun hA => absurd hA.2
    (not_le.mpr (h.trans_le (le_mul_of_one_le_left hG.le (one_le_exp_half_sq σ))))

/-- **T9 (ii)+(iii): dispersion threshold for a destroyed pass.** If the geometric centre
`G > 0` is inside the band and `σ ≥ 0`, the arithmetic value `exp(σ²/2)·G` still passes if and
only if `σ ≤ √(2 ln (C(1+b)/G))`; beyond that dispersion the pass is destroyed. -/
theorem arith_inBand_iff_of_geo_inBand {C b G σ : ℝ} (hG : 0 < G) (hGin : InBand C b G)
    (hσ : 0 ≤ σ) :
    InBand C b (Real.exp (σ ^ 2 / 2) * G) ↔
      σ ≤ Real.sqrt (2 * Real.log (C * (1 + b) / G)) := by
  have hr : 1 ≤ C * (1 + b) / G := (one_le_div hG).mpr hGin.2
  rw [← exp_half_sq_le_iff hσ hr, le_div_iff₀ hG]
  constructor
  · intro h
    exact h.2
  · intro h
    exact ⟨hGin.1.trans (le_mul_of_one_le_left hG.le (one_le_exp_half_sq σ)), h⟩

/-- Non-vacuity: `C = 1`, `b = 2/5`, centre `G = 1` (inside the band), `σ = 1`, every
hypothesis discharged. -/
example :
    InBand 1 (2 / 5) (Real.exp ((1 : ℝ) ^ 2 / 2) * 1) ↔
      (1 : ℝ) ≤ Real.sqrt (2 * Real.log (1 * (1 + 2 / 5) / 1)) :=
  arith_inBand_iff_of_geo_inBand one_pos (by unfold InBand; norm_num) zero_le_one

/-- Inside the band, more dispersion never helps: if the geometric centre `G > 0` is inside
the band and the arithmetic value passes at dispersion `σ₂`, it passes at every smaller
dispersion `0 ≤ σ₁ ≤ σ₂`.  (So an intervention that raises the dispersion at a fixed in-band
geometric centre can only lose arithmetic passes.) -/
theorem arith_inBand_of_le_of_geo_inBand {C b G σ₁ σ₂ : ℝ} (hG : 0 < G)
    (hGin : InBand C b G) (h1 : 0 ≤ σ₁) (h12 : σ₁ ≤ σ₂)
    (h : InBand C b (Real.exp (σ₂ ^ 2 / 2) * G)) :
    InBand C b (Real.exp (σ₁ ^ 2 / 2) * G) :=
  (arith_inBand_iff_of_geo_inBand hG hGin h1).mpr
    (h12.trans ((arith_inBand_iff_of_geo_inBand hG hGin (h1.trans h12)).mp h))

/-- **T9 (ii)+(iii): dispersion window for a manufactured pass.** If the geometric centre
`G > 0` is at or below the lower edge of the band (`0 < C`, `0 ≤ b`) and `σ ≥ 0`, the
arithmetic value `exp(σ²/2)·G` passes if and only if
`√(2 ln (C(1−b)/G)) ≤ σ ≤ √(2 ln (C(1+b)/G))`:
more dispersion first manufactures the pass and then carries it out of the top. -/
theorem arith_inBand_iff_of_geo_le {C b G σ : ℝ} (hC : 0 < C) (hb : 0 ≤ b) (hG : 0 < G)
    (hGle : G ≤ C * (1 - b)) (hσ : 0 ≤ σ) :
    InBand C b (Real.exp (σ ^ 2 / 2) * G) ↔
      Real.sqrt (2 * Real.log (C * (1 - b) / G)) ≤ σ ∧
        σ ≤ Real.sqrt (2 * Real.log (C * (1 + b) / G)) := by
  have hlu : C * (1 - b) ≤ C * (1 + b) := by nlinarith
  have hr1 : 1 ≤ C * (1 - b) / G := (one_le_div hG).mpr hGle
  have hr2 : 1 ≤ C * (1 + b) / G := (one_le_div hG).mpr (hGle.trans hlu)
  have hlo : Real.sqrt (2 * Real.log (C * (1 - b) / G)) ≤ σ ↔
      C * (1 - b) ≤ Real.exp (σ ^ 2 / 2) * G := by
    rw [← not_lt, ← exp_half_sq_lt_iff hσ hr1, not_lt, div_le_iff₀ hG]
  have hhi : σ ≤ Real.sqrt (2 * Real.log (C * (1 + b) / G)) ↔
      Real.exp (σ ^ 2 / 2) * G ≤ C * (1 + b) := by
    rw [← exp_half_sq_le_iff hσ hr2, le_div_iff₀ hG]
  rw [hlo, hhi]
  rfl

/-- Non-vacuity: `C = 1`, `b = 2/5`, centre `G = 1/2` (below the band), `σ = 1`, every
hypothesis discharged. -/
example :
    InBand 1 (2 / 5) (Real.exp ((1 : ℝ) ^ 2 / 2) * (1 / 2)) ↔
      Real.sqrt (2 * Real.log (1 * (1 - 2 / 5) / (1 / 2))) ≤ 1 ∧
        (1 : ℝ) ≤ Real.sqrt (2 * Real.log (1 * (1 + 2 / 5) / (1 / 2))) :=
  arith_inBand_iff_of_geo_le one_pos (by norm_num) (by norm_num) (by norm_num) zero_le_one

/-- **T9 (ii)+(iii): the decisive dispersion `√(2 ln (1+b))`.** A perfectly centred field
(geometric centre exactly `G = C`, with `0 < C`, `0 ≤ b`) still passes under the arithmetic
value `exp(σ²/2)·C` if and only if `σ ≤ √(2 ln (1+b))`, the dispersion at which the inflation
equals `1 + b`.  (Pre-registered instance with its non-vacuity example:
`centred_arith_inBand_pre_iff`.) -/
theorem centred_arith_inBand_iff {C b σ : ℝ} (hC : 0 < C) (hb : 0 ≤ b) (hσ : 0 ≤ σ) :
    InBand C b (Real.exp (σ ^ 2 / 2) * C) ↔ σ ≤ Real.sqrt (2 * Real.log (1 + b)) := by
  have hin : InBand C b C := ⟨by nlinarith, by nlinarith⟩
  have h := arith_inBand_iff_of_geo_inBand hC hin hσ
  rwa [mul_div_cancel_left₀ _ hC.ne'] at h

/-- **T9 (ii)+(iii): the dispersion beyond which no pass survives.** For a band with `0 < C`,
`0 ≤ b < 1` and `σ ≥ 0`: some geometric centre `G > 0` inside the band still has its
arithmetic value `exp(σ²/2)·G` inside the band if and only if
`σ ≤ √(2 ln ((1+b)/(1−b)))`, the dispersion at which the inflation equals the ratio of the
band edges.  (Pre-registered instance with its non-vacuity example:
`pass_can_survive_sigma_pre_iff`.) -/
theorem pass_can_survive_sigma_iff {C b σ : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1)
    (hσ : 0 ≤ σ) :
    (∃ G : ℝ, 0 < G ∧ InBand C b G ∧ InBand C b (Real.exp (σ ^ 2 / 2) * G)) ↔
      σ ≤ Real.sqrt (2 * Real.log ((1 + b) / (1 - b))) := by
  have h1b : 0 < 1 - b := by linarith
  have hr : 1 ≤ (1 + b) / (1 - b) := by
    rw [one_le_div h1b]
    linarith
  rw [pass_can_survive_iff hC (one_le_exp_half_sq σ), ← exp_half_sq_le_iff hσ hr,
    le_div_iff₀ h1b]

/-- Beyond the dispersion `√(2 ln ((1+b)/(1−b)))` the arithmetic value fails every geometric
centre that passes: for `0 < C`, `0 ≤ b < 1`, a centre `G` inside the band is carried above
the band.  (Pre-registered instance with its non-vacuity example:
`every_pass_destroyed_sigma_pre`.) -/
theorem every_pass_destroyed_sigma {C b G σ : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1)
    (hσ : Real.sqrt (2 * Real.log ((1 + b) / (1 - b))) < σ) (hG : InBand C b G) :
    C * (1 + b) < Real.exp (σ ^ 2 / 2) * G := by
  have h1b : 0 < 1 - b := by linarith
  have hr : 1 ≤ (1 + b) / (1 - b) := by
    rw [one_le_div h1b]
    linarith
  have hσ0 : 0 ≤ σ := (Real.sqrt_nonneg _).trans hσ.le
  have hk : (1 + b) / (1 - b) < Real.exp (σ ^ 2 / 2) := by
    rw [← not_le, exp_half_sq_le_iff hσ0 hr, not_le]
    exact hσ
  exact every_pass_destroyed hC (lt_of_le_of_lt hr hk) ((div_lt_iff₀ h1b).mp hk) hG

/-! ### The effective dispersion of a field

The form `A = exp(σ²/2)·G` is not an extra assumption: every positive field satisfies it with
exactly one `σ ≥ 0`, its *effective dispersion* `√(2 ln (A/G))`.  So the `σ`-statements above
apply to the two poolers of any positive field.  What the log-normal identity adds (and what
is not proved in this file) is that for a log-normal distribution this `σ` is the standard
deviation of the logs. -/

section EffectiveDispersion

variable {ι : Type*} [Fintype ι]

/-- The **effective dispersion** `σ_eff = √(2 ln (A/G))` of a field: the dispersion at which
the inflation `exp(σ²/2)` equals the field's own inflation factor `A/G`.  It is meaningful for
a positive field over a nonempty index type, where `A/G ≥ 1` (`one_le_inflation`).  It is
defined from the two poolers; it is not defined as, and in general need not equal, the sample
standard deviation of the logs. -/
def effDispersion (x : ι → ℝ) : ℝ :=
  Real.sqrt (2 * Real.log (inflation x))

/-- At the effective dispersion the inflation `exp(σ²/2)` is the field's inflation factor. -/
theorem exp_half_sq_effDispersion [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    Real.exp (effDispersion x ^ 2 / 2) = inflation x :=
  (exp_half_sq_eq_iff (Real.sqrt_nonneg _) (one_le_inflation hx)).mpr rfl

/-- **T9 (i)–(iii) joined: every positive field has the form `A = exp(σ²/2)·G`.**  For a
positive field over a nonempty finite index type, the arithmetic pooler is the geometric
pooler times `exp(σ²/2)`, with `σ` the effective dispersion of the field.  No distributional
assumption is involved. -/
theorem arithPool_eq_exp_mul_geoPool [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    arithPool x = Real.exp (effDispersion x ^ 2 / 2) * geoPool x := by
  rw [exp_half_sq_effDispersion hx]
  exact arithPool_eq_inflation_mul_geoPool x

/-- The effective dispersion is the only `σ ≥ 0` with `A = exp(σ²/2)·G`. -/
theorem effDispersion_unique [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) {σ : ℝ}
    (hσ : 0 ≤ σ) (h : arithPool x = Real.exp (σ ^ 2 / 2) * geoPool x) :
    σ = effDispersion x := by
  have hk : Real.exp (σ ^ 2 / 2) = inflation x := by
    rw [inflation, h, mul_div_cancel_right₀ _ (geoPool_pos x).ne']
  exact (exp_half_sq_eq_iff hσ (one_le_inflation hx)).mp hk

/-- The effective dispersion of a positive field vanishes exactly when the field is
constant. -/
theorem effDispersion_eq_zero_iff [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    effDispersion x = 0 ↔ ∀ i j, x i = x j := by
  have h1 := one_le_inflation hx
  constructor
  · intro h0
    have hk : Real.exp ((0 : ℝ) ^ 2 / 2) = inflation x :=
      (exp_half_sq_eq_iff le_rfl h1).mpr h0.symm
    have hk1 : inflation x = 1 := by
      rw [← hk]
      norm_num
    by_contra! hne
    exact ((one_lt_inflation_iff hx).mpr hne).ne' hk1
  · intro hconst
    have hk1 : inflation x = 1 := by
      rw [inflation, geoPool_eq_arithPool_of_const hx hconst, div_self (arithPool_pos hx).ne']
    rw [effDispersion, hk1, Real.log_one, mul_zero, Real.sqrt_zero]

/-- The effective dispersion depends on the shape of the field only: rescaling a positive
field by a constant `c > 0` does not change it. -/
theorem effDispersion_const_mul [Nonempty ι] {c : ℝ} (hc : 0 < c) {x : ι → ℝ}
    (hx : ∀ i, 0 < x i) : effDispersion (fun i => c * x i) = effDispersion x := by
  rw [effDispersion, effDispersion, inflation_const_mul hc hx]

/-- **Dispersion threshold for the two poolers of a field.** If the geometric pooler `G` of a
positive field is inside the band, the arithmetic pooler is inside the band if and only if the
effective dispersion of the field is at most `√(2 ln (C(1+b)/G))`. -/
theorem arithPool_inBand_iff_of_geoPool_inBand [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i)
    {C b : ℝ} (hG : InBand C b (geoPool x)) :
    InBand C b (arithPool x) ↔
      effDispersion x ≤ Real.sqrt (2 * Real.log (C * (1 + b) / geoPool x)) := by
  rw [arithPool_eq_exp_mul_geoPool hx]
  exact arith_inBand_iff_of_geo_inBand (geoPool_pos x) hG (Real.sqrt_nonneg _)

end EffectiveDispersion

/-- Non-vacuity: the two-cell field `(1, 4)` (poolers `2` and `5/2`) in the form
`A = exp(σ²/2)·G`, hypothesis discharged. -/
example :
    arithPool ![(1 : ℝ), 4] =
      Real.exp (effDispersion ![(1 : ℝ), 4] ^ 2 / 2) * geoPool ![(1 : ℝ), 4] :=
  arithPool_eq_exp_mul_geoPool (by intro i; fin_cases i <;> simp)

/-- The effective dispersion of the field `(1, 4)` is `√(2 ln (5/4))` (its inflation factor
is `(5/2)/2 = 5/4`), and it is not zero since the field is not constant. -/
example :
    effDispersion ![(1 : ℝ), 4] = Real.sqrt (2 * Real.log (5 / 4)) ∧
      effDispersion ![(1 : ℝ), 4] ≠ 0 := by
  constructor
  · have hg : geoPool ![(1 : ℝ), 4] = 2 := by
      rw [geoPool_two (by norm_num) (by norm_num), show (1 : ℝ) * 4 = 2 ^ 2 by norm_num,
        Real.sqrt_sq (by norm_num)]
    rw [effDispersion, inflation, hg, arithPool_two]
    norm_num
  · intro h
    exact absurd ((effDispersion_eq_zero_iff (by intro i; fin_cases i <;> simp)).mp h 0 1)
      (by norm_num)

/-! ### The pre-registered ±40% band -/

/-- The half-width of the project's pass band: ±40%, `b = 2/5`. -/
def bPre : ℝ := 2 / 5

/-- The half-width `2/5` is positive. -/
theorem bPre_pos : 0 < bPre := by norm_num [bPre]

/-- The half-width `2/5` is below `1` (the band is narrower than ±100%). -/
theorem bPre_lt_one : bPre < 1 := by norm_num [bPre]

/-- The lower edge of the ±40% band is `0.6·C`. -/
theorem one_sub_bPre : 1 - bPre = 3 / 5 := by norm_num [bPre]

/-- The upper edge of the ±40% band is `1.4·C`: the `1.4` of T9 (ii) is `1 + b`. -/
theorem one_add_bPre : 1 + bPre = 7 / 5 := by norm_num [bPre]

/-- The ±40% band is `[0.6·C, 1.4·C]`. -/
theorem inBand_bPre_iff {C v : ℝ} : InBand C bPre v ↔ C * (3 / 5) ≤ v ∧ v ≤ C * (7 / 5) := by
  rw [InBand, one_sub_bPre, one_add_bPre]

/-- **T9 (iii), pre-registered instance: ±40% band and `k = exp(σ²/2)`.**
For a reference value `C > 0`, the band `[0.6·C, 1.4·C]` and any dispersion `σ ≠ 0`, the
arithmetic value `A = exp(σ²/2)·G` satisfies:
1. some geometric centre `G > 0` below the band has `A` inside it (manufactured pass),
2. some geometric centre `G > 0` inside the band has `A` above it (destroyed pass),
3. `A > G` for every `G > 0`.

Formalises, for the project's numbers, "below the band that inflation manufactures passes,
but *inside* it the same inflation carries the estimate out the top and **destroys** them"
(the arithmetic collapse multiplying the geometric centre by `exp(σ²/2)` is the note's
log-normal identity, which is taken as the form of `A` here and is not proved in this
file). -/
theorem pass_fail_effect_pre {C σ : ℝ} (hC : 0 < C) (hσ : σ ≠ 0) :
    (∃ G : ℝ, 0 < G ∧ G < C * (3 / 5) ∧ C * (3 / 5) ≤ Real.exp (σ ^ 2 / 2) * G ∧
        Real.exp (σ ^ 2 / 2) * G ≤ C * (7 / 5)) ∧
    (∃ G : ℝ, 0 < G ∧ C * (3 / 5) ≤ G ∧ G ≤ C * (7 / 5) ∧
        C * (7 / 5) < Real.exp (σ ^ 2 / 2) * G) ∧
    (∀ G : ℝ, 0 < G → G < Real.exp (σ ^ 2 / 2) * G) := by
  have h := pass_fail_effect_not_one_directional hC bPre_pos bPre_lt_one (one_lt_exp_half_sq hσ)
  rwa [one_sub_bPre, one_add_bPre] at h

/-- Non-vacuity of the pre-registered instance: `C = 1`, `σ = 1`. -/
example :
    (∃ G : ℝ, 0 < G ∧ G < 1 * (3 / 5) ∧ 1 * (3 / 5) ≤ Real.exp ((1 : ℝ) ^ 2 / 2) * G ∧
        Real.exp ((1 : ℝ) ^ 2 / 2) * G ≤ 1 * (7 / 5)) ∧
    (∃ G : ℝ, 0 < G ∧ 1 * (3 / 5) ≤ G ∧ G ≤ 1 * (7 / 5) ∧
        1 * (7 / 5) < Real.exp ((1 : ℝ) ^ 2 / 2) * G) ∧
    (∀ G : ℝ, 0 < G → G < Real.exp ((1 : ℝ) ^ 2 / 2) * G) :=
  pass_fail_effect_pre one_pos one_ne_zero

/-- **T9 (ii) and (iii) together: a precise reading of the "decisive threshold of
σ = √(2 ln 1.4)".**  For the ±40% band and `σ ≥ 0`: a perfectly centred field (geometric
centre exactly `C > 0`) passes under the arithmetic value `exp(σ²/2)·C` if and only if
`σ ≤ √(2 ln 1.4)`.  (At this dispersion the inflation equals `1 + b = 1.4`, the upper edge
of the band relative to `C`.) -/
theorem centred_arith_inBand_pre_iff {C σ : ℝ} (hC : 0 < C) (hσ : 0 ≤ σ) :
    InBand C bPre (Real.exp (σ ^ 2 / 2) * C) ↔ σ ≤ Real.sqrt (2 * Real.log (7 / 5)) := by
  have h := centred_arith_inBand_iff (b := bPre) hC bPre_pos.le hσ
  rwa [one_add_bPre] at h

/-- Non-vacuity of the decisive-threshold reading: at `σ = 0.21` a perfectly centred field
(`C = 1`) passes under the arithmetic value; at `σ = 1` it does not. -/
example :
    InBand 1 bPre (Real.exp ((0.21 : ℝ) ^ 2 / 2) * 1) ∧
      ¬ InBand 1 bPre (Real.exp ((1 : ℝ) ^ 2 / 2) * 1) := by
  have h1 : (0.21 : ℝ) ≤ Real.sqrt (2 * Real.log (7 / 5)) :=
    (lt_trans (by norm_num) sqrt_two_log_seven_fifths_gt).le
  have h2 : Real.sqrt (2 * Real.log (7 / 5)) < 1 :=
    lt_trans sqrt_two_log_seven_fifths_lt (by norm_num)
  constructor
  · exact (centred_arith_inBand_pre_iff one_pos (by norm_num)).mpr h1
  · intro h
    have h3 := (centred_arith_inBand_pre_iff one_pos zero_le_one).mp h
    linarith

/-- **The decisive threshold for an actual field.** Grade a positive field over a nonempty
finite index type against a reference value equal to its own geometric pooler (a perfectly
centred field), with the ±40% band: the arithmetic pooler passes if and only if the effective
dispersion `√(2 ln (A/G))` of the field is at most `√(2 ln 1.4)`. -/
theorem centred_field_arithPool_inBand_pre_iff {ι : Type*} [Fintype ι] [Nonempty ι]
    {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    InBand (geoPool x) bPre (arithPool x) ↔
      effDispersion x ≤ Real.sqrt (2 * Real.log (7 / 5)) := by
  rw [arithPool_eq_exp_mul_geoPool hx]
  exact centred_arith_inBand_pre_iff (geoPool_pos x) (Real.sqrt_nonneg _)

/-- Non-vacuity: the field `(1, 4)` graded against its own geometric pooler `2` passes under
the arithmetic pooler (`5/2 ≤ 1.4 · 2`), so its effective dispersion is at most
`√(2 ln 1.4)`. -/
example : effDispersion ![(1 : ℝ), 4] ≤ Real.sqrt (2 * Real.log (7 / 5)) := by
  have hpos : ∀ i, 0 < ![(1 : ℝ), 4] i := by
    intro i
    fin_cases i <;> simp
  have hg : geoPool ![(1 : ℝ), 4] = 2 := by
    rw [geoPool_two (by norm_num) (by norm_num), show (1 : ℝ) * 4 = 2 ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
  refine (centred_field_arithPool_inBand_pre_iff hpos).mp ?_
  rw [hg, arithPool_two, inBand_bPre_iff]
  norm_num

/-- For the ±40% band a geometric pass can survive the inflation `k ≥ 1` if and only if
`k ≤ 7/3` (the ratio `1.4 / 0.6` of the band edges). -/
theorem pass_can_survive_pre_iff {C k : ℝ} (hC : 0 < C) (hk : 1 ≤ k) :
    (∃ G : ℝ, 0 < G ∧ InBand C bPre G ∧ InBand C bPre (k * G)) ↔ k ≤ 7 / 3 := by
  rw [pass_can_survive_iff hC hk, one_sub_bPre, one_add_bPre]
  constructor <;> intro h <;> linarith

/-- Non-vacuity: for the band `[0.6, 1.4]` a pass can survive the inflation `k = 2`. -/
example : ∃ G : ℝ, 0 < G ∧ InBand 1 bPre G ∧ InBand 1 bPre (2 * G) :=
  (pass_can_survive_pre_iff one_pos (by norm_num)).mpr (by norm_num)

/-- Non-vacuity: for the band `[0.6, 1.4]` no pass survives the inflation `k = 3`. -/
example : ¬ ∃ G : ℝ, 0 < G ∧ InBand 1 bPre G ∧ InBand 1 bPre (3 * G) := fun h =>
  absurd ((pass_can_survive_pre_iff one_pos (by norm_num)).mp h) (by norm_num)

/-- For the ±40% band, overshoot (`G` below `0.6·C`, `A = k·G` above `1.4·C`) is possible if
and only if `k > 7/3`. -/
theorem overshoot_possible_pre_iff {C k : ℝ} (hC : 0 < C) (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ G < C * (3 / 5) ∧ C * (7 / 5) < k * G) ↔ 7 / 3 < k := by
  have h := overshoot_possible_iff (b := bPre) hC hk
  rw [one_sub_bPre, one_add_bPre] at h
  rw [h]
  constructor <;> intro h' <;> linarith

/-- Non-vacuity: for the band `[0.6, 1.4]` the inflation `k = 3` overshoots some centre. -/
example : ∃ G : ℝ, 0 < G ∧ G < 1 * (3 / 5) ∧ 1 * (7 / 5) < 3 * G :=
  (overshoot_possible_pre_iff one_pos (by norm_num)).mpr (by norm_num)

/-! ### The second threshold of the ±40% band: `√(2 ln (7/3))`

`7/3 = 1.4 / 0.6` is the ratio of the band edges.  Up to the dispersion `√(2 ln (7/3))`
(between `1.301` and `1.302`) some geometric pass survives the arithmetic collapse; beyond it
none does. -/

/-- `0.8464 < ln (7/3)` (from the Taylor polynomial of `exp` of degree 7 with remainder). -/
theorem log_seven_thirds_gt : (529 / 625 : ℝ) < Real.log (7 / 3) := by
  rw [Real.lt_log_iff_exp_lt (by norm_num)]
  have h := Real.exp_bound' (x := (529 / 625 : ℝ)) (by norm_num) (by norm_num)
    (n := 8) (by norm_num)
  refine lt_of_le_of_lt h ?_
  norm_num [Finset.sum_range_succ, Nat.factorial]

/-- `ln (7/3) < 0.8476` (from the Taylor polynomial of `exp` of degree 7). -/
theorem log_seven_thirds_lt : Real.log (7 / 3) < (2119 / 2500 : ℝ) := by
  rw [Real.log_lt_iff_lt_exp (by norm_num)]
  have h := Real.sum_le_exp_of_nonneg (x := (2119 / 2500 : ℝ)) (by norm_num) 8
  refine lt_of_lt_of_le ?_ h
  norm_num [Finset.sum_range_succ, Nat.factorial]

/-- `1.301 < √(2 ln (7/3))`. -/
theorem sqrt_two_log_seven_thirds_gt : (1.301 : ℝ) < Real.sqrt (2 * Real.log (7 / 3)) := by
  rw [Real.lt_sqrt (by norm_num)]
  have := log_seven_thirds_gt
  norm_num at this ⊢
  linarith

/-- `√(2 ln (7/3)) < 1.302`. -/
theorem sqrt_two_log_seven_thirds_lt : Real.sqrt (2 * Real.log (7 / 3)) < (1.302 : ℝ) := by
  rw [Real.sqrt_lt' (by norm_num)]
  have := log_seven_thirds_lt
  norm_num at this ⊢
  linarith

/-- **T9 (ii)+(iii), pre-registered instance of the second threshold.** For the ±40% band,
a reference value `C > 0` and `σ ≥ 0`: some geometric centre `G > 0` inside the band still
has its arithmetic value `exp(σ²/2)·G` inside the band if and only if `σ ≤ √(2 ln (7/3))`. -/
theorem pass_can_survive_sigma_pre_iff {C σ : ℝ} (hC : 0 < C) (hσ : 0 ≤ σ) :
    (∃ G : ℝ, 0 < G ∧ InBand C bPre G ∧ InBand C bPre (Real.exp (σ ^ 2 / 2) * G)) ↔
      σ ≤ Real.sqrt (2 * Real.log (7 / 3)) := by
  have h := pass_can_survive_sigma_iff hC bPre_pos.le bPre_lt_one hσ
  rwa [one_sub_bPre, one_add_bPre, show ((7 : ℝ) / 5) / (3 / 5) = 7 / 3 by norm_num] at h

/-- Non-vacuity of the second threshold: for the band `[0.6, 1.4]` some geometric pass
survives at `σ = 1.3`, and none survives at `σ = 1.31`. -/
example :
    (∃ G : ℝ, 0 < G ∧ InBand 1 bPre G ∧ InBand 1 bPre (Real.exp ((1.3 : ℝ) ^ 2 / 2) * G)) ∧
    ¬ ∃ G : ℝ, 0 < G ∧ InBand 1 bPre G ∧
        InBand 1 bPre (Real.exp ((1.31 : ℝ) ^ 2 / 2) * G) := by
  constructor
  · exact (pass_can_survive_sigma_pre_iff one_pos (by norm_num)).mpr
      ((show (1.3 : ℝ) < 1.301 by norm_num).trans sqrt_two_log_seven_thirds_gt).le
  · intro h
    have h1 := (pass_can_survive_sigma_pre_iff one_pos (by norm_num)).mp h
    exact absurd (h1.trans_lt sqrt_two_log_seven_thirds_lt) (by norm_num)

/-- For the ±40% band around a reference value `C > 0` and a dispersion beyond
`√(2 ln (7/3))`, the arithmetic value `exp(σ²/2)·G` of every geometric centre `G` inside the
band is above the band. -/
theorem every_pass_destroyed_sigma_pre {C G σ : ℝ} (hC : 0 < C)
    (hσ : Real.sqrt (2 * Real.log (7 / 3)) < σ) (hG : InBand C bPre G) :
    C * (7 / 5) < Real.exp (σ ^ 2 / 2) * G := by
  have hσ' : Real.sqrt (2 * Real.log ((1 + bPre) / (1 - bPre))) < σ := by
    rwa [one_sub_bPre, one_add_bPre, show ((7 : ℝ) / 5) / (3 / 5) = 7 / 3 by norm_num]
  have h := every_pass_destroyed_sigma hC bPre_pos.le bPre_lt_one hσ' hG
  rwa [one_add_bPre] at h

/-- Non-vacuity: at `σ = 1.31` the perfectly centred field (`G = C = 1`, inside `[0.6, 1.4]`)
has its arithmetic value above `1.4`. -/
example : (1 : ℝ) * (7 / 5) < Real.exp ((1.31 : ℝ) ^ 2 / 2) * 1 :=
  every_pass_destroyed_sigma_pre one_pos
    (sqrt_two_log_seven_thirds_lt.trans (by norm_num))
    (inBand_bPre_iff.mpr ⟨by norm_num, by norm_num⟩)

end EmuGates.Pooler
