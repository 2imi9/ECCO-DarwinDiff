import EmuGates.Vote

/-!
# Audit witnesses for `EmuGates.Vote` (T10), auditor 2

Independent non-vacuity witnesses and fidelity probes for the statements of
`EmuGates/Vote.lean`. Nothing here is used by the project: every item is an `example`, apart
from two named lemmas (`count_eq_card_fin3`, `robust_bound_sharp_of_size`) and six
abbreviations for synthetic data.

What is exhibited:

* §0 the count `[a, b, c].count true` is the number of passing legs (all eight assignments,
  and an independent formulation with legs indexed by `Fin 3`), and T10 restated with no list
  and no distinguished position;
* §1 `two_of_three_iff_or` (T10) at every value of the two non-free legs, the free leg in each
  of the three positions, the counted form, the "always passes" form as an equality of rules,
  and the fact that the hypothesis is exactly as weak as it can be;
* §2 the propositional form with real-valued "within the band" legs (classical decidability);
* §3 the seed-level theorems on 100 synthetic seeds: "100 of 100" (exact collapse), "99 of 100"
  with a gap of exactly one seed, and "99 of 100" with exact collapse all the same; every
  hypothesis is discharged by computation;
* §4 numeric consequences of the existence theorem `robust_bound_sharp`, and a size-indexed
  strengthening of it;
* §5 the n-leg generalisation at concrete lists.

The legs of §2 and §3 are synthetic, chosen for illustration only. They are not project data.
-/

namespace EmuGates.Audit.VoteA2

open EmuGates.Vote
open scoped Finset

/-! ## 0. What the count means -/

/-- The count `[a, b, c].count true` at all eight assignments, by evaluation: it is the number
of legs equal to `true`. -/
example :
    [false, false, false].count true = 0 ∧ [true, false, false].count true = 1 ∧
    [false, true, false].count true = 1 ∧ [false, false, true].count true = 1 ∧
    [true, true, false].count true = 2 ∧ [true, false, true].count true = 2 ∧
    [false, true, true].count true = 2 ∧ [true, true, true].count true = 3 := by
  decide

/-- Independent reading of the count: with the legs indexed by `Fin 3`, the list count used in
the audited file is the number of indices whose leg passes. -/
theorem count_eq_card_fin3 (leg : Fin 3 → Bool) :
    [leg 0, leg 1, leg 2].count true = #{i : Fin 3 | leg i = true} := by
  rw [Finset.card_filter, Fin.sum_univ_three, count_true_eq_toNat_add]
  generalize leg 0 = x
  generalize leg 1 = y
  generalize leg 2 = z
  cases x <;> cases y <;> cases z <;> rfl

/-- T10 restated with no list and no distinguished position: for legs indexed by `Fin 3`, if
some leg `i₀` passes, then "at least two of the three legs pass" is equivalent to "some leg
other than `i₀` passes". Derived from the three positional forms of the audited file
(`two_of_three_iff_or_of_first`, `two_of_three_iff_or_of_second`, `two_of_three_iff_or`), so
those theorems do say what the claim says. -/
example (leg : Fin 3 → Bool) (i₀ : Fin 3) (h : leg i₀ = true) :
    2 ≤ #{i : Fin 3 | leg i = true} ↔ ∃ j, j ≠ i₀ ∧ leg j = true := by
  rw [← count_eq_card_fin3]
  have key : ∀ i : Fin 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide
  rcases key i₀ with rfl | rfl | rfl
  · rw [two_of_three_iff_or_of_first h, Bool.or_eq_true]
    constructor
    · rintro (h1 | h2)
      · exact ⟨1, by decide, h1⟩
      · exact ⟨2, by decide, h2⟩
    · rintro ⟨j, hj, hlj⟩
      rcases key j with rfl | rfl | rfl
      · exact absurd rfl hj
      · exact Or.inl hlj
      · exact Or.inr hlj
  · rw [two_of_three_iff_or_of_second h, Bool.or_eq_true]
    constructor
    · rintro (h1 | h2)
      · exact ⟨0, by decide, h1⟩
      · exact ⟨2, by decide, h2⟩
    · rintro ⟨j, hj, hlj⟩
      rcases key j with rfl | rfl | rfl
      · exact Or.inl hlj
      · exact absurd rfl hj
      · exact Or.inr hlj
  · rw [two_of_three_iff_or h, Bool.or_eq_true]
    constructor
    · rintro (h1 | h2)
      · exact ⟨0, by decide, h1⟩
      · exact ⟨1, by decide, h2⟩
    · rintro ⟨j, hj, hlj⟩
      rcases key j with rfl | rfl | rfl
      · exact Or.inl hlj
      · exact Or.inr hlj
      · exact absurd rfl hj

