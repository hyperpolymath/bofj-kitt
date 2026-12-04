#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath)
set -eu

fail() { printf '%s\n' "$*" >&2; exit 2; }

[ "$#" -eq 1 ] || fail "usage: bofj-proof-replay NEW_EVIDENCE_DIRECTORY"
for tool in sha256sum cmp env timeout mkdir cp dirname tee; do
    command -v "$tool" >/dev/null 2>&1 || fail "UNAVAILABLE: required tool $tool"
done

prefix=$(cd "$(dirname "$0")/.." && pwd)
[ -x "$prefix/bin/cake_lpr" ] || fail "UNAVAILABLE: installed CakeML checker"
evidence=$1
mkdir -m 700 -- "$evidence" || fail "Choose a new evidence directory: $evidence"
if ! (cd "$prefix" && sha256sum --check --strict share/SHA256SUMS) \
    > "$evidence/integrity.log" 2>&1; then
    fail "No verdict: integrity check failed. See $evidence/integrity.log."
fi
cp "$prefix/share/profile.txt" "$prefix/share/SHA256SUMS" "$evidence/"

check_witness() {
    label=$1
    witness=$2
    status=0
    env -i LC_ALL=C PATH="$PATH" timeout --kill-after=1s 5s "$prefix/bin/cake_lpr" \
        --CML_HEAP_SIZE=32 --CML_STACK_SIZE=8 "$prefix/share/example.cnf" "$witness" \
        > "$evidence/$label.stdout" 2> "$evidence/$label.stderr" || status=$?
    printf '%s\n' "$status" > "$evidence/$label.exit"
    [ "$status" -eq 0 ] || fail "No verdict for $label: checker exit $status. See $evidence."
}

check_witness valid "$prefix/share/example.lpr"
if ! printf 's VERIFIED UNSAT\n' | cmp -s - "$evidence/valid.stdout" ||
    [ -s "$evidence/valid.stderr" ]; then
    fail "Unexpected valid-witness output. See $evidence."
fi

check_witness altered "$prefix/share/altered.lpr"
if [ -s "$evidence/altered.stdout" ] ||
    ! printf 'c empty clause not derived at end of proof\n' | cmp -s - "$evidence/altered.stderr"; then
    fail "Unexpected altered-witness output. See $evidence."
fi

printf 'valid: verified\naltered: rejected\n' | tee "$evidence/verdicts.txt"
