# Lean 4

> Lean 4 is a programming language and a theorem prover: you write functions and theorems about them, and the kernel checks each proof.

- **Status:** tried (as the checker under Anneal and LemmaScript, and in the example here)
- **Version I used:** Lean 4.34.0 (LemmaScript), 4.37.1 (example)
- **Date:** 2026-12-24
- **Example in this repo:** [`examples/lean`](https://github.com/jellydn/formal-verification-101/tree/main/examples/lean)

## What it is

Lean is a functional language with dependent types. A theorem is a type, and a proof is a value of that type. Tactics such as `simp`, `split`, `omega`, and `decide` build most proofs. A small kernel checks the result, so you trust the kernel, not the tactics.

`elan` installs Lean versions (like `rustup`), and `lake` is the build tool (like `cargo`).

```sh
curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh
lake build        # fails if any proof is wrong
```

```lean
theorem locked_never_selected (g : Gates) (h : Nat) (l : Level) :
    isSelected true g h l = false := by
  simp [isSelected]
```

## How I tried it

- Under [Anneal](anneal.md): the spec and proof of a Rust selection rule were Lean files.
- Under [LemmaScript](lemmascript.md): Lean checked the translated TypeScript.
- In this repo: I wrote the same selection rule directly in Lean, with five theorems.

## Results

- In the example, five theorems prove with one or two tactic lines each. `lake build` takes about 2 seconds.
- When I removed `careful ||` from the Balanced case, `careful_le_balanced` failed with "unsolved goals". The spec catches the bug.
- Compare: the same rule needed 751 Lean lines under Anneal, because Anneal proves the compiled Rust (MIR), with overflow and every path. Proving a clean Lean model is cheap. Proving that real code matches it is the expensive part.

## What failed or was hard

- Lean was missing at first under LemmaScript. PDD Kit installs a pinned version.
- Tactic names and lemma names change between versions. Pin the version in `lean-toolchain`.

## Trade-offs

| Good | Bad |
| --- | --- |
| Very small trust base | Steep learning curve |
| Large math library (Mathlib) and community | Proofs about real programs need a bridge (Anneal, LemmaScript, Aeneas) |
| Good tactics make simple proofs short | Version changes can break proofs |

## When to use it

- Use it to state and prove a precise spec for a small, critical rule.
- Use it as the default when a project has no target language yet (PDD Kit does this).
- Do not use it alone for production code in another language; use a bridge tool and test the link.

## Alternatives

- Coq/Rocq, Isabelle, Agda: other proof assistants.
- Dafny, F\*: languages with built-in SMT-based verification, more automatic.

## Links

- https://lean-lang.org
- https://github.com/leanprover/lean4
- Theorem Proving in Lean 4: https://lean-lang.org/theorem_proving_in_lean4/
