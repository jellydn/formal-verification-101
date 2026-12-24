# Lean 4 example: selection rule

The selection rule from the [Anneal trial](../../notes/anneal.md), written in Lean, with five theorems as the spec.

```sh
lake build    # fails if a proof is wrong
```

To see the spec catch a bug, change `| .balanced => careful || balanced` to `| .balanced => balanced`. `careful_le_balanced` then fails with "unsolved goals". CI does this on each run.

See the [Lean note](../../notes/lean.md).
