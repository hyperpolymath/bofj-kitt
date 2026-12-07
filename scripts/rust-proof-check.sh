#!/usr/bin/env bash
# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath) <j.d.a.jewell@open.ac.uk>
#
# rust-proof-check.sh — check the proven core of the provers engine
# (tools/proof-toolchain/provers/core) with both Rust provers of the
# PROOF-POLICY Rust lane, Creusot and Verus. Both read the same source,
# src/lib.rs, which carries a Pearlite and a Verus contract set on one code.
#
#   rust-proof-check.sh LEG...
#   LEG: creusot | verus | equiv | mutants | certify | all
#
#   creusot  cargo creusot on src/lib.rs (Pearlite contracts; Why3 with
#            Alt-Ergo, Z3, CVC5 and CVC4 through why3find). It first replays
#            the committed certificates (core/why3find.proofs); if they do
#            not replay, a full search decides, and a pass says to certify
#   certify  search afresh and rewrite core/why3find.proofs (JCS), keeping
#            only certificates that replay in a clean copy
#   verus    verus on src/lib.rs (its verus_spec contracts)
#   equiv    cargo test: the core behaves as the engine code it replaced
#   mutants  negative control (full search, no certificates): each planted
#            bug in the shared code must make both provers fail (slow:
#            about a minute per mutant)
#   all      creusot verus equiv (not mutants)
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
        creusot|verus|equiv|mutants|certify) legs+=("$1"); shift ;;
        all) legs+=(creusot verus equiv); shift ;;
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
    cp -R "$core/Cargo.toml" "$core/src" "$core/tests" "$1/"
    # The engine's lock pins creusot-std and its macro dependencies.
    cp "$core/../Cargo.lock" "$1/"
    # why3find's project file: the Creusot package, the four solvers Creusot
    # installs, and the tactics and limits `cargo creusot init` writes.
    printf '%s\n' '{"depth":6,"drivers":[],"fast":0.2,"packages":["creusot"],"provers":["alt-ergo","z3","cvc5","cvc4"],"tactics":["compute_specified","split_vc"],"time":1,"warnoff":["unused_variable","axiom_abstract"]}' > "$1/why3find.json"
    # The committed proof certificates (why3find.proofs/, one JCS file per
    # function), which `cargo creusot --replay` checks without a search.
    if [ -d "$core/why3find.proofs" ]; then cp -R "$core/why3find.proofs" "$1/"; fi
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
creusot_outcome() {  # creusot_outcome <dir> [--replay]
    # --replay: re-run only the solver calls the certificates record.
    local d="$1"; shift
    (cd "$d" && cargo creusot "$@" > "$d/creusot.log" 2>&1) || true
    if grep -q '^Proved' "$d/creusot.log"; then echo proved
    elif grep -q 'unproved file' "$d/creusot.log"; then echo rejected
    else echo broken; fi
}
verus_outcome() {  # verus_outcome <dir>
    "$verus_bin" --crate-type=lib --triggers-mode silent "$1/src/lib.rs" > "$1/verus.log" 2>&1 || true
    if grep -q 'verification results:: [0-9]* verified, 0 errors' "$1/verus.log"; then echo proved
    elif grep -q 'verification results:: [0-9]* verified, [1-9][0-9]* errors' "$1/verus.log"; then echo rejected
    else echo broken; fi
}

