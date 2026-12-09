/-
# EmuGates.Vote — T10: a 2-of-3 vote with one free leg is a 1-of-2 vote

Pure Boolean / counting facts about the per-AOI "at least 2 of 3" rule. What is proved:

* `two_of_three_iff_or` (**T10**): for Boolean legs `a b c`, if leg `c` passes, then
  "at least 2 of the 3 legs pass" (`2 ≤ [a, b, c].count true`) holds iff "at least 1 of the
  other two passes" (`(a || b) = true`; with an explicit count, `1 ≤ [a, b].count true`, in
  `two_of_three_iff_one_of_two`). The free leg may sit in any of the three positions
  (`two_of_three_iff_or_of_first`, `two_of_three_iff_or_of_second`).
* `two_of_three_iff_or_prop`: the same for decidable propositions `P Q R`.
* `card_two_of_three_eq` (seed-level reading): over a finite set of seeds on every one of which
  leg `c` passes, the seeds passing the 2-of-3 rule are exactly the seeds on which `a` or `b`
  passes (`filter_two_of_three_eq`), so the two counts are equal.
* `card_two_of_three_robust` (robustness): if leg `c` fails on at most `m` seeds, then
  `#(2-of-3) ≤ #(a or b) ≤ #(2-of-3) + m`. The gap is exactly the number of seeds on which `c`
  fails and `a`, `b` disagree (`card_one_of_two_eq_add`), so the counts agree iff there is no
  such seed (`card_two_of_three_eq_iff`), and the bound `m` is attained (`robust_bound_sharp`).

Project wording this backs: "The per-AOI ≥2-of-3 rule is close to degenerate: one basin passes
in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to ≥1-of-{the other two}."

Scope. This is the logical step only. Whether a basin really passes on (almost) every seed is
an empirical input (the hypotheses `hc`, `hm`, `hpass` below) and is not shown here.

Conventions. `a b c` are Boolean legs, `true` = the leg passes; here `c` is a leg, not the
structural factor `c` of `EmuGates.Basic`. No threshold (`cPre`, `τPre`) occurs in this file, so
there is no pre-registered instance to state. "At least `k` of the legs pass" is always the
explicit count `k ≤ [legs].count true`. `#{s ∈ S | p s}` is Mathlib notation for
`(Finset.filter p S).card`, the number of seeds of `S` satisfying `p`.
-/
import EmuGates.Basic

namespace EmuGates.Vote

open scoped Finset

/-! ## One seed: Boolean legs -/

/-- The count used throughout, `[a, b, c].count true`, is the number of passing legs:
the sum of the three 0/1 indicators. -/
theorem count_true_eq_toNat_add (a b c : Bool) :
    [a, b, c].count true = a.toNat + b.toNat + c.toNat := by
  cases a <;> cases b <;> cases c <;> rfl

/-- The count does not depend on the order of the legs (cyclic shift). -/
theorem count_true_rotate (a b c : Bool) : [a, b, c].count true = [b, c, a].count true := by
  cases a <;> cases b <;> cases c <;> rfl

/-- The count does not depend on the order of the legs (swap). -/
theorem count_true_swap (a b c : Bool) : [a, b, c].count true = [b, a, c].count true := by
  cases a <;> cases b <;> cases c <;> rfl

/-- "At least 2 of 3" is the majority function: some two legs both pass. -/
theorem two_of_three_iff_majority (a b c : Bool) :
    2 ≤ [a, b, c].count true ↔ (a && b || a && c || b && c) = true := by
  cases a <;> cases b <;> cases c <;> decide

/-- "At least 1 of 2" with an explicit count is the Boolean "or". -/
theorem one_of_two_iff_or (a b : Bool) : 1 ≤ [a, b].count true ↔ (a || b) = true := by
  cases a <;> cases b <;> decide

/-- Unconditional form: the third leg selects which rule the other two face. If `c` passes
the 2-of-3 rule is "`a` or `b`"; if `c` fails it is "`a` and `b`". -/
theorem two_of_three_iff_cond (a b c : Bool) :
    2 ≤ [a, b, c].count true ↔ (bif c then a || b else a && b) = true := by
  cases a <;> cases b <;> cases c <;> decide

/-- **T10 (free vote).** For Boolean legs `a b c`: if leg `c` passes, then at least 2 of the 3
legs pass if and only if at least 1 of the other two legs `a`, `b` passes.

