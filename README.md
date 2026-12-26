# atto-source.lean

> **AI agent instructions (organization-wide):** Before working on code, issues, or pull requests, read and follow the [organization `AGENTS.md`](https://github.com/atto-lang/.github/blob/main/AGENTS.md) and this repository's [`AGENTS.md`](AGENTS.md).

AttoLang Lean 4 formally verified compilation.

## Design role

**Formally verified compilation.** A machine-checked semantics for an Atto core and verified transformations (constant folding, ownership lowering, continuation lowering, drop insertion), used as an oracle for the production compilers and, for the core subset, as a compiler in its own right.

- **Implementation language:** Lean 4
- **Toolkit:** **Lean 4** and **Lake**, Mathlib where needed, Lean metaprogramming for transformation passes. Interop with Rocq/CompCert work in atto-source.compcert and with atto-formal-verification.
- **Driver binary:** `attoc-lean`

```text
Atto core AST (Lean inductive) -> verified passes (each with a semantic-preservation theorem) -> verified MIR -> emission via an untrusted, translation-validated backend
```

This compiler is one of several independent `atto-source.*` implementations. Its value is that it is built on a **different toolkit** from the existing Java, Rust, LLVM, .NET, Cranelift, WASM and Forge compilers, so disagreements between implementations expose specification gaps and compiler bugs. See [`docs/architecture.md`](docs/architecture.md).

## Shared contracts (non-negotiable)

- **One language.** [atto-spec](https://github.com/atto-lang/atto-spec) defines observable semantics. Selecting this compiler must not change ownership, actor isolation, effects, suspension, failure or numeric behaviour. Unsupported constructs are **rejected with a diagnostic** (`ATTO-E-CAPABILITY-UNSUPPORTED` / `ATTO-E-BACKEND-*`), never emulated with weaker semantics.
- **Full AOT, zero guest GC.** The implementation language of this compiler may have its own runtime or GC; that runs only at compile time. Compiled guests link no tracing GC, interpreter or JIT in sealed AOT profiles.
- **Actors and continuations.** Actor-native execution, isolated actor heaps, stackless continuations, single-threaded and multithreaded parity, and the common native C ABI with the OresVM runtime root are required before any guest-execution claim.
- **Portable sources.** Core, alloc and std APIs come from [atto-common-source](https://github.com/atto-lang/atto-common-source); target constraints from [atto-target-profiles](https://github.com/atto-lang/atto-target-profiles). Do not fork them here.
- **Evidence.** Positive and negative guest results go to [atto-platform-conformance](https://github.com/atto-lang/atto-platform-conformance) and [atto-compilers-parity-testing](https://github.com/atto-lang/atto-compilers-parity-testing) as `passed`, `failed`, `unsupported` or `not executed`, with exact head, toolchain, target and nonzero executed steps. Host-only, parser-only and zero-step CI are NOT_EXECUTED.
- **Tooling.** Diagnostics follow [portable compiler diagnostics](https://github.com/atto-lang/atto-spec/blob/main/language/compiler-diagnostics-v1.md) and the structured `--diagnostics-v1/v2` transport. Editor support goes through the semantic provider interface proposed in [atto-spec#1062](https://github.com/atto-lang/atto-spec/pull/1062), not a second parser.
- **Naming.** Callables are `snake_case`, types `UpperCamelCase`. Source files use `.atto`.

## Current status

**Scaffold only.** The `attoc-lean` stub prints its version and **refuses every compilation request** with exit code 2 and an `ATTO-E-CAPABILITY-UNSUPPORTED` message on stderr, so nothing can mistake it for a working compiler. Built and smoke-tested locally on macOS on 2026-12-25 with Lean 4.37.1 (constant-folding proof checked); CI runs the same build and smoke test on Ubuntu (`.github/workflows/ci.yml`).

Capability state lives in [`atto-capabilities.json`](atto-capabilities.json): every feature is `not_executed`, certification `NOT_CERTIFIED`.

## Build and smoke test

```sh
lake build && ./tests/smoke.sh .lake/build/bin/attoc-lean
```

## Roadmap (intent, not feature support)

- M0 scaffold, fail-closed stub, and a first verified-pass seed: a constant-folding pass with a semantic-preservation theorem for a two-constructor core (`AttoLean/Core.lean`). The proof is checked by Lean 4.37.1 (`lake build`, no `sorry`).
- M1 core expressions, let/val bindings and functions with a small-step or big-step semantics; reconcile with atto-formal-verification.
- M2 ownership: prove that the drop-insertion pass releases every owned value exactly once on every path.
- M3 continuation lowering preserves observable traces for the suspension subset.
- M4 translation validation of atto-source.rs output for the scalar subset.
