import EmuGates.Vote

/-!
# Audit witnesses for `EmuGates.Vote` (claim T10) — fidelity auditor 1

Independent non-vacuity witnesses and derived consequences for the theorems of
`EmuGates/Vote.lean`. The blocks below apply the audited theorems at concrete values with every
hypothesis discharged, or derive consequences from them; the few checks that do not use the
audited file are marked as such. Concrete numbers are computed by `decide` or `rfl`.
The data are synthetic, invented by the auditor for this file. They are NOT project results.

Claim T10 (verbatim): "For booleans, if one of three legs always passes, "at least 2 of 3" is
equivalent to "at least 1 of the other two"."

The audited statements in plain mathematics (elaborated forms inspected with `#check` under
`pp.explicit`; the count is `List.count` on `Bool` with the standard decidable equality, a
natural number; all 29 declarations of the module are theorems, there is no definition):

* `two_of_three_iff_or`: for all Booleans `a b c`, if `c = true` then
  `#{legs among a, b, c equal to true} ≥ 2  ⟺  a ∨ b`.
* `two_of_three_iff_one_of_two`: same with right side `#{legs among a, b equal to true} ≥ 1`.
* `two_of_three_iff_or_of_first` / `_of_second`: same with the passing leg in position 1 / 2.
* `two_of_three_iff_or_of_always`: for legs depending on a trial `i` of any type, if `c i = true`
  for every `i`, the equivalence holds at every `i`.
* `two_of_three_iff_or_prop`: for propositions `P Q R` with any decidability instances, if `R`
  then `#{true among P, Q, R} ≥ 2 ⟺ P ∨ Q`.
* `filter_two_of_three_eq` / `card_two_of_three_eq`: for a finite set `S` of seeds of any type
  and legs `a b c : Seed → Bool`, if `c s = true` for every `s ∈ S` then
  `{s ∈ S | 2-of-3 at s} = {s ∈ S | a s ∨ b s}` (and so the cardinalities agree).
* `card_one_of_two_eq_add` (no hypothesis):
  `#{a ∨ b} = #{2-of-3} + #{s ∈ S | c s = false ∧ a s ≠ b s}`.
* `card_two_of_three_eq_iff`: `#{2-of-3} = #{a ∨ b} ⟺ ∀ s ∈ S, c s = false → a s = b s`.
* `card_two_of_three_robust`: if `#{s ∈ S | c s = false} ≤ m` then
  `#{2-of-3} ≤ #{a ∨ b} ≤ #{2-of-3} + m`; `card_verdicts_differ_le`: the verdicts differ on at
  most `m` seeds; `abs_card_sub_card_le`: the same as a distance in `ℤ`.
* `card_two_of_three_robust_of_card_pass`: hypothesis `#S ≤ #{s ∈ S | c s = true} + m` instead.
* `card_two_of_three_robust_99_of_100`: if `#S = 100` and `#{s ∈ S | c s = true} ≥ 99` then
  `#{2-of-3} ≤ #{a ∨ b} ≤ #{2-of-3} + 1`.
* `robust_bound_sharp`: for every `m` there are a finite `S ⊆ ℕ` and legs with
  `#{s ∈ S | c s = false} = m` and `#{a ∨ b} = #{2-of-3} + m`.
* `succ_le_count_true_iff`: for lists `l₁ l₂` of Booleans and every `k`,
  `k + 1 ≤ #true (l₁ ++ true :: l₂) ⟺ k ≤ #true (l₁ ++ l₂)`.

`Vote.lean` uses none of the shared definitions of `EmuGates.Basic` (checked mechanically over
all constants of the module), so no norm and no pre-registered threshold is involved. All counts
are natural numbers and the only subtraction (`abs_card_sub_card_le`) is taken in `ℤ` after
casting, so no truncated subtraction, division or other junk value occurs in any statement.

Audited snapshot: `EmuGates/Vote.lean` with sha256 `c1db39def100902c…` (29 theorems).
-/

namespace EmuGates.Audit.VoteA1

open EmuGates.Vote
open scoped Finset

/-! ## 0. What the count in the audited statements means

The audited statements write "at least `k` legs pass" as `k ≤ [legs].count true`. The next
facts evaluate that count and relate it to formulations chosen by the auditor that do not use
`List.count` (a cardinality over `Fin 3`, a sum of 0/1 indicators). -/

