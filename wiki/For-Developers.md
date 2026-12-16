<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000030
parent: 019b0000-b0f1-8000-8000-000000000001
position: 3
kind: page
tags:
  - section
  - developers
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# For developers

## Repository map

- `tools/proof-toolchain/`: `provers.sh` and the Rust `provers` engine; `provers/core` is the proven core.
- `tools/environments/`: the environment classes, measured reachability and the rendered files.
- `scripts/`: the proof scripts (`proof-check.sh`, `rust-proof-check.sh`) and the estate checks.
- `tests/`: shell tests for the scripts, the hooks and the setup script.
- `verification/proofs/`: RSR template proof files (not obligations of this repository).
- `docs/`: AsciiDoc only; status, decisions, practice and onboarding.

## Rules

- POSIX shell or Rust only: no Python, TypeScript, ReScript, Go or Nix.
- Every `.json` is JCS-canonical with a final newline; YAML is KYAML.
- No a2ml: it is deprecated across the estate, and this repository's files were removed on 2026-12-15.
- The status words are `PRESENT`, `DRIFT` and `UNAVAILABLE`, and nothing else.

## Testing

```sh
cargo test --locked --workspace --manifest-path tools/proof-toolchain/provers/Cargo.toml
bash tests/provers_test.sh
bash tests/rust_proof_check_test.sh
```

## Changing the proven core

Edit `tools/proof-toolchain/provers/core`, then run `scripts/rust-proof-check.sh all`. When the proofs pass, run `scripts/rust-proof-check.sh certify` (or `just proof-rust-certify`) to refresh the committed certificates. See [[For-Theorists]].
