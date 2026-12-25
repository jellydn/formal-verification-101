# Top 10 tools by language

> Start with the property test library for your language. Add a model checker for concurrent designs. Add a prover only for small code that must be correct.

This page recommends 10 open source formal verification tools, grouped by the language they check. Each entry gives the license, the activity, the method, real projects that use the tool, and when to use it or not. A decision table at the end helps you pick one. I checked the releases and every link on 2026-12-25.

New to these words? Read [Formal verification in 5 minutes](101.md) and the [basics note](00-basics.md) first.

## The list

| # | Tool | Checks | Method | Last release |
| --- | --- | --- | --- | --- |
| 1 | [Kani](#1-kani) | Rust | bounded model checking | 0.69.0, 2026-12-22 |
| 2 | [Verus](#2-verus) | Rust | auto-active proof (SMT) | 0.2026.12.20, 2026-12-21 |
| 3 | [CBMC](#3-cbmc) | C, some C++, Java (JBMC) | bounded model checking | 6.11.0, 2026-08-21 |
| 4 | [Frama-C](#4-frama-c) | C | static analysis and deductive proof | 34.0, 2026-12-14 |
| 5 | [fast-check](#5-fast-check) | TypeScript, JavaScript | property tests | 5.0.1, 2026-12-17 |
| 6 | [Hypothesis](#6-hypothesis) | Python | property tests | 6.179.0, 2026-12-25 |
| 7 | [TLA+ (TLC, Apalache)](#7-tla-tlc-and-apalache) | designs, any language | model checking | TLC 1.8.0 rolling, 2026-12-24 |
| 8 | [Dafny](#8-dafny) | Dafny, compiled to other languages | auto-active proof (SMT) | 4.11.0, 2025-08-25 |
| 9 | [Lean 4](#9-lean-4) | Lean, and other languages through bridges | interactive proof | 4.37.1, 2026-12-17 |
| 10 | [F\*](#10-f) | F\*, extracted to C, OCaml, F\# | proof with dependent types and SMT | 2026.12.20, 2026-12-20 |

## How I picked them

A tool got a place when it meets all of these rules:

1. It is open source, and a person or a team released it or changed it in 2026.
2. Real projects outside the tool team use it, and the results are public.
3. It is the best choice for at least one row of the [decision table](#decision-table).

I picked one or two tools for each language, and four tools that work for any language. Two tools on the list are property test libraries, not provers. They are on the list because they are the cheapest first check, and they find most bugs in my own trials (see the [comparison table](comparison.md)).

The methods, from the cheapest to the most expensive:

- **Property tests** run your code on many random inputs and shrink a failure to a small example. They find bugs. They do not prove that there are none.
- **Bounded model checking** examines every input up to a size limit, and gives a counterexample when a check fails.
- **Model checking** of a design examines every reachable state of a small model, not of the code.
- **Auto-active proof** means you write the contracts and some hints, and an SMT solver does the proof steps.
- **Interactive proof** means you write each proof step, or an AI agent writes it, and a small kernel checks it.

## Rust

### 1. Kani

**Why it is on the list:** Kani checks real Rust code, including `unsafe` code, with no new language. AWS supports it, and the Rust standard library verification challenge uses it.

- **Link:** [github.com/model-checking/kani](https://github.com/model-checking/kani), [docs](https://model-checking.github.io/kani/)
- **License:** MIT or Apache-2.0
- **Checks:** Rust
- **Activity:** release 0.69.0 on 2026-12-22. The AWS model-checking team maintains it. It had three releases in 2026.
- **Method:** bounded model checking. You write a proof harness with `#[kani::proof]` and `kani::any()` inputs. Kani converts the code for CBMC and checks every input up to the loop bounds. It finds panics, arithmetic overflow, undefined behavior, and failed assertions.
- **Real examples:**
    - [verify-rust-std](https://github.com/model-checking/verify-rust-std): a public challenge to verify the Rust standard library. Kani is one of its main tools.
    - [Firecracker](https://model-checking.github.io/kani-verifier-blog/2023/08/31/using-kani-to-validate-security-boundaries-in-aws-firecracker.html): AWS used Kani to check security boundaries in the Firecracker virtual machine monitor.
- **Use it when:** you have `unsafe` code, small functions with tricky arithmetic, or code that must never panic. You want a counterexample, not only a pass or a fail.
- **Do not use it when:** the code has loops without a small bound, large data, async code, or threads. The build can also be slow: in [my Kani trial](kani.md), no run finished.

### 2. Verus

**Why it is on the list:** Verus proves full functional correctness of Rust code, for all inputs. Many real systems projects use it, and AI agents can write Verus proofs (see the [PDD Kit note](pdd-kit.md)).

- **Link:** [github.com/verus-lang/verus](https://github.com/verus-lang/verus), [guide](https://verus-lang.github.io/verus/guide/)
- **License:** MIT
- **Checks:** a large subset of Rust
- **Activity:** rolling release 0.2026.12.20 on 2026-12-21, with new builds most days. The verus-lang team maintains it, with core members from CMU, Microsoft Research, and other groups.
- **Method:** auto-active proof. You write `requires`, `ensures`, loop invariants, and proof functions in Rust syntax. The Z3 solver checks them. The compiler removes the spec and proof code from the final binary.
- **Real examples:**
    - [Anvil](https://github.com/anvil-verifier/anvil): Kubernetes controllers with proofs of liveness. It won a best paper award at OSDI 2024.
    - [Asterinas vostd](https://github.com/asterinas/vostd): a verified version of the standard library of the Asterinas operating system.
- **Use it when:** you have pure logic or systems code with clear rules, and a bug costs a lot. You can change the code so that the prover can read it.
- **Do not use it when:** you must check existing code with no changes, or the team cannot keep the proofs current. Verus reads only part of Rust and uses its own toolchain. See [my Verus trial](verus.md).

## C and C++

### 3. CBMC

**Why it is on the list:** CBMC is the standard open source bounded model checker for C. AWS uses it for proofs in its C libraries and FreeRTOS, and it is the engine under Kani. Its sister tool JBMC checks Java bytecode.

- **Link:** [github.com/diffblue/cbmc](https://github.com/diffblue/cbmc), [website](https://www.cprover.org/cbmc/), [JBMC](https://www.cprover.org/jbmc/)
- **License:** BSD-style, with four clauses
- **Checks:** C, part of C++, and Java bytecode (JBMC)
- **Activity:** release 6.11.0 on 2026-08-21, with commits every week. Diffblue, AWS, and the original authors from Oxford maintain it.
- **Method:** bounded model checking. You write a harness that sets up non-deterministic inputs and calls the function. CBMC unwinds loops to a bound and asks a SAT or SMT solver for an input that breaks a check. It checks memory safety, overflow, and your assertions.
- **Real examples:**
    - [aws-c-common](https://github.com/awslabs/aws-c-common/tree/main/verification/cbmc): CBMC proofs for the basic C library of the AWS SDKs.
    - [FreeRTOS coreJSON](https://github.com/FreeRTOS/coreJSON/tree/main/test/cbmc): CBMC proofs of memory safety for a JSON parser for small devices.
- **Use it when:** you write embedded C, parsers, or buffer code, and you want to show memory safety for each function.
- **Do not use it when:** you want a proof for a whole program, or the loops have no small bound. C++ support is only partial.

### 4. Frama-C

**Why it is on the list:** Frama-C is one of the most complete open source platforms for C. One tool can show that runtime errors cannot occur, and another can prove contracts. Safety and security teams use it.

- **Link:** [frama-c.com](https://frama-c.com/)
- **License:** LGPL-2.1-only
- **Checks:** C. Frama-Clang adds experimental C++ support.
- **Activity:** release 34.0 (Selenium) on 2026-12-14. CEA List and Inria maintain it, with a major release about two times each year.
- **Method:** the Eva plug-in uses abstract interpretation to find all possible runtime errors. The WP plug-in proves ACSL contracts (`requires`, `ensures`, loop invariants) with SMT solvers. E-ACSL turns the contracts into runtime checks.
- **Real examples:**
    - [ANSSI x509-parser](https://github.com/ANSSI-FR/x509-parser): the French national cyber security agency wrote an X.509 parser and used Frama-C to show that it has no runtime errors.
    - [ACSL by Example](https://github.com/fraunhoferfokus/acsl-by-example): Fraunhofer FOKUS proved many standard C++ library algorithms, written in C, with Frama-C WP.
- **Use it when:** you have safety or security critical C, and you must show that undefined behavior cannot occur, for example for a certification.
- **Do not use it when:** you want a fast bug hunt (CBMC is faster to start), or the code is C++. ACSL also takes time to learn.

## TypeScript and JavaScript

### 5. fast-check

**Why it is on the list:** no mature prover reads normal TypeScript code yet. fast-check works on any TypeScript or JavaScript code today, and it found real bugs in Jest, React, and other large projects.

- **Link:** [github.com/dubzzz/fast-check](https://github.com/dubzzz/fast-check), [docs](https://fast-check.dev/)
- **License:** MIT
- **Checks:** TypeScript and JavaScript
- **Activity:** release 5.0.1 on 2026-12-17. Nicolas Dubien maintains it, with commits most days.
- **Method:** property tests. fast-check makes random inputs, runs your property many times, and shrinks a failure to a small input. It also has model-based tests (`fc.commands`) and a scheduler that finds race conditions in async code.
- **Real examples:**
    - [Track record](https://fast-check.dev/docs/introduction/track-record/): a list of bugs that fast-check found. For example, Jest's `toStrictEqual` did not see a difference between `0` and `5e-324`.
    - [MongoDB](https://github.com/mongodb/mongo/blob/master/jstests/libs/property_test_helpers/README.md): the MongoDB server tests its query language with property tests built on fast-check.
- **Use it when:** you have parsers, serializers, round trips, reducers, or any pure function. It runs in your current test runner in seconds.
- **Do not use it when:** you need a proof for all inputs, or the bug is in a distributed design. For a design, use [TLA-ts](tla-ts.md) or TLA+. For a proof of a small pure function, try [LemmaScript](lemmascript.md). [proptest](proptest.md) is the same idea for Rust.

## Python

### 6. Hypothesis

**Why it is on the list:** Hypothesis is the most used property test library for Python. It found a bug that stopped a CPython beta release. It can also run with CrossHair as a symbolic back end.

- **Link:** [github.com/HypothesisWorks/hypothesis](https://github.com/HypothesisWorks/hypothesis), [docs](https://hypothesis.readthedocs.io/)
- **License:** MPL-2.0
- **Checks:** Python
- **Activity:** release 6.179.0 on 2026-12-25. The maintainers release after almost each merged change. Zac Hatfield-Dodds, Liam DeVoe, and other volunteers maintain it.
- **Method:** property tests with shrinking, stateful tests, and a "ghostwriter" that writes first tests for you. The [hypothesis-crosshair](https://github.com/pschanely/hypothesis-crosshair) plug-in replaces random inputs with a symbolic search.
- **Real examples:**
    - [stdlib-property-tests](https://github.com/Zac-HD/stdlib-property-tests): property tests for the Python standard library. They found a segfault in the new parser that stopped the CPython 3.9 beta 1 release.
    - [NumPy pull request 29609](https://github.com/numpy/numpy/pull/29609): an AI agent wrote Hypothesis tests that found negative results from `numpy.random.wald`, and the fix shipped in NumPy 2.3.4.
- **Use it when:** you write Python data code, parsers, numerical code, or APIs.
- **Do not use it when:** you need a proof. Then look at Nagini or CrossHair in [Also considered](#also-considered). It is also hard to use on code with much I/O state that you cannot model.

## Any language

These tools use their own language. You model a design, or you write the code in a language that you can prove.

### 7. TLA+ (TLC and Apalache)

**Why it is on the list:** TLA+ has a long public record of finding real bugs in distributed and concurrent designs. AWS, Microsoft Azure, and many others use it. A foundation now maintains the tools.

- **Link:** [TLA+ home](https://lamport.azurewebsites.net/tla/tla.html), [github.com/tlaplus/tlaplus](https://github.com/tlaplus/tlaplus), [Apalache](https://apalache-mc.org/)
- **License:** MIT (TLA+ tools), Apache-2.0 (Apalache)
- **Checks:** a model of the design, written in TLA+ or PlusCal, not your code
- **Activity:** the TLA+ Foundation rebuilds the TLC 1.8.0 release from each commit; the last build was on 2026-12-24. Apalache 0.63.0 came out on 2026-11-10. Igor Konnov and a small group maintain Apalache with no funding.
- **Method:** model checking. TLC examines every reachable state of a small model. Apalache converts the model to SMT and checks bounded runs and inductive invariants, which helps with large integer state. TLAPS can also prove properties for all sizes.
- **Real examples:**
    - [How Amazon Web Services Uses Formal Methods](https://cacm.acm.org/research/how-amazon-web-services-uses-formal-methods/): TLC found a data loss bug in DynamoDB that needed 35 steps, and bugs in S3 algorithms.
    - [Azure Cosmos DB](https://github.com/Azure/azure-cosmos-tla): the TLA+ specs of the five consistency levels of Cosmos DB.
- **Use it when:** you design locks, leases, retries, queues, replication, or any protocol with many actors. Model it before you write the code.
- **Do not use it when:** the bug is in data handling inside one function. The model checks the design, not the code, so you must keep the two the same. If you write TypeScript, start with the [TLA-ts note](tla-ts.md).

### 8. Dafny

**Why it is on the list:** Dafny is a good first language for contracts and proofs, and AWS runs Dafny code in production. It compiles to C#, Java, Go, Python, and JavaScript.

- **Link:** [dafny.org](https://dafny.org/), [github.com/dafny-lang/dafny](https://github.com/dafny-lang/dafny)
- **License:** MIT
- **Checks:** programs written in Dafny
- **Activity:** **no release since 4.11.0 on 2025-08-25**, but the main branch gets commits every day. The dafny-lang team maintains it, with support from AWS.
- **Method:** auto-active proof. You write `requires`, `ensures`, and loop invariants, and Dafny checks them with the Boogie verifier and Z3. Then it compiles the code to your target language.
- **Real examples:**
    - [Formally verified cloud-scale authorization](https://www.amazon.science/publications/formally-verified-cloud-scale-authorization): AWS wrote a new authorization engine in Dafny and compiled it to Java. The engine runs about 1 billion times each second.
    - [AWS Encryption SDK](https://github.com/aws/aws-encryption-sdk): the AWS Encryption SDK for Dafny, with libraries generated for other languages.
- **Use it when:** you write a new critical component from the start and can generate it into your language. Also use it to learn how specs work.
- **Do not use it when:** you must check existing code in your own language, or you need a regular release schedule. The generated code can also be hard to read.

### 9. Lean 4

**Why it is on the list:** Lean 4 grows fast. AI provers write Lean proofs, and new bridges (Anneal, LemmaScript) check Rust and TypeScript code with it.

- **Link:** [lean-lang.org](https://lean-lang.org/), [github.com/leanprover/lean4](https://github.com/leanprover/lean4)
- **License:** Apache-2.0
- **Checks:** programs and math written in Lean; Rust and TypeScript through bridge tools
- **Activity:** release 4.37.1 on 2026-12-17, with 4.38.0-rc2 in test. The Lean FRO, a non-profit, maintains it and releases each month.
- **Method:** interactive proof. You write proof steps with tactics such as `simp`, `omega`, and `grind`, or an AI agent writes them. A small kernel checks each step. Mathlib gives a large library of proved math.
- **Real examples:**
    - [cedar-spec](https://github.com/cedar-policy/cedar-spec): AWS proves properties of the Cedar policy language in Lean, and runs differential tests of the Rust code against the Lean model.
    - [Mathlib](https://github.com/leanprover-community/mathlib4): the large community math library, with every proof checked by the Lean kernel.
- **Use it when:** you need a precise spec of a small rule, or a proof that an AI writes and a kernel checks. It is also a back end for other tools. See the [Lean note](lean.md), the [Anneal note](anneal.md), and the [LemmaScript note](lemmascript.md).
- **Do not use it when:** you want a fast bug hunt, or you must check code in a normal language with no bridge. A team that is new to proofs and has a deadline will find the learning curve hard.

### 10. F\*

**Why it is on the list:** F\* has the strongest record of proved code in wide use. Its crypto library HACL\* runs in Firefox, the Linux kernel, and CPython. Its parser generator EverParse runs in the Windows kernel.

- **Link:** [fstar-lang.org](https://fstar-lang.org/), [github.com/FStarLang/FStar](https://github.com/FStarLang/FStar)
- **License:** Apache-2.0
- **Checks:** programs written in F\*, extracted to C, OCaml, F\#, or Wasm
- **Activity:** release 2026.12.20 on 2026-12-20, with a new release most weeks. Microsoft Research and Inria maintain it.
- **Method:** proof with dependent types. Z3 does most of the proof steps, and you add lemmas and tactics for the rest. Low\* and Pulse let you write low-level code with memory proofs, and KaRaMeL turns it into readable C.
- **Real examples:**
    - [HACL\*](https://github.com/hacl-star/hacl-star): verified crypto code used in Firefox's NSS, the Linux kernel, and the [CPython hash functions](https://github.com/python/cpython/tree/main/Modules/_hacl).
    - [EverParse](https://github.com/project-everest/everparse): makes proved C parsers from format specs. Microsoft uses its parsers in the Hyper-V virtual switch in Windows.
- **Use it when:** you write crypto, parsers, or other low-level code that must ship as fast C and also have proofs.
- **Do not use it when:** you write normal application code, or the team has no proof experience. The docs are thinner than the docs of Dafny or Lean. See the [Pulse note](pulse.md) for a small trial.

## Also considered

These tools are good, but they did not get a place in the top 10. The reason is in the last column.

| Tool | Checks | Why it is not in the top 10 |
| --- | --- | --- |
| [Creusot](https://github.com/creusot-rs/creusot) | Rust | Strong deductive prover (0.16.0, 2026-12-02), but fewer real users than Verus. |
| [Prusti](https://github.com/prusti/prusti) | Rust | It moved to a new repo. It has only nightly builds since 2026-11, after a long pause. |
| [Anneal](anneal.md) | Rust, through Lean | Alpha from Google. It runs only on x86-64 Linux. |
| [proptest](proptest.md) | Rust | Good, but fast-check and Hypothesis show the same method on this list. Use it for Rust. |
| [LemmaScript](lemmascript.md) | TypeScript subset | Young (0.6.24) and accepts only a small subset of TypeScript. |
| [TLA-ts](tla-ts.md) | TypeScript models | Pre-1.0 (`tla` 0.0.25). A good start, but TLA+ has the longer record. |
| [CrossHair](https://github.com/pschanely/CrossHair) | Python | Useful symbolic search, but pre-1.0 (0.0.118) with one main maintainer. |
| [Nagini](https://github.com/marcoeilers/nagini) | Python subset | A research prover (1.3.1, 2026-07-06) with few users outside research. |
| [Gobra](https://github.com/viperproject/gobra) | Go | The most complete Go prover (26.09, 2026-10-13), but still a research tool. |
| [JBMC](https://www.cprover.org/jbmc/) | Java bytecode | Part of CBMC, so it is in entry 3. |
| [OpenJML](https://github.com/OpenJML/OpenJML) | Java | Active (21.0.30, 2026-12-07), but JML has few users now. |
| [Alloy](https://github.com/AlloyTools/org.alloytools.alloy) | designs | Good for data models, but TLA+ covers more behavior. The last release was 6.2.0 on 2025-01-09. |
| [Rocq](https://github.com/rocq-prover/rocq) | Rocq | Mature (9.3.1, 2026-12-15), with CompCert and Fiat Crypto. Lean 4 has the AI tools and the bridges in this repo. |
| [Pulse](pulse.md) | F\* | Part of F\*, so it is in entry 10. |

## Decision table

Find your language and your goal. Start with the tool in the third column.

| I write | and I want to | so I start with |
| --- | --- | --- |
| Rust | find bugs cheaply today | [proptest](proptest.md) |
| Rust | find panics, overflow, or undefined behavior in `unsafe` code | [Kani](#1-kani) |
| Rust | prove that a function is correct for all inputs | [Verus](#2-verus) |
| C | show memory safety of small functions | [CBMC](#3-cbmc) |
| C | show that runtime errors cannot occur, for a certification | [Frama-C](#4-frama-c) |
| C++ | any check | [CBMC](#3-cbmc). No open source C++ prover is mature yet. |
| TypeScript or JavaScript | find edge case bugs | [fast-check](#5-fast-check) |
| TypeScript | check a concurrent design (locks, leases, retries) | [TLA-ts](tla-ts.md), then [TLA+](#7-tla-tlc-and-apalache) |
| TypeScript | prove a small pure function | [LemmaScript](lemmascript.md) (draft), or write it in [Dafny](#8-dafny) |
| Python | find bugs | [Hypothesis](#6-hypothesis) |
| Python | search for counterexamples symbolically | [CrossHair](https://github.com/pschanely/CrossHair), through Hypothesis |
| Go | find bugs | [Go fuzzing](https://go.dev/doc/security/fuzz/), which is part of `go test` |
| Go | prove a function | [Gobra](https://github.com/viperproject/gobra) |
| Java | do a bounded check of bytecode | [JBMC](https://www.cprover.org/jbmc/) |
| Java | prove contracts | [OpenJML](https://github.com/OpenJML/OpenJML) |
| any language | check a distributed or concurrent design | [TLA+](#7-tla-tlc-and-apalache) |
| any language | write a new critical component with proofs | [Dafny](#8-dafny) |
| any language | get a precise spec that a kernel checks, with AI proofs | [Lean 4](#9-lean-4) |
| any language | ship proved crypto or parsers as C | [F\*](#10-f) |
| any language | check the structure of a data model | [Alloy](https://github.com/AlloyTools/org.alloytools.alloy) |

## Next steps

1. Pick one row of the decision table for your current project.
2. Write the spec first. In my trials, most bugs came from the spec, not from the proof (see the [comparison table](comparison.md)).
3. Show that the check can fail: break the code on purpose and see the tool report it.