example : ([true, true, false] : List Bool).count true = 2 := rfl
example : ([false, false, true] : List Bool).count true = 1 := rfl
example : ([false, false, false] : List Bool).count true = 0 := rfl
example : ([true, true, true] : List Bool).count true = 3 := rfl
example : true.toNat = 1 ∧ false.toNat = 0 := ⟨rfl, rfl⟩

/-- Instance of `count_true_eq_toNat_add`. -/
example : ([true, false, true] : List Bool).count true = true.toNat + false.toNat + true.toNat :=
  count_true_eq_toNat_add true false true

/-- The count of the audited statements is the cardinality of the set of passing legs, when the
three legs are indexed by `Fin 3`. -/
theorem count_eq_card_passing (leg : Fin 3 → Bool) :
    [leg 0, leg 1, leg 2].count true = #{i : Fin 3 | leg i = true} := by
  rw [count_true_eq_toNat_add, Finset.card_filter, Fin.sum_univ_three]
  cases leg 0 <;> cases leg 1 <;> cases leg 2 <;> rfl

/-- **T10 in the auditor's own formulation**, derived from the three audited forms
(`two_of_three_iff_or`, `two_of_three_iff_or_of_first`, `two_of_three_iff_or_of_second`):
for three legs indexed by `Fin 3`, if leg `j` passes then the number of passing legs is at
least 2 if and only if some *other* leg passes. -/
theorem t10_any_free_leg (leg : Fin 3 → Bool) (j : Fin 3) (hj : leg j = true) :
    2 ≤ #{i : Fin 3 | leg i = true} ↔ ∃ i, i ≠ j ∧ leg i = true := by
  rw [← count_eq_card_passing]
  have key : ∀ x : Fin 3, x = 0 ∨ x = 1 ∨ x = 2 := by decide
  rcases key j with rfl | rfl | rfl
  · rw [two_of_three_iff_or_of_first hj, Bool.or_eq_true]
    constructor
    · rintro (h | h)
      · exact ⟨1, by decide, h⟩
      · exact ⟨2, by decide, h⟩
    · rintro ⟨i, hi, h⟩
      rcases key i with rfl | rfl | rfl
      · exact absurd rfl hi
      · exact Or.inl h
      · exact Or.inr h
  · rw [two_of_three_iff_or_of_second hj, Bool.or_eq_true]
    constructor
    · rintro (h | h)
      · exact ⟨0, by decide, h⟩
      · exact ⟨2, by decide, h⟩
    · rintro ⟨i, hi, h⟩
      rcases key i with rfl | rfl | rfl
      · exact Or.inl h
      · exact absurd rfl hi
      · exact Or.inr h
  · rw [two_of_three_iff_or hj, Bool.or_eq_true]
    constructor
    · rintro (h | h)
      · exact ⟨0, by decide, h⟩
      · exact ⟨1, by decide, h⟩
    · rintro ⟨i, hi, h⟩
      rcases key i with rfl | rfl | rfl
      · exact Or.inl h
      · exact Or.inr h
      · exact absurd rfl hi

/-- Witness for `t10_any_free_leg`: legs `(false, true, true)`, free leg at index 1 (counting
from 0), the other passing leg at index 2. -/
example : 2 ≤ #{i : Fin 3 | (![false, true, true] : Fin 3 → Bool) i = true} :=
  (t10_any_free_leg ![false, true, true] 1 rfl).mpr ⟨2, by decide, rfl⟩

/-- T10 with the count written as a sum of 0/1 indicators, derived from the audited theorem. -/
example (a b c : Bool) (hc : c = true) :
    2 ≤ a.toNat + b.toNat + c.toNat ↔ 1 ≤ a.toNat + b.toNat := by
  rw [← count_true_eq_toNat_add, two_of_three_iff_or hc]
  cases a <;> cases b <;> decide

/-- The same sentence checked by brute force, independently of the audited file. -/
example : ∀ a b c : Bool, c = true →
    (2 ≤ a.toNat + b.toNat + c.toNat ↔ 1 ≤ a.toNat + b.toNat) := by
  decide

/-! ## 1. T10 for one seed -/

/-- `two_of_three_iff_or` with its hypothesis discharged (`c := true`), for all `a b`. -/
example : ∀ a b : Bool, (2 ≤ [a, b, true].count true ↔ (a || b) = true) :=
  fun _ _ => two_of_three_iff_or rfl

/-! The four cases with a passing third leg. The equivalence is not degenerate: both sides hold
in three cases and both fail in the fourth. "At least 2" includes 3. -/

