<!-- berrywiki
id: 019b0000-b0f1-8000-8000-000000000003
parent: 019b0000-b0f1-8000-8000-000000000001
position: 91
kind: page
tags:
  - status
-->
<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->

# Status and open items

Stage: pre-alpha, with no product code yet. The alpha is drafted but not tagged.

Open items, all the owner's:

1. Add the git forges' SSH keys and `RADICLE_KEY`, so mirroring stops failing.
2. Cut and sign `v0.3.0-alpha.1`, and decide what `release.yml` should do.
3. Answer the licence-metadata review thread on #159.
4. Remove the a2ml checks from the estate source (rsr-template-repo and the reusable workflows); this repository's a2ml files are gone (#167).
5. Review the six contractile declarations in `.machine_readable/contractiles/` (adopted from the template in #169). They are policy text written for this repository.
6. Pin the container images by digest, so the `container-images-pinned` check passes.

The contractile CLI has not been built yet, so nothing executes the declarations; the probes were run by hand.

The latest handover note is `docs/handover/2026-12-08.adoc`. The roadmap is `docs/status/ROADMAP.adoc`.
