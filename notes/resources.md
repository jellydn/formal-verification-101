# Resources

Talks, posts, and tools I used or plan to use.

New here? Start with the [Top 10](top-10.md). It puts the best articles and videos in a learning order.

## Talks

- **"All Code Is Slop (Except Mine)", Lauren Tan:** https://www.youtube.com/watch?v=O_zcc6Xl12g. How a team used architecture checks, lint, runtime checks, and formal verification with TLA+ and Lean to ship many agent PRs. The formal verification part starts at 10:50.
- **Matt Palmer with Lauren Tan:** https://www.youtube.com/watch?v=7_kbBlaCQ9k. Software factories, the "trust pyramid", and feedback loops.
- **"Trust coding agents with formal verification" (Warp webinar):** https://www.warp.dev/events/trust-coding-agents-with-formal-verification. Static checks, property tests, TLA+ models, verification loops.

## Idea behind this repo

Make wrong output hard to produce with checks that run on each change, instead of more written rules for agents. Use rules only for work that needs judgment.

## Tools not tried yet

- **Bombadil:** https://github.com/antithesishq/bombadil. Property-based testing for web and terminal UIs. It explores the UI and checks properties.
- **Stryker / cargo-mutants:** mutation testing. Run them nightly, not on each PR.
- **Apalache:** a symbolic model checker for TLA+.
- **Dafny:** a language with built-in verification that compiles to C#, Java, Go, and more.

## Docs

- TLA-ts: https://tla-ts.com/llms.txt
- Lean: https://lean-lang.org/theorem_proving_in_lean4/
- Verus guide: https://verus-lang.github.io/verus/guide/
- Kani: https://model-checking.github.io/kani/
- PDD Kit: https://github.com/githubnext/pdd-kit
- Anneal: https://github.com/google/anneal
