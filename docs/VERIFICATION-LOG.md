# VERIFICATION-LOG — append-only

Honest record of every verification event for LargeSieveLib. **Submitted ≠
validated**: a cloud submission is evidence of nothing until its result is
recorded here. Append entries; never rewrite history.

---

## 2026-08-18T21:05Z — Aristotle cloud statement-contract check SUBMITTED (not yet validated)

- **Project:** `74c96dda-6bde-4d27-b85a-1c87c786d95b` (name shown in
  `aristotle list`: `lsl-statement-check`)
- **Task:** `c0f68f99-f696-4a56-a9c5-c1534f2e0d7e`
- **Account:** admin key (`ARISTOTLE_API_KEY`), aristotlelib 2.1.0 pinned CLI
- **Mode:** `aristotle submit --project-dir <minimal Statement package>` —
  VALIDATION-ONLY prompt ("elaborate Statement/Defs.lean +
  Statement/LargeSieve.lean against Mathlib; the 2 `sorry`s are intentional;
  do NOT prove anything; report elaboration failures + minimal
  statement-preserving repairs").
- **Payload:** minimal trusted-statement package only — `lean-toolchain`
  (v4.32.0), statement-only `lakefile.toml`, `Statement.lean`,
  `Statement/Defs.lean`, `Statement/LargeSieve.lean` — as amended by the
  2026-08-18 pre-publication static review (doc-comment/`open … in` ordering
  fix included). The solution library was intentionally NOT submitted (no
  solver budget on proof attempts).
- **CLI warnings at submit time (recorded verbatim in substance):**
  1. toolchain mismatch — project pins `leanprover/lean4:v4.32.0`, Aristotle
     states it works best with `v4.28.0`;
  2. no `.lake` folder in payload (no local Mathlib build was possible on the
     authoring machine — disk constraint; cloud-side elaboration is the point
     of this submission).
- **Status at log time:** RUNNING (~1%). The solver-watch conveyor
  (`brockian-mathematics/aristotle/solver_watch.py`) polls `aristotle list`
  and will surface completion.
- **What this does and does not establish:** if the task completes reporting
  clean elaboration, that validates ONLY that the v0.2 statement surface
  typechecks against Mathlib — it proves no theorem, and does not by itself
  turn any status.json node green (green additionally requires Comparator,
  independent verification, and human review). Until the result is appended
  here, the statements remain **elaboration-unchecked**.
- **Known statement-surface risks flagged for the cloud check** (from the
  2026-08-18 static review; unresolvable locally without Mathlib):
  - `Finset.univ.filter (fun χ : DirichletCharacter ℂ q => χ.IsPrimitive)`
    in `multiplicative_large_sieve` requires a `Fintype
    (DirichletCharacter ℂ q)` instance for a *bound* `q : ℕ` with no
    `[NeZero q]` in scope (q ≥ 1 only via the `Finset.Icc 1 Q` membership,
    invisible to instance resolution). This may fail to elaborate.
  - `ZMod.stdAddChar` usage in the (unsubmitted) solution library's
    Character track — name/signature to be re-verified when that library is
    first elaborated.

## 2026-08-18T21:05Z — Pre-publication deep static review (local, no Mathlib build)

Full-repo static review against docs/AUDIT-2026-08-18.md. Results:

**Pass (verified as-is):**
- Balanced delimiters `() [] {} ⟨⟩ ⦃⦄` in all 10 `.lean` files; no non-ASCII
  identifiers; no invisible/confusable code-point surprises.
- Import graph is a DAG matching docs/DEPENDENCY-GRAPH.md; `Statement` lib
  imports only Mathlib + `Statement.Defs`; solution lib never imports
  `Statement.LargeSieve` (Comparator split intact); shared `Statement.Defs`
  is the only cross-boundary import (by design).
- `sorry` split exact: 2 statement-contract + 18 library (7 Analytic,
  5 Farey, 4 Character, 1 Additive, 1 Multiplicative) — matches
  formalization.yaml and the CI-enforced 2+18 gate.
- No `native_decide`, no `axiom` declarations, no `admit`/`unsafe
  def`/`implemented_by`/`extern` anywhere.
- Audit fixes all genuinely present: integer centre exact text
  (`def centre (M N : ℕ) : ℝ := ((M + (N + 1) / 2 : ℕ) : ℝ)`); `2πN`
  headline in BOTH additive and multiplicative statements (both
  environments); Farey wraparound both-numerators-≥1 language (false
  equality removed); the three Blocker-D nodes present in Farey.lean AND
  status.json AND DEPENDENCY-GRAPH.md.
- comparator.json parses; exactly the 5 audit-schema keys
  (`challenge_module`, `solution_module`, `theorem_names`,
  `permitted_axioms`, `enable_nanoda`).
- lakefile.toml + lean-toolchain consistent (both v4.32.0).
- `gen_status.py` runs clean; status.json states are red/mathlib ONLY (no
  green/amber emitted; generator policy note intact).
- ci.yml valid YAML; placeholder gate expects exactly 2+18.
- LICENSE is the full 11,358-byte Apache-2.0 text.
- README carries the audit's positioning blockquote verbatim.
- Secrets scan: clean (no keys, tokens, JWTs, private keys).

**Defects found and FIXED (this commit):**
1. **Doc-comment before `open scoped Classical in` is a Lean 4.32.0 parse
   error** (verified against the local 4.32.0 toolchain binary on a stub —
   `unexpected token 'open'`). Three declarations had the fatal ordering:
   `Statement/LargeSieve.lean` (multiplicative), `LargeSieveLib/Character.lean`
   (`primitiveCharSum_le`), `LargeSieveLib/Multiplicative.lean`. Reordered to
   the Mathlib-conventional `open … in` **before** the docstring.
2. **lakefile globs excluded the root modules** (`Statement.+` /
   `LargeSieveLib.+` build submodules only), so `import LargeSieveLib` in
   `scripts/print_axioms.lean` would fail after `lake build`. Globs now
   include the roots.
3. **status.json headline-theorem key collision**: challenge and solution
   declare the same fully-qualified names, so `gen_status.py` silently
   clobbered the 2 statement-contract records (18 recorded, not 20). Keys
   now disambiguated (`… [statement-contract]` / `… [library]`); status.json
   regenerated — 22 declaration records (20 red + 2 mathlib), counts
   unchanged (2 + 18).
4. **CI axiom-audit step was a no-op** (`! grep … || true` can never fail
   while claiming to be a gate). Replaced with a real parser of
   `#print axioms` output gating on any axiom outside
   {propext, Quot.sound, Classical.choice, sorryAx}.

## 2026-08-18 — Aristotle cloud elaboration: PASS
Project 74c96dda / task c0f68f99 (COMPLETE). Verdict: PASS — every definition
and both headline theorem statements elaborate against Mathlib; `lake build
Statement` succeeded (8,029 jobs); only diagnostics are the two intended
contract placeholders. Flagged risks resolved by direct check: DirichletCharacter
fintype instance is total (no NeZero needed); Classical scoping on the
primitivity filter confirmed load-bearing; integer centre confirmed
(centre 3 4 = 5). One build-config blocker (toolchain/Mathlib skew) repaired by
Aristotle: validated pin adopted = leanprover/lean4:v4.28.0 + mathlib v4.28.0.
Full report: docs/VALIDATION-2026-08-18.md. Publication gate: CLEARED.