example : 2 ≤ [true, true, true].count true := (two_of_three_iff_or rfl).mpr rfl
example : 2 ≤ [true, false, true].count true := (two_of_three_iff_or rfl).mpr rfl
example : 2 ≤ [false, true, true].count true := (two_of_three_iff_or rfl).mpr rfl
example : ¬ 2 ≤ [false, false, true].count true :=
  fun h => Bool.false_ne_true ((two_of_three_iff_or rfl).mp h)

/-- The hypothesis discharged for a leg that is not the literal `true`. -/
example : 2 ≤ [decide (7 < 9), false, decide (3 ≤ 5)].count true :=
  (two_of_three_iff_or (c := decide (3 ≤ 5)) (by decide)).mpr (by decide)

/-- The hypothesis of T10 is necessary as well as sufficient: if the 2-of-3 rule agrees with
"`a` or `b`" for all values of the other two legs, then the third leg passes. -/
theorem free_leg_necessary (c : Bool)
    (h : ∀ a b : Bool, 2 ≤ [a, b, c].count true ↔ (a || b) = true) : c = true := by
  cases c
  · exact absurd ((h true false).mpr rfl) (by decide)
  · rfl

/-- T10 is therefore an exact characterisation. -/
theorem t10_iff (c : Bool) :
    (∀ a b : Bool, 2 ≤ [a, b, c].count true ↔ (a || b) = true) ↔ c = true :=
  ⟨free_leg_necessary c, fun hc _ _ => two_of_three_iff_or hc⟩

/-- `two_of_three_iff_cond` at `c = false`: with a failing third leg the rule is "and". -/
example (a b : Bool) : 2 ≤ [a, b, false].count true ↔ (a && b) = true :=
  two_of_three_iff_cond a b false

/-- `two_of_three_iff_cond` at `c = true`: with a passing third leg the rule is "or". -/
example (a b : Bool) : 2 ≤ [a, b, true].count true ↔ (a || b) = true :=
  two_of_three_iff_cond a b true

/-- `two_of_three_iff_one_of_two`, hypothesis discharged. -/
example (a b : Bool) : 2 ≤ [a, b, true].count true ↔ 1 ≤ [a, b].count true :=
  two_of_three_iff_one_of_two rfl

example : ([true, false, true] : List Bool).count true = 2 ∧
    ([true, false] : List Bool).count true = 1 :=
  ⟨rfl, rfl⟩

/-! Free leg in the first and in the second position; each time one passing and one failing
instance. -/

example : 2 ≤ [true, false, true].count true := (two_of_three_iff_or_of_first rfl).mpr rfl
example : ¬ 2 ≤ [true, false, false].count true :=
  fun h => Bool.false_ne_true ((two_of_three_iff_or_of_first rfl).mp h)
example : 2 ≤ [false, true, true].count true := (two_of_three_iff_or_of_second rfl).mpr rfl
example : ¬ 2 ≤ [false, true, false].count true :=
  fun h => Bool.false_ne_true ((two_of_three_iff_or_of_second rfl).mp h)

/-- `two_of_three_iff_or_of_always` on the infinite index type `ℕ`: legs "`i` is even",
"`i` is a multiple of 3" and the leg "`0 ≤ i`", which passes on every trial. -/
example (i : ℕ) :
    2 ≤ [decide (i % 2 = 0), decide (i % 3 = 0), decide (0 ≤ i)].count true
      ↔ (decide (i % 2 = 0) || decide (i % 3 = 0)) = true :=
  two_of_three_iff_or_of_always (fun i : ℕ => decide (i % 2 = 0)) (fun i => decide (i % 3 = 0))
    (fun i => decide (0 ≤ i)) (fun i => decide_eq_true (Nat.zero_le i)) i

/-- `or_of_two_of_three`, hypothesis discharged with the third leg passing. -/
example : (true || false) = true :=
  or_of_two_of_three (a := true) (b := false) (c := true) (by decide)

/-- `or_of_two_of_three`, hypothesis discharged with the third leg failing. -/
example : (true || true) = true :=
  or_of_two_of_three (a := true) (b := true) (c := false) (by decide)

/-- `verdicts_differ_iff`: with `a = true`, `b = c = false` the two verdicts differ. -/
example : ¬ (2 ≤ [true, false, false].count true ↔ (true || false) = true) :=
  (verdicts_differ_iff true false false).mpr ⟨rfl, by decide⟩

/-- `verdicts_differ_iff`: with a passing third leg the verdicts never differ. -/
example (a b : Bool) : (2 ≤ [a, b, true].count true ↔ (a || b) = true) :=
  not_not.mp fun h => Bool.noConfusion ((verdicts_differ_iff a b true).mp h).1

