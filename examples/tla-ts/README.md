# TLA-ts example: lost update

Two workers read a shared version and then write `version + 1`.

| Model | Expected | Why |
| --- | --- | --- |
| `lost-update.tla.ts` | fail | Read and write are separate steps. Both workers read 0, both write 1. |
| `atomic-update.tla.ts` | pass | Read and write are one atomic step. |
| `atomic-update-probe.tla.ts` | fail | Probe: proves the checker reaches "both done", so the pass is not vacuous. |

```sh
npm ci
npm run check          # compares each result with the expected result
npx tla models/lost-update.tla.ts   # see the 5-step trace
```

See the [TLA-ts note](../../notes/tla-ts.md).
