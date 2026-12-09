/-
# EmuGates.Certificate — T2: a Jacobian-error bound certifies the structure gate, sharply

Pre-registered structural comparison (quoted):

> INVENTED if F_emu ⋠ F_box/0.64 + I/τ². Some direction holds more emulator information than
> 1.56× the box's plus one range-width's worth.
> LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image.
> P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of coordinates not at
> a bound.

Setting. At one point `u`, `J = Dr(u)` is the whitened box Jacobian and `J + E` is the whitened
emulator Jacobian at the same point, so `E` is the Jacobian error. The Fisher matrices
`F_box = JᵀJ` and `F_emu = (J + E)ᵀ(J + E)` are represented by their quadratic forms
`fisherForm J` and `fisherForm (J + E)` (see `EmuGates.Basic`). `‖E‖` is the operator norm
`sup ‖E x‖ / ‖x‖` for the norms of the two spaces; with Euclidean norms on both sides this is
the quantity usually called the spectral norm of the matrix of `E`.

What is proved, for general `0 < c < 1` and `0 < τ` (the pre-registered instance is
`c = cPre = 16/25`, `τ = τPre = ln 1.5`):

* `certificate` (T2). `‖E‖ ≤ δ` and `δ * τ ≤ √(1 - c)` imply that the Fisher forms of `J + E`
  and `J` are neither INVENTED nor LOST. Hand proof: `‖a + b‖² ≤ ‖a‖²/c + ‖b‖²/(1 - c)`
  (`norm_add_sq_le`), because `a²/c + b²/(1 - c) - (a + b)²` is a perfect square
  (`perfect_square`). `fisherForm_le_of_dir_error_le` is the same bound one direction at a time.
* `certificate_cPre`, `certificate_pre`, `certificate_pre_numeric`. For `c = 16/25` the condition
  reads `δ * τ ≤ 3/5`; with `τ = ln 1.5` it holds whenever `‖E‖ ≤ 1.479`.
* `certificate_sharp`, `certificate_sharp_lost`, `certificate_iff` (sharpness). For every `δ`
  with `δ * τ > √(1 - c)` there are `J`, `E` on `ℝ` with `‖E‖ = δ` for which INVENTED holds
  (`E = δ`, `J = δ c / (1 - c)`, see `invented_extremal`), and a mirror pair for which LOST
  holds. So `δ * τ ≤ √(1 - c)` is exactly the set of error levels that certify the gate for
  every Jacobian. This is a worst case over `J`: for one particular `J` a larger error may
  still pass (`not_flagged_of_zero_jacobian`). The same threshold is sharp for Jacobians
  between two different spaces, such as `ℝ^d → ℝ^m` with `d, m ≥ 1` (`certificate_threshold`).
* Restriction to a subspace (`opNorm_comp_subtypeL_le`, `not_invented_restrict`,
  `not_lost_restrict`, `certificate_restrict`, `certificate_free`, `certificate_P3`).
  Restricting `J` and `E` to a subspace `S` cannot increase `‖E‖`, and restricting the two
  forms cannot create a flag, so the certificate survives the restriction to the free subspace
  on which P3 is evaluated (`freeSubspace`, `freeSubspace_eq_span`). The threshold stays sharp
  on every subspace that contains a nonzero vector (`certificate_restrict_iff`,
  `certificate_threshold_on_subspace`); for P3 at the pre-registered constants it reads
  `δ * ln 1.5 ≤ 3/5` as soon as one coordinate is free and the output space is not the zero
  space (`certificate_P3_iff`): `‖E‖ ≤ 1.479` always passes (`certificate_P3_numeric`) and
  `‖E‖ = 1.48` can fail (`certificate_P3_sharp_numeric`).
* A convenience beyond the target claim (`opNorm_le_sqrt_sum_sq_columns`,
  `certificate_of_columns`): on `ℝ^d` the hypothesis `‖E‖ ≤ δ` follows from a bound on the
  summed squared column norms of `E`.

Scope. These are statements about the rule. Nothing here shows that any emulator satisfies the
bound `‖E‖ ≤ δ` on real data.
-/
import EmuGates.Basic

noncomputable section

namespace EmuGates.Certificate

/-! ## The perfect square behind the certificate -/

/-- The perfect square of the hand proof:
`a²/c + b²/(1 - c) - (a + b)² = ((1 - c) a - c b)² / (c (1 - c))`, for `c ≠ 0` and `c ≠ 1`. -/
theorem perfect_square {c : ℝ} (hc0 : c ≠ 0) (hc1 : c ≠ 1) (a b : ℝ) :
    a ^ 2 / c + b ^ 2 / (1 - c) - (a + b) ^ 2
      = ((1 - c) * a - c * b) ^ 2 / (c * (1 - c)) := by
  have h1 : 1 - c ≠ 0 := sub_ne_zero.mpr (Ne.symm hc1)
  field_simp
  ring

