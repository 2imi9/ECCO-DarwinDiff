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
  constant: `geoPool_le_arithPool`, `geoPool_lt_arithPool`, `geoPool_eq_arithPool_iff`.
* **T9 (ii)** For `σ ≥ 0`, `exp(σ²/2) = 1.4` exactly when `σ = √(2 ln 1.4)`:
  `exp_half_sq_eq_seven_fifths_iff`; the monotone reading `exp_half_sq_le_seven_fifths_iff`;
  the enclosure `0.8203 < √(2 ln 1.4) < 0.8204` (`sqrt_two_log_seven_fifths_gt`, `..._lt`).
* **T9 (iii)** With `A = k·G`, `k > 1`: `A > G` always (`lt_inflated`), yet for every band and
  every `k > 1` there is a geometric centre whose pass is *manufactured* (`G` below the band,
  `A` inside) and one whose pass is *destroyed* (`G` inside, `A` above):
  `pass_fail_effect_not_one_directional`.  What the inflation can and cannot do to a verdict
  is classified completely (`verdicts_differ_iff`, `above_band_stays_above`,
  `below_band_of_arith_below`, `pass_can_survive_iff`, `overshoot_possible_iff`), also for the
  two poolers of an actual field (`pooler_verdicts_differ_iff`, `manufactured_pass_field`,
  `destroyed_pass_field`), and in terms of the dispersion `σ` when `k = exp(σ²/2)`
  (`arith_inBand_iff_of_geo_le`, `arith_inBand_iff_of_geo_inBand`, `centred_arith_inBand_iff`).

Scope.  The identity `arithmetic mean = geometric mean × exp(σ²/2)` for a log-normal field is
a probabilistic statement and is NOT proved in this file.  Here `k` is an abstract inflation
factor `A / G`; part (i) shows that for every positive field it is `≥ 1`, and `> 1` exactly
when the field is not constant (`one_le_inflation`, `one_lt_inflation_iff`), and every pair
`0 < G`, `A = k·G` with `k ≥ 1` is the pair of poolers of a positive two-cell field
(`exists_two_cell_field`).  Claim T9 does not involve the structural factor `c` or the range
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
(`geoPool_eq_prod_rpow`).  It is meaningful only for a positive field over a nonempty index
type (otherwise `Real.log` and the division by `n = 0` return conventional values); every
theorem below that needs those hypotheses states them. -/
def geoPool (x : ι → ℝ) : ℝ :=
  Real.exp ((∑ i, Real.log (x i)) / (Fintype.card ι : ℝ))

/-- The **arithmetic pooler** (arithmetic collapse) of a per-cell field `x`: the plain mean
`(∑ i, x i) / n`, `n` the number of cells. -/
def arithPool (x : ι → ℝ) : ℝ :=
  (∑ i, x i) / (Fintype.card ι : ℝ)

/-- The number of cells of a nonempty index type is a positive real. -/
theorem card_pos_real [Nonempty ι] : (0 : ℝ) < (Fintype.card ι : ℝ) := by
  exact_mod_cast Fintype.card_pos

theorem geoPool_pos (x : ι → ℝ) : 0 < geoPool x :=
  Real.exp_pos _

theorem arithPool_pos [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) : 0 < arithPool x :=
  div_pos (Finset.sum_pos (fun i _ => hx i) Finset.univ_nonempty) card_pos_real

theorem sum_eq_card_mul_arithPool [Nonempty ι] (x : ι → ℝ) :
    ∑ i, x i = (Fintype.card ι : ℝ) * arithPool x := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := (card_pos_real (ι := ι)).ne'
  unfold arithPool
  field_simp

