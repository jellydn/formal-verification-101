# TLA-ts

> TLA-ts turns a small TypeScript model into TLA+ and model-checks every reachable state.

- **Status:** tried
- **Version I used:** `tla` 0.0.22 (trial), 0.0.24 (example)
- **Date:** 2026-12-19
- **Example in this repo:** [`examples/tla-ts`](https://github.com/jellydn/formal-verification-101/tree/main/examples/tla-ts)

## What it is

TLA-ts is the npm package `tla`. It transpiles TypeScript to TLA+ and checks it with a TypeScript copy of the TLC model checker. It also has a copy of the TLAPM proof manager.

It reads your file like this:

- Each top-level `let` is a state variable.
- Each exported function that changes state is an action. The checker calls it from every state.
- `if (...) return;` at the start of an action is its guard.
- Each exported function with no parameters that returns a boolean is an invariant.
- JSDoc tags make temporal properties: `@always` (gets the state before the step), `@eventually`, `@leadsTo`, `@fair`.

The checker makes input values from small default domains: `number` is -3 to 3, `string` is `""`, `"a"`, `"b"`, and arrays have at most 3 items. These domains apply to action parameters and to `let` variables without a start value. **They do not limit the values that actions make.** An action that does `n += 1` with a guard at 4 reaches `n = 4`, and one with no guard makes new states with no end. Put a guard on each action that grows state.

```sh
npm install tla
npx tla model.tla.ts      # check a model; exit code 12 on a violation
npx tla Spec.tla          # check a TLA+ spec
npx tla tlapm Spec.tla    # prove with TLAPM
```

## How I tried it

I asked an agent to verify the stateful code in a TypeScript agent orchestrator ([flowly](https://github.com/jellydn/flowly)). It made a plan: survey, write models in a scratch folder, report, and fix only after approval.

It wrote five models:

| Model | Covers | Invariants |
| --- | --- | --- |
| Lease (atomic store) | 2 workers, a clock, lease expiry, attempt limit | `distinctAttempts`, `versionNeverDecreases`, `branchMatchesRun` |
| Lease (GitHub comment store) | the same, with a save split into check and write | the same |
| Workspace fence | fencing tokens, suspend, garbage collection | `noStaleWrite`, `fenceNeverDrops` |
| Delivery store | duplicate event detection | `atMostOnce`, `dispatchedArePersisted` |
| Budget and retry | step budget, retry, fallback | `budgetBounded`, `permanentNeverRetried` |

I also asked for the same work on a Swift app. TLA-ts reads only TypeScript and JavaScript, so it checked nothing there.

## Results

It found **three real bugs**. All three had the same shape: a **check-then-act** that was not atomic.

1. The run store checked the version and wrote in two steps. Two workers both passed the check, and a late write rolled the run back. A pushed commit was then not recorded. The file store locked only in memory, so two processes could interleave.
2. The delivery store did `has(id)` and later `remember(id)`, and it rewrote the whole file from a cache. An event could be dispatched twice, or one id could overwrite another.
3. Two workspace operations took no fence. An old attempt could suspend a clone that a newer attempt used.

The fixes: a cross-process file lock, a lock with merge-on-write, and fence checks. After the fixes, the models passed again (27, 101, and 3,243 states). Each fix got a regression test that fails on the old code.

The GitHub comment store still fails. GitHub has no conditional comment update. The decision: keep a documented one-writer rule, which a CI concurrency group enforces.

## What failed or was hard

- **Running it on real code proves nothing.** The production modules have no top-level `let`. `npx tla` on a real file checked **0 states** and said "No error". You must write a separate model.
- **ESM:** the first run failed with `SyntaxError: Unexpected token 'export'`. Fix: `"type": "module"` in `package.json`.
- **State blowup:** a property with a `before` parameter but no `@always` tag became an action over every value. The run crawled. Keep `@always` on those properties.
- **Vacuous passes:** a renamed invariant was never set, so a pass meant nothing. A bad `sed` edit gave a false "0 violations". Fix: probe invariants that must fail.

## Trade-offs

| Good | Bad |
| --- | --- |
| You write TypeScript, not TLA+ | It checks a model, not your code |
| Gives a step-by-step trace for each violation | Small domains only; big models blow up |
| Fast, and no Java needed | Young project (0.0.x) |
| Finds race conditions that tests rarely hit | You must keep the model in sync with the code |

## When to use it

- Use it for concurrent or stateful logic: leases, locks, retries, queues, state machines, idempotency.
- Use it to look for check-then-act steps that are not atomic.
- Do not use it on UI or I/O code. Model the logic, not the I/O.
- Do not use it on code with one writer and no shared state. There is nothing to interleave.

## Alternatives

- **TLA+ with TLC or Apalache:** the original tools. More power and more docs, but you learn a new language.
- **PlusCal:** an algorithm language that compiles to TLA+.
- **P language, Alloy:** other model checkers.
- **Property tests with a fake scheduler:** cheaper, but they do not explore every interleaving.

## Links

- Docs for agents: https://tla-ts.com/llms.txt
- Playground: https://tla-ts.com
- TLA+: https://github.com/tlaplus/tlaplus