/-- `(a + b)² ≤ a²/c + b²/(1 - c)` for `0 < c < 1`: the difference is the perfect square of
`perfect_square`. -/
theorem sq_add_le {c : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (a b : ℝ) :
    (a + b) ^ 2 ≤ a ^ 2 / c + b ^ 2 / (1 - c) := by
  have h := perfect_square hc0.ne' hc1.ne a b
  have h1 : 0 < 1 - c := by linarith
  have h2 : 0 ≤ ((1 - c) * a - c * b) ^ 2 / (c * (1 - c)) := by positivity
  linarith

/-- Equality case of `sq_add_le`: equality holds exactly when `(1 - c) a = c b`. This is where
the extremal pair of the sharpness statement comes from (`a = δ c / (1 - c)`, `b = δ`). -/
theorem sq_add_eq_iff {c : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (a b : ℝ) :
    (a + b) ^ 2 = a ^ 2 / c + b ^ 2 / (1 - c) ↔ (1 - c) * a = c * b := by
  have h := perfect_square hc0.ne' hc1.ne a b
  have h1 : 0 < 1 - c := by linarith
  have hpos : 0 < c * (1 - c) := by positivity
  constructor
  · intro heq
    have h0 : ((1 - c) * a - c * b) ^ 2 / (c * (1 - c)) = 0 := by linarith
    have h2 : ((1 - c) * a - c * b) ^ 2 = 0 := by
      rcases div_eq_zero_iff.mp h0 with h3 | h3
      · exact h3
      · exact absurd h3 hpos.ne'
    have h3 : (1 - c) * a - c * b = 0 := pow_eq_zero_iff (two_ne_zero) |>.mp h2
    linarith
  · intro heq
    have h0 : ((1 - c) * a - c * b) ^ 2 / (c * (1 - c)) = 0 := by
      rw [heq, sub_self, zero_pow two_ne_zero, zero_div]
    linarith

/-- The inequality of the hand proof, for vectors of a normed space:
`‖a + b‖² ≤ ‖a‖²/c + ‖b‖²/(1 - c)` for `0 < c < 1`. -/
theorem norm_add_sq_le {W : Type*} [SeminormedAddCommGroup W] {c : ℝ} (hc0 : 0 < c)
    (hc1 : c < 1) (a b : W) :
    ‖a + b‖ ^ 2 ≤ ‖a‖ ^ 2 / c + ‖b‖ ^ 2 / (1 - c) := by
  calc ‖a + b‖ ^ 2 ≤ (‖a‖ + ‖b‖) ^ 2 := by
        gcongr
        exact norm_add_le a b
    _ ≤ ‖a‖ ^ 2 / c + ‖b‖ ^ 2 / (1 - c) := sq_add_le hc0 hc1 _ _

/-! ## T2: the certificate -/

section Cert

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- The certificate one direction at a time. If, in the direction `x`, the difference of two
Jacobians satisfies `‖(A - B) x‖ * τ ≤ √(1 - c) * ‖x‖`, then the structural comparison holds in
that direction: `‖A x‖² ≤ ‖B x‖² / c + ‖x‖² / τ²`. Read contrapositively: a direction that is
flagged is a direction in which the Jacobian error itself exceeds `√(1 - c) / τ` per unit
length. -/
theorem fisherForm_le_of_dir_error_le {c τ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (A B : V →L[ℝ] W) (x : V) (h : ‖(A - B) x‖ * τ ≤ Real.sqrt (1 - c) * ‖x‖) :
    fisherForm A x ≤ fisherForm B x / c + ‖x‖ ^ 2 / τ ^ 2 := by
  have h1c : 0 < 1 - c := by linarith
  have hsq : (‖(A - B) x‖ * τ) ^ 2 ≤ (1 - c) * ‖x‖ ^ 2 := by
    calc (‖(A - B) x‖ * τ) ^ 2 ≤ (Real.sqrt (1 - c) * ‖x‖) ^ 2 := by gcongr
      _ = (1 - c) * ‖x‖ ^ 2 := by rw [mul_pow, Real.sq_sqrt h1c.le]
  have hE2 : ‖(A - B) x‖ ^ 2 / (1 - c) ≤ ‖x‖ ^ 2 / τ ^ 2 := by
    rw [div_le_div_iff₀ h1c (by positivity)]
    calc ‖(A - B) x‖ ^ 2 * τ ^ 2 = (‖(A - B) x‖ * τ) ^ 2 := by ring
      _ ≤ (1 - c) * ‖x‖ ^ 2 := hsq
      _ = ‖x‖ ^ 2 * (1 - c) := by ring
  have hAx : A x = B x + (A - B) x := by
    rw [sub_apply, add_sub_cancel]
  simp only [fisherForm_apply]
  calc ‖A x‖ ^ 2 = ‖B x + (A - B) x‖ ^ 2 := by rw [← hAx]
    _ ≤ ‖B x‖ ^ 2 / c + ‖(A - B) x‖ ^ 2 / (1 - c) := norm_add_sq_le hc0 hc1 _ _
    _ ≤ ‖B x‖ ^ 2 / c + ‖x‖ ^ 2 / τ ^ 2 := by gcongr

/-- One-sided core of the certificate, symmetric in the two Jacobians: if
`‖A - B‖ * τ ≤ √(1 - c)` then `F_A ⪯ F_B / c + I / τ²`, i.e. the pair `(A, B)` is not flagged.
Applied to `(J + E, J)` it rules out INVENTED, applied to `(J, J + E)` it rules out LOST. -/
theorem not_invented_of_norm_sub_le {c τ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (A B : V →L[ℝ] W) (h : ‖A - B‖ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fisherForm A) (fisherForm B) := by
  rw [not_invented_iff]
  intro x
  apply fisherForm_le_of_dir_error_le hc0 hc1 hτ
  calc ‖(A - B) x‖ * τ ≤ ‖A - B‖ * ‖x‖ * τ := by
        gcongr
        exact (A - B).le_opNorm x
    _ = ‖A - B‖ * τ * ‖x‖ := by ring
    _ ≤ Real.sqrt (1 - c) * ‖x‖ := by gcongr

/-- **T2 (certificate).** A bound on the Jacobian error certifies the structure gate.
`J` is the whitened box Jacobian at a point, `J + E` the emulator Jacobian at the same point,
`0 < c < 1` the structural factor and `τ > 0` the range width. If the operator norm of the error
satisfies `‖E‖ ≤ δ` with `δ * τ ≤ √(1 - c)`, then the Fisher forms of `J + E` and `J` are
neither INVENTED nor LOST, that is, for every direction `x`
`‖(J + E) x‖² ≤ ‖J x‖² / c + ‖x‖² / τ²` and `‖J x‖² ≤ ‖(J + E) x‖² / c + ‖x‖² / τ²`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². Some direction holds more emulator
information than 1.56× the box's plus one range-width's worth." "LOST if F_box ⋠ F_emu/0.64 +
I/τ². The mirror image." "P3, same structure at û_emu: neither INVENTED nor LOST, on the
subspace of coordinates not at a bound." (The subspace is treated in `certificate_restrict`.)

Hand proof: `‖a + b‖² ≤ ‖a‖²/c + ‖b‖²/(1 - c)` with `a = J x`, `b = E x`, and
`‖E x‖² / (1 - c) ≤ δ² ‖x‖² / (1 - c) ≤ ‖x‖² / τ²`. For LOST write `J x = (J + E) x - E x`. -/
theorem certificate {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (J E : V →L[ℝ] W) (hE : ‖E‖ ≤ δ) (hδ : δ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost c τ (fisherForm (J + E)) (fisherForm J) := by
  have h : ‖E‖ * τ ≤ Real.sqrt (1 - c) := le_trans (by gcongr) hδ
  constructor
  · apply not_invented_of_norm_sub_le hc0 hc1 hτ
    rwa [add_sub_cancel_left]
  · rw [lost_iff_invented_swap]
    apply not_invented_of_norm_sub_le hc0 hc1 hτ
    rwa [sub_add_cancel_left, norm_neg]

/-- Non-vacuity of `certificate` on `ℝ`: box Jacobian `2`, error `1/2`, `c = 16/25`, `τ = 1`,
`δ = 1/2`; here `δ * τ = 1/2 ≤ 3/5 = √(1 - c)` and the error is not zero. -/
example :
    ¬ Invented (16 / 25) 1
        (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ
          + (1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) ∧
      ¬ Lost (16 / 25) 1
        (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ
          + (1 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) :=
  certificate (c := 16 / 25) (τ := 1) (δ := 1 / 2) (by norm_num) (by norm_num) one_pos _ _
    (by rw [norm_smul, ContinuousLinearMap.norm_id]; norm_num) (by norm_num)

/-- The certificate with the condition squared, which avoids the square root:
`‖E‖ ≤ δ` and `(δ * τ)² ≤ 1 - c` give neither INVENTED nor LOST. (Since `δ * τ ≥ 0` this
hypothesis is the same condition as `δ * τ ≤ √(1 - c)`.) -/
theorem certificate_of_sq_le {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (J E : V →L[ℝ] W) (hE : ‖E‖ ≤ δ) (hδ : (δ * τ) ^ 2 ≤ 1 - c) :
    ¬ Invented c τ (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost c τ (fisherForm (J + E)) (fisherForm J) := by
  have hδ0 : 0 ≤ δ := (norm_nonneg E).trans hE
  have h0 : 0 ≤ δ * τ := mul_nonneg hδ0 hτ.le
  exact certificate hc0 hc1 hτ J E hE ((Real.le_sqrt h0 (by linarith)).mpr hδ)

/-- The certificate stated for two Jacobians instead of a Jacobian and an error: if the emulator
and box Jacobians at a point satisfy `‖Jemu - Jbox‖ ≤ δ` with `δ * τ ≤ √(1 - c)`, their Fisher
forms are neither INVENTED nor LOST. -/
theorem certificate_sub {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (Jemu Jbox : V →L[ℝ] W) (hE : ‖Jemu - Jbox‖ ≤ δ) (hδ : δ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fisherForm Jemu) (fisherForm Jbox) ∧
      ¬ Lost c τ (fisherForm Jemu) (fisherForm Jbox) := by
  have h := certificate hc0 hc1 hτ Jbox (Jemu - Jbox) hE hδ
  rwa [add_sub_cancel] at h

/-- Non-vacuity of `certificate_sub` on `ℝ`: emulator Jacobian `5/2`, box Jacobian `2`,
`c = 16/25`, `τ = 1`, `δ = 1/2`. -/
example :
    ¬ Invented (16 / 25) 1 (fisherForm ((5 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) ∧
      ¬ Lost (16 / 25) 1 (fisherForm ((5 / 2 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((2 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) :=
  certificate_sub (c := 16 / 25) (τ := 1) (δ := 1 / 2) (by norm_num) (by norm_num) one_pos _ _
    (by rw [← sub_smul, norm_smul, ContinuousLinearMap.norm_id]; norm_num) (by norm_num)

/-! ### The pre-registered instance -/

/-- **T2 (certificate, structural factor 0.64).** For `c = cPre = 16/25` the condition of
`certificate` reads `δ * τ ≤ 3/5`, because `√(1 - 16/25) = 3/5`.

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64 (sensitivity rows 0.72
and 0.5); …". -/
theorem certificate_cPre {τ δ : ℝ} (hτ : 0 < τ) (J E : V →L[ℝ] W) (hE : ‖E‖ ≤ δ)
    (hδ : δ * τ ≤ 3 / 5) :
    ¬ Invented cPre τ (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost cPre τ (fisherForm (J + E)) (fisherForm J) :=
  certificate cPre_pos cPre_lt_one hτ J E hE (by rw [sqrt_one_sub_cPre]; exact hδ)

/-- Non-vacuity of `certificate_cPre`, on the boundary: `τ = 1`, error `3/5` (so `δ * τ = 3/5`
exactly), box Jacobian `7`. -/
example :
    ¬ Invented cPre 1
        (fisherForm ((7 : ℝ) • ContinuousLinearMap.id ℝ ℝ
          + (3 / 5 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((7 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) ∧
      ¬ Lost cPre 1
        (fisherForm ((7 : ℝ) • ContinuousLinearMap.id ℝ ℝ
          + (3 / 5 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((7 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) :=
  certificate_cPre (δ := 3 / 5) one_pos _ _
    (by rw [norm_smul, ContinuousLinearMap.norm_id]; norm_num) (by norm_num)

/-- **T2 (certificate, pre-registered instance).** With the pre-registered constants
`c = cPre = 0.64` and `τ = τPre = ln 1.5`: if the Jacobian error satisfies `‖E‖ * ln 1.5 ≤ 3/5`
then the Fisher forms of `J + E` and `J` are neither INVENTED nor LOST.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²." "LOST if F_box ⋠ F_emu/0.64 + I/τ².
The mirror image." "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64 …". -/
theorem certificate_pre (J E : V →L[ℝ] W) (hE : ‖E‖ * τPre ≤ 3 / 5) :
    ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J) :=
  certificate_cPre τPre_pos J E le_rfl hE

end Cert

/-- `ln 1.5 = ln 3 - ln 2`. -/
theorem τPre_eq : τPre = Real.log 3 - Real.log 2 := by
  rw [τPre, Real.log_div (by norm_num) (by norm_num)]

/-- Numerical upper bound `ln 1.5 < 0.4054651085`. -/
theorem τPre_lt : τPre < 0.4054651085 := by
  have h3 := Real.log_three_lt_d9
  have h2 := Real.log_two_gt_d9
  rw [τPre_eq]
  norm_num at h3 h2 ⊢
  linarith

/-- Numerical lower bound `0.4054651077 < ln 1.5`. -/
theorem τPre_gt : 0.4054651077 < τPre := by
  have h3 := Real.log_three_gt_d9
  have h2 := Real.log_two_lt_d9
  rw [τPre_eq]
  norm_num at h3 h2 ⊢
  linarith

section CertNumeric

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T2 (certificate, pre-registered instance, explicit number).** With `c = 0.64` and
`τ = ln 1.5`, a Jacobian error of operator norm at most `1.479` certifies the structure gate:
neither INVENTED nor LOST. (The exact threshold is `0.6 / ln 1.5`; `1.479` is below it and
`1.48` is above it, see `certificate_pre_sharp_numeric`.)

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64 …". -/
theorem certificate_pre_numeric (J E : V →L[ℝ] W) (hE : ‖E‖ ≤ 1.479) :
    ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J) := by
  refine certificate_cPre τPre_pos J E hE ?_
  have h := τPre_lt
  norm_num at h ⊢
  linarith

/-- Non-vacuity of `certificate_pre` on `ℝ`: box Jacobian `3`, error `1`, and
`1 * ln 1.5 ≤ 3/5`. -/
example :
    ¬ Invented cPre τPre
        (fisherForm ((3 : ℝ) • ContinuousLinearMap.id ℝ ℝ + ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((3 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) ∧
      ¬ Lost cPre τPre
        (fisherForm ((3 : ℝ) • ContinuousLinearMap.id ℝ ℝ + ContinuousLinearMap.id ℝ ℝ))
        (fisherForm ((3 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) := by
  refine certificate_pre _ _ ?_
  have h := τPre_lt
  rw [ContinuousLinearMap.norm_id, one_mul]
  norm_num at h
  linarith

/-- Non-vacuity of `certificate_pre_numeric` in `ℝ²`: any box Jacobian `J`, with the
identity as Jacobian error (operator norm at most `1`, not zero). -/
example (J : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2)) :
    ¬ Invented cPre τPre
        (fisherForm (J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))))
        (fisherForm J) ∧
      ¬ Lost cPre τPre
        (fisherForm (J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))))
        (fisherForm J) :=
  certificate_pre_numeric J _ (ContinuousLinearMap.norm_id_le.trans (by norm_num))

/-- The sensitivity row `c = 0.72`: the general certificate applies with `(δ τ)² ≤ 0.28`. -/
example (J E : V →L[ℝ] W) (h : (‖E‖ * τPre) ^ 2 ≤ 7 / 25) :
    ¬ Invented (18 / 25) τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost (18 / 25) τPre (fisherForm (J + E)) (fisherForm J) :=
  certificate_of_sq_le (by norm_num) (by norm_num) τPre_pos J E le_rfl (by norm_num; exact h)

/-- The sensitivity row `c = 0.5`: the general certificate applies with `(δ τ)² ≤ 0.5`. -/
example (J E : V →L[ℝ] W) (h : (‖E‖ * τPre) ^ 2 ≤ 1 / 2) :
    ¬ Invented (1 / 2) τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost (1 / 2) τPre (fisherForm (J + E)) (fisherForm J) :=
  certificate_of_sq_le (by norm_num) (by norm_num) τPre_pos J E le_rfl (by norm_num; exact h)

end CertNumeric

/-! ## T2: sharpness -/

section Sharp

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- The Fisher form of a multiple `a • id` of the identity is `a² ‖x‖²`. -/
theorem fisherForm_smul_id (a : ℝ) (x : V) :
    fisherForm (a • ContinuousLinearMap.id ℝ V) x = a ^ 2 * ‖x‖ ^ 2 := by
  simp [fisherForm, norm_smul, mul_pow]

/-- On a space with a nonzero vector, the operator norm of `a • id` is `|a|`. -/
theorem norm_smul_id [Nontrivial V] (a : ℝ) : ‖a • ContinuousLinearMap.id ℝ V‖ = |a| := by
  rw [norm_smul, ContinuousLinearMap.norm_id, mul_one, Real.norm_eq_abs]

/-- The scalar computation behind sharpness: with `J = δ c / (1 - c)` and `E = δ`,
`(J + E)² - J²/c - 1/τ² = ((δ τ)² - (1 - c)) / ((1 - c) τ²)`, which is positive as soon as
`δ τ > √(1 - c)`. -/
theorem sharp_ineq {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) :
    (δ * c / (1 - c)) ^ 2 / c + 1 / τ ^ 2 < (δ * c / (1 - c) + δ) ^ 2 := by
  have hc : c ≠ 0 := hc0.ne'
  have h1c : 0 < 1 - c := by linarith
  have hsq : 1 - c < (δ * τ) ^ 2 := by
    calc 1 - c = (Real.sqrt (1 - c)) ^ 2 := (Real.sq_sqrt h1c.le).symm
      _ < (δ * τ) ^ 2 := by gcongr
  have key : (δ * c / (1 - c) + δ) ^ 2 - ((δ * c / (1 - c)) ^ 2 / c + 1 / τ ^ 2)
      = ((δ * τ) ^ 2 - (1 - c)) / ((1 - c) * τ ^ 2) := by
    field_simp
    ring
  have hpos : 0 < ((δ * τ) ^ 2 - (1 - c)) / ((1 - c) * τ ^ 2) := by
    have : 0 < (δ * τ) ^ 2 - (1 - c) := by linarith
    positivity
  linarith

/-- The extremal pair, direction by direction: for `δ * τ > √(1 - c)`, the box Jacobian
`J = (δ c / (1 - c)) • id` with the error `E = δ • id` violates the rule in every nonzero
direction `x`: `‖(J + E) x‖² > ‖J x‖² / c + ‖x‖² / τ²`. -/
theorem extremal_gt {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) {x : V} (hx : x ≠ 0) :
    fisherForm ((δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V) x / c + ‖x‖ ^ 2 / τ ^ 2
      < fisherForm ((δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V
        + δ • ContinuousLinearMap.id ℝ V) x := by
  have hn : 0 < ‖x‖ := norm_pos_iff.mpr hx
  rw [← add_smul, fisherForm_smul_id, fisherForm_smul_id]
  have h := sharp_ineq hc0 hc1 hτ hδ
  calc (δ * c / (1 - c)) ^ 2 * ‖x‖ ^ 2 / c + ‖x‖ ^ 2 / τ ^ 2
      = ((δ * c / (1 - c)) ^ 2 / c + 1 / τ ^ 2) * ‖x‖ ^ 2 := by ring
    _ < (δ * c / (1 - c) + δ) ^ 2 * ‖x‖ ^ 2 := by gcongr

/-- The extremal pair is flagged. On any space with a nonzero vector, for `δ * τ > √(1 - c)`,
the box Jacobian `J = (δ c / (1 - c)) • id` with the error `E = δ • id` is INVENTED. -/
theorem invented_extremal [Nontrivial V] {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) :
    Invented c τ
      (fisherForm ((δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V
        + δ • ContinuousLinearMap.id ℝ V))
      (fisherForm ((δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V)) := by
  obtain ⟨x, hx⟩ := exists_ne (0 : V)
  exact ⟨x, extremal_gt hc0 hc1 hτ hδ hx⟩

/-- At the threshold itself, `δ * τ = √(1 - c)`, the extremal pair sits exactly on the rule:
`F_emu = F_box / c + I / τ²` in every direction. So it is not flagged (as `certificate` says),
and the inequality certified by `certificate` cannot be improved. -/
theorem extremal_eq {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : δ * τ = Real.sqrt (1 - c)) (x : V) :
    fisherForm ((δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V
        + δ • ContinuousLinearMap.id ℝ V) x
      = fisherForm ((δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V) x / c
        + ‖x‖ ^ 2 / τ ^ 2 := by
  have h1c : 0 < 1 - c := by linarith
  have hc : c ≠ 0 := hc0.ne'
  have hτ0 : τ ≠ 0 := hτ.ne'
  have hsq : δ ^ 2 * τ ^ 2 = 1 - c := by
    rw [← mul_pow, hδ, Real.sq_sqrt h1c.le]
  rw [← add_smul, fisherForm_smul_id, fisherForm_smul_id]
  field_simp
  linear_combination (‖x‖ ^ 2 * (1 - c)) * hsq

/-- `extremal_eq` at concrete values: `c = 16/25`, `τ = 1`, `δ = 3/5` (on the threshold). The
box Jacobian is `(3/5)(16/25)/(9/25) = 16/15`, the emulator Jacobian is `16/15 + 3/5 = 5/3`, and
`(5/3)² = (16/15)² / (16/25) + 1`. -/
example (x : ℝ) :
    fisherForm (((3 / 5 : ℝ) * cPre / (1 - cPre)) • ContinuousLinearMap.id ℝ ℝ
        + (3 / 5 : ℝ) • ContinuousLinearMap.id ℝ ℝ) x
      = fisherForm (((3 / 5 : ℝ) * cPre / (1 - cPre)) • ContinuousLinearMap.id ℝ ℝ) x / cPre
        + ‖x‖ ^ 2 / (1 : ℝ) ^ 2 :=
  extremal_eq cPre_pos cPre_lt_one one_pos (by rw [sqrt_one_sub_cPre, mul_one]) x

end Sharp

section SharpExists

/-- Sharpness on any normed space `V` with a nonzero vector (for instance `ℝ`, or `ℝ^d` with
`d ≥ 1`): for every `δ` with `δ * τ > √(1 - c)` there are a Jacobian `J` and an error `E` on
`V` with `‖E‖ = δ` exactly for which INVENTED holds. Witnesses: `E = δ • id`,
`J = (δ c / (1 - c)) • id`. -/
theorem exists_invented_of_gt (V : Type*) [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Nontrivial V] {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : V →L[ℝ] V, ‖E‖ = δ ∧ Invented c τ (fisherForm (J + E)) (fisherForm J) := by
  have hδ0 : 0 < δ := by
    have h : 0 < δ * τ := lt_of_le_of_lt (Real.sqrt_nonneg _) hδ
    exact pos_of_mul_pos_left h hτ.le
  refine ⟨(δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V, δ • ContinuousLinearMap.id ℝ V,
    ?_, invented_extremal hc0 hc1 hτ hδ⟩
  rw [norm_smul_id, abs_of_pos hδ0]

/-- The mirror of `exists_invented_of_gt`: for every `δ` with `δ * τ > √(1 - c)` there are `J`
and `E` on `V` with `‖E‖ = δ` for which LOST holds. Witnesses: box Jacobian
`J = (δ / (1 - c)) • id` and error `E = -δ • id` (the pair of `exists_invented_of_gt` with the
roles of box and emulator exchanged). -/
theorem exists_lost_of_gt (V : Type*) [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Nontrivial V] {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : V →L[ℝ] V, ‖E‖ = δ ∧ Lost c τ (fisherForm (J + E)) (fisherForm J) := by
  obtain ⟨J, E, hE, h⟩ := exists_invented_of_gt V hc0 hc1 hτ hδ
  refine ⟨J + E, -E, by rw [norm_neg, hE], ?_⟩
  rw [lost_iff_invented_swap, add_neg_cancel_right]
  exact h

/-- **T2 (sharpness).** The constant in `certificate` cannot be improved. For `0 < c < 1`,
`τ > 0` and every `δ` with `δ * τ > √(1 - c)` there are a Jacobian `J` and an error `E` on `ℝ`
with `‖E‖ = δ` for which INVENTED holds between the Fisher forms of `J + E` and `J`
(`E = δ`, `J = δ c / (1 - c)`; see `invented_extremal` for the explicit pair).

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ². Some direction holds more emulator
information than 1.56× the box's plus one range-width's worth." -/
theorem certificate_sharp {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = δ ∧ Invented c τ (fisherForm (J + E)) (fisherForm J) :=
  exists_invented_of_gt ℝ hc0 hc1 hτ hδ

/-- **T2 (sharpness, mirror).** For `0 < c < 1`, `τ > 0` and every `δ` with
`δ * τ > √(1 - c)` there are `J` and `E` on `ℝ` with `‖E‖ = δ` for which LOST holds between the
Fisher forms of `J + E` and `J` (`J = δ / (1 - c)`, `E = -δ`).

Pre-registration: "LOST if F_box ⋠ F_emu/0.64 + I/τ². The mirror image." -/
theorem certificate_sharp_lost {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = δ ∧ Lost c τ (fisherForm (J + E)) (fisherForm J) :=
  exists_lost_of_gt ℝ hc0 hc1 hτ hδ

/-- Non-vacuity of `certificate_sharp`: `c = 16/25`, `τ = 1`, `δ = 1`, and `1 > 3/5`. -/
example :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = 1 ∧ Invented (16 / 25) 1 (fisherForm (J + E)) (fisherForm J) :=
  certificate_sharp (by norm_num) (by norm_num) one_pos (by norm_num)

/-- The same instance checked by hand, without the theorem: box Jacobian `16/9`, error `1`,
direction `x = 1`. Indeed `(25/9)² = 625/81 > 400/81 + 1 = (16/9)² / (16/25) + 1`. -/
example :
    Invented (16 / 25) 1
      (fisherForm ((16 / 9 : ℝ) • ContinuousLinearMap.id ℝ ℝ
        + (1 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
      (fisherForm ((16 / 9 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) := by
  refine ⟨1, ?_⟩
  rw [← add_smul, fisherForm_smul_id, fisherForm_smul_id]
  norm_num

/-- Non-vacuity of `certificate_sharp_lost`: `c = 16/25`, `τ = 1`, `δ = 1`. -/
example :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = 1 ∧ Lost (16 / 25) 1 (fisherForm (J + E)) (fisherForm J) :=
  certificate_sharp_lost (by norm_num) (by norm_num) one_pos (by norm_num)

/-- The mirror instance checked by hand: box Jacobian `25/9`, error `-1` (emulator Jacobian
`16/9`), direction `x = 1`. The box holds `625/81`, more than `400/81 + 1`. -/
example :
    Lost (16 / 25) 1
      (fisherForm ((25 / 9 : ℝ) • ContinuousLinearMap.id ℝ ℝ
        + (-1 : ℝ) • ContinuousLinearMap.id ℝ ℝ))
      (fisherForm ((25 / 9 : ℝ) • ContinuousLinearMap.id ℝ ℝ)) := by
  rw [lost_iff_invented_swap]
  refine ⟨1, ?_⟩
  rw [← add_smul, fisherForm_smul_id, fisherForm_smul_id]
  norm_num

/-- **T2 (sharp threshold).** Certificate and sharpness together: on a normed space `V` with a
nonzero vector, an error level `δ` certifies the structure gate for every box Jacobian `J` and
every error `E` with `‖E‖ ≤ δ` if and only if `δ * τ ≤ √(1 - c)`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²." "LOST if F_box ⋠ F_emu/0.64 + I/τ².
The mirror image." -/
theorem certificate_iff (V : Type*) [NormedAddCommGroup V] [NormedSpace ℝ V] [Nontrivial V]
    {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) :
    (∀ J E : V →L[ℝ] V, ‖E‖ ≤ δ →
        ¬ Invented c τ (fisherForm (J + E)) (fisherForm J) ∧
          ¬ Lost c τ (fisherForm (J + E)) (fisherForm J)) ↔
      δ * τ ≤ Real.sqrt (1 - c) := by
  constructor
  · intro h
    by_contra hlt
    obtain ⟨J, E, hE, hI⟩ := exists_invented_of_gt V hc0 hc1 hτ (not_le.mp hlt)
    exact (h J E hE.le).1 hI
  · intro h J E hE
    exact certificate hc0 hc1 hτ J E hE h

/-- **T2 (sharpness, pre-registered instance).** With `c = 0.64` and `τ = ln 1.5`: for every
`δ` with `δ * ln 1.5 > 3/5` there are `J`, `E` on `ℝ` with `‖E‖ = δ` for which INVENTED holds.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²." "Thresholds: σ_f = τ = ln 1.5;
structural factor 0.64 …". -/
theorem certificate_sharp_pre {δ : ℝ} (hδ : 3 / 5 < δ * τPre) :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = δ ∧ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) :=
  certificate_sharp cPre_pos cPre_lt_one τPre_pos (by rw [sqrt_one_sub_cPre]; exact hδ)

/-- **T2 (sharpness, pre-registered instance, explicit number).** With `c = 0.64` and
`τ = ln 1.5` a Jacobian error of operator norm `1.48` can already be flagged INVENTED, while
`1.479` cannot (`certificate_pre_numeric`).

Pre-registration: "Thresholds: σ_f = τ = ln 1.5; structural factor 0.64 …". -/
theorem certificate_pre_sharp_numeric :
    ∃ J E : ℝ →L[ℝ] ℝ, ‖E‖ = 1.48 ∧
      Invented cPre τPre (fisherForm (J + E)) (fisherForm J) := by
  refine certificate_sharp_pre ?_
  have h := τPre_gt
  norm_num at h ⊢
  linarith

/-- The sharp threshold at the pre-registered constants, on `ℝ`: the level `δ` certifies the
gate for all `J`, `E` with `‖E‖ ≤ δ` if and only if `δ * ln 1.5 ≤ 3/5`. -/
example (δ : ℝ) :
    (∀ J E : ℝ →L[ℝ] ℝ, ‖E‖ ≤ δ →
        ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
          ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J)) ↔
      δ * τPre ≤ 3 / 5 := by
  rw [← sqrt_one_sub_cPre]
  exact certificate_iff ℝ cPre_pos cPre_lt_one τPre_pos

/-- The same sharp threshold in `ℝ²`. -/
example (δ : ℝ) :
    (∀ J E : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2), ‖E‖ ≤ δ →
        ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
          ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J)) ↔
      δ * τPre ≤ 3 / 5 := by
  rw [← sqrt_one_sub_cPre]
  exact certificate_iff _ cPre_pos cPre_lt_one τPre_pos

/-- The threshold is a worst case over the box Jacobian; the certificate is sufficient, not
necessary, for one particular `J`. With the box Jacobian `J = 0`, every error with
`‖E‖ * τ ≤ 1` passes, although `certificate` only covers `‖E‖ * τ ≤ √(1 - c) < 1`. -/
theorem not_flagged_of_zero_jacobian {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [NormedAddCommGroup W] [NormedSpace ℝ W] {c τ : ℝ} (hc0 : 0 < c) (hτ : 0 < τ)
    (E : V →L[ℝ] W) (hE : ‖E‖ * τ ≤ 1) :
    ¬ Invented c τ (fisherForm (0 + E)) (fisherForm (0 : V →L[ℝ] W)) ∧
      ¬ Lost c τ (fisherForm (0 + E)) (fisherForm (0 : V →L[ℝ] W)) := by
  constructor
  · rw [not_invented_iff]
    intro x
    have h2 : ‖E x‖ * τ ≤ ‖x‖ := by
      calc ‖E x‖ * τ ≤ ‖E‖ * ‖x‖ * τ := by
            gcongr
            exact E.le_opNorm x
        _ = ‖E‖ * τ * ‖x‖ := by ring
        _ ≤ 1 * ‖x‖ := by gcongr
        _ = ‖x‖ := one_mul _
    have h3 : ‖E x‖ ^ 2 ≤ ‖x‖ ^ 2 / τ ^ 2 := by
      rw [le_div_iff₀ (by positivity)]
      calc ‖E x‖ ^ 2 * τ ^ 2 = (‖E x‖ * τ) ^ 2 := by ring
        _ ≤ ‖x‖ ^ 2 := by gcongr
    simp only [fisherForm_apply, zero_add, zero_apply, norm_zero]
    rw [zero_pow two_ne_zero, zero_div, zero_add]
    exact h3
  · rw [not_lost_iff]
    intro x
    have h1 : 0 ≤ fisherForm (0 + E) x / c := div_nonneg (fisherForm_nonneg _ _) hc0.le
    have h2 : 0 ≤ ‖x‖ ^ 2 / τ ^ 2 := by positivity
    simp only [fisherForm_apply, zero_apply, norm_zero] at h1 ⊢
    rw [zero_pow two_ne_zero]
    linarith

/-- The error `E = 1` on `ℝ` with `c = 16/25`, `τ = 1` (so `‖E‖ * τ = 1 > 3/5`): flagged with the
box Jacobian `16/9` (example above), not flagged with the box Jacobian `0`. -/
example :
    ¬ Invented (16 / 25) 1 (fisherForm (0 + ContinuousLinearMap.id ℝ ℝ))
        (fisherForm (0 : ℝ →L[ℝ] ℝ)) ∧
      ¬ Lost (16 / 25) 1 (fisherForm (0 + ContinuousLinearMap.id ℝ ℝ))
        (fisherForm (0 : ℝ →L[ℝ] ℝ)) :=
  not_flagged_of_zero_jacobian (by norm_num) one_pos _
    (by rw [ContinuousLinearMap.norm_id, mul_one])

end SharpExists

/-! ### Sharpness for Jacobians between two different spaces

The Jacobian of the setting maps the parameter space `ℝ^d` to the residual space `ℝ^m`, so it is
not square in general. The threshold is the same: the extremal pair is built on a rank-one map
instead of the identity. -/

section SharpRect

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- For a nonzero direction `x` and an output space with a nonzero vector there is a linear map
`T` of operator norm `1` that keeps the length of `x`: `‖T x‖ = ‖x‖`. (A norm-one functional
that attains its norm at `x`, which exists by the Hahn–Banach theorem, times a unit vector of
the output space.) -/
theorem exists_norm_one_map [Nontrivial W] {x : V} (hx : x ≠ 0) :
    ∃ T : V →L[ℝ] W, ‖T‖ = 1 ∧ ‖T x‖ = ‖x‖ := by
  obtain ⟨g, hg, hgx⟩ := exists_dual_vector ℝ x (norm_ne_zero_iff.mpr hx)
  obtain ⟨w₀, hw₀⟩ := exists_ne (0 : W)
  have hw1 : ‖‖w₀‖⁻¹ • w₀‖ = 1 := by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.mpr hw₀)]
  refine ⟨g.smulRight (‖w₀‖⁻¹ • w₀), ?_, ?_⟩
  · rw [ContinuousLinearMap.norm_smulRight_apply, hg, hw1, mul_one]
  · rw [ContinuousLinearMap.smulRight_apply, norm_smul, hw1, mul_one, hgx]
    simp

/-- Sharpness one direction at a time, for Jacobians `V →L[ℝ] W`. Let `x ≠ 0` be any direction
of the parameter space and let the output space contain a nonzero vector. For every `δ` with
`δ * τ > √(1 - c)` there are `J`, `E` with `‖E‖ = δ` that violate the rule in the direction `x`:
`‖(J + E) x‖² > ‖J x‖² / c + ‖x‖² / τ²`. Witnesses: `E = δ • T`, `J = (δ c / (1 - c)) • T` with
`T` from `exists_norm_one_map`. -/
theorem exists_flagged_direction [Nontrivial W] {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1)
    (hτ : 0 < τ) (hδ : Real.sqrt (1 - c) < δ * τ) {x : V} (hx : x ≠ 0) :
    ∃ J E : V →L[ℝ] W, ‖E‖ = δ ∧
      fisherForm J x / c + ‖x‖ ^ 2 / τ ^ 2 < fisherForm (J + E) x := by
  obtain ⟨T, hT, hTx⟩ := exists_norm_one_map (W := W) hx
  have hδ0 : 0 < δ := by
    have h : 0 < δ * τ := lt_of_le_of_lt (Real.sqrt_nonneg _) hδ
    exact pos_of_mul_pos_left h hτ.le
  have hn : 0 < ‖x‖ := norm_pos_iff.mpr hx
  have hJ : fisherForm ((δ * c / (1 - c)) • T) x = (δ * c / (1 - c)) ^ 2 * ‖x‖ ^ 2 := by
    rw [fisherForm_apply, smul_apply, norm_smul, hTx, mul_pow, Real.norm_eq_abs, sq_abs]
  have hJE : fisherForm ((δ * c / (1 - c)) • T + δ • T) x
      = (δ * c / (1 - c) + δ) ^ 2 * ‖x‖ ^ 2 := by
    rw [← add_smul, fisherForm_apply, smul_apply, norm_smul, hTx, mul_pow, Real.norm_eq_abs,
      sq_abs]
  refine ⟨(δ * c / (1 - c)) • T, δ • T, ?_, ?_⟩
  · rw [norm_smul, hT, mul_one, Real.norm_eq_abs, abs_of_pos hδ0]
  · rw [hJ, hJE]
    have h := sharp_ineq hc0 hc1 hτ hδ
    calc (δ * c / (1 - c)) ^ 2 * ‖x‖ ^ 2 / c + ‖x‖ ^ 2 / τ ^ 2
        = ((δ * c / (1 - c)) ^ 2 / c + 1 / τ ^ 2) * ‖x‖ ^ 2 := by ring
      _ < (δ * c / (1 - c) + δ) ^ 2 * ‖x‖ ^ 2 := by gcongr

end SharpRect

/-- **T2 (sharp threshold, Jacobians between two spaces).** Let the parameter space `V` and the
output space `W` each contain a nonzero vector (for instance `ℝ^d` and `ℝ^m` with `d, m ≥ 1`).
An error level `δ` certifies the structure gate for every box Jacobian `J : V → W` and every
error `E` with `‖E‖ ≤ δ` if and only if `δ * τ ≤ √(1 - c)`. This extends `certificate_iff`, where
`W = V`.

Pre-registration: "INVENTED if F_emu ⋠ F_box/0.64 + I/τ²." "LOST if F_box ⋠ F_emu/0.64 + I/τ².
The mirror image." -/
theorem certificate_threshold (V W : Type*) [NormedAddCommGroup V] [NormedSpace ℝ V]
    [NormedAddCommGroup W] [NormedSpace ℝ W] [Nontrivial V] [Nontrivial W]
    {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) :
    (∀ J E : V →L[ℝ] W, ‖E‖ ≤ δ →
        ¬ Invented c τ (fisherForm (J + E)) (fisherForm J) ∧
          ¬ Lost c τ (fisherForm (J + E)) (fisherForm J)) ↔
      δ * τ ≤ Real.sqrt (1 - c) := by
  constructor
  · intro h
    by_contra hlt
    obtain ⟨x, hx⟩ := exists_ne (0 : V)
    obtain ⟨J, E, hE, hI⟩ :=
      exists_flagged_direction (W := W) hc0 hc1 hτ (not_le.mp hlt) hx
    exact (h J E hE.le).1 ⟨x, hI⟩
  · intro h J E hE
    exact certificate hc0 hc1 hτ J E hE h

/-- The sharp threshold at the pre-registered constants for three parameters and five
residuals: the level `δ` certifies the gate for all `J`, `E` with `‖E‖ ≤ δ` if and only if
`δ * ln 1.5 ≤ 3/5`. -/
example (δ : ℝ) :
    (∀ J E : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 5), ‖E‖ ≤ δ →
        ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
          ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J)) ↔
      δ * τPre ≤ 3 / 5 := by
  rw [← sqrt_one_sub_cPre]
  exact certificate_threshold _ _ cPre_pos cPre_lt_one τPre_pos

/-! ## T2: the certificate survives restriction to a subspace

P3 is evaluated "on the subspace of coordinates not at a bound". For a subspace `S` of the
parameter space, the restricted Jacobian is `J.comp S.subtypeL` (`S.subtypeL` is the inclusion
of `S`), and the norm on `S` is the restricted norm, so `Invented`/`Lost` on `S` compare the
restricted forms against `I / τ²` on `S`, direction by direction in `S`. -/

section Restrict

variable {V W : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
  [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- **T2 (restriction, i).** Restricting the Jacobian error to a subspace cannot increase its
operator norm: `‖E|_S‖ ≤ ‖E‖`.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem opNorm_comp_subtypeL_le (S : Submodule ℝ V) (E : V →L[ℝ] W) :
    ‖E.comp S.subtypeL‖ ≤ ‖E‖ := by
  refine ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg E) fun x => ?_
  rw [ContinuousLinearMap.comp_apply, Submodule.subtypeL_apply, ← Submodule.norm_coe]
  exact E.le_opNorm (x : V)

/-- A flag on a subspace is a flag on the whole space: the witness direction lies in the whole
space and the norm on the subspace is the restricted norm. -/
theorem invented_of_restrict (S : Submodule ℝ V) {c τ : ℝ} {qe qb : V → ℝ}
    (h : Invented c τ (fun x : S => qe x) (fun x : S => qb x)) : Invented c τ qe qb := by
  obtain ⟨x, hx⟩ := h
  exact ⟨(x : V), hx⟩

/-- **T2 (restriction, ii, INVENTED).** Restricting both quadratic forms to a subspace cannot
create an INVENTED flag: if the pair is not INVENTED on the whole space, it is not INVENTED on
the subspace `S` (with the restricted norm).

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem not_invented_restrict (S : Submodule ℝ V) {c τ : ℝ} {qe qb : V → ℝ}
    (h : ¬ Invented c τ qe qb) : ¬ Invented c τ (fun x : S => qe x) (fun x : S => qb x) :=
  fun h' => h (invented_of_restrict S h')

/-- **T2 (restriction, ii, LOST).** Restricting both quadratic forms to a subspace cannot create
a LOST flag.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem not_lost_restrict (S : Submodule ℝ V) {c τ : ℝ} {qe qb : V → ℝ}
    (h : ¬ Lost c τ qe qb) : ¬ Lost c τ (fun x : S => qe x) (fun x : S => qb x) :=
  not_invented_restrict S h

/-- The Fisher form of the restricted Jacobian is the restriction of the Fisher form. -/
theorem fisherForm_comp_subtypeL (S : Submodule ℝ V) (J : V →L[ℝ] W) :
    fisherForm (J.comp S.subtypeL) = fun x : S => fisherForm J x := by
  funext x
  rw [fisherForm_apply, fisherForm_apply, ContinuousLinearMap.comp_apply,
    Submodule.subtypeL_apply]

/-- The certificate on a subspace needs only the restricted error: if `‖E|_S‖ ≤ δ` and
`δ * τ ≤ √(1 - c)`, the Fisher forms of `(J + E)|_S` and `J|_S` are neither INVENTED nor LOST
on `S`. (This is `certificate` applied to the restricted Jacobians.) -/
theorem certificate_of_restricted_error (S : Submodule ℝ V) {c τ δ : ℝ} (hc0 : 0 < c)
    (hc1 : c < 1) (hτ : 0 < τ) (J E : V →L[ℝ] W) (hE : ‖E.comp S.subtypeL‖ ≤ δ)
    (hδ : δ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) ∧
      ¬ Lost c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) := by
  rw [ContinuousLinearMap.add_comp]
  exact certificate hc0 hc1 hτ _ _ hE hδ

/-- **T2 (restriction, iii).** The certificate survives the restriction to a subspace. If the
Jacobian error on the whole space satisfies `‖E‖ ≤ δ` with `δ * τ ≤ √(1 - c)`, then for every
subspace `S` the Fisher forms of the restricted Jacobians `(J + E)|_S` and `J|_S` are neither
INVENTED nor LOST on `S`. By `fisherForm_comp_subtypeL` these are the restrictions to `S` of
the two Fisher forms (`certificate_restrict_forms` states the conclusion that way).

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_restrict (S : Submodule ℝ V) {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1)
    (hτ : 0 < τ) (J E : V →L[ℝ] W) (hE : ‖E‖ ≤ δ) (hδ : δ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) ∧
      ¬ Lost c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) :=
  certificate_of_restricted_error S hc0 hc1 hτ J E ((opNorm_comp_subtypeL_le S E).trans hE) hδ

/-- The conclusion of `certificate_restrict` written with the restricted quadratic forms, and
obtained the other way: first the certificate on the whole space, then
`not_invented_restrict` and `not_lost_restrict`. -/
theorem certificate_restrict_forms (S : Submodule ℝ V) {c τ δ : ℝ} (hc0 : 0 < c)
    (hc1 : c < 1) (hτ : 0 < τ) (J E : V →L[ℝ] W) (hE : ‖E‖ ≤ δ)
    (hδ : δ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fun x : S => fisherForm (J + E) x) (fun x : S => fisherForm J x) ∧
      ¬ Lost c τ (fun x : S => fisherForm (J + E) x) (fun x : S => fisherForm J x) :=
  have h := certificate hc0 hc1 hτ J E hE hδ
  ⟨not_invented_restrict S h.1, not_lost_restrict S h.2⟩

/-- Sharpness survives the restriction as well. On a subspace `S` that contains a nonzero
vector, for every `δ` with `δ * τ > √(1 - c)` there are `J`, `E` on the whole space with
`‖E‖ = δ` whose restrictions to `S` are INVENTED (the extremal pair of `extremal_gt`, which
violates the rule in every nonzero direction). -/
theorem exists_invented_restrict_of_gt (S : Submodule ℝ V) (hS : S ≠ ⊥) {c τ δ : ℝ}
    (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : V →L[ℝ] V, ‖E‖ = δ ∧
      Invented c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) := by
  obtain ⟨x, hxS, hx⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hS
  have : Nontrivial V := ⟨⟨x, 0, hx⟩⟩
  have hδ0 : 0 < δ := by
    have h : 0 < δ * τ := lt_of_le_of_lt (Real.sqrt_nonneg _) hδ
    exact pos_of_mul_pos_left h hτ.le
  refine ⟨(δ * c / (1 - c)) • ContinuousLinearMap.id ℝ V, δ • ContinuousLinearMap.id ℝ V,
    ?_, ⟨⟨x, hxS⟩, ?_⟩⟩
  · rw [norm_smul_id, abs_of_pos hδ0]
  · exact extremal_gt hc0 hc1 hτ hδ hx

/-- The sharp threshold on a subspace: if `S` contains a nonzero vector, an error level `δ`
certifies the restricted structure test on `S` for every `J` and every `E` with `‖E‖ ≤ δ` if
and only if `δ * τ ≤ √(1 - c)`. -/
theorem certificate_restrict_iff (S : Submodule ℝ V) (hS : S ≠ ⊥) {c τ δ : ℝ}
    (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) :
    (∀ J E : V →L[ℝ] V, ‖E‖ ≤ δ →
        ¬ Invented c τ (fisherForm ((J + E).comp S.subtypeL))
            (fisherForm (J.comp S.subtypeL)) ∧
          ¬ Lost c τ (fisherForm ((J + E).comp S.subtypeL))
            (fisherForm (J.comp S.subtypeL))) ↔
      δ * τ ≤ Real.sqrt (1 - c) := by
  constructor
  · intro h
    by_contra hlt
    obtain ⟨J, E, hE, hI⟩ := exists_invented_restrict_of_gt S hS hc0 hc1 hτ (not_le.mp hlt)
    exact (h J E hE.le).1 hI
  · intro h J E hE
    exact certificate_restrict S hc0 hc1 hτ J E hE h

/-- Sharpness on a subspace for Jacobians `V →L[ℝ] W`: if the subspace `S` and the output space
`W` each contain a nonzero vector, then for every `δ` with `δ * τ > √(1 - c)` there are `J`, `E`
with `‖E‖ = δ` whose restrictions to `S` are INVENTED. -/
theorem exists_invented_on_subspace (S : Submodule ℝ V) (hS : S ≠ ⊥) [Nontrivial W]
    {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : V →L[ℝ] W, ‖E‖ = δ ∧
      Invented c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) := by
  obtain ⟨x, hxS, hx⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hS
  obtain ⟨J, E, hE, h⟩ := exists_flagged_direction (W := W) hc0 hc1 hτ hδ hx
  exact ⟨J, E, hE, ⟨⟨x, hxS⟩, h⟩⟩

/-- The mirror of `exists_invented_on_subspace`: under the same assumptions there are `J`, `E`
with `‖E‖ = δ` whose restrictions to `S` are LOST (the same pair with the roles of box and
emulator exchanged). -/
theorem exists_lost_on_subspace (S : Submodule ℝ V) (hS : S ≠ ⊥) [Nontrivial W]
    {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) (hδ : Real.sqrt (1 - c) < δ * τ) :
    ∃ J E : V →L[ℝ] W, ‖E‖ = δ ∧
      Lost c τ (fisherForm ((J + E).comp S.subtypeL)) (fisherForm (J.comp S.subtypeL)) := by
  obtain ⟨J, E, hE, h⟩ := exists_invented_on_subspace (W := W) S hS hc0 hc1 hτ hδ
  refine ⟨J + E, -E, by rw [norm_neg, hE], ?_⟩
  rw [lost_iff_invented_swap, add_neg_cancel_right]
  exact h

/-- **T2 (sharp threshold on a subspace, Jacobians between two spaces).** Let the subspace `S`
of the parameter space and the output space `W` each contain a nonzero vector. An error level
`δ` certifies the restricted structure test on `S` for every `J : V → W` and every error `E`
with `‖E‖ ≤ δ` if and only if `δ * τ ≤ √(1 - c)`. So restricting to a subspace neither breaks
the certificate nor relaxes its threshold.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_threshold_on_subspace (S : Submodule ℝ V) (hS : S ≠ ⊥) [Nontrivial W]
    {c τ δ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ) :
    (∀ J E : V →L[ℝ] W, ‖E‖ ≤ δ →
        ¬ Invented c τ (fisherForm ((J + E).comp S.subtypeL))
            (fisherForm (J.comp S.subtypeL)) ∧
          ¬ Lost c τ (fisherForm ((J + E).comp S.subtypeL))
            (fisherForm (J.comp S.subtypeL))) ↔
      δ * τ ≤ Real.sqrt (1 - c) := by
  constructor
  · intro h
    by_contra hlt
    obtain ⟨J, E, hE, hI⟩ :=
      exists_invented_on_subspace (W := W) S hS hc0 hc1 hτ (not_le.mp hlt)
    exact (h J E hE.le).1 hI
  · intro h J E hE
    exact certificate_restrict S hc0 hc1 hτ J E hE h

/-! ### The free subspace of P3 -/

/-- The free subspace of `ℝ^d`: the vectors that vanish on every coordinate that sits at a
bound. It is the span of the coordinate directions not at a bound (`freeSubspace_eq_span`).
`atBound` is the set of coordinates at a bound (in the setting, the `j` with `|u_j| = τ`).
(Matrix reading, not proved in this file: restricting a quadratic form `xᵀ F x` to this
subspace amounts to deleting the rows and columns of `F` that belong to coordinates at a
bound.) -/
def freeSubspace {d : ℕ} (atBound : Set (Fin d)) : Submodule ℝ (EuclideanSpace ℝ (Fin d)) where
  carrier := {x | ∀ i ∈ atBound, x i = 0}
  add_mem' := by
    intro x y hx hy i hi
    simp [hx i hi, hy i hi]
  zero_mem' := by
    intro i _
    simp
  smul_mem' := by
    intro a x hx i hi
    simp [hx i hi]

/-- Membership in the free subspace: every coordinate at a bound is zero. -/
theorem mem_freeSubspace {d : ℕ} {atBound : Set (Fin d)} {x : EuclideanSpace ℝ (Fin d)} :
    x ∈ freeSubspace atBound ↔ ∀ i ∈ atBound, x i = 0 :=
  Iff.rfl

/-- The coordinate direction `e_i` lies in the free subspace exactly when coordinate `i` is not
at a bound. -/
theorem single_mem_freeSubspace {d : ℕ} {atBound : Set (Fin d)} (i : Fin d) :
    EuclideanSpace.single i (1 : ℝ) ∈ freeSubspace atBound ↔ i ∉ atBound := by
  rw [mem_freeSubspace]
  constructor
  · intro h hi
    have h1 := h i hi
    rw [PiLp.single_eq_same] at h1
    exact one_ne_zero h1
  · intro h j hj
    have hji : j ≠ i := fun e => h (e ▸ hj)
    exact PiLp.single_eq_of_ne 2 hji 1

/-- The free subspace is the span of the coordinate directions `e_i` with `i` not at a bound:
"the subspace of coordinates not at a bound". -/
theorem freeSubspace_eq_span {d : ℕ} (atBound : Set (Fin d)) :
    freeSubspace atBound =
      Submodule.span ℝ ((fun i => EuclideanSpace.single i (1 : ℝ)) '' atBoundᶜ) := by
  apply le_antisymm
  · intro x hx
    have hsum : x = ∑ i, x i • EuclideanSpace.single i (1 : ℝ) := by
      have h := (EuclideanSpace.basisFun (Fin d) ℝ).sum_repr x
      simpa using h.symm
    rw [hsum]
    refine Submodule.sum_mem _ fun i _ => ?_
    by_cases hi : i ∈ atBound
    · rw [hx i hi, zero_smul]
      exact Submodule.zero_mem _
    · exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨i, hi, rfl⟩)
  · rw [Submodule.span_le]
    rintro _ ⟨i, hi, rfl⟩
    exact (single_mem_freeSubspace i).mpr hi

/-- With no coordinate at a bound the free subspace is the whole space. -/
theorem freeSubspace_empty {d : ℕ} : freeSubspace (∅ : Set (Fin d)) = ⊤ := by
  ext x
  simp [mem_freeSubspace]

/-- As soon as one coordinate is not at a bound, the free subspace contains a nonzero vector. -/
theorem freeSubspace_ne_bot {d : ℕ} {atBound : Set (Fin d)} {i : Fin d} (hi : i ∉ atBound) :
    freeSubspace atBound ≠ ⊥ := by
  rw [Submodule.ne_bot_iff]
  refine ⟨EuclideanSpace.single i (1 : ℝ), (single_mem_freeSubspace i).mpr hi, ?_⟩
  intro h
  have h1 : (EuclideanSpace.single i (1 : ℝ)) i = (0 : EuclideanSpace ℝ (Fin d)) i := by rw [h]
  rw [PiLp.single_eq_same] at h1
  exact one_ne_zero h1

/-- **T2 (P3 on the free subspace).** For any set of coordinates at a bound, a Jacobian error
with `‖E‖ ≤ δ` and `δ * τ ≤ √(1 - c)` gives neither INVENTED nor LOST on the subspace of
coordinates not at a bound.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_free {d : ℕ} (atBound : Set (Fin d)) {c τ δ : ℝ} (hc0 : 0 < c)
    (hc1 : c < 1) (hτ : 0 < τ) (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] W) (hE : ‖E‖ ≤ δ)
    (hδ : δ * τ ≤ Real.sqrt (1 - c)) :
    ¬ Invented c τ (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) ∧
      ¬ Lost c τ (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) :=
  certificate_restrict _ hc0 hc1 hτ J E hE hδ

/-- **T2 (P3 on the free subspace, pre-registered instance).** With `c = 0.64` and
`τ = ln 1.5`: let `J` and `J + E` be the box and emulator Jacobians at the emulator optimum. If
`‖E‖ * ln 1.5 ≤ 3/5` then, whichever coordinates are at a bound, the pair is neither INVENTED
nor LOST on the subspace of coordinates not at a bound, which is the condition P3.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_P3 {d : ℕ} (atBound : Set (Fin d))
    (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] W) (hE : ‖E‖ * τPre ≤ 3 / 5) :
    ¬ Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) ∧
      ¬ Lost cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) :=
  certificate_free atBound cPre_pos cPre_lt_one τPre_pos J E le_rfl
    (by rw [sqrt_one_sub_cPre]; exact hE)

/-- **T2 (P3 on the free subspace, pre-registered instance, explicit number).** With `c = 0.64`
and `τ = ln 1.5`: if the Jacobian error at the emulator optimum has operator norm at most
`1.479` then, whichever coordinates are at a bound, the pair is neither INVENTED nor LOST on
the subspace of coordinates not at a bound.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_P3_numeric {d : ℕ} (atBound : Set (Fin d))
    (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] W) (hE : ‖E‖ ≤ 1.479) :
    ¬ Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) ∧
      ¬ Lost cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) := by
  refine certificate_free atBound cPre_pos cPre_lt_one τPre_pos J E hE ?_
  rw [sqrt_one_sub_cPre]
  have h := τPre_lt
  norm_num at h ⊢
  linarith

/-- **T2 (P3 on the free subspace, sharp threshold at the pre-registered constants).** With
`c = 0.64` and `τ = ln 1.5`. Suppose at least one coordinate is not at a bound and the output
space contains a nonzero vector. Then an error level `δ` guarantees the condition P3 (neither
INVENTED nor LOST on the subspace of coordinates not at a bound) for every box Jacobian `J` and
every Jacobian error `E` with `‖E‖ ≤ δ` if and only if `δ * ln 1.5 ≤ 3/5`.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_P3_iff {d : ℕ} {atBound : Set (Fin d)} {i : Fin d} (hi : i ∉ atBound)
    [Nontrivial W] {δ : ℝ} :
    (∀ J E : EuclideanSpace ℝ (Fin d) →L[ℝ] W, ‖E‖ ≤ δ →
        ¬ Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
            (fisherForm (J.comp (freeSubspace atBound).subtypeL)) ∧
          ¬ Lost cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
            (fisherForm (J.comp (freeSubspace atBound).subtypeL))) ↔
      δ * τPre ≤ 3 / 5 := by
  rw [← sqrt_one_sub_cPre]
  exact certificate_threshold_on_subspace _ (freeSubspace_ne_bot hi) cPre_pos cPre_lt_one
    τPre_pos

/-- **T2 (P3 on the free subspace, sharpness with an explicit number).** With `c = 0.64` and
`τ = ln 1.5`, if at least one coordinate is not at a bound and the output space contains a
nonzero vector, there are a box Jacobian `J` and an error `E` of operator norm exactly `1.48`
that are INVENTED on the subspace of coordinates not at a bound. Together with
`certificate_P3_numeric`: `1.479` always passes, `1.48` can fail.

Pre-registration: "P3, same structure at û_emu: neither INVENTED nor LOST, on the subspace of
coordinates not at a bound." -/
theorem certificate_P3_sharp_numeric {d : ℕ} {atBound : Set (Fin d)} {i : Fin d}
    (hi : i ∉ atBound) [Nontrivial W] :
    ∃ J E : EuclideanSpace ℝ (Fin d) →L[ℝ] W, ‖E‖ = 1.48 ∧
      Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace atBound).subtypeL))
        (fisherForm (J.comp (freeSubspace atBound).subtypeL)) := by
  refine exists_invented_on_subspace (W := W) _ (freeSubspace_ne_bot hi) cPre_pos cPre_lt_one
    τPre_pos ?_
  rw [sqrt_one_sub_cPre]
  have h := τPre_gt
  norm_num at h ⊢
  linarith

/-- `certificate_P3_iff` for three parameters and five residuals with coordinates `0` and `2`
at a bound (coordinate `1` is free). -/
example (δ : ℝ) :
    (∀ J E : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 5), ‖E‖ ≤ δ →
        ¬ Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace {0, 2}).subtypeL))
            (fisherForm (J.comp (freeSubspace {0, 2}).subtypeL)) ∧
          ¬ Lost cPre τPre (fisherForm ((J + E).comp (freeSubspace {0, 2}).subtypeL))
            (fisherForm (J.comp (freeSubspace {0, 2}).subtypeL))) ↔
      δ * τPre ≤ 3 / 5 :=
  certificate_P3_iff (i := 1) (by simp)

/-- `certificate_P3_sharp_numeric` in the same situation. -/
example :
    ∃ J E : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 5), ‖E‖ = 1.48 ∧
      Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace {0, 2}).subtypeL))
        (fisherForm (J.comp (freeSubspace {0, 2}).subtypeL)) :=
  certificate_P3_sharp_numeric (i := 1) (by simp)

/-- Non-vacuity of `certificate_P3_numeric` in `ℝ²` with coordinate `1` at a bound: any box
Jacobian `J`, the identity as error (operator norm at most `1 ≤ 1.479`, and not zero). -/
example (J : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2)) :
    ¬ Invented cPre τPre
        (fisherForm ((J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))).comp
          (freeSubspace {1}).subtypeL))
        (fisherForm (J.comp (freeSubspace {1}).subtypeL)) ∧
      ¬ Lost cPre τPre
        (fisherForm ((J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))).comp
          (freeSubspace {1}).subtypeL))
        (fisherForm (J.comp (freeSubspace {1}).subtypeL)) :=
  certificate_P3_numeric {1} J _ (ContinuousLinearMap.norm_id_le.trans (by norm_num))

/-- Non-vacuity of `certificate_P3` in `ℝ²` with coordinate `1` at a bound: any box Jacobian
`J`, the identity as error (`‖id‖ * ln 1.5 ≤ 3/5`). The free subspace is not trivial: it
contains `e_0` and not `e_1` (membership examples below). -/
example (J : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2)) :
    ¬ Invented cPre τPre
        (fisherForm ((J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))).comp
          (freeSubspace {1}).subtypeL))
        (fisherForm (J.comp (freeSubspace {1}).subtypeL)) ∧
      ¬ Lost cPre τPre
        (fisherForm ((J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))).comp
          (freeSubspace {1}).subtypeL))
        (fisherForm (J.comp (freeSubspace {1}).subtypeL)) := by
  refine certificate_P3 {1} J _ ?_
  have h1 : ‖ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))‖ ≤ 1 :=
    ContinuousLinearMap.norm_id_le
  have h2 := τPre_lt
  have h3 := τPre_pos
  norm_num at h2
  nlinarith