for leg in "${legs[@]}"; do
    case "$leg" in
        creusot)
            creusot_ok || continue
            # Fast path: replay the committed certificates. Replay is not fully
            # deterministic (a goal a solver closed in the search can miss in
            # replay), so a miss is not a verdict: a full search decides.
            replay=none
            if [ -d "$core/why3find.proofs" ]; then
                copy_core "$work/replay"
                replay="$(creusot_outcome "$work/replay" --replay)"
            fi
            if [ "$replay" = proved ]; then
                report creusot PASS "certificates replayed: $(grep '^Proved' "$work/replay/creusot.log")"
                continue
            fi
            copy_core "$work/creusot"; rm -rf "$work/creusot/why3find.proofs"
            if [ "$(creusot_outcome "$work/creusot")" = proved ]; then
                note="full search: $(grep '^Proved' "$work/creusot/creusot.log")"
                if [ "$replay" != none ]; then
                    note="$note; the certificates did not replay ($replay), so run rust-proof-check.sh certify"
                    if [ -n "${GITHUB_ACTIONS:-}" ]; then
                        echo "::warning title=Creusot certificates::the committed certificates did not replay; the full search proved the core. Run scripts/rust-proof-check.sh certify."
                    fi
                fi
                report creusot PASS "$note"
            else
                report creusot FAIL "unproved goals or a build error:"
                grep -v '^ *[0-9]*: \|^ *at ' "$work/creusot/creusot.log" | tail -n 30 | sed 's/^/         /'
            fi ;;
        certify)
            creusot_ok || continue
            # Search afresh, keep the certificates only once they replay in a
            # clean copy (up to three searches), then store them JCS-canonical.
            kept=""
            for attempt in 1 2 3; do
                d="$work/certify$attempt"; copy_core "$d"; rm -rf "$d/why3find.proofs"
                [ "$(creusot_outcome "$d")" = proved ] || break
                # Canonicalise before the replay, so the files kept are the files
                # that replayed (and still JCS afterwards: replay does not write).
                r="$work/recheck$attempt"; copy_core "$r"; rm -rf "$r/why3find.proofs"
                cp -R "$d/why3find.proofs" "$r/"
                "$repo_root/tools/proof-toolchain/provers.sh" jcs "$r"/why3find.proofs/*.json
                if [ "$(creusot_outcome "$r" --replay)" = proved ] &&
                    "$repo_root/tools/proof-toolchain/provers.sh" jcs --check "$r"/why3find.proofs/*.json; then
                    kept="$r"; break
                fi
            done
            if [ -z "$kept" ]; then
                report certify FAIL "no search produced certificates that replay (or the search failed):"
                grep -v '^ *[0-9]*: \|^ *at ' "$d/creusot.log" | tail -n 20 | sed 's/^/         /'
                continue
            fi
            # Stage beside the committed set, then swap; the old set stays in
            # place until the new one is complete, and comes back on failure.
            new="$core/why3find.proofs.new"; old="$core/why3find.proofs.old"
            # A backup left by an interrupted run is the committed set: put it
            # back if the set is missing, and never delete it while both exist.
            if [ -d "$old" ]; then
                if [ ! -d "$core/why3find.proofs" ]; then
                    mv "$old" "$core/why3find.proofs" ||
                        { report certify FAIL "could not restore the backup $old"; continue; }
                else
                    report certify FAIL "both why3find.proofs and why3find.proofs.old exist (an interrupted certify); keep the right one by hand, then rerun"
                    continue
                fi
            fi
            rm -rf "$new"
            if ! cp -R "$kept/why3find.proofs" "$new"; then
                rm -rf "$new"
                report certify FAIL "could not stage the new certificates; the committed set is unchanged"
                continue
            fi
            if [ -d "$core/why3find.proofs" ] && ! mv "$core/why3find.proofs" "$old"; then
                rm -rf "$new"
                report certify FAIL "could not move the committed certificates aside; they are unchanged"
                continue
            fi
            if ! mv "$new" "$core/why3find.proofs"; then
                [ ! -d "$old" ] || mv "$old" "$core/why3find.proofs"
                rm -rf "$new"
                report certify FAIL "could not install the new certificates; the previous set is restored"
                continue
            fi
            rm -rf "$old"
            report certify PASS "$(find "$core/why3find.proofs" -name '*.json' | wc -l | tr -d ' ') certificates written to tools/proof-toolchain/provers/core/why3find.proofs (search $attempt; they replay)" ;;
        verus)
            verus_ok || continue
            copy_core "$work/verus"
            if [ "$(verus_outcome "$work/verus")" = proved ]; then
                report verus PASS "$(grep -o 'verification results:: .*' "$work/verus/verus.log")"
            else
                report verus FAIL "verification errors:"
                tail -n 30 "$work/verus/verus.log" | sed 's/^/         /'
            fi ;;
        equiv)
            if ! command -v cargo > /dev/null 2>&1; then
                report equiv UNAVAILABLE "cargo is not on PATH; the check did not run"; continue
            fi
            copy_core "$work/equiv"
            if (cd "$work/equiv" && cargo test --quiet > "$work/equiv.log" 2>&1); then
                report equiv PASS "the core behaves as the engine code it replaced (equivalence tests)"
            else
                report equiv FAIL "cargo test failed:"
                tail -n 30 "$work/equiv.log" | sed 's/^/         /'
            fi ;;
        mutants)
            creusot_ok || continue
            verus_ok || continue
            # Mutant k replaces an executable line of the core (from[k]) with a
            # planted bug (to[k]). Both provers read the changed file, so only the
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
            copy_core "$work/baseline"; rm -rf "$work/baseline/why3find.proofs"
            bc="$(creusot_outcome "$work/baseline")"; bv="$(verus_outcome "$work/baseline")"
            if [ "$bc" != proved ] || [ "$bv" != proved ]; then
                report mutants FAIL "the unmodified core is not proved (creusot $bc, verus $bv); no mutant was run"
                continue
            fi
            total=${#from[@]}; by_creusot=0; by_verus=0; problems=""
            for k in "${!from[@]}"; do
                n=$((k + 1)); d="$work/mutant$n"; copy_core "$d"; rm -rf "$d/why3find.proofs"
                for f in "$d/src/lib.rs"; do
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
