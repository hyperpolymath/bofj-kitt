# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
#
# FORMAL VERIFICATION (PROOFS)
#
# Imported by ../../Justfile via `import? "build/just/proofs.just"`.
# The recipes call scripts/proof-check.sh, which follows the estate
# PROOF-POLICY (metadatastician/standards, 3-practice/PROOF-POLICY.adoc):
# Agda runs with the canonical `--safe --without-K --cubical-compatible`
# invocation (§2.1), and a missing checker is reported UNAVAILABLE and fails
# the run instead of passing (exit 3). Set AGDA_STDLIB to the standard
# library's source directory if it is not a registered Agda library.
#
# The proof files here are RSR template material, not obligations of this
# repository; docs/status/PROOF-STATUS.adoc records their status.

# Check every proof file and scan for escape hatches
proof-check-all:
    scripts/proof-check.sh all

# Install the bounded CakeML proof profile into a new Linux x86-64 prefix
setup-local-proof prefix:
    sh tools/proof-toolchain/setup-local-proof.sh "$1"

# Check Idris2 proofs
proof-check-idris2:
    scripts/proof-check.sh idris2

# Check Lean 4 proofs
proof-check-lean4:
    scripts/proof-check.sh lean4

# Check Agda proofs (PROOF-POLICY §2.1 invocation)
proof-check-agda:
    scripts/proof-check.sh agda

# Check Coq (Rocq) proofs
proof-check-coq:
    scripts/proof-check.sh coq

# Scan proof code (comments and strings ignored) for escape hatches
proof-scan-dangerous:
    scripts/proof-check.sh scan

# Show the proof ledger summary
proof-status:
    @sed -n '/^== Ledger/,/^== /p' docs/status/PROOF-STATUS.adoc | sed '$d'

# Rust lane: prove the provers engine's core in Creusot and Verus (one source,
# two contract sets) and run its equivalence tests (scripts/rust-proof-check.sh)
proof-rust:
    scripts/rust-proof-check.sh all

# Rust lane negative control: planted bugs must fail both provers (slow)
proof-rust-mutants:
    scripts/rust-proof-check.sh mutants

# Rust lane: search afresh and rewrite the Creusot proof certificates
# (core/why3find.proofs, JCS) that CI replays; run after changing the core
proof-rust-certify:
    scripts/rust-proof-check.sh certify