/-! ## 1. T10 on one seed -/

/-- `two_of_three_iff_or` applied at every value of the two non-free legs; the free leg is
`true` and the hypothesis is discharged by `rfl`. -/
example :
    (2 ≤ [true, true, true].count true ↔ (true || true) = true) ∧
    (2 ≤ [true, false, true].count true ↔ (true || false) = true) ∧
    (2 ≤ [false, true, true].count true ↔ (false || true) = true) ∧
    (2 ≤ [false, false, true].count true ↔ (false || false) = true) :=
  ⟨two_of_three_iff_or rfl, two_of_three_iff_or rfl, two_of_three_iff_or rfl,
    two_of_three_iff_or rfl⟩

/-- The truth values of the two sides in those four cases, by evaluation and not through the
theorem: both sides hold in three cases and both fail in one, so the equivalence is neither
vacuous nor between constant statements. -/
example :
    (2 ≤ [true, true, true].count true ∧ (true || true) = true) ∧
    (2 ≤ [true, false, true].count true ∧ (true || false) = true) ∧
    (2 ≤ [false, true, true].count true ∧ (false || true) = true) ∧
    (¬ 2 ≤ [false, false, true].count true ∧ ¬ (false || false) = true) := by
  decide

/-- The hypothesis of T10 is exactly as weak as it can be: the equivalence holds if and only if
the third leg passes or the other two legs agree. (Independent case check, in agreement with
`verdicts_differ_iff`.) -/
example (a b c : Bool) :
    (2 ≤ [a, b, c].count true ↔ (a || b) = true) ↔ (c = true ∨ a = b) := by
  cases a <;> cases b <;> cases c <;> decide

/-- With the third leg failing the two rules do differ: `a` passes alone
(`verdicts_differ_iff` at `a = true`, `b = c = false`). -/
example : ¬ (2 ≤ [true, false, false].count true ↔ (true || false) = true) :=
  (verdicts_differ_iff true false false).mpr ⟨rfl, by decide⟩

/-- Scope guard: T10 reduces 2-of-3 to "1 of the other two", not to a single other leg. -/
example : ¬ ∀ a b : Bool, (2 ≤ [a, b, true].count true ↔ a = true) := by decide

/-- Free leg in the first position (`a = true`, `b = false`, `c = true`). -/
example : 2 ≤ [true, false, true].count true ↔ (false || true) = true :=
  two_of_three_iff_or_of_first rfl

/-- Free leg in the second position, a case where both sides fail (`a = c = false`). -/
example : 2 ≤ [false, true, false].count true ↔ (false || false) = true :=
  two_of_three_iff_or_of_second rfl

/-- The counted form at `a = true`, `b = false`, `c = true`. -/
example : 2 ≤ [true, false, true].count true ↔ 1 ≤ [true, false].count true :=
  two_of_three_iff_one_of_two rfl

/-- "One leg always passes" read at the level of rules: as functions of the trial, the 2-of-3
verdict and the 1-of-2 verdict are the same function. Derived from
`two_of_three_iff_or_of_always`; the index type is arbitrary. -/
example {ι : Type*} (a b c : ι → Bool) (hc : ∀ i, c i = true) :
    (fun i => decide (2 ≤ [a i, b i, c i].count true)) = fun i => (a i || b i) := by
  funext i
  rw [Bool.eq_iff_iff, decide_eq_true_iff]
  exact two_of_three_iff_or_of_always a b c hc i

/-- `two_of_three_iff_or_of_always` on an infinite index type: trials `i : ℕ`, legs "`i` is
even", "`i` is a multiple of 3", and the always-passing leg "`0 ≤ i`". -/
example (i : ℕ) :
    2 ≤ [decide (i % 2 = 0), decide (i % 3 = 0), decide (0 ≤ i)].count true
      ↔ (decide (i % 2 = 0) || decide (i % 3 = 0)) = true :=
  two_of_three_iff_or_of_always (fun i : ℕ => decide (i % 2 = 0)) (fun i => decide (i % 3 = 0))
    (fun i => decide (0 ≤ i)) (fun i => decide_eq_true (Nat.zero_le i)) i

