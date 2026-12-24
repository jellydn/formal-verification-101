# Anneal

> Anneal checks a Lean 4 proof that a Rust function matches a Lean 4 spec, and writes a receipt that lists what is proven and what is assumed.

- **Status:** tried
- **Version I used:** `cargo-anneal` 0.2.0-alpha (source build, commit `4404d86`)
- **Date:** 2026-12-10
- **Example in this repo:** none (it needs Linux and a large toolchain). The same rule is proved in plain Lean in [`examples/lean`](https://github.com/jellydn/formal-verification-101/tree/main/examples/lean).

## What it is

Anneal is an alpha verifier for Rust from Google. You give it three things: the Rust code, a spec in Lean 4, and a Lean 4 proof. It reads the compiler's MIR, and the Lean kernel checks the proof. Lean runs in a sandbox.

Stage 0 accepts only pointer-free scalar Rust (Profile v1) on `x86_64-unknown-linux-gnu`. Profile v2 (experimental) adds references, raw pointers, and integer slices, but not `str`.

Its README says it is "not yet a trustworthy oracle for program correctness" but "a useful oracle for program bugginess".

```sh
cargo install --locked cargo-anneal@0.2.0-alpha.17   # prebuilt, x86_64 Linux only
cargo anneal setup
cargo anneal init                                    # starter files
cargo anneal verify --request request.json
cargo anneal skill list                              # guidance for agents
```

## How I tried it

I used the selection rule of a disk-cleanup app ([folderlens](https://github.com/jellydn/folderlens)). Profile v1 refuses `Option`, structs, and references, so I copied three functions into one scalar function with 11 `bool`/`u32` arguments and an enum.

I wrote the spec from the intended behavior:

1. The function never panics and always ends.
2. A locked row, or a row with no gate, is never selected.
3. Level `None` selects nothing.
4. Careful ⊆ Balanced ⊆ Aggressive.

## Results

- All four claims were proved. Receipt: `selected_unit_verified`, no taint, 0 `sorry`, only the `propext` axiom, 3598 kernel declarations replayed.
- An exhaustive test compared the copy with the real functions on 614,656 inputs. Changing `>=` to `>` made the test fail.
- To check the spec, I removed `careful ||` from Balanced. Only the Careful ⊆ Balanced lemma failed, with a counterexample.
- **No bug found.** Anneal does not search for bugs.
- **Cost:** 21 lines of Rust needed 751 lines of Lean (about 425 generated, 325 by hand). Setup took 29 minutes, the spec and proof 15 minutes each, one verify run 116 seconds.

## What failed or was hard

- **ARM64 cloud sandbox:** the prebuilt toolchain is x86_64 only. A source build was too slow (downloads at 8 to 75 KB/s).
- **Cloud Mac:** the Nix build needed two patches, and then `verify` refused: "typed MIR capture requires Linux".
- **Rosetta (x86_64 on Apple silicon):** capture refused the Rosetta binary because it is not in the verified sysroot. This is a deliberate integrity check. Do not work around it.
- **What worked:** a native arm64 Ubuntu VM (Lima, `--vm-type=vz`), `kernel.apparmor_restrict_unprivileged_userns=0` so that bwrap runs, single-user Nix, and three local patches to the Nix build.
- About 2 hours went to setup attempts before the first proof.
- Side effects ("record choice does not delete") cannot be stated.

## Trade-offs

| Good | Bad |
| --- | --- |
| Small trust base; the Lean kernel checks every proof | Alpha; breaking changes are frequent |
| The receipt lists every assumption | Linux only; prebuilt toolchain is x86_64 only |
| Models overflow, wrapping, and casts exactly | You often prove a scalar copy, not the shipped code |
| Agent skills for specs and proofs | About 15:1 to 36:1 Lean lines per Rust line |

## When to use it

- Use it for a few small, critical arithmetic or `unsafe` functions where overflow and casts matter.
- Use it when you want a receipt that lists assumptions.
- Do not use it for string or slice parsers. Profile v1 refuses them.
- Do not use it when the input space is small. An exhaustive test is already a full proof, at a much lower cost.

## Alternatives

- [Verus](verus.md): Rust proofs with Z3, more automatic, more mature in my trials.
- [Kani](kani.md): bounded model checking of real Rust, no proof to write.
- [proptest](proptest.md): finds bugs in the shipped code in minutes.

## Links

- https://github.com/google/anneal (`docs/alpha.md`, `docs/how-anneal-earns-trust.md`, `skills/README.md`)
