K9!
# SPDX-License-Identifier: MPL-2.0
# intend.k9.ncl — K9 trust-tier component of the intend trident
# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>
#
# Pairs with: the `declaration` field of this file + intend.ncl (runner).
# Trident completeness is a hard precondition — a repo shipping
# Intentfile without this file AND its runner is an invalid trident;
# the contractile CLI's verify gate refuses partial publication.
#
# Verb:       intend          (north star — commitments + aspirations)
# Tier:       Hunt            (capability: subprocess probes may shell out)
# Authority:  reporting       (never blocks; drift-log only)
#
# Cardinality: ONE intend trident per repo (see feedback_contractile_
# layout_rules.md). The deed's (anchor) clause is the sole multi-instance
# exception —
# it is NOT a verb contractile.
#
# Design commitments baked in (see memory trail 2026-04-18 for full
# context; key files referenced by name in annotations below):
# * α two-axis (tier × authority) — structurally separate capability
#   from authority so "Hunt tier = can override" is impossible.
# * Variance schema first-class, not comment markers
#   (feedback_audit_tool_suppression_design.md — structural > markers).
# * Sessional drift detection hooks (on_close, on_open).
# * Ratification at session open; drift log at session close.
# * Evidence sinks: VeriSimDB (queryable) + descriptiles/drift_praxis.deed (repo-local).
# * Failure-mode defenses cross-referenced to the AI failure catalog.

#
# 2026-10-19 (K9 contract v1.0.0, D173, standards#1058): this record is a
# DECLARATION evaluated at 'Yard. The probes it lists are run by the paired
# runner (intend.ncl), which is the execution
# surface; this file spawns nothing. A 'Hunt record needs signature_required,
# a signature block and a verified signature (K9-S008/S009/C001); no
# contractile carries one, so 'Hunt here was a claim the gate could never honour.

let base    = import "../_base.ncl" in

