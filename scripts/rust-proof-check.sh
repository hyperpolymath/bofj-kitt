#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
#
# rust-proof-check.sh — check the proven core of the provers engine
# (tools/proof-toolchain/provers/core) with both Rust provers of the
# PROOF-POLICY Rust lane, Creusot and Verus, and check that the Verus copy
# holds the shipped code.
#
#   rust-proof-check.sh LEG...
#   LEG: creusot | verus | mirror | mutants | all
#
#   creusot  cargo creusot on src/lib.rs (Pearlite contracts; Why3 with
#            Alt-Ergo, Z3, CVC5 and CVC4 through why3find)
#   verus    verus on verus/lib.rs
#   mirror   cargo test: the Verus copy has the same executable code as
#            src/lib.rs, and the core behaves as the code it replaced
#   mutants  negative control: each planted bug, applied to both copies,
#            must make both provers fail (slow: about a minute per mutant)
#   all      creusot verus mirror (not mutants)
#
# Each leg reports PASS, FAIL, DRIFT or UNAVAILABLE. A prover that is not on
# PATH is UNAVAILABLE, never a pass. A prover at another version than the pin
# below is DRIFT and fails the run: a proof by another version is not the
# pinned evidence.
#
# Pins (the versions the proofs were checked with):
#   Creusot 0.15.0 (creusot-rs/creusot fd4d85b2c237ef93147e99f6a0c04acfc89a6a17,
#     toolchain nightly-2026-08-03, Why3 and why3find from its creusot-deps.opam)
#   Verus 0.2026.11.29.f823b28 (release asset verus-0.2026.11.29.f823b28-x86-linux.zip,
#     sha256 1cb9ec46bb68674a46697f1abb50b2471eda7bd91604cc5fca616821678acb16;
#     toolchain 1.100.0; its own bundled Z3)
# VERUS names the verus binary when it is not on PATH.
#
# The provers run on a temporary copy of the core, so their output (verif/,
# .why3find, target/) never lands in the working tree.
#
# Exit codes: 0 all passed; 1 a leg failed or drifted; 2 usage; 3 no leg
# failed but a prover was unavailable.

set -euo pipefail

CREUSOT_PIN="0.15.0"
VERUS_PIN="0.2026.11.29.f823b28"

usage() {
    sed -n '/^#   rust-proof-check.sh/,/^#   LEG:/p' "$0" | sed 's/^# \{0,3\}//' >&2
    exit 2
}

legs=()
while [ "$#" -gt 0 ]; do
    case "$1" in
        creusot|verus|mirror|mutants) legs+=("$1"); shift ;;
        all) legs+=(creusot verus mirror); shift ;;
        *) usage ;;
    esac
done
[ "${#legs[@]}" -gt 0 ] || usage

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
core="$repo_root/tools/proof-toolchain/provers/core"
verus_bin="${VERUS:-verus}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

failed=0
unavailable=0
report() {  # report <leg> <PASS|FAIL|DRIFT|UNAVAILABLE> <detail>
    printf '%-8s %-11s %s\n' "$1" "$2" "$3"
    case "$2" in
        FAIL|DRIFT) failed=1 ;;
        UNAVAILABLE) unavailable=1 ;;
        *) ;;
    esac
}

copy_core() {  # copy_core <dest>: the core's sources, without build output
    mkdir -p "$1"
    cp -R "$core/Cargo.toml" "$core/src" "$core/verus" "$core/tests" "$1/"
    # The engine's lock pins creusot-std and its macro dependencies.
    cp "$core/../Cargo.lock" "$1/"
    # why3find's project file: the Creusot package, the four solvers Creusot
    # installs, and the tactics and limits `cargo creusot init` writes.
    printf '%s\n' '{"depth":6,"drivers":[],"fast":0.2,"packages":["creusot"],"provers":["alt-ergo","z3","cvc5","cvc4"],"tactics":["compute_specified","split_vc"],"time":1,"warnoff":["unused_variable","axiom_abstract"]}' > "$1/why3find.json"
}

