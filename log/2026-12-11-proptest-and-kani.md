# 2026-12-11: proptest and Kani on a log analyzer

## What I did

- Compared Anneal, Kani, proptest, cargo-fuzz, and snapshot tests for a Rust log analyzer. Tried the cheapest first.
- [proptest](../notes/proptest.md) found 3 real bugs in about 1¾ hours: a parser panic on a multi-byte character, `Unknown` sorted above `Fatal`, and a text scan that overrode a structured level. All fixed and pushed.
- [Kani](../notes/kani.md) installed, but the build of all dependencies with its compiler was too slow, and the machine restarted. No result.
- Did not use Anneal: the functions it accepts have only 28 and 49 inputs, so exhaustive tests cover them.

## What I learned

- Property tests on shipped code give the most value per hour.
- Run the new tests on the old code to prove that they catch the bug.
- Commit the `*.proptest-regressions` file.
