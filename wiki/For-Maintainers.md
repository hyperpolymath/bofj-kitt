<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000020
parent: 019b0000-b0f1-8000-8000-000000000001
position: 2
kind: page
tags:
  - section
  - maintainers
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# For maintainers

## CI gates

- **Estate rules:** root-shape allowlist (`.machine_readable/root-allow.txt`), no `.md` under `docs/`, the `provers` engine's format, lints and unit tests, and the render drift check.
- **Proven:** the umbrella gate pinned in `.proven.toml` and `proven.yml`, with its stamped lock gate (`actions.lock`).
- **Proof check:** the template proof files, checked by Agda, Coq, Lean 4 and Idris2, plus an escape-hatch scan (`proof-check.yml`).
- **Rust proofs:** Creusot and Verus on `provers-core` (`rust-proofs.yml`). It runs on pull requests and pushes that touch the core, the engine, the proof script or the workflow. A weekly run and manual dispatch also run the mutants negative control.

A `proven / verdict` failure on a commit that a later push replaced is usually a cancelled run, not a real failure. Check that the run's other jobs read `cancelled`.

## The cloud environment

Never hand-edit a file under `tools/environments/rendered/`. Edit `tools/environments/environments.kyaml` or `tools/proof-toolchain/toolchain.kyaml`, then run `provers.sh render` and `render --check`. Only the owner applies the settings to the environment.

## Signing

The SessionStart hook configures commit signing in cloud sessions. `.claude/signing/mode` is `key` or `cert`. In `cert` mode commits fail until the owner issues a certificate. Runbook: `docs/practice/session-signing-certificates.adoc`.

## Mirrors

"Mirror to Git Forges" needs the forges' SSH private keys and `RADICLE_KEY` as repository secrets. Until the owner adds them, it fails on every push to `main`.

## Releases

The owner cuts and signs tags. The alpha is drafted in `docs/status/ALPHA-CHECKLIST.adoc` and `docs/status/ALPHA-RELEASE-NOTES.adoc`.

## The wiki

This wiki's source is `/wiki` in the repository, as BerryWiki Markdown pages. `/wiki` is on the root allowlist by the owner's decision of 2026-12-08. Each page starts with a hidden `<!-- berrywiki ... -->` block (`id`, `parent`, `position`, `kind`, `tags`); the `parent` ids form the tree rooted at [[Home]]. No sidebar generator is in this repository yet, so keep `_Sidebar.md` in step with the tree by hand.

To publish to the forge wiki (`bofj-kitt.wiki.git`, a separate repository):

```sh
git clone https://github.com/hyperpolymath/bofj-kitt.wiki.git
cp bofj-kitt/wiki/*.md bofj-kitt.wiki/
cd bofj-kitt.wiki && git add -A && git commit -m "docs(wiki): sync from /wiki" && git push
```
