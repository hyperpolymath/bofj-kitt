<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000040
parent: 019b0000-b0f1-8000-8000-000000000001
position: 4
kind: page
tags:
  - section
  - theorists
  - proofs
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# For theorists

## The ledger

`docs/status/PROOF-STATUS.adoc` is normative. It uses the estate PROOF-POLICY's closed vocabulary (`PROVEN`, `PROVEN-WITH-AXIOMS`, `TESTED`, `ASSUMED`, `OPEN`) and assigns no Proof Witness Grade.

Census: 5 obligations, 4 `PROVEN`, 1 `TESTED`.

- **R1** Bash quoting (`sh_quote`): the accepted values, and that bash reads the quoted form back as the value.
- **R2** Input validators: `is_hex64`, `is_hostname` (byte by byte, label lengths through a recursive `label_run`), `url_host_end`.
- **R3** Doctor status and exit mapping, including counter saturation.
- **R4** The KYAML lexical layer: whitespace and comments, `\u` escapes, surrogate pairs, the I-JSON integer range.
- **R5** The KYAML reader's recursive descent: `TESTED` only, and transitional until a pinned kyq replaces it.

R1 to R4 are `PROVEN` in both Creusot (Pearlite contracts) and Verus, from one source. The 12 executable functions are proven in both: Creusot reports `Proved (13 files)`, Verus `24 verified, 0 errors`.

## Evidence

- CI receipts on `main` (`rust-proofs.yml`), with exact prover pins.
- Creusot certificates (`why3find`) are committed and replayed. A replay miss falls back to a full search, which decides.
- An equivalence test shows the core behaves as the engine code it replaced.
- The negative control plants 11 bugs, and each prover rejects all 11. It runs weekly in CI.

## Reproducing

```sh
scripts/rust-proof-check.sh all       # creusot, verus, equiv
scripts/rust-proof-check.sh mutants   # the negative control
```

Install the provers at the pinned versions. The script refuses any other version.