/-- A consequence of `verdicts_differ_iff` for the fuller project sentence, which adds "there is
not one seed where [one of the other two legs] passes and the parameter fails". Under that extra
input (`hb`) the two rules can still disagree in exactly one configuration: the third leg fails,
`a` passes and `b` fails. So with a third leg that fails on some seed the collapse is exact only
if that configuration does not occur. -/
example (a b c : Bool) (hb : b = true → 2 ≤ [a, b, c].count true) :
    ¬ (2 ≤ [a, b, c].count true ↔ (a || b) = true) ↔ (c = false ∧ a = true ∧ b = false) := by
  rw [verdicts_differ_iff]
  revert hb
  cases a <;> cases b <;> cases c <;> decide

/-! Instances of the unconditional companions. -/

example : 2 ≤ [true, true, false].count true ↔
    (true && true || true && false || true && false) = true :=
  two_of_three_iff_majority true true false
example : 1 ≤ [false, true].count true ↔ (false || true) = true := one_of_two_iff_or false true
example : [true, false, false].count true = [false, false, true].count true :=
  count_true_rotate true false false
example : [true, false, false].count true = [false, true, false].count true :=
  count_true_swap true false false

/-! ## 2. Propositional forms -/

/-- `two_of_three_iff_or_prop` with `R := 5 ∣ 10` (holds), `P := 2 ∣ 10` (holds),
`Q := 3 ∣ 10` (fails): the rule passes. -/
example : 2 ≤ [decide ((2 : ℕ) ∣ 10), decide ((3 : ℕ) ∣ 10), decide ((5 : ℕ) ∣ 10)].count true :=
  (two_of_three_iff_or_prop (P := (2 : ℕ) ∣ 10) (Q := (3 : ℕ) ∣ 10) (R := (5 : ℕ) ∣ 10)
    (by decide)).mpr (Or.inl (by decide))

/-- `two_of_three_iff_or_prop` with `R := 5 ∣ 10` (holds), `P := 3 ∣ 10`, `Q := 7 ∣ 10` (both
fail): the rule fails. -/
example : ¬ 2 ≤ [decide ((3 : ℕ) ∣ 10), decide ((7 : ℕ) ∣ 10), decide ((5 : ℕ) ∣ 10)].count true :=
  fun h => ((two_of_three_iff_or_prop (P := (3 : ℕ) ∣ 10) (Q := (7 : ℕ) ∣ 10) (R := (5 : ℕ) ∣ 10)
    (by decide)).mp h).elim (by decide) (by decide)

/-- The propositional form does not depend on the decidability instances: it applies to
arbitrary propositions with the classical instances. -/
example (P Q R : Prop) (hR : R) :
    2 ≤ [@decide P (Classical.propDecidable P), @decide Q (Classical.propDecidable Q),
        @decide R (Classical.propDecidable R)].count true ↔ P ∨ Q :=
  @two_of_three_iff_or_prop P Q R (Classical.propDecidable P) (Classical.propDecidable Q)
    (Classical.propDecidable R) hR

/-- `majority_iff_or_prop` with `R := (0 : ℝ) < 1` and arbitrary `P Q`. -/
example (P Q : Prop) : (P ∧ Q) ∨ (P ∧ (0 : ℝ) < 1) ∨ (Q ∧ (0 : ℝ) < 1) ↔ P ∨ Q :=
  majority_iff_or_prop zero_lt_one

example :
    [decide ((2 : ℕ) ∣ 10), decide ((3 : ℕ) ∣ 10), decide ((5 : ℕ) ∣ 10)].count true
      = (if (2 : ℕ) ∣ 10 then 1 else 0) + (if (3 : ℕ) ∣ 10 then 1 else 0)
        + (if (5 : ℕ) ∣ 10 then 1 else 0) :=
  count_decide_eq_ite_add _ _ _

example :
    2 ≤ [decide ((2 : ℕ) ∣ 10), decide ((3 : ℕ) ∣ 10), decide ((5 : ℕ) ∣ 10)].count true ↔
      ((2 : ℕ) ∣ 10 ∧ (3 : ℕ) ∣ 10) ∨ ((2 : ℕ) ∣ 10 ∧ (5 : ℕ) ∣ 10)
        ∨ ((3 : ℕ) ∣ 10 ∧ (5 : ℕ) ∣ 10) :=
  two_of_three_iff_majority_prop _ _ _