/-- `or_of_two_of_three` at `a = true`, `b = false`, `c = true`. -/
example : (true || false) = true :=
  or_of_two_of_three (a := true) (b := false) (c := true) (by decide)

/-- `two_of_three_iff_cond` read at a failing third leg: the 2-of-3 rule then asks for both of
the other two legs. This is why a leg that fails matters and a leg that passes is "free". -/
example (a b : Bool) : 2 ≤ [a, b, false].count true ↔ (a && b) = true :=
  two_of_three_iff_cond a b false

/-- A consequence of `verdicts_differ_iff`. If, in addition, `b` passing always makes the
2-of-3 rule pass, the two rules can differ only where the third leg fails, `b` fails and `a`
passes alone. -/
example (a b c : Bool) (hb : b = true → 2 ≤ [a, b, c].count true)
    (h : ¬ (2 ≤ [a, b, c].count true ↔ (a || b) = true)) :
    c = false ∧ b = false ∧ a = true := by
  obtain ⟨hc, hab⟩ := (verdicts_differ_iff a b c).mp h
  subst hc
  revert hb hab
  cases a <;> cases b <;> decide

/-! ## 2. Propositional form with real-valued legs -/

/-- Legs of the kind the project grades: "the ratio is within 40% of 1". Comparisons of real
numbers are decidable only classically; `two_of_three_iff_or_prop` applies with whatever
`Decidable` instances are found. -/
example (x y z : ℝ) (hz : |z - 1| ≤ 0.4) :
    2 ≤ [decide (|x - 1| ≤ 0.4), decide (|y - 1| ≤ 0.4), decide (|z - 1| ≤ 0.4)].count true
      ↔ (|x - 1| ≤ 0.4 ∨ |y - 1| ≤ 0.4) :=
  two_of_three_iff_or_prop hz

/-- Synthetic numbers: the third leg passes (`0.80`), the other two fail (`0.55`, `1.70`), so
the 2-of-3 rule fails. The hypothesis of the theorem is discharged by arithmetic. -/
example :
    ¬ 2 ≤ [decide (|(0.55 : ℝ) - 1| ≤ 0.4), decide (|(1.70 : ℝ) - 1| ≤ 0.4),
        decide (|(0.80 : ℝ) - 1| ≤ 0.4)].count true := by
  have hz : |(0.80 : ℝ) - 1| ≤ 0.4 := by rw [abs_le]; constructor <;> norm_num
  rw [two_of_three_iff_or_prop hz]
  rintro (h | h)
  · rw [abs_le] at h
    norm_num at h
  · rw [abs_le] at h
    norm_num at h

/-- Synthetic numbers: the third leg passes (`0.80`) and the first passes (`0.90`), so the
2-of-3 rule passes although the second leg fails (`0.45`). -/
example :
    2 ≤ [decide (|(0.90 : ℝ) - 1| ≤ 0.4), decide (|(0.45 : ℝ) - 1| ≤ 0.4),
        decide (|(0.80 : ℝ) - 1| ≤ 0.4)].count true := by
  have hz : |(0.80 : ℝ) - 1| ≤ 0.4 := by rw [abs_le]; constructor <;> norm_num
  exact (two_of_three_iff_or_prop hz).mpr (Or.inl (by rw [abs_le]; constructor <;> norm_num))

/-- The count-free form needs no decidability: any propositions `P`, `Q`, with `R := True`. -/
example (P Q : Prop) : (P ∧ Q) ∨ (P ∧ True) ∨ (Q ∧ True) ↔ P ∨ Q :=
  majority_iff_or_prop trivial

/-! ## 3. Many seeds: synthetic data on 100 seeds

Seeds `0, …, 99`. Leg `legA` passes on the 14 seeds `3, 10, …, 94`; leg `legB` passes on the
40 seeds `0, …, 39`; one of them passes on 48 seeds. Three versions of the free leg:
`free100` passes on all 100 seeds; `free99` fails on seed 9 only, where `legA` fails and `legB`
passes; `free99agree` fails on seed 10 only, where `legA` and `legB` both pass. -/

/-- The 100 seeds `0, …, 99`. -/
abbrev seeds : Finset ℕ := Finset.range 100

