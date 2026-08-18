/-
Copyright 2026 The LargeSieveLib contributors.
Released under Apache 2.0 license as described in the file LICENSE.

LargeSieveLib/Farey.lean — Farey-spacing track. All proofs open (`sorry` = red).

AUDIT BLOCKER-C NOTE (spec correction, do not regress): earlier blueprint text
claimed the FALSE equality ‖a/q − a′/q′‖ = |aq′ − a′q|/(qq′). Distance mod 1 is
  min( |aq′−a′q|/(qq′), 1 − |aq′−a′q|/(qq′) ),
so the equality fails in the wraparound case. The valid argument, and the one
any prover should follow here: for distinct reduced fractions both relevant
numerators are positive integers,
  |aq′ − a′q| ≥ 1   and   qq′ − |aq′ − a′q| ≥ 1,
hence both the direct and the wraparound distance are ≥ 1/(qq′) ≥ 1/Q².
No step may assert the displayed equality.

AUDIT BLOCKER-D NOTE: `reducedFraction_injective`,
`farey_denominator_sets_pairwiseDisjoint` and
`sum_reducedFractions_eq_sum_fareySet` are the explicit bookkeeping nodes the
original package treated as free; formal double-sum ↔ deduplicated-Finset
transport needs them.
-/
import Statement.Defs

open scoped BigOperators

namespace LargeSieve

/-- Farey spacing lower bound: distinct reduced fractions with denominators
`≤ Q` are at distance `≥ 1/Q²` modulo 1. Proof route per audit Blocker C:
both numerators `|aq′−a′q|` and `qq′−|aq′−a′q|` are `≥ 1`, so BOTH the direct
and wraparound distances are `≥ 1/(qq′) ≥ 1/Q²`. -/
theorem distZ_fraction_lower_bound
    (a q a' q' Q : ℕ) (hq : 1 ≤ q) (hq' : 1 ≤ q') (hqQ : q ≤ Q) (hq'Q : q' ≤ Q)
    (ha : a < q) (ha' : a' < q')
    (hco : Nat.Coprime a q) (hco' : Nat.Coprime a' q')
    (hne : (a : ℝ) / q ≠ (a' : ℝ) / q') :
    1 / (Q : ℝ) ^ 2 ≤ distZ ((a : ℝ) / q - (a' : ℝ) / q') := by
  sorry

/-- Reduced fractions in canonical ranges are unique (audit Blocker D):
`a/q = a′/q′` with `0 ≤ a < q`, `0 ≤ a′ < q′`, both reduced, forces
`a = a′ ∧ q = q′`. -/
theorem reducedFraction_injective
    (a q a' q' : ℕ) (hq : 1 ≤ q) (hq' : 1 ≤ q')
    (ha : a < q) (ha' : a' < q')
    (hco : Nat.Coprime a q) (hco' : Nat.Coprime a' q')
    (heq : (a : ℝ) / q = (a' : ℝ) / q') :
    a = a' ∧ q = q' := by
  sorry

/-- The per-denominator reduced-fraction images are pairwise disjoint as
subsets of ℝ (audit Blocker D bookkeeping node). -/
theorem farey_denominator_sets_pairwiseDisjoint (Q : ℕ) :
    Set.PairwiseDisjoint (Finset.Icc 1 Q : Finset ℕ) (fun q =>
      (((Finset.range q).filter fun a => Nat.Coprime a q).image
        fun a => (a : ℝ) / q : Finset ℝ)) := by
  sorry

/-- Transport between the double sum over denominators/reduced numerators and
the sum over the deduplicated Farey `Finset` (audit Blocker D). -/
theorem sum_reducedFractions_eq_sum_fareySet (Q : ℕ) (F : ℝ → ℝ) :
    ∑ q ∈ Finset.Icc 1 Q,
      ∑ a ∈ (Finset.range q).filter (fun a => Nat.Coprime a q),
        F ((a : ℝ) / q)
      = ∑ x ∈ fareySet Q, F x := by
  sorry

/-- The Farey set is `1/Q²`-spaced modulo 1. -/
theorem fareySet_isSpaced (Q : ℕ) (hQ : 1 ≤ Q) :
    IsSpaced (fareySet Q) (1 / (Q : ℝ) ^ 2) := by
  sorry

end LargeSieve