Claim T10: "For booleans, if one of three legs always passes, "at least 2 of 3" is equivalent
to "at least 1 of the other two"." Project wording: "The per-AOI ≥2-of-3 rule is close to
degenerate: one basin passes in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to
≥1-of-{the other two}." -/
theorem two_of_three_iff_or {a b c : Bool} (hc : c = true) :
    2 ≤ [a, b, c].count true ↔ (a || b) = true := by
  subst hc
  cases a <;> cases b <;> decide

/-- Non-vacuity: `c` passes and `a` passes, so the rule passes although `b` fails. -/
example : 2 ≤ [true, false, true].count true := (two_of_three_iff_or rfl).mpr rfl

/-- Non-vacuity: `c` passes alone, and both sides of the equivalence fail. -/
example : ¬ 2 ≤ [false, false, true].count true :=
  fun h => Bool.false_ne_true ((two_of_three_iff_or rfl).mp h)

/-- The hypothesis "`c` passes" cannot be dropped: with `a = true`, `b = c = false` the
1-of-2 side holds and the 2-of-3 side fails. -/
example : ¬ ∀ a b c : Bool, 2 ≤ [a, b, c].count true ↔ (a || b) = true := by decide

/-- **T10 (free vote), both sides as counts.** If leg `c` passes, "at least 2 of `a, b, c`
pass" is equivalent to "at least 1 of `a, b` passes".

Claim T10: "For booleans, if one of three legs always passes, "at least 2 of 3" is equivalent
to "at least 1 of the other two"." -/
theorem two_of_three_iff_one_of_two {a b c : Bool} (hc : c = true) :
    2 ≤ [a, b, c].count true ↔ 1 ≤ [a, b].count true := by
  rw [two_of_three_iff_or hc, one_of_two_iff_or]

/-- Non-vacuity: `c` and `b` pass, `a` fails. -/
example : 2 ≤ [false, true, true].count true ↔ 1 ≤ [false, true].count true :=
  two_of_three_iff_one_of_two rfl

/-- T10 with the free leg in the first position. -/
theorem two_of_three_iff_or_of_first {a b c : Bool} (ha : a = true) :
    2 ≤ [a, b, c].count true ↔ (b || c) = true := by
  rw [count_true_rotate]
  exact two_of_three_iff_or ha

/-- T10 with the free leg in the second position. -/
theorem two_of_three_iff_or_of_second {a b c : Bool} (hb : b = true) :
    2 ≤ [a, b, c].count true ↔ (a || c) = true := by
  rw [count_true_swap, count_true_rotate]
  exact two_of_three_iff_or hb

/-- T10 for legs that vary over trials `i` (any index type, finite or not): if leg `c` passes
on every trial, the 2-of-3 rule and the "`a` or `b`" rule agree on every trial. -/
theorem two_of_three_iff_or_of_always {ι : Type*} (a b c : ι → Bool) (hc : ∀ i, c i = true)
    (i : ι) : 2 ≤ [a i, b i, c i].count true ↔ (a i || b i) = true :=
  two_of_three_iff_or (hc i)

/-- No hypothesis is needed for this direction: if 2 of 3 pass then `a` or `b` passes
(at most one of the two passing legs can be `c`). -/
theorem or_of_two_of_three {a b c : Bool} (h : 2 ≤ [a, b, c].count true) : (a || b) = true := by
  revert h
  cases a <;> cases b <;> cases c <;> decide

/-- Where the two rules disagree: "`a` or `b`" passes while 2-of-3 fails exactly when leg `c`
fails and exactly one of `a`, `b` passes. -/
theorem or_and_not_two_of_three_iff (a b c : Bool) :
    ((a || b) = true ∧ ¬ 2 ≤ [a, b, c].count true) ↔ (c = false ∧ a ≠ b) := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## One seed: decidable propositions -/

/-- For propositions the count of true legs is the sum of the three 0/1 indicators. -/
theorem count_decide_eq_ite_add (P Q R : Prop) [Decidable P] [Decidable Q] [Decidable R] :
    [decide P, decide Q, decide R].count true
      = (if P then 1 else 0) + (if Q then 1 else 0) + (if R then 1 else 0) := by
  by_cases hP : P <;> by_cases hQ : Q <;> by_cases hR : R <;> simp [hP, hQ, hR]