/-- Synthetic leg: passes on the 14 seeds `3, 10, …, 94`. -/
abbrev legA : ℕ → Bool := fun s => decide (s % 7 = 3)

/-- Synthetic leg: passes on the 40 seeds `0, …, 39`. -/
abbrev legB : ℕ → Bool := fun s => decide (s < 40)

/-- Free leg, "100 of 100". -/
abbrev free100 : ℕ → Bool := fun _ => true

/-- Free leg, "99 of 100": fails on seed 9 only, where `legA` fails and `legB` passes. -/
abbrev free99 : ℕ → Bool := fun s => decide (s ≠ 9)

/-- Free leg, "99 of 100": fails on seed 10 only, where `legA` and `legB` both pass. -/
abbrev free99agree : ℕ → Bool := fun s => decide (s ≠ 10)

/-- The pass counts of the synthetic legs, by computation. -/
example :
    #seeds = 100 ∧ #{s ∈ seeds | legA s = true} = 14 ∧ #{s ∈ seeds | legB s = true} = 40 ∧
      #{s ∈ seeds | free100 s = true} = 100 ∧ #{s ∈ seeds | free99 s = true} = 99 ∧
      #{s ∈ seeds | free99agree s = true} = 99 := by
  decide

/-- `filter_two_of_three_eq`, "100 of 100": the same seeds pass both rules. -/
example :
    {s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true}
      = {s ∈ seeds | (legA s || legB s) = true} :=
  filter_two_of_three_eq seeds legA legB free100 (fun _ _ => rfl)

/-- `card_two_of_three_eq`, "100 of 100": the two counts are equal, and the common value is 48
(so neither rule is passed by all seeds or by none). -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true}
        = #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true} = 48 :=
  ⟨card_two_of_three_eq seeds legA legB free100 (fun _ _ => rfl), by decide⟩

/-- `card_two_of_three_robust`, "99 of 100" (`m = 1`); the hypothesis "the free leg fails on at
most 1 seed" is discharged by computation. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true} + 1 :=
  card_two_of_three_robust seeds legA legB free99 1 (by decide)

/-- The numbers behind the previous item: the free leg fails on exactly 1 seed, 47 seeds pass
2-of-3 and 48 seeds pass 1-of-2. So with "99 of 100" the collapse is not exact in general, and
the bound `m = 1` is attained. -/
example :
    #{s ∈ seeds | free99 s = false} = 1 ∧
      #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true} = 47 ∧
      #{s ∈ seeds | (legA s || legB s) = true} = 48 := by
  decide

/-- `card_verdicts_differ_le`, "99 of 100" (`m = 1`). -/
example :
    #{s ∈ seeds | ¬ (2 ≤ [legA s, legB s, free99 s].count true ↔ (legA s || legB s) = true)}
      ≤ 1 :=
  card_verdicts_differ_le seeds legA legB free99 1 (by decide)

/-- The seeds on which the two verdicts differ are exactly `{9}`: the seed where the free leg
fails. -/
example :
    {s ∈ seeds | ¬ (2 ≤ [legA s, legB s, free99 s].count true ↔ (legA s || legB s) = true)}
      = {9} := by
  decide

/-- `card_two_of_three_robust_of_card_pass` (`m = 1`): the hypothesis reads `100 ≤ 99 + 1`. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true} + 1 :=
  card_two_of_three_robust_of_card_pass seeds legA legB free99 1 (by decide)

/-- `card_two_of_three_robust_99_of_100`: both hypotheses (`#S = 100` and "at least 99 pass")
hold for the synthetic data. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true} + 1 :=
  card_two_of_three_robust_99_of_100 seeds legA legB free99 (Finset.card_range 100) (by decide)