/-- Non-vacuity of `not_invented_restrict` (route ii): the whole-space certificate for the same
pair, then the restriction of the two forms to the free subspace. -/
example (J : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2)) :
    ¬ Invented cPre τPre
        (fun x : freeSubspace ({1} : Set (Fin 2)) =>
          fisherForm (J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))) x)
        (fun x : freeSubspace ({1} : Set (Fin 2)) => fisherForm J x) :=
  not_invented_restrict _
    (certificate_pre_numeric J _ (ContinuousLinearMap.norm_id_le.trans (by norm_num))).1

/-- Non-vacuity of `not_lost_restrict`, same pair. -/
example (J : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2)) :
    ¬ Lost cPre τPre
        (fun x : freeSubspace ({1} : Set (Fin 2)) =>
          fisherForm (J + ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))) x)
        (fun x : freeSubspace ({1} : Set (Fin 2)) => fisherForm J x) :=
  not_lost_restrict _
    (certificate_pre_numeric J _ (ContinuousLinearMap.norm_id_le.trans (by norm_num))).2

example : EuclideanSpace.single (0 : Fin 2) (1 : ℝ) ∈ freeSubspace ({1} : Set (Fin 2)) :=
  (single_mem_freeSubspace 0).mpr (by simp)

example : EuclideanSpace.single (1 : Fin 2) (1 : ℝ) ∉ freeSubspace ({1} : Set (Fin 2)) :=
  fun h => (single_mem_freeSubspace 1).mp h rfl