/-! ## 3. Many seeds

Synthetic data (invented for this audit, not project results): the 100 seeds `0, …, 99`;
leg `legA` passes on the 15 multiples of 7, leg `legB` passes on the 40 seeds below 40, so
"`legA` or `legB`" passes on 49 seeds. Five candidate free legs:

* `free100` passes on all 100 seeds;
* `free99gap` fails on seed 42 only, where `legA` passes and `legB` fails;
* `free99miss` fails on seed 41 only, where both other legs fail;
* `free99both` fails on seed 7 only, where both other legs pass;
* `free98` fails on seeds 1 and 42, on each of which exactly one other leg passes. -/

/-- The 100 seeds `0, …, 99`. -/
def seeds : Finset ℕ := Finset.range 100
/-- Passes on the multiples of 7. -/
def legA (s : ℕ) : Bool := decide (s % 7 = 0)
/-- Passes on the seeds below 40. -/
def legB (s : ℕ) : Bool := decide (s < 40)
/-- Passes on every seed. -/
def free100 (_ : ℕ) : Bool := true
/-- Fails on seed 42 only. -/
def free99gap (s : ℕ) : Bool := decide (s ≠ 42)
/-- Fails on seed 41 only. -/
def free99miss (s : ℕ) : Bool := decide (s ≠ 41)
/-- Fails on seed 7 only. -/
def free99both (s : ℕ) : Bool := decide (s ≠ 7)
/-- Fails on seeds 1 and 42 only. -/
def free98 (s : ℕ) : Bool := decide (s ≠ 1 ∧ s ≠ 42)

theorem card_seeds : #seeds = 100 := Finset.card_range 100

/-- The pass counts of the two ordinary legs and of their "or". -/
theorem facts_legs :
    #{s ∈ seeds | legA s = true} = 15 ∧ #{s ∈ seeds | legB s = true} = 40 ∧
      #{s ∈ seeds | (legA s || legB s) = true} = 49 := by
  decide

/-- The pass counts of the five candidate free legs. -/
theorem facts_free :
    #{s ∈ seeds | free100 s = true} = 100 ∧ #{s ∈ seeds | free99gap s = true} = 99 ∧
      #{s ∈ seeds | free99miss s = true} = 99 ∧ #{s ∈ seeds | free99both s = true} = 99 ∧
      #{s ∈ seeds | free98 s = true} = 98 := by
  decide

/-! ### "100 of 100": exact collapse -/

/-- `card_two_of_three_eq`, hypothesis discharged; consequence: 49 seeds pass 2-of-3. -/
example : #{s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true} = 49 :=
  (card_two_of_three_eq seeds legA legB free100 (fun _ _ => rfl)).trans facts_legs.2.2

/-- `filter_two_of_three_eq`: seed 42 (only `legA` passes besides the free leg) is in. -/
example : 42 ∈ {s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true} := by
  rw [filter_two_of_three_eq seeds legA legB free100 (fun _ _ => rfl)]
  decide

/-- `filter_two_of_three_eq`: seed 41 (neither other leg passes) is out. -/
example : 41 ∉ {s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true} := by
  rw [filter_two_of_three_eq seeds legA legB free100 (fun _ _ => rfl)]
  decide

/-- The hypothesis of `card_two_of_three_eq` is needed on the seeds of `S` only: the leg
"`s < 100`" passes on every seed of `seeds` and fails on every other natural number. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, decide (s < 100)].count true}
      = #{s ∈ seeds | (legA s || legB s) = true} :=
  card_two_of_three_eq seeds legA legB (fun s => decide (s < 100)) (by decide)

/-- `card_two_of_three_robust_99_of_100` also covers "100 of 100" (`99 ≤ 100`). -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free100 s].count true} + 1 :=
  card_two_of_three_robust_99_of_100 seeds legA legB free100 card_seeds
    (by rw [facts_free.1]; norm_num)

/-- The seed-level theorem for a seed type other than `ℕ`: the four outcomes of `(a, b)` as
seeds, third leg always passing; three of the four outcomes pass 2-of-3. -/
example :
    #{p ∈ (Finset.univ : Finset (Bool × Bool)) | 2 ≤ [p.1, p.2, true].count true} = 3 :=
  (card_two_of_three_eq Finset.univ Prod.fst Prod.snd (fun _ => true) (fun _ _ => rfl)).trans
    (by decide)

/-! ### "99 of 100" with the gap attained