/-- `card_two_of_three_robust_99_of_100` also covers "100 of 100" (the hypothesis is "at least
99"); there the conclusion is weaker than the equality of `card_two_of_three_eq`. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true} + 1 :=
  card_two_of_three_robust_99_of_100 seeds legA legB free100 (Finset.card_range 100) (by decide)

/-- The constant 1 in `card_two_of_three_robust_99_of_100` cannot be lowered to 0: the
synthetic data satisfy both hypotheses and have 48 seeds passing 1-of-2 against 47 passing
2-of-3. -/
example :
    ¬ ∀ (S : Finset ℕ) (a b c : ℕ → Bool), #S = 100 → 99 ≤ #{s ∈ S | c s = true} →
        #{s ∈ S | (a s || b s) = true} ≤ #{s ∈ S | 2 ≤ [a s, b s, c s].count true} :=
  fun h => absurd (h seeds legA legB free99 (Finset.card_range 100) (by decide)) (by decide)

/-- The seed type is arbitrary: the same data on `Seed := Fin 100` with `S := Finset.univ`. -/
example :
    #{s : Fin 100 | 2 ≤ [decide (s.val % 7 = 3), decide (s.val < 40),
          decide (s.val ≠ 9)].count true}
        ≤ #{s : Fin 100 | (decide (s.val % 7 = 3) || decide (s.val < 40)) = true} ∧
      #{s : Fin 100 | (decide (s.val % 7 = 3) || decide (s.val < 40)) = true}
        ≤ #{s : Fin 100 | 2 ≤ [decide (s.val % 7 = 3), decide (s.val < 40),
          decide (s.val ≠ 9)].count true} + 1 :=
  card_two_of_three_robust_99_of_100 (Finset.univ : Finset (Fin 100))
    (fun s => decide (s.val % 7 = 3)) (fun s => decide (s.val < 40))
    (fun s => decide (s.val ≠ 9)) (Finset.card_fin 100) (by decide)

/-- `abs_card_sub_card_le` (`m = 1`); the subtraction is taken in `ℤ`. -/
example :
    |(#{s ∈ seeds | (legA s || legB s) = true} : ℤ)
        - (#{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true} : ℤ)| ≤ ((1 : ℕ) : ℤ) :=
  abs_card_sub_card_le seeds legA legB free99 1 (by decide)

/-- `card_one_of_two_eq_add` for the synthetic data: `48 = 47 + 1`. -/
example :
    #{s ∈ seeds | (legA s || legB s) = true}
      = #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true}
        + #{s ∈ seeds | free99 s = false ∧ legA s ≠ legB s} :=
  card_one_of_two_eq_add seeds legA legB free99

/-- The last term of the previous item is 1. -/
example : #{s ∈ seeds | free99 s = false ∧ legA s ≠ legB s} = 1 := by decide

/-- `card_two_of_three_eq_iff`, right to left, with a free leg that does fail once: on the
failing seed 10 the other two legs agree, so the collapse is exact although only 99 of 100
seeds pass the free leg. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99agree s].count true}
      = #{s ∈ seeds | (legA s || legB s) = true} :=
  (card_two_of_three_eq_iff seeds legA legB free99agree).mpr (by decide)

/-- `card_two_of_three_eq_iff`, contrapositive: on the failing seed 9 the other two legs
disagree, so the two counts are different. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99 s].count true}
      ≠ #{s ∈ seeds | (legA s || legB s) = true} :=
  (card_two_of_three_eq_iff seeds legA legB free99).not.mpr (by decide)