/-- `opNorm_comp_subtypeL_le` at a concrete subspace. -/
example (E : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 3)) :
    ‖E.comp (freeSubspace {1}).subtypeL‖ ≤ ‖E‖ :=
  opNorm_comp_subtypeL_le _ E

/-- Sharpness of the P3 certificate at the pre-registered constants: in `ℝ²` with coordinate
`1` at a bound, a Jacobian error of operator norm `1.48` can be flagged INVENTED on the free
subspace, while `1.479` cannot (`certificate_P3_numeric`). -/
example :
    ∃ J E : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2), ‖E‖ = 1.48 ∧
      Invented cPre τPre (fisherForm ((J + E).comp (freeSubspace {1}).subtypeL))
        (fisherForm (J.comp (freeSubspace {1}).subtypeL)) := by
  refine exists_invented_restrict_of_gt _ (freeSubspace_ne_bot (i := 0) (by simp))
    cPre_pos cPre_lt_one τPre_pos ?_
  rw [sqrt_one_sub_cPre]
  have h := τPre_gt
  norm_num at h ⊢
  linarith

end Restrict

/-! ## A checkable sufficient condition for `‖E‖ ≤ δ` on `ℝ^d`

This part goes beyond the target claim. It is a convenience and it is not sharp. -/

section Columns

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W]