# Tool presence and version; prints nothing and returns 0 when usable.
creusot_ok() {
    if ! command -v cargo-creusot > /dev/null 2>&1; then
        report creusot UNAVAILABLE "cargo-creusot is not on PATH; the check did not run"; return 1
    fi
    # First line: "cargo-creusot <version>"; the version must equal the pin.
    local v
    v="$(cargo creusot version 2>/dev/null | sed -n '1s/^cargo-creusot //p')" || v=""
    if [ "$v" != "$CREUSOT_PIN" ]; then
        report creusot DRIFT "cargo creusot reports '${v:-no version}', pinned $CREUSOT_PIN"; return 1
    fi
}
verus_ok() {
    if ! command -v "$verus_bin" > /dev/null 2>&1; then
        report verus UNAVAILABLE "$verus_bin is not on PATH (set VERUS); the check did not run"; return 1
    fi
    # A line "  Version: <version>"; the version must equal the pin.
    local v
    v="$("$verus_bin" --version 2>/dev/null | sed -n 's/^ *Version: *//p' | head -n 1)" || v=""
    if [ "$v" != "$VERUS_PIN" ]; then
        report verus DRIFT "verus reports '${v:-no version}', pinned $VERUS_PIN"; return 1
    fi
}

# Each run prints its outcome: proved; rejected (the prover ran and found an
# unproved goal); or broken (a build, setup or tool failure, so nothing was
# checked). Only "rejected" counts as a prover catching a mutant.
creusot_outcome() {  # creusot_outcome <dir>
    (cd "$1" && cargo creusot > "$1/creusot.log" 2>&1) || true
    if grep -q '^Proved' "$1/creusot.log"; then echo proved
    elif grep -q 'unproved file' "$1/creusot.log"; then echo rejected
    else echo broken; fi
}
verus_outcome() {  # verus_outcome <dir>
    "$verus_bin" --crate-type=lib --triggers-mode silent "$1/verus/lib.rs" > "$1/verus.log" 2>&1 || true
    if grep -q 'verification results:: [0-9]* verified, 0 errors' "$1/verus.log"; then echo proved
    elif grep -q 'verification results:: [0-9]* verified, [1-9][0-9]* errors' "$1/verus.log"; then echo rejected
    else echo broken; fi
}