/-- "100 of 100" stated by counts and not seed by seed: if the pass count of the free leg
equals the number of seeds, the two counts are equal. Derived from
`card_two_of_three_robust_of_card_pass` with `m = 0`. -/
example {Seed : Type*} (S : Finset Seed) (a b c : Seed → Bool)
    (h : #{s ∈ S | c s = true} = #S) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} = #{s ∈ S | (a s || b s) = true} := by
  have := card_two_of_three_robust_of_card_pass S a b c 0 (by omega)
  omega

/-! ## 4. The existence theorem `robust_bound_sharp` -/

/-- Consequence of `robust_bound_sharp`: the bound of `card_two_of_three_robust` is false with
`m` replaced by anything smaller. -/
example (m : ℕ) :
    ¬ ∀ (S : Finset ℕ) (a b c : ℕ → Bool), #{s ∈ S | c s = false} ≤ m + 1 →
        #{s ∈ S | (a s || b s) = true} ≤ #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + m := by
  intro h
  obtain ⟨S, a, b, c, hc, hgap⟩ := robust_bound_sharp (m + 1)
  have := h S a b c hc.le
  omega

/-- Consequence of `robust_bound_sharp 1`: one failing seed of the free leg is enough to make
the two counts different. -/
example :
    ∃ (S : Finset ℕ) (a b c : ℕ → Bool), #{s ∈ S | c s = false} = 1 ∧
      #{s ∈ S | 2 ≤ [a s, b s, c s].count true} ≠ #{s ∈ S | (a s || b s) = true} := by
  obtain ⟨S, a, b, c, hc, hgap⟩ := robust_bound_sharp 1
  exact ⟨S, a, b, c, hc, by omega⟩

/-- Size-indexed sharpness. `robust_bound_sharp m` is proved in the audited file with a set of
only `m` seeds on which the "free" leg never passes. The bound is attained also in the regime
the project wording is about: for every `m ≤ N` there are `N` seeds and legs such that the free
leg passes on exactly `N - m` seeds, fails on exactly `m`, and the two counts differ by exactly
`m`. -/
theorem robust_bound_sharp_of_size (N m : ℕ) (hmN : m ≤ N) :
    ∃ (S : Finset ℕ) (a b c : ℕ → Bool),
      #S = N ∧ #{s ∈ S | c s = true} + m = N ∧ #{s ∈ S | c s = false} = m ∧
        #{s ∈ S | (a s || b s) = true} = #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + m := by
  have hfail : #{s ∈ Finset.range N | decide (m ≤ s) = false} = m := by
    have h : {s ∈ Finset.range N | decide (m ≤ s) = false} = Finset.range m := by
      ext s
      simp only [Finset.mem_filter, Finset.mem_range, decide_eq_false_iff_not, not_le]
      omega
    rw [h, Finset.card_range]
  have hsplit := Finset.card_filter_add_card_filter_not (s := Finset.range N)
    (fun s => decide (m ≤ s) = true)
  have hnot : {s ∈ Finset.range N | ¬ decide (m ≤ s) = true}
      = {s ∈ Finset.range N | decide (m ≤ s) = false} :=
    Finset.filter_congr fun s _ => by rw [Bool.not_eq_true]
  rw [hnot, hfail, Finset.card_range] at hsplit
  refine ⟨Finset.range N, fun _ => true, fun _ => false, fun s => decide (m ≤ s),
    Finset.card_range N, hsplit, hfail, ?_⟩
  have hgap := card_one_of_two_eq_add (Finset.range N) (fun _ => true) (fun _ => false)
    (fun s => decide (m ≤ s))
  have h' : {s ∈ Finset.range N | decide (m ≤ s) = false ∧ true ≠ false}
      = {s ∈ Finset.range N | decide (m ≤ s) = false} :=
    Finset.filter_congr fun s _ => by simp
  rw [h', hfail] at hgap
  exact hgap

/-- The project's numbers: there are 100 seeds and legs such that the free leg passes on 99 of
them and the two counts differ by exactly 1. -/
example :
    ∃ (S : Finset ℕ) (a b c : ℕ → Bool), #S = 100 ∧ #{s ∈ S | c s = true} = 99 ∧
      #{s ∈ S | (a s || b s) = true} = #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + 1 := by
  obtain ⟨S, a, b, c, hS, hpass, -, hgap⟩ := robust_bound_sharp_of_size 100 1 (by norm_num)
  exact ⟨S, a, b, c, hS, by omega, hgap⟩

/-! ## 5. Any number of legs -/

/-- `succ_le_count_true_iff` gives T10 with the free leg last, … -/
example (a b : Bool) : 2 ≤ [a, b, true].count true ↔ 1 ≤ [a, b].count true :=
  succ_le_count_true_iff [a, b] [] 1

/-- … in the middle, … -/
example (a b : Bool) : 2 ≤ [a, true, b].count true ↔ 1 ≤ [a, b].count true :=
  succ_le_count_true_iff [a] [b] 1

/-- … and first. -/
example (a b : Bool) : 2 ≤ [true, a, b].count true ↔ 1 ≤ [a, b].count true :=
  succ_le_count_true_iff [] [a, b] 1

/-- Five legs: with one free leg, "at least 3 of 5" is "at least 2 of the other 4". -/
example (a b c d : Bool) :
    3 ≤ [a, b, true, c, d].count true ↔ 2 ≤ [a, b, c, d].count true :=
  succ_le_count_true_iff [a, b] [c, d] 2

/-- A numeric instance of the five-leg rule. -/
example : 3 ≤ [true, false, true, true, false].count true :=
  (succ_le_count_true_iff [true, false] [true, false] 2).mpr (by decide)

end EmuGates.Audit.VoteA2
