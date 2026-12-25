# Top 10: start here

> New to formal verification? Read and watch these 10 resources in this order. Together they take about 5 hours.

The table gives the type, length, and level of each item. The list is a learning path. Items 1 to 2 explain the idea. Items 3 to 4 show the tools find real bugs. Items 5 to 10 show you how to use them on your own code. All 10 are free. I checked each link on 2026-12-24.

Short on time? Read [Formal verification in 5 minutes](101.md) first.

| # | Resource | Type | Length | Level |
| --- | --- | --- | --- | --- |
| 1 | [Why Don't People Use Formal Methods?](https://www.hillelwayne.com/post/why-dont-people-use-formal-methods/) | article | 30 min | beginner |
| 2 | [Systems Correctness Practices at Amazon Web Services](https://cacm.acm.org/practice/systems-correctness-practices-at-amazon-web-services/) | article | 15 min | beginner |
| 3 | [Tackling Concurrency Bugs with TLA+](https://www.youtube.com/watch?v=_9B__0S21y8) | video | 30 min | beginner |
| 4 | [Your Code Has Bugs. Lean4 Has Proofs](https://www.youtube.com/watch?v=lRa9sPaMyy4) | video | 10 min | beginner |
| 5 | [Learn TLA+: Conceptual Overview](https://learntla.com/intro/conceptual-overview.html) | article | 15 min | beginner |
| 6 | [What is Property-Based Testing?](https://fast-check.dev/docs/introduction/what-is-property-based-testing/) | article | 5 min | beginner |
| 7 | [How to Specify It!](https://www.youtube.com/watch?v=zvRAyq5wj38) | video | 44 min | intermediate |
| 8 | [Getting Started with Dafny: A Guide](https://dafny.org/latest/OnlineTutorial/guide) | article (hands-on) | 2 h | intermediate |
| 9 | [Formalizing a proof in Lean using Claude Code](https://www.youtube.com/watch?v=JHEO7cplfk8) | video | 26 min | intermediate |
| 10 | [Prediction: AI will make formal verification go mainstream](https://martin.kleppmann.com/2025/12/08/ai-formal-verification.html) | article | 10 min | beginner |

## 1. Get the idea

**1. [Why Don't People Use Formal Methods?](https://www.hillelwayne.com/post/why-dont-people-use-formal-methods/)**, Hillel Wayne (2019)

Read this first. It gives you the words you need: specification, verification, code versus design. It also tells you honestly why proofs of code are hard and why checks of designs are easier.

**2. [Systems Correctness Practices at Amazon Web Services](https://cacm.acm.org/practice/systems-correctness-practices-at-amazon-web-services/)**, Marc Brooker and Ankush Desai (2025)

This shows the full range of checks at one large company: TLA+ and P models, property tests, fuzzing, and proofs in Dafny, Kani, and Lean. Use it to see which check fits which problem.

## 2. See it work

**3. [Tackling Concurrency Bugs with TLA+](https://www.youtube.com/watch?v=_9B__0S21y8)**, Hillel Wayne, Strange Loop (2017)

A model checker finds race conditions in a real system, live. Watch it before the [TLA-ts note](tla-ts.md); it is the same idea in TLA+.

**4. [Your Code Has Bugs. Lean4 Has Proofs](https://www.youtube.com/watch?v=lRa9sPaMyy4)**, Varun Pant, AWS, AI Engineer World's Fair (2026)

A short tour of Lean, Verus, and AI that writes the proof. The main lesson: people own the spec, and tools own the code and the proof.

## 3. Apply it to your code

**5. [Learn TLA+: Conceptual Overview](https://learntla.com/intro/conceptual-overview.html)**, Hillel Wayne

A bank transfer with a check-then-act race, modeled and checked step by step. Compare it with the [lost-update example](https://github.com/jellydn/formal-verification-101/tree/main/examples/tla-ts) in this repo.

**6. [What is Property-Based Testing?](https://fast-check.dev/docs/introduction/what-is-property-based-testing/)**, fast-check docs

The three parts of a property test: random inputs, many runs, and shrinking. This is the cheapest check to add to a project today. See the [proptest note](proptest.md) for the Rust version.

**7. [How to Specify It!](https://www.youtube.com/watch?v=zvRAyq5wj38)**, John Hughes, Code Mesh LDN (2019)

The co-author of QuickCheck shows five ways to find good properties, and which ones find the most bugs. Watch it when you do not know what to test.

**8. [Getting Started with Dafny: A Guide](https://dafny.org/latest/OnlineTutorial/guide)**, Dafny docs

Write `requires`, `ensures`, and loop invariants, and see the verifier accept or refuse your code. Verus uses the same ideas for Rust; see the [Verus note](verus.md).

**9. [Formalizing a proof in Lean using Claude Code](https://www.youtube.com/watch?v=JHEO7cplfk8)**, Terence Tao (2026)

A coding agent writes most of a Lean proof while a person stays in control. It shows what AI plus proofs looks like in practice, including where the person must step in.

**10. [Prediction: AI will make formal verification go mainstream](https://martin.kleppmann.com/2025/12/08/ai-formal-verification.html)**, Martin Kleppmann (2025)

Why proofs get cheaper when AI writes them, and why AI code needs them. Read it last, then pick one critical function in your project and write its spec.

## Next steps

1. Read the [basics note](00-basics.md) and the [comparison table](comparison.md).
2. Pick a tool for your language in [Top 10 tools by language](top-10-tools.md).
3. Run the [examples](https://github.com/jellydn/formal-verification-101/tree/main/examples) in this repo.
4. For more talks and tools, see [Resources](resources.md).
