# atto-source.lean architecture

Status: **scaffold** (2026-12-25). Nothing here is implemented beyond the fail-closed stub.

## Pipeline

```text
Atto core AST (Lean inductive) -> verified passes (each with a semantic-preservation theorem) -> verified MIR -> emission via an untrusted, translation-validated backend
```

## What is shared, what is unique

| Layer | Source |
|---|---|
| Grammar and semantics | atto-spec (normative) |
| Portable core/alloc/std `.atto` | atto-common-source |
| Target profiles and capability limits | atto-target-profiles |
| Runtime root, scheduler, actor heaps (C ABI) | OresVM / ores-scheduler, consumed through the common native C ABI |
| Intermediate representation | A versioned Atto MIR interchange; until one is ratified, consume the typed linked IR contract (`atto-spec/language/typed-linked-ir-v1.md`) and record the exact schema version |
| **Unique to this repository** | **Lean 4** and **Lake**, Mathlib where needed, Lean metaprogramming for transformation passes. Interop with Rocq/CompCert work in atto-source.compcert and with atto-formal-verification. |

The long-term goal is that frontends and backends combine through the MIR interchange (for example an OCaml frontend with a GCC backend), so this repository should keep its frontend and backend halves separable.

## Milestones

0. M0 scaffold, fail-closed stub, and a first verified-pass seed: a constant-folding pass with a semantic-preservation theorem for a two-constructor core (`AttoLean/Core.lean`). The proof is written but **not yet checked by Lean**; M0 is done only when `lake build` accepts it.
1. M1 core expressions, let/val bindings and functions with a small-step or big-step semantics; reconcile with atto-formal-verification.
2. M2 ownership: prove that the drop-insertion pass releases every owned value exactly once on every path.
3. M3 continuation lowering preserves observable traces for the suspension subset.
4. M4 translation validation of atto-source.rs output for the scalar subset.

## Risks and constraints

- Proofs cover the stated model only; the parser, emitter and runtime remain in the trusted base until separately verified.
- Pin the Lean toolchain before relying on proofs in CI (`lean-toolchain` currently tracks `stable`).

## Evidence rules

Each milestone is complete only with executed positive and negative fixtures recorded in atto-platform-conformance (exact head, toolchain, target, executed steps). Golden-file or host-only tests are useful but are not guest-execution evidence.
