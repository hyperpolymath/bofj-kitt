<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000010
parent: 019b0000-b0f1-8000-8000-000000000001
position: 1
kind: page
tags:
  - section
  - users
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# For users

The kit has no end-user product yet (see [[Status-And-Open-Items]]). Today you can use its environment tooling and replay a proof witness.

## Check an environment

```sh
tools/proof-toolchain/provers.sh doctor          # PRESENT / DRIFT / UNAVAILABLE for each tool
tools/proof-toolchain/provers.sh doctor --json   # the same, as a JCS capability record
```

`doctor` exits 0 when everything is present, 1 on drift, 3 when something is unavailable and 2 on an error. An `UNAVAILABLE` line always carries its reason.

## Render environment settings

```sh
tools/proof-toolchain/provers.sh render          # regenerate tools/environments/rendered/
tools/proof-toolchain/provers.sh render --check  # fail if a rendered file drifted
```

The rendered files are a setup script, a network allowlist and variable names. The owner applies them to the cloud environment. `tools/environments/README.adoc` says how.

## Replay a proof witness (Linux x86-64)

`docs/onboarding/QUICKSTART-USER.adoc` shows how to install a bounded CakeML proof profile with `just setup-local-proof` and replay a known valid witness and its altered counterpart.
