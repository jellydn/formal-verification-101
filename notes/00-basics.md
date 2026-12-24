# Basics: spec, model checking, theorem proving

> Formal verification proves that code matches a spec. It proves only what the spec says, so the spec is the most important part.

## Spec

A spec is a precise statement of what the code must do. It has three common parts:

- **Precondition:** what must be true before a call. Example: `capacity >= 1`.
- **Postcondition:** what must be true after a call. Example: `len() <= capacity`.
- **Invariant:** what must be true in every state. Example: `version === writes`.

A temporal property talks about many steps. Example: "the version never decreases" or "every request is eventually answered".

**Lesson:** write the spec from the intended behavior, not from the code. If you copy the code into the spec, the proof only shows that the code equals itself.

## Spectrum of checks

From cheap and weak to expensive and strong:

| Check | What it gives you | Example tool |
| --- | --- | --- |
| Types and lint | A class of errors cannot happen | TypeScript, Clippy, Biome |
| Example tests | The code is correct for the inputs you chose | Vitest, `cargo test` |
| Property tests | The code is correct for many random inputs; the tool shrinks a failure to a small input | proptest, fast-check |
| Exhaustive tests | For a small finite input, every case is tested. This is a full proof | a loop over all values |
| Mutation tests | Your tests fail when the code changes | Stryker, cargo-mutants |
| Model checking | Every reachable state of a small model is checked | TLA-ts, TLC |
| Bounded model checking | Every path up to a bound is checked in real code | Kani |
| Deductive proof of code | The code matches the spec for every input | Verus, Anneal, Pulse, LemmaScript |
| Deductive proof of a model | A model you wrote matches the spec for every input; it says nothing about other code | Lean (alone) |

## Model checking

A model checker explores every reachable state of a model and checks each invariant. When an invariant fails, it gives a **trace**: the exact steps that cause the failure.

- It is automatic. You write the model and the properties; the tool does the search.
- The state space must be finite and small. Use 2 workers, a few clock ticks, and small number ranges.
- It checks a **model**, not your code. The model must copy the real code faithfully.
- A pass can be **vacuous**: the checker never reached the interesting states. Add a probe invariant that must fail to prove that the checker reaches them.

See [TLA-ts](tla-ts.md) and the [example](https://github.com/jellydn/formal-verification-101/tree/main/examples/tla-ts).

## Theorem proving

A theorem prover checks a proof that the code matches the spec for **all** inputs, not only small ones.

- The proof is code too. You (or an agent) write it, and a small trusted kernel checks it.
- Some tools find most of the proof with an SMT solver such as Z3 (Verus, Pulse). Others need more manual steps (Lean, Anneal).
- A failed proof does not always mean a bug. It can mean that the proof is not finished, or that the spec is too strong.
- The tool does not search for bugs. A bug shows up as a proof that you cannot finish.

**A proof covers only the code that the tool reads.** The [Lean example] in this repo proves a rule written again in Lean. It does not prove the Rust code that the rule came from. To connect a proof to production code, you need a checked link: a tool that reads the real code (Verus, Anneal, LemmaScript), or a test that compares the model with the code on many inputs.

See [Lean](lean.md), [Verus](verus.md), [Anneal](anneal.md), and the [Lean example](https://github.com/jellydn/formal-verification-101/tree/main/examples/lean).

## Trust boundary

Every proof assumes something: the compiler is correct, a library function does what its contract says, the input is shorter than `i32::MAX`. Good tools list these assumptions. Read the list. A proof with a wrong assumption proves nothing about production.

## Rules I keep

1. Start with property tests. They found more real bugs per hour than any prover in my trials.
2. Use a model checker for concurrent, stateful logic: leases, locks, retries, queues.
3. Use a prover for small, critical, pure functions: money, limits, parsers, arithmetic.
4. Always prove that the check can fail: add a probe, or change the code on purpose and see the check fail.
5. Put the check in CI. A proof that does not run again on each change goes stale.