/-- For propositions, "at least two of `P, Q, R` hold" as a count is the same as the
count-free statement "some two of them both hold". -/
theorem two_of_three_iff_majority_prop (P Q R : Prop) [Decidable P] [Decidable Q]
    [Decidable R] :
    2 ≤ [decide P, decide Q, decide R].count true ↔ (P ∧ Q) ∨ (P ∧ R) ∨ (Q ∧ R) := by
  rw [two_of_three_iff_majority]
  simp [or_assoc]

/-- **T10 (free vote), propositional form.** For decidable propositions `P Q R`: if `R` holds,
then at least two of `P, Q, R` hold if and only if `P ∨ Q`.

Claim T10: "For booleans, if one of three legs always passes, "at least 2 of 3" is equivalent
to "at least 1 of the other two"." -/
theorem two_of_three_iff_or_prop {P Q R : Prop} [Decidable P] [Decidable Q] [Decidable R]
    (hR : R) : 2 ≤ [decide P, decide Q, decide R].count true ↔ P ∨ Q := by
  rw [two_of_three_iff_or (decide_eq_true hR)]
  simp

/-- Non-vacuity: `R := (0 = 0)` holds, `P := (1 < 2)` holds, `Q := (5 < 3)` fails. -/
example :
    2 ≤ [decide ((1 : ℕ) < 2), decide ((5 : ℕ) < 3), decide ((0 : ℕ) = 0)].count true
      ↔ ((1 : ℕ) < 2 ∨ (5 : ℕ) < 3) :=
  two_of_three_iff_or_prop rfl

/-- The same fact with no count and no decidability: if `R` holds, "some two of `P, Q, R` both
hold" is equivalent to `P ∨ Q`. -/
theorem majority_iff_or_prop {P Q R : Prop} (hR : R) :
    (P ∧ Q) ∨ (P ∧ R) ∨ (Q ∧ R) ↔ P ∨ Q :=
  ⟨fun h => h.elim (fun pq => Or.inl pq.1)
      (fun h' => h'.elim (fun pr => Or.inl pr.1) (fun qr => Or.inr qr.1)),
    fun h => h.elim (fun p => Or.inr (Or.inl ⟨p, hR⟩)) (fun q => Or.inr (Or.inr ⟨q, hR⟩))⟩

/-! ## Many seeds: the number of seeds passing each rule -/

section Seeds

variable {Seed : Type*}

/-- The notation `#{s ∈ S | p s}` used below is `(Finset.filter p S).card`. -/
example (S : Finset Seed) (p : Seed → Prop) [DecidablePred p] :
    #{s ∈ S | p s} = (Finset.filter p S).card :=
  rfl

/-- **T10 (seed-level reading, which seeds).** If leg `c` passes on every seed of `S`, the
seeds of `S` passing the 2-of-3 rule are exactly the seeds of `S` on which `a` or `b` passes.

Project wording: "one basin passes in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to
≥1-of-{the other two}." (This is the case "100 of 100".) -/
theorem filter_two_of_three_eq (S : Finset Seed) (a b c : Seed → Bool)
    (hc : ∀ s ∈ S, c s = true) :
    {s ∈ S | 2 ≤ [a s, b s, c s].count true} = {s ∈ S | (a s || b s) = true} :=
  Finset.filter_congr fun s hs => two_of_three_iff_or (hc s hs)

/-- **T10 (seed-level reading, how many seeds).** Over a finite set `S` of seeds, if leg `c`
passes on every seed, then the number of seeds passing the 2-of-3 rule equals the number of
seeds on which `a` or `b` passes.

Project wording: "one basin passes in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to
≥1-of-{the other two}." (This is the case "100 of 100".) -/
theorem card_two_of_three_eq (S : Finset Seed) (a b c : Seed → Bool)
    (hc : ∀ s ∈ S, c s = true) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} = #{s ∈ S | (a s || b s) = true} := by
  rw [filter_two_of_three_eq S a b c hc]

/-- Non-vacuity: 100 seeds, `a` = "even", `b` = "multiple of 3", `c` always passes.
The two counts are equal, and their common value is 67. -/
example :
    #{s ∈ Finset.range 100 | 2 ≤ [decide (s % 2 = 0), decide (s % 3 = 0), true].count true}
        = #{s ∈ Finset.range 100 | (decide (s % 2 = 0) || decide (s % 3 = 0)) = true} ∧
      #{s ∈ Finset.range 100 | (decide (s % 2 = 0) || decide (s % 3 = 0)) = true} = 67 :=
  ⟨card_two_of_three_eq _ _ _ _ (fun _ _ => rfl), by decide⟩

