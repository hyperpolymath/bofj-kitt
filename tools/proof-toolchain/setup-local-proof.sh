#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell (hyperpolymath)
set -eu

fail() { printf '%s\n' "$*" >&2; exit 1; }

[ "$#" -eq 1 ] || fail "usage: sh $0 ABSOLUTE_NEW_PREFIX"
case "$1" in
    /*) ;;
    *) fail "Choose an absolute installation prefix." ;;
esac
[ "$(uname -s):$(uname -m)" = "Linux:x86_64" ] || fail "Local proof setup supports Linux x86-64."
for tool in git make cc sha256sum sed cmp env timeout mktemp mkdir mv cp rm chmod realpath dirname tee; do
    command -v "$tool" >/dev/null 2>&1 || fail "UNAVAILABLE: required tool $tool"
done

repo_dir=$(cd "$(dirname "$0")/../.." && pwd)
kit_commit=$(git -C "$repo_dir" rev-parse HEAD)
prefix=$(realpath -m -- "$1")
[ ! -e "$prefix" ] && [ ! -L "$prefix" ] || fail "Prefix already exists: $prefix"
parent=$(dirname "$prefix")
mkdir -p -- "$parent"
work=$(mktemp -d -- "$parent/.bofj-proof-setup.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM

checker_commit=033aad53d1733bd4b8ca41cf6f1b5fb5d84f8de2
checker_source=https://github.com/tanyongkiam/cake_lpr.git
source_dir="$work/cake_lpr"
bundle="$work/local-proof"
git init --quiet "$source_dir"
git -C "$source_dir" fetch --quiet --depth=1 "$checker_source" "$checker_commit"
git -C "$source_dir" checkout --quiet --detach FETCH_HEAD
[ "$(git -C "$source_dir" rev-parse HEAD)" = "$checker_commit" ] ||
    fail "Checker source revision differs from $checker_commit."
(
    cd "$source_dir"
    sha256sum --check --strict cake_lpr.sha256
    make CC=cc
)

mkdir -p "$bundle"/bin "$bundle"/share
cp "$source_dir/cake_lpr" "$bundle/bin/cake_lpr"
cp "$repo_dir/tools/proof-toolchain/replay-local-proof.sh" "$bundle/bin/bofj-proof-replay"
chmod 755 "$bundle/bin/cake_lpr" "$bundle/bin/bofj-proof-replay"
cp "$source_dir/example.cnf" "$source_dir/example.lpr" "$source_dir/LICENSE" "$bundle/share/"
sed '$d' "$source_dir/example.lpr" > "$bundle/share/altered.lpr"
{
    printf 'checker_source=%s\nchecker_commit=%s\n' "$checker_source" "$checker_commit"
    printf 'kit_base_commit=%s\nplatform=Linux:x86_64\n' "$kit_commit"
    printf 'compiler=%s\n' "$(cc --version | sed -n '1p')"
} > "$bundle/share/profile.txt"
(
    cd "$bundle"
    sha256sum bin/cake_lpr bin/bofj-proof-replay share/example.cnf share/example.lpr \
        share/altered.lpr share/LICENSE share/profile.txt > share/SHA256SUMS
)

# Publish only a complete installation, without replacing an existing prefix.
mv -T --no-clobber -- "$bundle" "$prefix"
[ ! -e "$bundle" ] || fail "Prefix was created during setup: $prefix"
printf 'Installed local proof profile at %s\n' "$prefix"
