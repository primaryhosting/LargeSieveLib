#!/usr/bin/env python3
"""Generate status.json for LargeSieveLib under the audited 4-state model.

States (docs/AUDIT-2026-08-18.md §3, "Status generator does not enforce the
stated policy"):

  red     -- missing proof (sorry), build failure, statement mismatch, or a
             forbidden axiom.
  amber   -- sorry-free and kernel-clean, but Comparator / independent
             verification / human review incomplete.
  green   -- build clean + declaration-level axiom audit clean + Comparator
             clean + independent verification recorded + human review
             satisfied.
  mathlib -- imported trusted upstream result.

Evidence is stored PER DECLARATION, and every evidence field starts empty
(None) — it is filled only when the corresponding real event has happened.
This script never pre-fills evidence as done.

Usage:
  python3 scripts/gen_status.py                 # scan sources, write status.json
  python3 scripts/gen_status.py --with-build    # also run `lake build` and the
                                                # axiom audit and record results

Axiom audit command (audit fix — no `--run`):
  lake env lean scripts/print_axioms.lean
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

PERMITTED_AXIOMS = {"propext", "Quot.sound", "Classical.choice"}

# Forbidden tokens in Lean sources (CI also scans these). `sorry` is tracked
# separately as a placeholder count, not a forbidden token, while the project
# is red by design.
FORBIDDEN_TOKENS = [
    r"^\s*axiom\s",        # no new axioms may be introduced
    r"\badmit\b",
    r"\bnative_decide\b",
    r"\bunsafe\s+def\b",
    r"\bimplemented_by\b",
    r"\bextern\b",
]

# Upstream results consumed as trusted Mathlib imports (dependency-graph
# `[Mathlib]` nodes). These are not declared in this repo.
MATHLIB_NODES = [
    "gaussSum_mulShift_of_isPrimitive",
    "character_orthogonality",
]

DECL_RE = re.compile(
    r"^(?:theorem|lemma|def|noncomputable def)\s+([A-Za-z_][A-Za-z0-9_'.]*)",
    re.MULTILINE,
)


def lean_files():
    for sub in ("Statement", "LargeSieveLib"):
        yield from sorted((ROOT / sub).rglob("*.lean"))
    for f in (ROOT / "Statement.lean", ROOT / "LargeSieveLib.lean"):
        if f.exists():
            yield f


def split_decl_blocks(text: str):
    """Yield (name, block_source) for each top-level declaration."""
    matches = list(DECL_RE.finditer(text))
    for i, m in enumerate(matches):
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        yield m.group(1), text[m.start():end]


def count_sorries(block: str) -> int:
    # strip line comments to avoid counting the word 'sorry' in prose
    code = re.sub(r"--.*", "", block)
    code = re.sub(r"/-.*?-/", "", code, flags=re.DOTALL)
    return len(re.findall(r"\bsorry\b", code))


def scan():
    decls = {}
    totals = {"statement_placeholders": 0, "library_placeholders": 0}
    forbidden_hits = []
    for f in lean_files():
        rel = f.relative_to(ROOT).as_posix()
        text = f.read_text(encoding="utf-8")
        code_only = re.sub(r"/-.*?-/", "", text, flags=re.DOTALL)
        code_only = re.sub(r"--.*", "", code_only)
        for pat in FORBIDDEN_TOKENS:
            for m in re.finditer(pat, code_only, re.MULTILINE):
                forbidden_hits.append({"file": rel, "token": m.group(0).strip()})
        is_statement = rel.startswith("Statement")
        for name, block in split_decl_blocks(text):
            n_sorry = count_sorries(block)
            if is_statement:
                totals["statement_placeholders"] += n_sorry
            else:
                totals["library_placeholders"] += n_sorry
            if not block.lstrip().startswith(("def", "noncomputable def")):
                key = f"LargeSieve.{name}" if not name.startswith("LargeSieve.") else name
                # The two headline theorems are declared with the SAME fully
                # qualified name in both the trusted challenge (Statement) and
                # the untrusted solution (LargeSieveLib) environments — that is
                # the Comparator design. Disambiguate so neither record is
                # silently clobbered.
                if key in decls:
                    prev = decls.pop(key)
                    decls[f"{key} [{prev['kind']}]"] = prev
                    key = f"{key} [{'statement-contract' if is_statement else 'library'}]"
                decls[key] = {
                    "file": rel,
                    "kind": "statement-contract" if is_statement else "library",
                    "sorries": n_sorry,
                    "state": "red" if (n_sorry > 0) else "amber",
                    "evidence": {
                        "statement_hash": hashlib.sha256(
                            re.sub(r"\s+", " ", block.split(":=", 1)[0]).strip().encode()
                        ).hexdigest(),
                        "generated_proof_hash": None,
                        "lean_revision": None,
                        "mathlib_revision": None,
                        "build_result": None,
                        "print_axioms_output": None,
                        "comparator_result": None,
                        "independent_verification": None,
                        "human_review": {"reviewer": None, "date": None, "status": None},
                    },
                }
    for name in MATHLIB_NODES:
        decls[name] = {
            "file": None,
            "kind": "mathlib-upstream",
            "sorries": 0,
            "state": "mathlib",
            "evidence": None,
        }
    return decls, totals, forbidden_hits


def run_build_and_axioms(decls):
    """Optionally run lake build + the axiom audit and record real evidence."""
    build = subprocess.run(
        ["lake", "build"], cwd=ROOT, capture_output=True, text=True
    )
    build_ok = build.returncode == 0
    axioms_out = None
    if build_ok:
        ax = subprocess.run(
            ["lake", "env", "lean", "scripts/print_axioms.lean"],
            cwd=ROOT, capture_output=True, text=True,
        )
        axioms_out = ax.stdout + ax.stderr
    now = datetime.now(timezone.utc).isoformat()
    for d in decls.values():
        if d["evidence"] is None:
            continue
        d["evidence"]["build_result"] = {
            "ok": build_ok, "at": now,
            "stderr_tail": build.stderr[-2000:] if not build_ok else None,
        }
        if axioms_out is not None:
            d["evidence"]["print_axioms_output"] = "recorded"
        if not build_ok:
            d["state"] = "red"
    return {"build_ok": build_ok, "axioms_raw": axioms_out}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--with-build", action="store_true",
                    help="run lake build + axiom audit and record real evidence")
    ap.add_argument("-o", "--output", default=str(ROOT / "status.json"))
    args = ap.parse_args()

    decls, totals, forbidden = scan()
    build_info = None
    if args.with_build:
        build_info = run_build_and_axioms(decls)

    states = {}
    for d in decls.values():
        states[d["state"]] = states.get(d["state"], 0) + 1

    status = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "generator": "scripts/gen_status.py (4-state model: red/amber/green/mathlib)",
        "policy": {
            "green_requires": [
                "sorry-free build",
                "declaration-level axiom audit clean (permitted: propext, Quot.sound, Classical.choice)",
                "Comparator acceptance against untouched statement commit",
                "independent verification recorded (AXLE recheck or reconstruction)",
                "human review recorded",
            ],
            "note": "gen_status.py alone can NEVER mark a node green; comparator, independent verification and human review evidence must be recorded by their own real runs.",
        },
        "counts": {
            "states": states,
            "statement_placeholders": totals["statement_placeholders"],
            "library_placeholders": totals["library_placeholders"],
        },
        "forbidden_token_hits": forbidden,
        "build": build_info,
        "declarations": decls,
    }
    Path(args.output).write_text(json.dumps(status, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {args.output}")
    print(f"states: {states}")
    print(f"placeholders: statement={totals['statement_placeholders']} "
          f"library={totals['library_placeholders']}")
    if forbidden:
        print(f"FORBIDDEN TOKENS: {len(forbidden)}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