With `free99gap` the hypothesis "the third leg always passes" is false, the exact collapse
fails, and the robustness bound with `m = 1` is attained: 48 seeds pass 2-of-3 against 49
seeds on which `legA` or `legB` passes. -/

example : #{s ∈ seeds | free99gap s = false} = 1 ∧
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true} = 48 := by
  decide

/-- `card_two_of_three_robust` with `m = 1`, hypothesis discharged. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true} + 1 :=
  card_two_of_three_robust seeds legA legB free99gap 1 (by decide)

/-- `card_verdicts_differ_le` with `m = 1`, hypothesis discharged. -/
example :
    #{s ∈ seeds | ¬ (2 ≤ [legA s, legB s, free99gap s].count true ↔ (legA s || legB s) = true)}
      ≤ 1 :=
  card_verdicts_differ_le seeds legA legB free99gap 1 (by decide)

/-- The verdicts differ on exactly one seed. -/
example :
    #{s ∈ seeds | ¬ (2 ≤ [legA s, legB s, free99gap s].count true ↔ (legA s || legB s) = true)}
      = 1 := by
  decide

/-- `abs_card_sub_card_le` with `m = 1`; consequence in numbers: `|49 − 48| ≤ 1` in `ℤ`. -/
example : |((49 : ℕ) : ℤ) - ((48 : ℕ) : ℤ)| ≤ ((1 : ℕ) : ℤ) := by
  have h := abs_card_sub_card_le seeds legA legB free99gap 1 (by decide)
  rwa [facts_legs.2.2,
    show #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true} = 48 by decide] at h

/-- `card_two_of_three_robust_of_card_pass` with `m = 1`: `#seeds = 100 ≤ 99 + 1`. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true} + 1 :=
  card_two_of_three_robust_of_card_pass seeds legA legB free99gap 1 (by decide)

/-- `card_two_of_three_robust_99_of_100`, both hypotheses discharged. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true} + 1 :=
  card_two_of_three_robust_99_of_100 seeds legA legB free99gap card_seeds
    (le_of_eq facts_free.2.1.symm)

/-- `card_two_of_three_eq_iff`, direction "equal counts imply the criterion", used
contrapositively: for `free99gap` the two counts are different. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true}
      ≠ #{s ∈ seeds | (legA s || legB s) = true} :=
  fun h => absurd ((card_two_of_three_eq_iff seeds legA legB free99gap).mp h) (by decide)

/-! ### "99 of 100" with exact collapse all the same

The hypothesis of `card_two_of_three_eq` is sufficient, not necessary: the counts agree whenever
the other two legs agree on the seeds where the third leg fails. -/

/-- `card_two_of_three_eq_iff`, criterion discharged: the free leg fails where both others fail. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99miss s].count true}
      = #{s ∈ seeds | (legA s || legB s) = true} :=
  (card_two_of_three_eq_iff seeds legA legB free99miss).mpr (by decide)

/-- `card_two_of_three_eq_iff`, criterion discharged: the free leg fails where both others pass. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free99both s].count true}
      = #{s ∈ seeds | (legA s || legB s) = true} :=
  (card_two_of_three_eq_iff seeds legA legB free99both).mpr (by decide)

/-! ### "98 of 100": the hypothesis `99 ≤ …` is doing work -/

/-- `card_one_of_two_eq_add` (no hypothesis) at the `free98` data. -/
example :
    #{s ∈ seeds | (legA s || legB s) = true}
      = #{s ∈ seeds | 2 ≤ [legA s, legB s, free98 s].count true}
        + #{s ∈ seeds | free98 s = false ∧ legA s ≠ legB s} :=
  card_one_of_two_eq_add seeds legA legB free98

/-- In numbers: `49 = 47 + 2`. -/
example : #{s ∈ seeds | free98 s = false ∧ legA s ≠ legB s} = 2 ∧
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free98 s].count true} = 47 := by
  decide

/-- `card_two_of_three_robust` with `m = 2`, hypothesis discharged. -/
example :
    #{s ∈ seeds | 2 ≤ [legA s, legB s, free98 s].count true}
        ≤ #{s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free98 s].count true} + 2 :=
  card_two_of_three_robust seeds legA legB free98 2 (by decide)

