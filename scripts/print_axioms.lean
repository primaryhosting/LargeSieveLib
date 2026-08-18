/-
Declaration-level axiom audit.

Invoke as:   lake env lean scripts/print_axioms.lean
(NOT `lake env lean --run ...` — this file contains `#print axioms` commands,
not a `main`; the audit flagged the `--run` invocation as wrong.)

While declarations are still `sorry`d, `#print axioms` will report
`sorryAx`; the audit gate treats any axiom outside
{propext, Quot.sound, Classical.choice} as red.
-/
import LargeSieveLib

#print axioms LargeSieve.expSumC_periodic
#print axioms LargeSieve.norm_expSumC
#print axioms LargeSieve.hasDerivAt_expSumC
#print axioms LargeSieve.parseval_expSum
#print axioms LargeSieve.deriv_expSumC_sq_integral_le
#print axioms LargeSieve.sobolev_pointwise
#print axioms LargeSieve.gallagher_sum
#print axioms LargeSieve.distZ_fraction_lower_bound
#print axioms LargeSieve.reducedFraction_injective
#print axioms LargeSieve.farey_denominator_sets_pairwiseDisjoint
#print axioms LargeSieve.sum_reducedFractions_eq_sum_fareySet
#print axioms LargeSieve.fareySet_isSpaced
#print axioms LargeSieve.primitive_character_support_on_units
#print axioms LargeSieve.norm_gaussSum_sq_of_isPrimitive
#print axioms LargeSieve.charSum_eq_gaussSum_inv_mul_expSum
#print axioms LargeSieve.primitiveCharSum_le
#print axioms LargeSieve.additive_large_sieve
#print axioms LargeSieve.multiplicative_large_sieve
