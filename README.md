# Formal Verification 101

[![examples](https://github.com/jellydn/formal-verification-101/actions/workflows/examples.yml/badge.svg)](https://github.com/jellydn/formal-verification-101/actions/workflows/examples.yml)
[![pages](https://github.com/jellydn/formal-verification-101/actions/workflows/pages.yml/badge.svg)](https://github.com/jellydn/formal-verification-101/actions/workflows/pages.yml)
[![GitHub release](https://img.shields.io/github/v/release/jellydn/formal-verification-101)](https://github.com/jellydn/formal-verification-101/releases/latest)
[![GitHub stars](https://img.shields.io/github/stars/jellydn/formal-verification-101)](https://github.com/jellydn/formal-verification-101/stargazers)
[![GitHub license](https://img.shields.io/github/license/jellydn/formal-verification-101)](https://github.com/jellydn/formal-verification-101/blob/main/LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](https://github.com/jellydn/formal-verification-101/blob/main/CONTRIBUTING.md)

Learning in public: what I learned from each formal verification tool I tried on my own projects.

**New to formal verification? Read the [5-minute 101](notes/101.md), then the [Top 10 articles and videos](notes/top-10.md).** To read on a Kindle or an e-reader, [download the EPUB or PDF](notes/download.md).

Each note says what the tool is, how I used it, what failed, the trade-offs, when to use it, and the alternatives. The notes use real results from real code. Small examples in [`examples/`](https://github.com/jellydn/formal-verification-101/tree/main/examples) run in CI.

## Start here

1. [Formal verification in 5 minutes](notes/101.md)
2. [Top 10: articles and videos for newcomers](notes/top-10.md)
3. [Top 10 tools by language](notes/top-10-tools.md)
4. [Read offline: EPUB and PDF](notes/download.md)
5. [Basics: spec, model checking, theorem proving](notes/00-basics.md)
6. [Comparison table](notes/comparison.md)
7. [Resources](notes/resources.md)

## Tool index

| Tool | Kind | Language | Status | Example |
| --- | --- | --- | --- | --- |
| [proptest](notes/proptest.md) | property tests | Rust | tried, found 3 bugs | [examples/proptest](https://github.com/jellydn/formal-verification-101/tree/main/examples/proptest) |
| [TLA-ts](notes/tla-ts.md) | model checking | TypeScript | tried, found 3 bugs | [examples/tla-ts](https://github.com/jellydn/formal-verification-101/tree/main/examples/tla-ts) |
| [Kani](notes/kani.md) | bounded model checking | Rust | tried, no run finished | none |
| [Anneal](notes/anneal.md) | proof (Lean 4) | Rust | tried, 4 claims proved | see Lean example |
| [Lean 4](notes/lean.md) | proof assistant | Lean | tried | [examples/lean](https://github.com/jellydn/formal-verification-101/tree/main/examples/lean) |
| [Verus](notes/verus.md) | proof (Z3) | Rust | tried, 6 functions proved | none yet |
| [LemmaScript](notes/lemmascript.md) | proof (Lean) | TypeScript | tried, draft | none |
| [Pulse / palcs](notes/pulse.md) | proof (F\*) | C# | feasibility check | none |
| [PDD Kit](notes/pdd-kit.md) | agent workflow | many | tried | none |

## Progress log

Dated entries are in the `log/` folder.

| Date | Entry |
| --- | --- |
| 2026-12-10 | [Quality gates and the Anneal trial](log/2026-12-10-quality-gates-and-anneal.md) |
| 2026-12-11 | [proptest and Kani on a log analyzer](log/2026-12-11-proptest-and-kani.md) |
| 2026-12-19 | [TLA-ts on an agent orchestrator](log/2026-12-19-tla-ts.md) |
| 2026-12-22 | [PDD Kit: Verus, LemmaScript, Pulse](log/2026-12-22-pdd-kit.md) |
| 2026-12-24 | [Repo set up](log/2026-12-24-repo-setup.md) |
| 2026-12-24 | [The notes as an EPUB and a PDF](log/2026-12-24-book-export.md) |

## Run the examples

Run each command from the repository root.

```sh
# TLA-ts (Node.js 20 or later)
(cd examples/tla-ts && npm ci && npm run check)

# proptest (Rust stable): the tests pass, then the buggy code fails them
(cd examples/proptest && cargo test && cargo test --features bug --no-run && ! cargo test --features bug)

# Lean 4 (elan)
(cd examples/lean && lake build)
```

CI runs these checks on each pull request and on each push to `main`. It also checks each expected failure on its own. See [`.github/workflows/examples.yml`](https://github.com/jellydn/formal-verification-101/blob/main/.github/workflows/examples.yml).

## Add a note

1. Copy [`notes/_template.md`](notes/_template.md) to `notes/<tool>.md`.
2. Add a row to the tool index and the [comparison table](notes/comparison.md).
3. Add a dated file in `log/`.

## Rules for this repo

- Only technical lessons. No secrets, no private project names, no business details.
- Every example must show that its check can fail, not only that it passes.
- Write in ASD-STE100 Simplified Technical English.

## Back up

Everything is plain Markdown and source code in Git. `git clone` is a full backup. Each [release](https://github.com/jellydn/formal-verification-101/releases) also has the notes as one EPUB and one PDF.

## Website

The notes are published at https://jellydn.github.io/formal-verification-101/ from `main`. Build the site locally:

```sh
pip install -r requirements-docs.txt
./scripts/build-docs.sh     # strict build; writes site/
mkdocs serve                # preview; run the script again after you edit a note
```

## Author

👤 **Dung Duc Huynh (Kaka) <dung@productsway.com>**

- Website: https://productsway.com/
- GitHub: [@jellydn](https://github.com/jellydn)

## 🤝 Contributing

Contributions, issues and feature requests are welcome. See the [issues page](https://github.com/jellydn/formal-verification-101/issues) and the [contributing guide](https://github.com/jellydn/formal-verification-101/blob/main/CONTRIBUTING.md).

## Show your support

Give a ⭐️ if this project helped you!

## 📝 License

Copyright © 2026 [Dung Duc Huynh (Kaka)](https://github.com/jellydn).
This project is [MIT](https://github.com/jellydn/formal-verification-101/blob/main/LICENSE) licensed.

[![kofi](https://img.shields.io/badge/Ko--fi-F16061?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/dunghd)
[![paypal](https://img.shields.io/badge/PayPal-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/dunghd)
[![buymeacoffee](https://img.shields.io/badge/Buy_Me_A_Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://www.buymeacoffee.com/dunghd)
