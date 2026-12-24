# PDD Kit

> PDD Kit gives a coding agent skills to plan a spec, prove code against it, attack the proof, and add the proof check to CI.

- **Status:** tried
- **Version I used:** 0.0.17
- **Date:** 2026-12-22
- **Example in this repo:** none (it is a workflow, not a library)

## What it is

PDD Kit (proof-driven development) is a research prototype from GitHub Next and Microsoft Research. It chooses a backend for each language:

| Language | Backend |
| --- | --- |
| Lean, or no target yet | [Lean](lean.md) through Lake |
| Rust | [Verus](verus.md) |
| TypeScript | [LemmaScript](lemmascript.md) |
| C, C# | [Pulse](pulse.md) |
| Protocols, state machines | a TLA+ model (does not prove the code) |

Units that no backend accepts stay **trusted boundaries**, checked by tests. Each unit gets a label: Proven, Tested, Trusted, or Not applicable.

```sh
curl -fsSL https://raw.githubusercontent.com/githubnext/pdd-kit/main/scripts/install.sh | bash -s -- --agents amp
pdd-kit --version          # needs Node.js 24.20 or later
pdd-kit tool plan check
pdd-kit tool verus trust   # trust gate
pdd-kit tool verus mutate  # spec mutation
```

## How I tried it

1. "Verify `<module>`, plan only." The `pdd-plan` skill writes a plan and research notes. Two reviewers check the spec.
2. When the plan says `Status: ready to prove`: "Prove the plan." The `pdd-prove` skill proves the code, and two adversary agents try to break it.
3. Add the proof check to CI.

I ran it on a Rust log analyzer (proved and in CI), a Rust disk-cleanup app (draft), a TypeScript shop (draft), and a C# feasibility check.

## Results

- The Rust project went from nothing to six proved functions and a green CI proof job.
- Spec work and adversaries found five new bugs across two projects.
- The trust gate refuses `assume`/`admit` and forces a `// TRUSTED:` comment on each assumption. That makes the trust boundary easy to review.

## What failed or was hard

- Skills load only in agent sessions that start after the install.
- It wants two reviewers from model families other than the author's. With one model family, plans could not leave draft.
- "Plan only" means docs only, so the spec cannot be checked until you allow contracts in source.
- `plan check` needs commit permalinks, so commit the plan first.
- Its pre-check refused files that the real verifier accepted (a parse bug).
- `verus mutate` mutates whole files, so test code changes count too, and the score looked bad (36%) while all mutants in verified code were caught.
- The trust gate failed with mise `cargo`/`rustc` shims first on `PATH`.
- Spec mutation runs used about 12 GB of disk.
- Review rounds must be recorded when they happen; it refused to record round 3 later.

## Trade-offs

| Good | Bad |
| --- | --- |
| One workflow for four languages | Research prototype; many rough edges |
| Independent reviewers and adversaries test the spec | More agent threads and more cost |
| Labels and trust gate make the result honest | Tool bugs can block a run that the verifier accepts |
| Puts proofs in CI | Long setup per language |

## When to use it

- Use it when an agent will write the proofs and you want the spec reviewed and attacked.
- Use it on pure logic with clear rules: money, parsers, state machines.
- Do not use it for UI, glue code, or LLM calls. Not supported: Swift, Python, Dart, Lua.

## Alternatives

- Use the backend tool directly (Verus, Lean) with your own review process.
- Property tests first; they are cheaper and find many of the same bugs.

## Links

- https://github.com/githubnext/pdd-kit
- Backends: https://github.com/githubnext/pdd-kit/blob/main/packages/core/docs/proof-backends.md
