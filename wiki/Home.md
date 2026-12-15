<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000001
parent: null
position: 0
kind: page
tags:
  - index
  - overview
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# bofj-kitt

bofj-kitt is the estate's shared developer-environment kit (the "SuperChainsaw") for the BoJ server. It is **pre-alpha**: there is no product code yet.

What exists and runs today is the environment tooling. It measures what an agent session can reach. It records what the session really has installed. It renders the environment settings the owner applies, so nobody writes them by hand. Its byte-level core, `provers-core`, is proven in Creusot and Verus, and CI re-proves it.

Pick the section for you:

- [[For-Users]]: what the kit does today and how to run it.
- [[For-Maintainers]]: CI gates, the environment, signing, mirrors.
- [[For-Developers]]: repository map, languages, tests.
- [[For-Theorists]]: the proof ledger, the Rust lane, reproducing proofs.
- [[Glossary]] and [[Status-And-Open-Items]].

Facts here must match `docs/status/PROOF-STATUS.adoc` and `CHANGELOG.adoc` on `main`. When they disagree, those files win and this wiki is fixed.
