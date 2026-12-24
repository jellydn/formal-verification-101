# Verus

> Verus proves that Rust functions match `requires`/`ensures` contracts that you write inside the code, with the Z3 solver.

- **Status:** tried (with PDD Kit)
- **Version I used:** Verus 0.2026.11.29, Rust 1.100
- **Date:** 2026-12-22
- **Example in this repo:** none yet (see "Next" below)

## What it is

Verus is a verifier for a subset of Rust. Specs, proofs, and loop invariants go in `verus! { ... }` blocks next to the code. `vstd` is its standard library of specs. Z3 does most of the proof work; you add lemmas and loop invariants where Z3 needs help.

The shape of a contract (the real proof of this function also needed bit-vector lemmas):

```rust
verus! {
pub fn hamming_distance(a: u64, b: u64) -> (r: u32)
    ensures r <= 64,
{
    (a ^ b).count_ones()
}
}
```

```sh
cargo verus verify
```

## How I tried it

I used [PDD Kit](pdd-kit.md) on two Rust projects. The agent wrote plans, two reviewers from other model families checked the specs, and then the agent proved the code.

- **Log analyzer ([logpilot](https://github.com/jellydn/logpilot)):** six functions: ring-buffer `push`, `hamming_distance`, `compute_simhash`, `should_open_incident`, `Alert::acknowledge`, `Alert::resolve`.
- **Disk-cleanup app ([folderlens](https://github.com/jellydn/folderlens)):** contracts on the selection rule (still a draft).

## Results

- logpilot: **all six proved.** 40 library items and 71 test items verified, 0 errors. 148 unit tests pass. The trust check says "justified".
- Two adversary agents found no input that breaks a contract. Hand mutations: 31 of 34 caught. The survivors: an acknowledge time (the contract asks only for `Some`), and two memory-reservation changes that no contract talks about.
- New bugs found: the dedup queue grows with no limit; `Severity::Unknown` sorts above `Fatal`; a `[..20]` slice panics on a multi-byte character.
- A CI job (`proofs (Verus)`) runs the proof and the trust gate on each pull request. It is green.
- folderlens: 12 spec tests verify, all 6 must-fail tests fail, spec mutation caught 18 of 20.

## What failed or was hard

- Verus refused `into_iter().flatten().any(..)`. I rewrote it as a `match` and a small verified helper.
- Iterator loops became index loops so that they could have loop invariants.
- vstd cannot compare a `String` with a `&str`, so one function stayed trusted.
- Types with serde derives stayed outside `verus!`.
- Regex, async, `DashMap`, `DefaultHasher`, and `Utc::now` stay trusted boundaries.
- The binary built with Rust 1.99, but Verus checks with 1.100. The CI runner needed `rustup toolchain install 1.100.0 --component rust-src`.
- Spec gaps that the proof made visible: capacity 0 is accepted at run time but the proof requires ≥ 1; text longer than `i32::MAX` is assumed away.

## Trade-offs

| Good | Bad |
| --- | --- |
| Proves the real code in place, not a copy | Only a subset of Rust; iterators and some std APIs are refused |
| Z3 does most of the work | Proofs can be slow or fragile when Z3 times out |
| Runs on macOS and Linux | Its pinned Rust version can differ from your build |
| Easy to put in CI | `cargo verus verify` accepts unverified assumptions (`assume`, `external_body`); only a separate gate, such as the PDD Kit trust gate, forces a `// TRUSTED:` comment on each one |

## When to use it

- Use it for pure Rust logic with clear rules: buffers, limits, hashes, state transitions.
- Do not use it on async, I/O, or heavy generic code. Keep those as trusted boundaries with tests.

## Alternatives

- [Anneal](anneal.md): Lean proofs and receipts; less automatic, Linux only.
- [Kani](kani.md): bounded checking with no proof to write.
- Creusot, Prusti, Aeneas: other Rust verifiers (not tried).

## Next

Add a small Verus example to this repo when the setup is quick enough for CI.

## Links

- https://github.com/verus-lang/verus
- Guide: https://verus-lang.github.io/verus/guide/
