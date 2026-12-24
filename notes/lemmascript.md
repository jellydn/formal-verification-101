# LemmaScript

> LemmaScript translates a subset of TypeScript and its `//@` contracts into Lean, and Lean checks the proof.

- **Status:** tried (with PDD Kit), still a draft
- **Version I used:** lsc 0.6.19, Lean 4.34.0
- **Date:** 2026-12-22
- **Example in this repo:** none

## What it is

You add contracts as `//@` comments above TypeScript functions. `lsc gen` writes Lean files, and `lake build` checks them. It accepts only pure code in a small subset of TypeScript.

```sh
pdd-kit tool lemmascript install
pdd-kit tool lemmascript ready   # runs lsc gen and lake build
```

## How I tried it

I used PDD Kit on a TypeScript web shop ([sellsnap](https://github.com/jellydn/sellsnap)). Four plans: parse a price to cents, decide a download, paginate, parse a limit.

## Results

- `lemmascript ready` passes. The six spec tests for `parseLimit` pass.
- The spec work found real bugs before any proof was done:
  - The price parser read `"1e3"` as 100000 cents and `"0x10"` as 0. `"Infinity"` passed, and `"12abc"` became 1200.
  - `paginate` returned length − 1 rows instead of `take` in one case.
- It stays a draft: no reviewers yet, no mutation run, and the price contract is too weak (a stub that refuses every price passes it).

## What failed or was hard

- It refused route files, because closures capture the database client and module state. Move logic into pure functions first.
- It cannot return `number | null`. Use `{ valid, cents }`.
- It refuses generics. Split a generic function into a non-generic core and a generic shell.
- It translated `slice(0, -1)` wrongly.
- `number` becomes an unbounded integer, so work on digits and whole cents, not floats.
- Pass the time as a parameter (`now`) instead of reading the clock.

## Trade-offs

| Good | Bad |
| --- | --- |
| Proofs for TypeScript, with Lean as the checker | Small subset; most app code must be reshaped |
| Contracts live next to the code | Young tool; I hit a translation bug |
| Writing the spec finds bugs early | `number` is an integer, not a float |

## When to use it

- Use it for small pure TypeScript functions: money parsing, limits, date rules.
- Do not use it on route handlers, React components, or code with closures over state.

## Alternatives

- **fast-check:** property tests for TypeScript, much cheaper.
- [TLA-ts](tla-ts.md): for stateful and concurrent TypeScript logic.
- Write the core in Lean or Dafny and test the TypeScript against it.

## Links

- https://github.com/midspiral/lemmascript
