# Kani

> Kani is a bounded model checker for Rust: it checks every path of a harness up to a loop bound.

- **Status:** tried, but it never finished a run
- **Version I used:** Kani 0.68
- **Date:** 2026-12-11
- **Example in this repo:** none

## What it is

Kani is from AWS. You write a harness with `#[kani::proof]` and symbolic inputs from `kani::any()`. Kani translates the code with its own compiler and uses a SAT/SMT solver (through CBMC) to check every path. It finds panics, overflows, and failed assertions, and it gives a concrete counterexample.

```sh
cargo install --locked kani-verifier
cargo kani setup
cargo kani --lib --harness logfmt_pairs_never_panics
```

```rust
#[cfg(kani)]
#[kani::proof]
#[kani::unwind(8)]
fn logfmt_pairs_never_panics() {
    let bytes: [u8; 6] = kani::any();
    if let Ok(line) = std::str::from_utf8(&bytes) {
        let _ = logfmt_pairs(line);
    }
}
```

## How I tried it

I tried it on the logfmt parser of a Rust log analyzer. I moved the scan loop into a pure function and added a `[lints.rust] unexpected_cfgs` entry for `cfg(kani)` in `Cargo.toml`.

## Results

- It installed on arm64 Linux (Anneal cannot do that). Setup took about 15 minutes. The first setup failed because rustup had no default toolchain.
- `cargo kani` recompiles the whole dependency tree with its own compiler. After 9 minutes it had built about 42 of 300 crates. Then the machine restarted under the load and lost the caches.
- I reverted the harness. About 30 minutes, no result.

## Trade-offs

| Good | Bad |
| --- | --- |
| Checks real Rust code, not a copy | Builds all dependencies again; slow on big crates |
| No proof to write; a harness is like a test | Bounded: it proves nothing past the unwind limit |
| Concrete counterexamples | Needs a fast machine with much memory |

## When to use it

- Use it for small crates, or small pure functions in a crate with few dependencies.
- Use it for `unsafe` code, overflow, and panic freedom with small bounded inputs.
- Do not use it on a crate with hundreds of dependencies on a small machine.

## Alternatives

- [proptest](proptest.md): found the bugs Kani was meant to find, in seconds.
- [Verus](verus.md): unbounded proofs, with more manual work.

## Links

- https://github.com/model-checking/kani
- https://model-checking.github.io/kani/