for leg in "${legs[@]}"; do
    case "$leg" in
        creusot)
            creusot_ok || continue
            copy_core "$work/creusot"
            if [ "$(creusot_outcome "$work/creusot")" = proved ]; then
                report creusot PASS "$(grep '^Proved' "$work/creusot/creusot.log")"
            else
                report creusot FAIL "unproved goals or a build error:"
                grep -v '^ *[0-9]*: \|^ *at ' "$work/creusot/creusot.log" | tail -n 30 | sed 's/^/         /'
            fi ;;
        verus)
            verus_ok || continue
            copy_core "$work/verus"
            if [ "$(verus_outcome "$work/verus")" = proved ]; then
                report verus PASS "$(grep -o 'verification results:: .*' "$work/verus/verus.log")"
            else
                report verus FAIL "verification errors:"
                tail -n 30 "$work/verus/verus.log" | sed 's/^/         /'
            fi ;;
        mirror)
            if ! command -v cargo > /dev/null 2>&1; then
                report mirror UNAVAILABLE "cargo is not on PATH; the check did not run"; continue
            fi
            copy_core "$work/mirror"
            if (cd "$work/mirror" && cargo test --quiet > "$work/mirror.log" 2>&1); then
                report mirror PASS "the Verus copy holds the shipped code; equivalence tests pass"
            else
                report mirror FAIL "cargo test failed:"
                tail -n 30 "$work/mirror.log" | sed 's/^/         /'
            fi ;;
        mutants)
            creusot_ok || continue
            verus_ok || continue
            # Mutant k replaces an executable line of the core (from[k]) with a
            # planted bug (to[k]). Both copies get the same change, so only the
            # proofs can catch it. Kept as two lists: the code holds `|`.
            from=(); to=()
            from+=('if v[i] == QUOTE || v[i] == NEWLINE {'); to+=('if v[i] == QUOTE {')
            from+=('if !((0x30 <= b && b <= 0x39) || (0x61 <= b && b <= 0x66)) {')
            to+=('if !((0x30 <= b && b <= 0x39) || (0x61 <= b && b <= 0x67)) {')
            from+=('if run >= 63 {'); to+=('if run >= 64 {')
            from+=('    dot && alpha'); to+=('    dot')
            from+=('if b == 0x2f || b == 0x3a || b == 0x3f {'); to+=('if b == 0x2f || b == 0x3a {')
            from+=('        } else if self.unavailable > 0 {'); to+=('        } else if self.present > 0 {')
            from+=('self.drift = bump(self.drift);'); to+=('self.unavailable = bump(self.unavailable);')
            from+=('if c == 0x20 || c == 0x09 || c == 0x0a || c == 0x0d {')
            to+=('if c == 0x20 || c == 0x09 || c == 0x0a || c == 0x0d || c == 0x2b {')
            from+=('} else if 0x41 <= b && b <= 0x46 {'); to+=('} else if 0x41 <= b && b <= 0x47 {')
            from+=('if 0xD800 <= hi && hi < 0xDC00 && 0xDC00 <= lo && lo < 0xE000 {')
            to+=('if 0xD800 <= hi && hi < 0xDC00 && 0xDC00 <= lo && lo <= 0xE000 {')
            from+=('    -9007199254740992 < n && n < 9007199254740992')
            to+=('    -9007199254740992 <= n && n < 9007199254740992')
            # Baseline: the unmodified core must prove in both provers, or no
            # rejection below means anything.
            copy_core "$work/baseline"
            bc="$(creusot_outcome "$work/baseline")"; bv="$(verus_outcome "$work/baseline")"
            if [ "$bc" != proved ] || [ "$bv" != proved ]; then
                report mutants FAIL "the unmodified core is not proved (creusot $bc, verus $bv); no mutant was run"
                continue
            fi
            total=${#from[@]}; by_creusot=0; by_verus=0; problems=""
            for k in "${!from[@]}"; do
                n=$((k + 1)); d="$work/mutant$n"; copy_core "$d"
                for f in "$d/src/lib.rs" "$d/verus/lib.rs"; do
                    FROM="${from[$k]}" TO="${to[$k]}" perl -0pi -e 's/\Q$ENV{FROM}\E/$ENV{TO}/' "$f"
                    if cmp -s "$f" "${f/$d/$core}"; then
                        report mutants FAIL "mutant $n does not apply to ${f#"$d"/}: ${from[$k]}"; continue 3
                    fi
                done
                c="$(creusot_outcome "$d")"; v="$(verus_outcome "$d")"
                if [ "$c" = rejected ]; then by_creusot=$((by_creusot + 1)); fi
                if [ "$v" = rejected ]; then by_verus=$((by_verus + 1)); fi
                if [ "$c" != rejected ] || [ "$v" != rejected ]; then
                    problems="$problems; mutant $n (${from[$k]}): creusot $c, verus $v"
                fi
                rm -rf "$d"
            done
            if [ -z "$problems" ]; then
                report mutants PASS "both provers prove the unmodified core; creusot rejected $by_creusot of $total mutants, verus $by_verus of $total"
            else
                report mutants FAIL "creusot rejected $by_creusot of $total mutants, verus $by_verus of $total$problems"
            fi ;;
    esac
done

if [ "$failed" -ne 0 ]; then exit 1; fi
if [ "$unavailable" -ne 0 ]; then exit 3; fi
exit 0
