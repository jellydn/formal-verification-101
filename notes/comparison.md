# Comparison

> Start with property tests. Use a model checker for concurrent state and a prover for small critical functions.

The ratings come from my own trials, not from benchmarks. "Bugs found" counts real bugs in shipped code.

| Tool | Kind | Language | Learning curve | Automation | Checks real code? | Setup in my trials | Bugs found | Best fit |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| [proptest](proptest.md) | property tests | Rust | Low | High | Yes | Minutes | 3 | Parsers, decision logic |
| [TLA-ts](tla-ts.md) | model checking | TypeScript model | Medium | High | No, a model | Minutes | 3 | Leases, locks, retries, queues |
| [Kani](kani.md) | bounded model checking | Rust | Medium | High | Yes | 15 min, never finished a run | 0 | Small crates, `unsafe`, panics |
| [Verus](verus.md) | deductive proof (SMT) | Rust | High | Medium | Yes, in place | Hours (with PDD Kit) | 3 | Pure Rust logic with clear rules |
| [Anneal](anneal.md) | deductive proof (Lean) | Rust | Very high | Low | A scalar copy | About 2.5 hours | 0 | Small arithmetic or `unsafe` functions |
| [LemmaScript](lemmascript.md) | deductive proof (Lean) | TypeScript subset | High | Medium | Yes, after reshaping | Under an hour | 2 (from spec work) | Small pure TS functions |
| [Pulse / palcs](pulse.md) | deductive proof (F\*) | C# subset | High | Medium | A small core | About 6 min install | 0 | Integer money rules |
| [Lean 4](lean.md) | proof assistant | Lean | High | Low to medium | No, a model | Minutes | 0 | Precise specs of small rules |
| [PDD Kit](pdd-kit.md) | agent workflow | all of the above | Medium | High (agents) | Depends on backend | Hours | 5 | Agent-written proofs with review |

## Cost per result

| Trial | Time | Result |
| --- | --- | --- |
| proptest on a log analyzer | about 1¾ h | 3 bugs fixed |
| TLA-ts on an orchestrator | one session | 3 bugs fixed, 1 design decision |
| Kani on a log analyzer | about 30 min | nothing (build too slow) |
| Anneal on a selection rule | about 2.5 h | 4 claims proved, no bug, 751 Lean lines for 21 Rust lines |
| Verus + PDD Kit on a log analyzer | about 2 days, mostly agent time | 6 functions proved, CI gate, 3 new issues |

## What I learned

- Most bugs came from **writing the spec**, not from the proof. Stating the rule exactly makes gaps visible.
- **Check-then-act** that is not atomic caused every concurrency bug I found.
- **Character boundaries** caused every parser panic I found.
- A small finite input does not need a prover. Test every case.
- Always show that the check can fail: a probe, a mutation, or a `bug` feature.