/-- The seed-level statement does not depend on which leg is the free one: here it is `a`. -/
example (S : Finset Seed) (a b c : Seed → Bool) (ha : ∀ s ∈ S, a s = true) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} = #{s ∈ S | (b s || c s) = true} := by
  simp only [count_true_rotate (a _)]
  exact card_two_of_three_eq S b c a ha

/-- One-seed bookkeeping behind `card_one_of_two_eq_add`. -/
theorem indicator_one_of_two (x y z : Bool) :
    (if (x || y) = true then 1 else 0 : ℕ)
      = (if 2 ≤ [x, y, z].count true then 1 else 0) + (if z = false ∧ x ≠ y then 1 else 0) := by
  cases x <;> cases y <;> cases z <;> rfl

/-- Exact gap (supporting lemma, no hypothesis on `c`): the number of seeds on which `a` or
`b` passes equals the number passing 2-of-3 plus the number of seeds on which leg `c` fails
and exactly one of `a`, `b` passes. -/
theorem card_one_of_two_eq_add (S : Finset Seed) (a b c : Seed → Bool) :
    #{s ∈ S | (a s || b s) = true}
      = #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + #{s ∈ S | c s = false ∧ a s ≠ b s} := by
  simp only [Finset.card_filter, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun s _ => indicator_one_of_two (a s) (b s) (c s)

/-- Exact collapse criterion (supporting lemma): the two counts are equal if and only if there
is no seed on which leg `c` fails while exactly one of `a`, `b` passes. "Leg `c` passes on
every seed" (`card_two_of_three_eq`) is the special case where the condition holds vacuously. -/
theorem card_two_of_three_eq_iff (S : Finset Seed) (a b c : Seed → Bool) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} = #{s ∈ S | (a s || b s) = true}
      ↔ ∀ s ∈ S, c s = false → a s = b s := by
  have h1 := card_one_of_two_eq_add S a b c
  have h2 : #{s ∈ S | c s = false ∧ a s ≠ b s} = 0 ↔ ∀ s ∈ S, c s = false → a s = b s := by
    rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    exact forall₂_congr fun s _ => by rw [not_and, not_not]
  rw [← h2]
  omega

/-- **T10 (robustness).** If leg `c` fails on at most `m` seeds of `S`, the number of seeds
passing 2-of-3 and the number of seeds on which `a` or `b` passes differ by at most `m`:
the first never exceeds the second, and the second exceeds the first by at most `m`.

