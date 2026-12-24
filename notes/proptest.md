# proptest

> proptest runs a Rust property on many random inputs and shrinks a failure to a small input.

- **Status:** tried
- **Version I used:** `proptest` 1.x
- **Date:** 2026-12-11
- **Example in this repo:** [`examples/proptest`](https://github.com/jellydn/formal-verification-101/tree/main/examples/proptest)

## What it is

proptest is a property-based testing library for Rust, like QuickCheck or Hypothesis. You write a rule that must be true for all inputs, and a strategy that makes inputs. When a case fails, proptest shrinks it to a minimal input and saves the seed in a `*.proptest-regressions` file. Commit that file so the failure runs again.

```sh
cargo add --dev proptest@1
cargo test
```

```rust
proptest! {
    #[test]
    fn short_label_is_a_short_prefix(text in "\\PC{0,40}") {
        let label = short_label(&text);
        prop_assert!(text.starts_with(label));
        prop_assert!(label.len() <= 20);
    }
}
```

## How I tried it

I wanted to know which check gives the most value per hour on a Rust log analyzer ([logpilot](https://github.com/jellydn/logpilot)). I compared Anneal, Kani, proptest, cargo-fuzz, and snapshot tests, and I tried the cheapest one first.

Properties:

- The JSON, logfmt, and regex parsers never panic on random lines.
- An incident needs a recurring pattern or a first Error/Fatal line, and each pattern maps to one incident.
- A line with no level never sets an incident to `Unknown`.
- All 49 pairs (7×7) of `Severity::escalate` give the correct result.
- A structured JSON level wins over words in the message.

## Results

It found **three real bugs** in the shipped code, in about 1¾ hours (most of it build time):

1. The logfmt parser panicked on `"\u{a0}="`. It cut a string at a byte position inside a multi-byte character.
2. `Unknown` sorted above `Fatal`, so lines with no level opened incidents.
3. The text scan overrode a structured JSON `level`, so `{"msg":"error handled","level":"info"}` became an error.

I ran the properties on the old code to prove that they catch the bugs. The three property tests run in about 1.4 seconds.

## What failed or was hard

- Nothing in the tool. The hard part is to state a good rule. "Never panics" is easy; a rule about incidents needed thought.
- One case is still open: an unknown structured level such as `"notice"` still lets the text scan decide.

## Trade-offs

| Good | Bad |
| --- | --- |
| Runs on the real code | It samples inputs; it does not prove all of them |
| Fast (seconds) and easy to add | A weak property finds nothing |
| Shrinks failures to a small input | Random strings rarely hit deep structure without a custom strategy |

## When to use it

- Use it first, on any parser, encoder, or decision logic.
- Use an exhaustive loop instead when the input is small and finite (for example 7 enum values).
- Use a prover after it, only for code where "very likely correct" is not enough.

## Alternatives

- **fast-check** for TypeScript, **Hypothesis** for Python.
- **cargo-fuzz:** coverage-guided, better for deep parsers and long runs.
- [Kani](kani.md) or [Verus](verus.md) when you need a proof, not a sample.

## Links

- https://github.com/proptest-rs/proptest
- Book: https://proptest-rs.github.io/proptest/
