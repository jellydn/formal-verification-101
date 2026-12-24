# 2026-12-10: Quality gates and the Anneal trial

## What I did

- Read a post that argues for deterministic checks (types, lint, architecture checks, property and mutation tests, formal methods) instead of more written rules for agents.
- Applied it to my AI tools repo: fixed a typecheck that passed without checking anything, removed two formatters that fought each other, turned shell rules into a convention-check script, and made one `check` command (14 s instead of about 43 s).
- The convention check found a real bug: a `--dry-run` deleted installed files because one `rm -rf` was not wrapped.
- Tried [Anneal](../notes/anneal.md) on a Rust selection rule. About 2 hours went to toolchain setup (x86_64-only prebuilt, macOS refused, Rosetta refused). A native arm64 Linux VM worked. All 4 claims proved; no bug.

## What I learned

- A check that cannot fail is worse than no check. Make it fail on purpose once.
- Formal proof is expensive: 751 Lean lines for 21 Rust lines.
- For a small finite input, an exhaustive test is already a full proof.
