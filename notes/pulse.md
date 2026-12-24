# Pulse (F\*) for C#

> Pulse is a separation-logic language on F\*. Through `palcs`, it proves C# methods that carry `[Requires]`/`[Ensures]` attributes.

- **Status:** tried a feasibility check (partial pass)
- **Version I used:** the pinned pal-csharp, F\*, .NET SDK 10.0.405, Z3 from PDD Kit 0.0.17
- **Date:** 2026-12-24
- **Example in this repo:** none

## What it is

F\* is a proof-oriented language with an SMT solver. Pulse adds separation logic for programs with memory. PDD Kit uses Pulse with PAL and KaRaMeL for C, and `palcs` for C#. `palcs` translates C# to F\*, and F\* checks the contracts.

```sh
pdd-kit tool pulse-csharp install   # about 6 minutes
pdd-kit tool pulse-csharp ready     # smoke test
pdd-kit tool pulse-csharp report File.cs
```

## How I tried it

I checked an invoice app in C# (a private repo). The candidates were a discount rule, a result check, and an invoice status transition table.

## Results

- The status transition check (`IsAllowed`) translated cleanly. Enums became `I32` comparisons.
- The discount rule failed as written. A copy with `long` cents **verified**:

  ```csharp
  [Requires("discount < 1000000000000L && expected < 1000000000000L")]
  [Ensures("Result == -1L || (Result > 0L && Result == discount - expected && finalAmount == 0L && expected > 0L && discount >= 0L)")]
  public static long TryNewDiscount(long expected, long discount, long finalAmount) { ... }
  ```

- Changing `next <= 0L` to `next < 0L` made F\* reject the code. The proof catches a real bug.

## What failed or was hard

- `report` printed only "palcs wrote no diagnostics.json" and hid the cause.
- `palcs` does not apply the project's implicit usings. A scratch `global using System;` file fixed the compile errors.
- Not supported: record parameters and members, interpolated strings, exceptions with non-constant messages.
- `decimal` supports only comparisons and equality. Subtraction was refused.
- Some code that `palcs` accepted still failed later in F\* (`0m` literals, ordinal `string.Equals`).

## Trade-offs

| Good | Bad |
| --- | --- |
| Proofs for C#, which few tools offer | Small subset of C#; no records, `decimal` math, or rich exceptions |
| SMT does most of the work | Error messages can hide the cause |
| Catches off-by-one in money rules | You often need a separate proof core |

## When to use it

- Use it for a small pure core in integer units (cents), next to the normal API. The API converts `decimal` to cents, and tests check that conversion.
- Do not use it on code built on records, LINQ, or exceptions.

## Alternatives

- **FsCheck / CsCheck:** property tests for .NET, much cheaper.
- [Verus](verus.md) if the rule can live in Rust.
- **Dafny:** compiles to C#; write the core in Dafny.

## Links

- https://github.com/FStarLang/FStar
- https://github.com/FStarLang/pulse
- PDD Kit backends: https://github.com/githubnext/pdd-kit/blob/main/packages/core/docs/proof-backends.md
