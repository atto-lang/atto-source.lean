# Linux archive session emitter

A standalone Lean 4 host tool for archive-session-v1. The ordinary Lake
executable stays disabled. This path uses the shared checker and emits LLVM
IR. It does not provide a Lean proof of ownership or correctness.

Use Lean from lean-toolchain. Set LLVM to a trusted absolute path to the
atto-source.llvm checkout. Use a trusted environment and build directory.

```sh
set -e
(cd "$LLVM" && c++ -std=c++17 -Isrc/main/cpp native-deps/session-check.cpp -o session-check)
export ATTO_SESSION_CHECKER="$LLVM/session-check"
./driver --native-session-v1 regular archive_store session_blocking "$HASH" "$SOURCE" > guest.ll
llc -filetype=obj -relocation-model=pic -o guest.o guest.ll
cc guest.o "$LLVM/native-deps/launch.c" -o guest
```

HASH is the host-approved image digest and SOURCE the absolute .atto file.
Lean runs only as a build tool. The compiled guest uses the C launcher to
check runtime grants and invoke the native manager. Keep this profile out
of tenant VMs. For real worker tests set ATTO_SESSION_LEAN to this checkout
in atto-platform-conformance/native-session-v1.
