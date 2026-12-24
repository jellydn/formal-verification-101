# 2026-12-24: Repo set up

## What I did

- Wrote one note per tool, a basics note, and a comparison table.
- Added three runnable examples, each with a check that must fail:
  - TLA-ts: a lost-update model that fails, an atomic model that passes, and a probe.
  - proptest: two bugs behind a `bug` feature; the tests pass without it and fail with it.
  - Lean 4: five theorems about a selection rule; removing one clause breaks a proof.
- Added CI that runs all three.

## Next

- Add a small Verus example when its setup is quick enough for CI.
- Try Bombadil for UI properties and Stryker for mutation testing.
- Publish the notes with GitHub Pages (done in the same pull request).