/-- With only 98 of 100 the conclusion of `card_two_of_three_robust_99_of_100` is false. -/
example :
    ¬ (#{s ∈ seeds | (legA s || legB s) = true}
        ≤ #{s ∈ seeds | 2 ≤ [legA s, legB s, free98 s].count true} + 1) := by
  decide

/-- Instance of the one-seed bookkeeping lemma. -/
example : (if (true || false) = true then 1 else 0 : ℕ)
    = (if 2 ≤ [true, false, false].count true then 1 else 0)
      + (if false = false ∧ true ≠ false then 1 else 0) :=
  indicator_one_of_two true false false

/-! ### Derived seed-level consequences (not stated in the audited file) -/

/-- Equal counts are the same thing as equal sets of passing seeds, because the 2-of-3 pass set
is always contained in the 1-of-2 pass set (`or_of_two_of_three`). So the count statements of
the audited file lose nothing against seed-by-seed statements. -/
theorem card_eq_iff_filter_eq {Seed : Type*} (T : Finset Seed) (a b c : Seed → Bool) :
    #{s ∈ T | 2 ≤ [a s, b s, c s].count true} = #{s ∈ T | (a s || b s) = true}
      ↔ {s ∈ T | 2 ≤ [a s, b s, c s].count true} = {s ∈ T | (a s || b s) = true} := by
  constructor
  · intro h
    exact Finset.eq_of_subset_of_card_le
      (Finset.monotone_filter_right T fun _ _ h2 => or_of_two_of_three h2) h.ge
  · intro h
    rw [h]

/-- The number of seeds on which the verdicts differ is exactly the gap term of
`card_one_of_two_eq_add` (from `verdicts_differ_iff`). -/
theorem card_differ_eq_gap {Seed : Type*} (T : Finset Seed) (a b c : Seed → Bool) :
    #{s ∈ T | ¬ (2 ≤ [a s, b s, c s].count true ↔ (a s || b s) = true)}
      = #{s ∈ T | c s = false ∧ a s ≠ b s} :=
  congrArg Finset.card
    (Finset.filter_congr fun s _ => verdicts_differ_iff (a s) (b s) (c s))

/-- The "99–100 of 100" reading at the level of verdicts, derived from the audited theorems:
with 100 seeds of which the third leg passes on at least 99, every seed passing 2-of-3 also
passes 1-of-2, and at most one seed separates the two rules. -/
theorem verdicts_99_of_100 {Seed : Type*} (T : Finset Seed) (a b c : Seed → Bool)
    (hT : #T = 100) (h99 : 99 ≤ #{s ∈ T | c s = true}) :
    {s ∈ T | 2 ≤ [a s, b s, c s].count true} ⊆ {s ∈ T | (a s || b s) = true} ∧
      #{s ∈ T | ¬ (2 ≤ [a s, b s, c s].count true ↔ (a s || b s) = true)} ≤ 1 := by
  have h := Finset.card_filter_add_card_filter_not (s := T) (fun s => c s = true)
  have h' : {s ∈ T | ¬ c s = true} = {s ∈ T | c s = false} :=
    Finset.filter_congr fun s _ => by rw [Bool.not_eq_true]
  rw [h'] at h
  exact ⟨Finset.monotone_filter_right T fun _ _ h2 => or_of_two_of_three h2,
    card_verdicts_differ_le T a b c 1 (by omega)⟩

/-- `verdicts_99_of_100` at the synthetic data. -/
example :
    {s ∈ seeds | 2 ≤ [legA s, legB s, free99gap s].count true}
        ⊆ {s ∈ seeds | (legA s || legB s) = true} ∧
      #{s ∈ seeds | ¬ (2 ≤ [legA s, legB s, free99gap s].count true
        ↔ (legA s || legB s) = true)} ≤ 1 :=
  verdicts_99_of_100 seeds legA legB free99gap card_seeds (le_of_eq facts_free.2.1.symm)

/-! ## 4. Sharpness

`robust_bound_sharp` is an existence statement. Its own witness is `S = {0, …, m − 1}` with a
third leg that fails on every seed. Concrete consequences, and a version at a prescribed sample
size. -/

/-- From `robust_bound_sharp 1`: "the third leg fails on at most one seed" does not give equal
counts. (For a configuration with exactly 100 seeds see `free99gap` above and
`sharp_at_sample_size` below.) -/
example : ¬ ∀ (T : Finset ℕ) (a b c : ℕ → Bool), #{s ∈ T | c s = false} ≤ 1 →
    #{s ∈ T | 2 ≤ [a s, b s, c s].count true} = #{s ∈ T | (a s || b s) = true} := by
  intro h
  obtain ⟨T, a, b, c, h1, h2⟩ := robust_bound_sharp 1
  have := h T a b c h1.le
  omega

/-- From `robust_bound_sharp`: no `k < m` can replace `m` in `card_two_of_three_robust`. -/
theorem no_smaller_bound (m k : ℕ) (hk : k < m) :
    ¬ ∀ (T : Finset ℕ) (a b c : ℕ → Bool), #{s ∈ T | c s = false} ≤ m →
      #{s ∈ T | (a s || b s) = true} ≤ #{s ∈ T | 2 ≤ [a s, b s, c s].count true} + k := by
  intro h
  obtain ⟨T, a, b, c, h1, h2⟩ := robust_bound_sharp m
  have := h T a b c h1.le
  omega

/-- Sharpness at a prescribed sample size, stronger than `robust_bound_sharp`: for all `m ≤ n`
there are `n` seeds on which the third leg passes on exactly `n − m` (written without
subtraction), fails on exactly `m`, and the gap between the two counts is exactly `m`. -/
theorem sharp_at_sample_size (n m : ℕ) (hmn : m ≤ n) :
    ∃ (T : Finset ℕ) (a b c : ℕ → Bool), #T = n ∧ #{s ∈ T | c s = true} + m = n ∧
      #{s ∈ T | c s = false} = m ∧
      #{s ∈ T | (a s || b s) = true} = #{s ∈ T | 2 ≤ [a s, b s, c s].count true} + m := by
  have hF : {s ∈ Finset.range n | decide (m ≤ s) = false} = Finset.range m := by
    ext s
    simp only [Finset.mem_filter, Finset.mem_range, decide_eq_false_iff_not, not_le]
    omega
  have hG : {s ∈ Finset.range n | decide (m ≤ s) = false ∧ true ≠ false} = Finset.range m := by
    rw [← hF]
    exact Finset.filter_congr fun s _ => by simp
  have hsplit := Finset.card_filter_add_card_filter_not (s := Finset.range n)
    (fun s => decide (m ≤ s) = true)
  have hnot : {s ∈ Finset.range n | ¬ decide (m ≤ s) = true}
      = {s ∈ Finset.range n | decide (m ≤ s) = false} :=
    Finset.filter_congr fun s _ => by rw [Bool.not_eq_true]
  rw [hnot, hF, Finset.card_range, Finset.card_range] at hsplit
  refine ⟨Finset.range n, fun _ => true, fun _ => false, fun s => decide (m ≤ s),
    Finset.card_range n, hsplit, ?_, ?_⟩
  · rw [hF, Finset.card_range]
  · rw [card_one_of_two_eq_add (Finset.range n) (fun _ => true) (fun _ => false)
      (fun s => decide (m ≤ s)), hG, Finset.card_range]

/-- At the sample size of the project wording (100 seeds, third leg passing on 99) there is a
(synthetic) configuration whose gap is exactly 1. -/
example : ∃ (T : Finset ℕ) (a b c : ℕ → Bool), #T = 100 ∧ #{s ∈ T | c s = true} + 1 = 100 ∧
    #{s ∈ T | c s = false} = 1 ∧
    #{s ∈ T | (a s || b s) = true} = #{s ∈ T | 2 ≤ [a s, b s, c s].count true} + 1 :=
  sharp_at_sample_size 100 1 (by norm_num)

/-! ## 5. Any number of legs -/

/-- `succ_le_count_true_iff` with a passing leg in the middle of five: "3 of 5" becomes
"2 of the other 4". -/
example : 3 ≤ [true, false, true, false, true].count true
    ↔ 2 ≤ [true, false, false, true].count true :=
  succ_le_count_true_iff [true, false] [false, true] 2

/-- Both sides of the previous instance hold. -/
example : 3 ≤ [true, false, true, false, true].count true ∧
    2 ≤ [true, false, false, true].count true := by
  decide

/-- T10 with the free leg in the middle position, from the general statement. -/
example (a b : Bool) : 2 ≤ [a, true, b].count true ↔ 1 ≤ [a, b].count true :=
  succ_le_count_true_iff [a] [b] 1

/-- `k = 0`: a passing leg makes "at least 1" true. -/
example (l₁ l₂ : List Bool) : 1 ≤ (l₁ ++ true :: l₂).count true :=
  (succ_le_count_true_iff l₁ l₂ 0).mpr (Nat.zero_le _)

/-! ## 6. The shared constants (for the record; `Vote.lean` does not use them) -/

example : EmuGates.cPre = 16 / 25 := rfl
example : EmuGates.τPre = Real.log (3 / 2) := rfl

end EmuGates.Audit.VoteA1
