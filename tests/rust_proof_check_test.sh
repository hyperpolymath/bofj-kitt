#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
#
# Test scripts/rust-proof-check.sh against stub provers: a missing prover is
# UNAVAILABLE (exit 3), another version is DRIFT (exit 1), a failed proof is
# FAIL (exit 1), and only a run that reports every goal proved passes. It does
# not run Creusot or Verus (run `just proof-rust` for that).
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
check="$repo_root/scripts/rust-proof-check.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

# Only the utilities the script needs, so provers installed on this machine
# cannot answer for the stubs.
mkdir -p "$work/sysbin" "$work/stubs"
for tool in bash sed grep cp mkdir mktemp rm head tail cat perl cmp dirname; do
    ln -s "$(command -v "$tool")" "$work/sysbin/$tool"
done

# STUB_CREUSOT_VERSION / STUB_VERUS_VERSION set the reported versions;
# STUB_FAIL names a prover whose proof fails; STUB_REPLAY=miss makes only the
# certificate replay miss (the full search still proves).
cat > "$work/stubs/cargo" <<'SH'
#!/bin/sh
case "$1 $2" in
  "creusot version") echo "cargo-creusot ${STUB_CREUSOT_VERSION:-0.15.0}"; exit 0 ;;
  "creusot --replay") [ "${STUB_FAIL:-}" = creusot ] || [ "${STUB_REPLAY:-}" = miss ] && { echo "Error: 1 unproved file"; exit 1; }
              echo "Proved (13 files) ✔"; exit 0 ;;
  "creusot ") [ "${STUB_FAIL:-}" = creusot ] && { echo "Error: 1 unproved file"; exit 1; }
              echo "Proved (14 files) ✔"; exit 0 ;;
  "test --quiet") [ "${STUB_FAIL:-}" = equiv ] && exit 101; exit 0 ;;
esac
echo "stub cargo: unexpected $*" >&2; exit 9
SH
cat > "$work/stubs/cargo-creusot" <<'SH'
#!/bin/sh
exit 0
SH
cat > "$work/stubs/verus" <<'SH'
#!/bin/sh
[ "$1" = --version ] && { echo "Verus"; echo "  Version: ${STUB_VERUS_VERSION:-0.2026.11.29.f823b28}"; exit 0; }
[ "${STUB_FAIL:-}" = verus ] && { echo "verification results:: 23 verified, 1 errors"; exit 1; }
echo "verification results:: 24 verified, 0 errors"
SH
chmod +x "$work/stubs/"*

run() {  # run <expected-exit> <PATH> <args...>; output goes to $work/out
    local want="$1" path="$2"; shift 2
    local got=0
    # VERUS would name a verus outside the stubbed PATH.
    env -u VERUS PATH="$path" bash "$check" "$@" > "$work/out" 2>&1 || got=$?
    [ "$got" -eq "$want" ] || { cat "$work/out" >&2; fail "rust-proof-check $* exited $got, expected $want"; }
}
has() { grep -q "$1" "$work/out" || { cat "$work/out" >&2; fail "no line matching: $1"; }; }

# No prover on PATH: every leg UNAVAILABLE, exit 3, never a pass.
run 3 "$work/sysbin" all
has '^creusot  UNAVAILABLE'
has '^verus    UNAVAILABLE'
has '^equiv    UNAVAILABLE'
grep -q PASS "$work/out" && fail "a missing prover was reported as a pass"

# Pinned stubs that report success: all three legs pass.
run 0 "$work/stubs:$work/sysbin" all
has '^creusot  PASS'
has '^verus    PASS'
has '^equiv    PASS'

# Another version is DRIFT and fails the run.
STUB_CREUSOT_VERSION=0.14.0 run 1 "$work/stubs:$work/sysbin" creusot
has '^creusot  DRIFT'
STUB_VERUS_VERSION=0.2026.10.1.abc1234 run 1 "$work/stubs:$work/sysbin" verus
has '^verus    DRIFT'
# The version must equal the pin: a longer version that contains it drifts.
STUB_CREUSOT_VERSION=0.15.0-dev run 1 "$work/stubs:$work/sysbin" creusot
has '^creusot  DRIFT'
STUB_VERUS_VERSION=0.2026.11.29.f823b28x run 1 "$work/stubs:$work/sysbin" verus
has '^verus    DRIFT'

# A failed proof or equivalence test fails the run.
for leg in creusot verus equiv; do
    STUB_FAIL=$leg run 1 "$work/stubs:$work/sysbin" "$leg"
    has "^$leg *FAIL"
done

# Creusot replays the committed certificates; a replay miss falls back to a
# full search, which decides, and the pass says to re-certify.
run 0 "$work/stubs:$work/sysbin" creusot
has '^creusot  PASS        certificates replayed'
STUB_REPLAY=miss run 0 "$work/stubs:$work/sysbin" creusot
has '^creusot  PASS        full search: .*did not replay (rejected), so run rust-proof-check.sh certify'

# certify keeps nothing when the search fails, and leaves the committed
# certificates as they were.
certs="$repo_root/tools/proof-toolchain/provers/core/why3find.proofs"
before="$(cat "$certs"/*.json | cksum)"
STUB_FAIL=creusot run 1 "$work/stubs:$work/sysbin" certify
has '^certify  FAIL'
[ "$(cat "$certs"/*.json | cksum)" = "$before" ] || fail "certify changed the certificates after a failed search"

# Mutants first need the unmodified core proved; a failing baseline stops
# them, so a broken prover can never pass as a rejection.
STUB_FAIL=creusot run 1 "$work/stubs:$work/sysbin" mutants
has '^mutants  FAIL .*unmodified core is not proved'

# Usage errors.
run 2 "$work/sysbin"
run 2 "$work/sysbin" bogus

echo 'PASS: rust-proof-check UNAVAILABLE, DRIFT, FAIL and PASS reporting and exit codes'