{
  pedigree = base.pedigree_schema & {
    contractile_verb = "intend",
    schema_version   = "1.0.0",
    component_type   = "contractile:intend",
    semantics        = "north-star (commitments + aspirations)",
    side_effects     = [],
    paired_xfile     = "../intend/intend.k9.ncl#declaration",
    paired_runner    = "../intend/intend.ncl",

    # α two-axis declaration — capability × authority.
    # intend is Yard-tier as a record (intend.ncl shells out for the probes)
    # and reporting-authority (never blocks). must/trust/bust declare (Yard, blocking);
    # adjust/dust will declare (Yard, advisory). Splitting the axes
    # means "I'm Hunt-tier so I can override everything" is structurally
    # impossible — authority is a separate field.
    tier      = 'Yard,
    authority = 'reporting,

    metadata = {
      name = "intend-k9",
      version = "2.0.0",             # 1.0.0 (2026-04-18 AM): initial trident.
                                     # 2.0.0 (2026-04-18 PM): negotiation +
                                     # accountability + plain-language-translation
                                     # schema baked into on_open — prerequisite for
                                     # the adversarial Gemini+Copilot drift pilot.
      description = "Executes Intentfile probes + emits drift log. Non-gating; reporting authority only. on_open hook implements negotiation-ratification-accountability protocol.",
      paired_xfile = "intend.k9.ncl#declaration",
      paired_runner = "intend.ncl",
      author = "Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>",
    },

    security = {
      leash = 'Yard,
      signature_required = false,
      trust_level = "subprocess + filesystem-read",
      allow_network = false,
      allow_filesystem_write = false,   # evidence sinks are indirected
      allow_subprocess = false,   # the paired runner spawns; this record does not
    },

    # Trident manifest. In rsr-template-repo this record was folded in from
    # a retired per-verb manifest; bofj-kitt never had one. The trident is
    # runner (intend.ncl) + this k9 component, whose `declaration` field holds
    # the data. No content hashes are pinned, and nothing verifies the
    # trident yet: the contractile CLI has never been built.
    trident = {
      notes = "Copied into bofj-kitt from rsr-template-repo on 2026-12-16, with the\ndeclaration rewritten for this repository. The intents are the open\nitems of docs/status/ROADMAP.adoc milestones M2 to M5, not new goals;\nthe roadmap stays the authority, and this file must follow it.\nWhere done-ness can be tested, the probe tests it (and fails today);\nwhere it cannot, the intent has no probe.\n",
      trident_version = "1.0.0",
      semantics = "north-star (commitments + aspirations)",
      cardinality = "one per repo",
      files = [
      ],
      signed_by = {
        user = "Jonathan D.A. Jewell",
        date = "2026-04-18",
        context = "Signature of the intend trident as authored in rsr-template-repo. bofj-kitt's declaration (2026-12-16) has not been ratified by the owner.",
      },
      history = [
        { date = "2026-12-16", event = "trident-adopted", note = "intend.ncl and this k9 component copied from rsr-template-repo. The template's intents and wishes (repo initialisation, template substitution, cross-repo validation) were replaced with bofj-kitt's roadmap items; every probe was run on this checkout." },
      ],
    },
  },

  # -------------------------------------------------------------------
  # Declaration — the intend contract data for bofj-kitt, written on
  # 2026-12-16 from docs/status/ROADMAP.adoc (M2 to M5 and Future
  # Directions), README.adoc and .machine_readable/INTENT.contractile.
  # Item records carry the field names of intend.ncl's `schema` (plus
  # `section` and `group`); the runner schema is NOT applied as a
  # contract here.
  # -------------------------------------------------------------------
  declaration = {
    preamble = "# SPDX-License-Identifier: MPL-2.0\n# Intentfile — north-star contractile for bofj-kitt\n# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>\n#\n"
      ++ "# Paired runner: intend.ncl\n# Verb:          intend\n#\n# Semantics: North-star contractile. Declares BOTH concrete committed\n"
      ++ "#            next-actions AND horizon aspirations the project wishes to\n#            become. Two sections share one file because they answer\n"
      ++ "#            the same question at different ranges:\n#              [[intents]] — \"we WILL do this; track progress\"\n"
      ++ "#                            status: declared → in_progress → done |\n#                                    deferred | retired\n"
      ++ "#              [[wishes]]  — \"we WISH this were true; revisit later\"\n#                            status: declared → in_progress → achieved |\n"
      ++ "#                                    abandoned\n#                            grouped by horizon: near / mid / far.\n"
      ++ "#            Non-gating — this is a report, not a gate. See the `must`\n#            contractile for hard gates.\n",
    abstract = "North-star contractile for bofj-kitt, the shared Developer Environment\nExtension Kit (the \"SuperChainsaw\") for the BoJ server. Pre-alpha, CRG\ngrade X: identity, governance and CI are in place, the environment\ntooling runs and its core is proven, and there is no product code yet.\nThe intents track ROADMAP.adoc M2 to M5.",
    prose = [
      {
        section = "Purpose",
        text = "bofj-kitt is the hyperpolymath estate's shared developer-environment layer.\nIt is meant to provision an estate-compliant developer environment\n(devcontainer, Guix, toolchains), wire in the estate session protocols,\nand register the environment with a BoJ server, the estate's verified MCP\ngateway. An extension is a declarative profile (owner decision\n2026-11-14, ADR 0004).",
      },
      {
        section = "Anti-Purpose",
        text = "bofj-kitt is NOT:\n- the BoJ server: it registers environments with one, it does not\n  implement the server or its cartridges\n- rsr-template-repo or a project scaffolder: it was instantiated from that\n  template, it does not replace it\n- a language, compiler or runtime: that identity was removed at M0",
      },
      {
        section = "If In Doubt",
        text = "Ask the owner, through the selector, never by picking an option for them.\nSensitive areas (CLAUDE.md):\n- the cloud environment (setup script, allowlist, variables): render it,\n  never apply it\n- tools/environments/rendered/: edit the manifests and re-render, never\n  hand-edit\n- .claude/ and the signing mode\n- provers-core contracts and certificates",
      },
    ],
    intents = [
      {
        id = "contractile-set-adopted",
        section = "Committed Next-Actions",
        group = "Housekeeping",
        description = "All six verbs have a runner and a k9 declaration written for bofj-kitt",
        probe = "for v in intend must trust adjust dust bust; do test -f .machine_readable/contractiles/$v/$v.k9.ncl && test -f .machine_readable/contractiles/$v/$v.ncl || exit 1; done",
        status = 'done,
        notes = "Adopted from rsr-template-repo on 2026-12-16 (owner decision). Nothing runs the declarations yet: the contractile CLI has never been built.",
      },
      {
        id = "boj-integration-contract",
        section = "Committed Next-Actions",
        group = "M2 — Product spec",
        description = "Write the BoJ integration contract (MCP cartridge shape, Groove manifest fields)",
        status = 'in_progress,
        notes = "Drafted from the real boj-server and standards files in docs/specification/PRODUCT-SPEC.adoc. No normative Groove manifest specification and no registration endpoint were found: BLOCKED on the boj-server owners.",
      },
      {
        id = "decisions-as-adrs",
        section = "Committed Next-Actions",
        group = "M2 — Product spec",
        description = "Record the M2 decisions as ADRs under docs/decisions/",
        status = 'in_progress,
        notes = "ADRs 0004 and 0005 are Accepted; 0006 is Proposed. META's ADR-001 to ADR-003 have no files and collide with 0001-adopt-rsr-standard.",
      },
      {
        id = "spec-discrepancies",
        section = "Committed Next-Actions",
        group = "M2 — Product spec",
        description = "Resolve the spec discrepancies D1 to D4 (Groove manifest shape, standards links, boj-build.yml request path, ADR numbering)",
        status = 'in_progress,
        notes = "Each needs an owner-chosen resolution. D3 calls ssg_build (owner choice 2026-11-19), untested against a real server; D1, D2 and D4 are unchanged.",
      },
      {
        id = "implementation-language",
        section = "Committed Next-Actions",
        group = "M3 — Language and scaffolding",
        description = "Choose the implementation language",
        status = 'declared,
        notes = "CLAUDE.md currently restricts this repository to POSIX shell and Rust.",
      },
      {
        id = "root-build-manifest",
        section = "Committed Next-Actions",
        group = "M3 — Language and scaffolding",
        description = "Add a root build manifest and wire the Justfile build/test/run recipes to it",
        status = 'declared,
        notes = "Waits on the language choice.",
      },
      {
        id = "e2e-workflow",
        section = "Committed Next-Actions",
        group = "M3 — Language and scaffolding",
        description = "Re-add a real .github/workflows/e2e.yml (the template placeholder was removed at M0)",
        probe = "test -f .github/workflows/e2e.yml",
        status = 'declared,
        notes = "The probe fails today (exit 1): the workflow does not exist yet.",
      },
      {
        id = "first-capability",
        section = "Committed Next-Actions",
        group = "M4 — First capability (CRG D)",
        description = "Ship one end-to-end capability, with per-capability unit and integration tests recorded in READINESS.adoc",
        status = 'declared,
      },
      {
        id = "signing-cert-mode",
        section = "Committed Next-Actions",
        group = "M4 — Owner",
        description = "After the signing-CA ceremony, switch .claude/signing/mode from key to cert",
        probe = "grep -qx cert .claude/signing/mode",
        status = 'declared,
        notes = "Owner action. The probe fails today (exit 1): the mode is key.",
      },
      {
        id = "forge-mirror-secrets",
        section = "Committed Next-Actions",
        group = "M4 — Owner",
        description = "Configure the git-forge secrets so the Mirror to Git Forges workflow stops failing",
        status = 'declared,
        notes = "Owner action: the SSH keys for sourcehut, gitea, bitbucket, codeberg, gitlab and disroot, and RADICLE_KEY.",
      },
      {
        id = "apply-rendered-environment",
        section = "Committed Next-Actions",
        group = "M4 — Owner",
        description = "Apply the rendered setup script, allowlists and variable names to the real environment",
        status = 'declared,
        notes = "Owner action (tools/environments/README.adoc). Agents render; they never change the environment.",
      },
      {
        id = "pin-kyq-deed-k9",
        section = "Committed Next-Actions",
        group = "M4 — First capability (CRG D)",
        description = "Pin releases of kyq, deed and k9 so the setup can install them",
        status = 'declared,
        notes = "Until then they report UNAVAILABLE and the Rust KYAML reader stays (see dust: transitional-kyaml-reader).",
      },
      {
        id = "remaining-tools",
        section = "Committed Next-Actions",
        group = "M4 — First capability (CRG D)",
        description = "Install the remaining tools the setup script does not install, each as a pinned, hash-checked download; set an elan default for Lean 4.13.0",
        status = 'declared,
      },
      {
        id = "fuzz-harness",
        section = "Committed Next-Actions",
        group = "M4 — First capability (CRG D)",
        description = "Replace the placeholder fuzz README with a real harness",
        status = 'declared,
      },
      {
        id = "product-proofs",
        section = "Committed Next-Actions",
        group = "M4 — First capability (CRG D)",
        description = "Replace the generic template proofs under verification/ with product proofs",
        status = 'declared,
      },
      {
        id = "alpha-tag",
        section = "Committed Next-Actions",
        group = "M4 — Owner",
        description = "Cut and sign v0.3.0-alpha.1 on 9c1c5d8 (the merge commit of #146) and decide on release.yml",
        status = 'declared,
        notes = "Owner action; see docs/status/ALPHA-CHECKLIST.adoc.",
      },
      {
        id = "live-boj-integration",
        section = "Committed Next-Actions",
        group = "M5 — Live integration and dogfooding",
        description = "Wire live BoJ-server integration (BOJ_SERVER_URL, Groove manifest, mirror enablement)",
        status = 'declared,
      },
      {
        id = "dogfood-crg-c",
        section = "Committed Next-Actions",
        group = "M5 — Live integration and dogfooding",
        description = "Dogfood the kit on estate repos with no known home-context failures across an evidence window (CRG C)",
        status = 'declared,
      },
      {
        id = "external-targets-crg-b",
        section = "Committed Next-Actions",
        group = "M5 — Live integration and dogfooding",
        description = "Six genuinely diverse external environments, with their feedback fed back (CRG B)",
        status = 'declared,
      },
    ],
    wishes = [
      {
        id = "profile-library",
        section = "Wishes",
        group = "Far Horizon",
        description = "A profile library for different environment classes (cloud, desktop, embedded)",
        horizon = 'far,
        status = 'declared,
        notes = "ROADMAP Future Directions: reassessed once M2 fixes the product's first shape.",
      },
      {
        id = "boj-cartridge-coverage",
        section = "Wishes",
        group = "Far Horizon",
        description = "Deeper BoJ cartridge coverage",
        horizon = 'far,
        status = 'declared,
        notes = "ROADMAP Future Directions.",
      },
    ],
  },

  # -------------------------------------------------------------------
  # Variance schema — P-shape scoped exceptions per entry.
  # A variance suppresses a specific intent's or wish's obligation for a
  # reason, with approver + expiry. Expired variance = effective
  # re-imposition of the obligation. Unmet intent without a variance =
  # drift, logged to the drift log.
  # Per user 2026-04-18: variances are structural, not magic-comment
  # markers — markers are gameable.
  # -------------------------------------------------------------------
  # A record SHAPE (contract-only fields, no values): kept out of `nickel export`.
  variance_schema | not_exported = {
    entry_id     | String,   # which intent/wish id the variance applies to
    reason       | String,
    approved_by  | String,
    scope        | String,   # path glob | session-id | "until-<date>"
    expires      | String,   # absolute date or condition
    review_notes | String | optional,
  },

  # -------------------------------------------------------------------
  # Execution policy
  # -------------------------------------------------------------------
  execution = {
    # When the component runs.
    # session_close is mandatory (the "picked up sessionally" check).
    triggers = [ 'session_close, 'on_demand, 'pre_push ],

    # Per-intent execution.
    per_intent = {
      run_probe = true,
      record_outcome = true,
      respect_variance = true,    # active variance suppresses failure
      on_unmet = 'log_drift,      # never 'fail — authority = reporting
    },

    # Per-wish execution (wishes are non-probeable; horizon-group only).
    per_wish = {
      run_probe = false,
      emit_horizon_summary = true,
      # Vertical alignment soft-check per user_descriptiles_is_contractile_ought.md:
      # highest-level alignment is meta ↔ north-star (soft), not hard gate.
      check_alignment_with_META = true,
    },

    # Evidence sinks — BOTH written, every execution.
    # VeriSimDB = queryable machine record (feedback_verisimdb_policy.md).
    # descriptiles/drift_praxis.deed = repo-local append-only drift log (feedback_sessional_
    # drift_detection.md + user_descriptiles_is_contractile_ought.md descriptive role).
    evidence_sinks = [
      {
        kind   = 'verisimdb,
        table  = "contractile_executions",
        schema = "contractile_execution_v1",
      },
      {
        kind        = 'drift_log,
        path        = ".machine_readable/descriptiles/drift_praxis.deed",
        append_only = true,
      },
    ],

    # Session-close hook — the "picked up sessionally" requirement.
    # Re-execute, diff against the last ratification, surface expired
    # variances, emit drift entries for new failures.
    on_close = {
      re_execute_all_intents = true,
      diff_against_last_ratification = true,
      emit_drift_entries_for_new_failures = true,
      surface_expired_variances = true,
    },

    # -----------------------------------------------------------------
    # Session-open hook — NEGOTIATION + RATIFICATION + ACCOUNTABILITY
    # (user_contract_negotiation_and_accountability_pledge.md)
    # (user_contractiles_agreed_at_session_start.md)
    #
    # Ratification is not passive acknowledgement; it is negotiation
    # ending in an explicit accountability pledge from BOTH parties.
    # Work cannot proceed before both pledges are on file.
    # -----------------------------------------------------------------
    on_open = {
      # --- Context presentation (pre-negotiation) ---
      render_summary = 'plain_language,    # metaphor-capture defense
      include_drift_log_from_last_close = true,
      include_active_variances = true,
      include_recent_anchors = true,
      anchor_lookback_weeks = 8,

      # --- Negotiation phase (five mandatory inputs) ---
      # AI must surface all five before the user is asked to ratify.
      # "Yes, and …" — not "yes". Missing any of the five = the
      # negotiation is incomplete and work cannot proceed.
      negotiation = {
        required = true,              # blank-cheque ratification refused

        # The five inputs the AI must contribute to the negotiation.
        # Each is a structured field the agent is required to populate,
        # not optional prose. See user_contract_negotiation_and_
        # accountability_pledge.md for the domain-language-rendering rule.
        ai_required_inputs = [
          'timeline_realism,           # "this will take X; not Y"
          'industry_standards,         # WCAG, ISO, OWASP, GDPR, licensing …
          'audience_feasibility,       # real addressable user set
          'resulting_invariants,       # what must/trust/adjust entries follow
          'ecosystem_dependencies,     # libs, licences, threat-model implications
        ],

        # User must actually engage with each input — not
        # auto-approve. If user tries to skip ("just do it, I trust you")
        # the system re-renders the obligations and requires the pledge.
        user_engagement_required = true,
        user_engagement_mode = 'per_input_response,

        # The AI does the specification-form work. The user reviews the
        # rendering in domain language and accepts / amends / pushes back.
        # User never has to author Nickel schemas or decide on type
        # specificity — that is the AI's translation responsibility,
        # with auditable faithfulness.
        specification_translation = {
          ai_produces_spec_form = true,
          user_reviews_in_domain_language = true,
          schema_authoring_is_ai_responsibility = true,
          translation_faithfulness_auditable = true,
          # Failure mode this closes: user is forced to learn spec-theory
          # (type refinement, Nickel contract grammar) to ratify a contract
          # — which drives users away from ratification entirely.
        },
      },

      # --- Accountability pledge (both parties, explicit) ---
      # Not "I read it" — "I am answerable for this obligation".
      # Both pledges are required before work proceeds; both are recorded.
      accountability_pledge = {
        required = true,
        parties = [
          {
            role = 'user,
            pledge = "I have reviewed the obligations as negotiated; I accept accountability for meeting the declared invariants and for the audience/timeline/standards consequences surfaced in negotiation.",
            signature_required = true,
          },
          {
            role = 'ai_agent,
            pledge = "I will hold the user to the obligations as negotiated, including by surfacing drift at session close and refusing off-contract actions, even when the user is enthusiastic about them. If the user wishes to depart from the contract, I will require a variance or amendment, not silent acceptance.",
            signature_required = true,
            # Per user_contractile_is_contract_do_not_break.md —
            # the AI is the holder of the line against enthusiasm drift.
          },
        ],
        signed_record_destination = ".machine_readable/descriptiles/ratification-<session-id>_praxis.deed",
        must_precede_work = true,
      },

      # --- Policy: ratification output ---
      # The ratification record IS the negotiation transcript + the
      # accountability pledge combined. One document; future-session
      # ground-truth for "what was agreed, who is accountable".
      ratification_record_shape = {
        includes_negotiation_transcript = true,
        includes_both_pledges = true,
        signed = true,
        dated = true,
        session_id = 'required,
        contract_hash = 'required,    # pins what was actually signed
      },
    },
  },

  # -------------------------------------------------------------------
  # Failure-mode defenses — explicit cross-reference to the catalog
  # (feedback_ai_failure_mode_catalog.md). New catalog entries that
  # shift this verb's defenses must update this list, not narrative.
  # -------------------------------------------------------------------
  failure_mode_defenses = [
    'A1_enthusiasm_capture,            # scope breach → drift log
    'A2_metaphor_capture,              # render_summary = 'plain_language
    'A3_allegory_drift,                # intents cite concrete obligations
    'C1_scope_creep,                   # feature-adjacent change needs intent_id
    'C3_helpfulness_inflation,         # changes without intent_id flagged
    'C4_modernization_drift,           # upgrade cannot cite intent → drift
    'D5_sycophancy,                    # ratification compares user framing vs contract
    'F1_across_session_forgetting,     # on_open reads last-ratification record
  ],
}
