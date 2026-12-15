<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000002
parent: 019b0000-b0f1-8000-8000-000000000001
position: 90
kind: page
tags:
  - reference
  - glossary
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# Glossary

- **BoJ server**: the estate server that this kit will integrate with.
- **Capability record**: the JCS JSON that `provers.sh doctor --json` writes, recording what an environment has.
- **Census**: a count of proof obligations by status, always given with its denominator.
- **Creusot**: a Rust verifier using Pearlite contracts and Why3.
- **Equivalence test**: tests that the proven core gives the same results as the code it replaced.
- **JCS**: the JSON Canonicalization Scheme (RFC 8785).
- **KYAML**: the estate's restricted YAML dialect.
- **Mutants (negative control)**: deliberately broken copies of the core that the provers must reject.
- **PRESENT / DRIFT / UNAVAILABLE**: the only status words `doctor` reports.
- **provers-core**: the proven Rust core of the `provers` engine.
- **Verus**: a Rust verifier using SMT.