/-- The geometric pooler is the usual geometric mean: for a positive field,
`geoPool x = (∏ i, x i) ^ (1/n)`. -/
theorem geoPool_eq_prod_rpow {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    geoPool x = (∏ i, x i) ^ ((Fintype.card ι : ℝ)⁻¹) := by
  rw [Real.rpow_def_of_pos (Finset.prod_pos fun i _ => hx i),
    Real.log_prod (fun i _ => (hx i).ne'), geoPool, div_eq_mul_inv]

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

Both hypotheses are needed for this formulation: on an empty index type, or on a field with a
non-positive cell, `geoPool` is a conventional value and the inequality is not meaningful. -/
theorem geoPool_le_arithPool [Nonempty ι] {x : ι → ℝ} (hx : ∀ i, 0 < x i) :
    geoPool x ≤ arithPool x :=
  calc geoPool x ≤ Real.exp (Real.log (arithPool x)) :=
        Real.exp_le_exp.mpr (mean_log_le_log_arithPool hx)
    _ = arithPool x := Real.exp_log (arithPool_pos hx)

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

/-- Non-vacuity of T9 (i): the two-cell field `(1, 4)` has geometric pooler `2` and arithmetic
pooler `5/2`. -/
example : geoPool ![(1 : ℝ), 4] = 2 ∧ arithPool ![(1 : ℝ), 4] = 5 / 2 := by
  refine ⟨?_, ?_⟩
  · rw [geoPool_two (by norm_num) (by norm_num), show (1 : ℝ) * 4 = 2 ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
  · rw [arithPool_two]
    norm_num

/-- Non-vacuity of T9 (i): the theorem applied to the field `(1, 4)`, hypothesis discharged. -/
example : geoPool ![(1 : ℝ), 4] ≤ arithPool ![(1 : ℝ), 4] :=
  geoPool_le_arithPool (by intro i; fin_cases i <;> simp)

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

/-- The inflation factor `exp(σ²/2)` is strictly increasing in the dispersion `σ ≥ 0`:
"the arithmetic collapse inflates with sigma at fixed geometric centre". -/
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
project's "decisive threshold of σ = √(2 ln 1.4) = 0.820".  (`7/5` is `1.4`; the same
statement with the decimal literal is `exp_half_sq_eq_one_point_four_iff`.) -/
theorem exp_half_sq_eq_seven_fifths_iff {σ : ℝ} (hσ : 0 ≤ σ) :
    Real.exp (σ ^ 2 / 2) = 7 / 5 ↔ σ = Real.sqrt (2 * Real.log (7 / 5)) :=
  exp_half_sq_eq_iff hσ (by norm_num)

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

/-- Non-vacuity of T9 (ii): the threshold itself satisfies the equation. -/
example : Real.exp (Real.sqrt (2 * Real.log (7 / 5)) ^ 2 / 2) = 7 / 5 :=
  (exp_half_sq_eq_seven_fifths_iff (Real.sqrt_nonneg _)).mpr rfl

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
centre is `G > 0` and the arithmetic value is `A = k·G` with inflation `k > 1`.

| `G` \ `A` | below            | inside                                   | above                                   |
|-----------|------------------|------------------------------------------|-----------------------------------------|
| below     | possible         | **manufactured**: possible for every `k` | possible iff `1 + b < k(1 − b)`         |
| inside    | impossible       | possible iff `k(1 − b) ≤ 1 + b`          | **destroyed**: possible for every `k`   |
| above     | impossible       | impossible                               | forced                                  |

Row "below": `manufactured_pass_possible`, `overshoot_possible_iff`.  Row "inside":
`below_band_of_arith_below`, `pass_can_survive_iff`, `destroyed_pass_possible`.  Row "above":
`above_band_stays_above`.  (The entry below/below is not stated separately: a small enough
`G` does it.)  The verdicts of the two poolers therefore differ in exactly two ways,
`verdicts_differ_iff`. -/

/-- `InBand C b v`: the value `v` passes, i.e. lies in the closed band `[C(1−b), C(1+b)]`. -/
def InBand (C b v : ℝ) : Prop :=
  C * (1 - b) ≤ v ∧ v ≤ C * (1 + b)

theorem inBand_iff {C b v : ℝ} : InBand C b v ↔ C * (1 - b) ≤ v ∧ v ≤ C * (1 + b) :=
  Iff.rfl

/-- **T9 (iii) (the value bias is one-directional).** With `G > 0` and `k > 1` the arithmetic
value `A = k·G` is strictly above the geometric centre `G`.

Formalises "while A ≥ G always; so the value bias is one-directional". -/
theorem lt_inflated {G k : ℝ} (hG : 0 < G) (hk : 1 < k) : G < k * G :=
  lt_mul_of_one_lt_left hG hk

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

/-- **T9 (iii) (a manufactured pass is possible for every `k > 1`).**
For a band with `0 < C`, `0 ≤ b < 1` and every inflation `k > 1` there is a geometric centre
`G > 0` *below* the band whose arithmetic value `k·G` is *inside* the band.

Formalises "a "manufactured pass" (G below the band, A inside) ... possible for every k > 1"
and the note's "below the band that inflation manufactures passes".
The hypotheses are weaker than the claim's `0 < b < 1` (`0 ≤ b` suffices).  `0 < C` and
`b < 1` make the lower edge `C(1−b)` positive; without a positive lower edge no positive
centre lies below the band and the statement is false (`manufactured_pass_possible_iff`). -/
theorem manufactured_pass_possible {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hb1 : b < 1)
    (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ G < C * (1 - b) ∧ C * (1 - b) ≤ k * G ∧ k * G ≤ C * (1 + b) :=
  (manufactured_pass_possible_iff hk).mpr ⟨mul_pos hC (by linarith), by nlinarith⟩

/-- **T9 (iii) (a destroyed pass is possible for every `k > 1`).**
For a band with `0 < C`, `0 ≤ b` and every inflation `k > 1` there is a geometric centre
`G > 0` *inside* the band whose arithmetic value `k·G` is *above* the band.

Formalises "a "destroyed pass" (G inside, A above) ... possible for every k > 1" and the
note's "inside it the same inflation carries the estimate out the top and destroys them".
The hypotheses are weaker than the claim's `0 < b < 1` (`0 ≤ b` suffices, `b < 1` is not
used); the exact condition is `destroyed_pass_possible_iff`. -/
theorem destroyed_pass_possible {C b k : ℝ} (hC : 0 < C) (hb0 : 0 ≤ b) (hk : 1 < k) :
    ∃ G : ℝ, 0 < G ∧ C * (1 - b) ≤ G ∧ G ≤ C * (1 + b) ∧ C * (1 + b) < k * G :=
  (destroyed_pass_possible_iff hk).mpr ⟨mul_pos hC (by linarith), by nlinarith⟩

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
positive upper edge (`destroyed_pass_possible_iff`). -/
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

/-! ### The two entries of the table that depend on the size of `k` -/

/-- A geometric pass can survive the inflation `k > 1` if and only if `k(1 − b) ≤ 1 + b`,
i.e. the inflation does not exceed the ratio `(1+b)/(1−b)` of the band edges. -/
theorem pass_can_survive_iff {C b k : ℝ} (hC : 0 < C) (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ InBand C b G ∧ InBand C b (k * G)) ↔ k * (1 - b) ≤ 1 + b := by
  have hk0 : 0 < k := by linarith
  constructor
  · rintro ⟨G, _, ⟨h1, _⟩, ⟨_, h4⟩⟩
    have h5 : k * (C * (1 - b)) ≤ k * G := mul_le_mul_of_nonneg_left h1 hk0.le
    have h6 : C * (k * (1 - b)) ≤ C * (1 + b) := by linarith
    exact le_of_mul_le_mul_left h6 hC
  · intro h
    have hb : 0 < b := by
      by_contra! hb
      nlinarith [mul_nonneg (neg_nonneg.mpr hb) hk0.le]
    have hu : 0 < C * (1 + b) := mul_pos hC (by linarith)
    have e : k * (C * (1 + b) / k) = C * (1 + b) := by field_simp
    have hlu : C * (1 - b) ≤ C * (1 + b) := by nlinarith
    refine ⟨C * (1 + b) / k, div_pos hu hk0, ⟨?_, div_le_self hu.le hk.le⟩, ?_⟩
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

end Fields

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

/-- A geometric centre above the band is failed by the arithmetic value at every dispersion. -/
theorem arith_not_inBand_of_geo_above {C b G : ℝ} (σ : ℝ) (hG : 0 < G)
    (h : C * (1 + b) < G) : ¬ InBand C b (Real.exp (σ ^ 2 / 2) * G) :=
  fun hA => absurd hA.2
    (not_le.mpr (h.trans_le (le_mul_of_one_le_left hG.le (one_le_exp_half_sq σ))))

/-- **Dispersion threshold for a destroyed pass.** If the geometric centre `G > 0` is inside
the band and `σ ≥ 0`, the arithmetic value `exp(σ²/2)·G` still passes if and only if
`σ ≤ √(2 ln (C(1+b)/G))`; beyond that dispersion the pass is destroyed. -/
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

/-- **Dispersion window for a manufactured pass.** If the geometric centre `G > 0` is at or
below the lower edge of the band (`0 < C`, `0 ≤ b`) and `σ ≥ 0`, the arithmetic value
`exp(σ²/2)·G` passes if and only if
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

/-- **The decisive dispersion `√(2 ln (1+b))`.** A perfectly centred field (geometric centre
exactly `G = C`, with `0 < C`, `0 ≤ b`) still passes under the arithmetic value
`exp(σ²/2)·C` if and only if `σ ≤ √(2 ln (1+b))`, the dispersion at which the inflation
equals `1 + b`. -/
theorem centred_arith_inBand_iff {C b σ : ℝ} (hC : 0 < C) (hb : 0 ≤ b) (hσ : 0 ≤ σ) :
    InBand C b (Real.exp (σ ^ 2 / 2) * C) ↔ σ ≤ Real.sqrt (2 * Real.log (1 + b)) := by
  have hin : InBand C b C := ⟨by nlinarith, by nlinarith⟩
  have h := arith_inBand_iff_of_geo_inBand hC hin hσ
  rwa [mul_div_cancel_left₀ _ hC.ne'] at h

/-! ### The pre-registered ±40% band -/

/-- The half-width of the project's pass band: ±40%, `b = 2/5`. -/
def bPre : ℝ := 2 / 5

theorem bPre_pos : 0 < bPre := by norm_num [bPre]

theorem bPre_lt_one : bPre < 1 := by norm_num [bPre]

theorem one_sub_bPre : 1 - bPre = 3 / 5 := by norm_num [bPre]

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

/-- **T9 (ii) and (iii) together: what "decisive threshold σ = √(2 ln 1.4)" means.**
For the ±40% band and `σ ≥ 0`: a perfectly centred field (geometric centre exactly `C > 0`)
passes under the arithmetic value `exp(σ²/2)·C` if and only if `σ ≤ √(2 ln 1.4)`. -/
theorem centred_arith_inBand_pre_iff {C σ : ℝ} (hC : 0 < C) (hσ : 0 ≤ σ) :
    InBand C bPre (Real.exp (σ ^ 2 / 2) * C) ↔ σ ≤ Real.sqrt (2 * Real.log (7 / 5)) := by
  have h := centred_arith_inBand_iff (b := bPre) hC bPre_pos.le hσ
  rwa [one_add_bPre] at h

/-- For the ±40% band a geometric pass can survive the inflation `k > 1` if and only if
`k ≤ 7/3` (the ratio `1.4 / 0.6` of the band edges). -/
theorem pass_can_survive_pre_iff {C k : ℝ} (hC : 0 < C) (hk : 1 < k) :
    (∃ G : ℝ, 0 < G ∧ InBand C bPre G ∧ InBand C bPre (k * G)) ↔ k ≤ 7 / 3 := by
  rw [pass_can_survive_iff hC hk, one_sub_bPre, one_add_bPre]
  constructor <;> intro h <;> linarith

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

end EmuGates.Pooler