Project wording: "one basin passes in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to
≥1-of-{the other two}." (The case "99 of 100" is `m = 1`.) -/
theorem card_two_of_three_robust (S : Finset Seed) (a b c : Seed → Bool) (m : ℕ)
    (hm : #{s ∈ S | c s = false} ≤ m) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} ≤ #{s ∈ S | (a s || b s) = true} ∧
      #{s ∈ S | (a s || b s) = true} ≤ #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + m := by
  have h1 := card_one_of_two_eq_add S a b c
  have h2 : #{s ∈ S | c s = false ∧ a s ≠ b s} ≤ #{s ∈ S | c s = false} :=
    Finset.card_le_card (Finset.monotone_filter_right S fun _ _ h => h.1)
  omega

/-- The robustness bound as a single distance (in `ℤ`, so that the subtraction is exact). -/
theorem abs_card_sub_card_le (S : Finset Seed) (a b c : Seed → Bool) (m : ℕ)
    (hm : #{s ∈ S | c s = false} ≤ m) :
    |(#{s ∈ S | (a s || b s) = true} : ℤ) - (#{s ∈ S | 2 ≤ [a s, b s, c s].count true} : ℤ)|
      ≤ (m : ℤ) := by
  obtain ⟨h1, h2⟩ := card_two_of_three_robust S a b c m hm
  rw [abs_le]
  constructor <;> omega

/-- **T10 (robustness, stated with the pass count of the free leg).** If leg `c` passes on all
but at most `m` seeds of `S` (that is, `#S ≤ #{seeds on which c passes} + m`), the two counts
differ by at most `m`.

Project wording: "one basin passes in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to
≥1-of-{the other two}." -/
theorem card_two_of_three_robust_of_card_pass (S : Finset Seed) (a b c : Seed → Bool) (m : ℕ)
    (hpass : #S ≤ #{s ∈ S | c s = true} + m) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} ≤ #{s ∈ S | (a s || b s) = true} ∧
      #{s ∈ S | (a s || b s) = true} ≤ #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + m := by
  refine card_two_of_three_robust S a b c m ?_
  have h := Finset.card_filter_add_card_filter_not (s := S) (fun s => c s = true)
  have h' : {s ∈ S | ¬ c s = true} = {s ∈ S | c s = false} :=
    Finset.filter_congr fun s _ => by rw [Bool.not_eq_true]
  rw [h'] at h
  omega

/-- **T10 (robustness, in the project's numbers).** With 100 seeds of which leg `c` passes on
at least 99, the two counts differ by at most 1.

Project wording: "one basin passes in 99–100 of 100 seeds, a free vote, so ≥2-of-3 collapses to
≥1-of-{the other two}." -/
theorem card_two_of_three_robust_99_of_100 (S : Finset Seed) (a b c : Seed → Bool)
    (hS : #S = 100) (h99 : 99 ≤ #{s ∈ S | c s = true}) :
    #{s ∈ S | 2 ≤ [a s, b s, c s].count true} ≤ #{s ∈ S | (a s || b s) = true} ∧
      #{s ∈ S | (a s || b s) = true} ≤ #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + 1 :=
  card_two_of_three_robust_of_card_pass S a b c 1 (by omega)

/-- Non-vacuity at "99 of 100", with the bound attained: 100 seeds, `a` = "even",
`b` = "multiple of 3", `c` fails on seed 2 only (where `a` passes and `b` fails). Both
hypotheses are discharged, and the counts are 66 (2-of-3) and 67 (`a` or `b`). -/
example :
    (#{s ∈ Finset.range 100 |
          2 ≤ [decide (s % 2 = 0), decide (s % 3 = 0), decide (s ≠ 2)].count true}
        ≤ #{s ∈ Finset.range 100 | (decide (s % 2 = 0) || decide (s % 3 = 0)) = true} ∧
      #{s ∈ Finset.range 100 | (decide (s % 2 = 0) || decide (s % 3 = 0)) = true}
        ≤ #{s ∈ Finset.range 100 |
          2 ≤ [decide (s % 2 = 0), decide (s % 3 = 0), decide (s ≠ 2)].count true} + 1) ∧
      #{s ∈ Finset.range 100 |
          2 ≤ [decide (s % 2 = 0), decide (s % 3 = 0), decide (s ≠ 2)].count true} = 66 ∧
      #{s ∈ Finset.range 100 | (decide (s % 2 = 0) || decide (s % 3 = 0)) = true} = 67 :=
  ⟨card_two_of_three_robust_99_of_100 _ _ _ _ (by decide) (by decide), by decide, by decide⟩

/-- The bound `m` in `card_two_of_three_robust` cannot be improved: for every `m` there are
legs with `c` failing on exactly `m` seeds and a gap of exactly `m`. -/
theorem robust_bound_sharp (m : ℕ) :
    ∃ (S : Finset ℕ) (a b c : ℕ → Bool),
      #{s ∈ S | c s = false} = m ∧
        #{s ∈ S | (a s || b s) = true} = #{s ∈ S | 2 ≤ [a s, b s, c s].count true} + m :=
  ⟨Finset.range m, fun _ => true, fun _ => false, fun _ => false, by simp, by simp⟩

end Seeds

/-! ## Any number of legs -/

/-- **Generalisation of T10 (not part of the claim).** For any list of Boolean legs, a leg that
passes, wherever it sits, lowers the rule "at least `k + 1` of the legs pass" to "at least `k`
of the remaining legs pass". T10 is `l₁ = [a, b]`, `l₂ = []`, `k = 1`. -/
theorem succ_le_count_true_iff (l₁ l₂ : List Bool) (k : ℕ) :
    k + 1 ≤ (l₁ ++ true :: l₂).count true ↔ k ≤ (l₁ ++ l₂).count true := by
  simp only [List.count_append, List.count_cons_self]
  omega

/-- T10 recovered from the general statement. -/
example (a b : Bool) : 2 ≤ [a, b, true].count true ↔ 1 ≤ [a, b].count true :=
  succ_le_count_true_iff [a, b] [] 1

end EmuGates.Vote