/-- On `ℝ^d` the operator norm of `E` is at most the root of its summed squared column norms.
Column `j` is `E e_j`, the error in the whitened sensitivity to parameter `j`. (When the output
space is Euclidean too, the sum is the squared Frobenius norm of the matrix of `E`.) -/
theorem opNorm_le_sqrt_sum_sq_columns {d : ℕ} (E : EuclideanSpace ℝ (Fin d) →L[ℝ] W) :
    ‖E‖ ≤ Real.sqrt (∑ j, ‖E (EuclideanSpace.single j 1)‖ ^ 2) := by
  refine E.opNorm_le_bound (Real.sqrt_nonneg _) fun x => ?_
  have hsum : x = ∑ j, x j • EuclideanSpace.single j (1 : ℝ) := by
    have h := (EuclideanSpace.basisFun (Fin d) ℝ).sum_repr x
    simpa using h.symm
  have h1 : ‖E x‖ ≤ ∑ j, |x j| * ‖E (EuclideanSpace.single j 1)‖ := by
    conv_lhs => rw [hsum, map_sum]
    refine (norm_sum_le _ _).trans (le_of_eq ?_)
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [map_smul, norm_smul, Real.norm_eq_abs]
  have h2 : ∑ j, |x j| * ‖E (EuclideanSpace.single j 1)‖
      ≤ Real.sqrt (∑ j, |x j| ^ 2) * Real.sqrt (∑ j, ‖E (EuclideanSpace.single j 1)‖ ^ 2) :=
    Real.sum_mul_le_sqrt_mul_sqrt _ _ _
  have h3 : ‖x‖ = Real.sqrt (∑ j, |x j| ^ 2) := by
    rw [EuclideanSpace.norm_eq]
    simp
  rw [h3, mul_comm]
  exact h1.trans h2

/-- The certificate from column errors: if the squared column norms of the Jacobian error sum
to at most `(1 - c) / τ²`, written `(∑ j, ‖E e_j‖²) * τ² ≤ 1 - c`, then the Fisher forms of
`J + E` and `J` are neither INVENTED nor LOST. Sufficient, not sharp. -/
theorem certificate_of_columns {d : ℕ} {c τ : ℝ} (hc0 : 0 < c) (hc1 : c < 1) (hτ : 0 < τ)
    (J E : EuclideanSpace ℝ (Fin d) →L[ℝ] W)
    (h : (∑ j, ‖E (EuclideanSpace.single j 1)‖ ^ 2) * τ ^ 2 ≤ 1 - c) :
    ¬ Invented c τ (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost c τ (fisherForm (J + E)) (fisherForm J) := by
  have hs : 0 ≤ ∑ j, ‖E (EuclideanSpace.single j 1)‖ ^ 2 :=
    Finset.sum_nonneg fun j _ => sq_nonneg _
  refine certificate_of_sq_le hc0 hc1 hτ J E (opNorm_le_sqrt_sum_sq_columns E) ?_
  rw [mul_pow, Real.sq_sqrt hs]
  exact h

/-- `certificate_of_columns` at the pre-registered constants: the condition reads
`(∑ j, ‖E e_j‖²) * (ln 1.5)² ≤ 9/25`. -/
example (J E : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 5))
    (h : (∑ j, ‖E (EuclideanSpace.single j 1)‖ ^ 2) * τPre ^ 2 ≤ 9 / 25) :
    ¬ Invented cPre τPre (fisherForm (J + E)) (fisherForm J) ∧
      ¬ Lost cPre τPre (fisherForm (J + E)) (fisherForm J) :=
  certificate_of_columns cPre_pos cPre_lt_one τPre_pos J E
    (by rw [show (1 : ℝ) - cPre = 9 / 25 by norm_num [cPre]]; exact h)

/-- Non-vacuity of `certificate_of_columns` in `ℝ²`: any box Jacobian `J`, error `(2/5) • id`,
`c = 16/25`, `τ = 1`. Each column of the error has norm `2/5`, and
`(4/25 + 4/25) * 1 = 8/25 ≤ 9/25 = 1 - c`. -/
example (J : EuclideanSpace ℝ (Fin 2) →L[ℝ] EuclideanSpace ℝ (Fin 2)) :
    ¬ Invented (16 / 25) 1
        (fisherForm (J + (2 / 5 : ℝ) • ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))))
        (fisherForm J) ∧
      ¬ Lost (16 / 25) 1
        (fisherForm (J + (2 / 5 : ℝ) • ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2))))
        (fisherForm J) := by
  refine certificate_of_columns (by norm_num) (by norm_num) one_pos J _ ?_
  have hcol : ∀ j : Fin 2,
      ‖((2 / 5 : ℝ) • ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 2)))
        (EuclideanSpace.single j 1)‖ = 2 / 5 := by
    intro j
    norm_num [norm_smul]
  rw [Fin.sum_univ_two, hcol, hcol]
  norm_num

end Columns

end EmuGates.Certificate
