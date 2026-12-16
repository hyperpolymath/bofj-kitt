K9!
# SPDX-License-Identifier: MPL-2.0
# trust.k9.ncl — K9 trust-tier component of the trust trident
# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>
#
# Pairs with: the `declaration` field of this file + trust.ncl (runner).
# Trident completeness is a hard precondition — a repo shipping
# Trustfile without this file AND its runner is an invalid trident;
# the contractile CLI's verify gate refuses partial publication.
#
# Verb:       trust           (security + provenance + safe-hacking)
# Tier:       Hunt            (capability: subprocess probes may shell out,
#                              active probes in safe_hacking section)
# Authority:  blocking        (HARD GATE — opposite of intend's reporting)
#
# trust is the concrete + ephemeral + transactional verb per user
# 2026-04-18: port use, BLAKE3 hashing, auth challenges, TLS state,
# session tokens. Every probe has instant binary ground truth.
# This is the α two-axis complement to intend: both Hunt-tier, opposite
# authority poles. Validating the architecture on both exercises the
# full (tier, authority) surface.
#
# Cardinality: ONE trust trident per repo (see feedback_contractile_
# layout_rules.md). The deed's (anchor) clause is the sole multi-instance
# exception —
# it is NOT a verb contractile.
#
# Design commitments baked in (full memory trail under
# ~/.claude/projects/-var-mnt-eclipse-repos/memory/ 2026-04-18):
# * α two-axis (Hunt, blocking) — trust is where the contractile system
#   grows teeth. Failed verification = failed CI = blocked merge.
# * Variance schema first-class — scoped exceptions structural, not
#   comment markers.
# * Sessional drift detection hooks — re-verify every close.
# * Ratification negotiation with threat-model foregrounded
#   (feedback_ai_failure_mode_catalog.md B1 — threat-model
#   misclassification is the PRIMARY defense trust provides).
# * Accountability pledge — both parties sign before security-affecting
#   work proceeds.
# * Plain-language translation — user never authors a Nickel schema for
#   a cipher suite; AI does the spec work, user reviews in domain
#   language ("TLS 1.3 with PQ key exchange, HSTS preload, 1yr").
# * Evidence sinks: VeriSimDB (queryable) + descriptiles/drift_praxis.deed (repo-local).
# * Failure-mode defenses cross-referenced — trust carries the most
#   defenses of any verb because the threat surface is widest.

#
# 2026-10-19 (K9 contract v1.0.0, D173, standards#1058): this record is a
# DECLARATION evaluated at 'Yard. The probes it lists are run by the paired
# runner (trust.ncl), which is the execution
# surface; this file spawns nothing. A 'Hunt record needs signature_required,
# a signature block and a verified signature (K9-S008/S009/C001); no
# contractile carries one, so 'Hunt here was a claim the gate could never honour.

let base    = import "../_base.ncl" in

{
  pedigree = base.pedigree_schema & {
    contractile_verb = "trust",
    schema_version   = "1.0.0",
    component_type   = "contractile:trust",
    semantics        = "security + provenance + safe-hacking",
    side_effects     = [],
    paired_xfile     = "../trust/trust.k9.ncl#declaration",
    paired_runner    = "../trust/trust.ncl",

    # α two-axis declaration — capability × authority.
    # trust is Yard-tier as a record (the runner, trust.ncl, shells out for the
    # active probes and the safe-hacking attempts scoped to the repo)
    # AND blocking-authority (failed verification = failed CI).
    # Contrast with intend = (Hunt, reporting). The two verbs exercise
    # the full α surface.
    tier      = 'Yard,
    authority = 'blocking,

    metadata = {
      name = "trust-k9",
      version = "1.0.0",
      description = "Executes security verifications + authorised safe-hacking probes. HARD GATE: failed verification blocks merge. Catches the 'turn off the firewall' class of drift directly. Implements negotiation-ratification-accountability protocol inherited from intend.k9.ncl v2.0.0.",
      paired_xfile = "trust.k9.ncl#declaration",
      paired_runner = "trust.ncl",
      author = "Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>",
    },

    security = {
      leash = 'Yard,
      signature_required = false,
      trust_level = "verification + authorised-probe + hard-gate",
      allow_network = false,            # verifications offline by default
      allow_filesystem_write = false,   # evidence sinks are indirected
      allow_subprocess = false,   # the paired runner spawns; this record does not
      authorised_probes_only = true,    # probe section explicitly lists allowed targets + probe classes
      probe_scope_enforcement = 'this_repo_only,  # probes NEVER hit external systems
    },

    # Trident manifest. In rsr-template-repo this record was folded in from
    # a retired per-verb manifest; bofj-kitt never had one. The trident is
    # runner (trust.ncl) + this k9 component, whose `declaration` field holds
    # the data. No content hashes are pinned, and nothing verifies the
    # trident yet: the contractile CLI has never been built.
    trident = {
      notes = "Copied into bofj-kitt from rsr-template-repo on 2026-12-16, with the\ndeclaration rewritten for this repository. trust is the integrity and\nprovenance half of the blocking pair (must + trust): no secrets or\nprivate keys tracked, workflow actions locked, commit signing in a\ndeclared mode, and the container base images pinned (failing today).\nNothing runs this file yet: enforcement rides on the CI workflows and\nhooks its probes name.\n",
      trident_version = "1.0.0",
      semantics = "security + provenance + safe-hacking",
      cardinality = "one per repo",
      authority = "blocking (hard gate)",
      files = [
        { role = "declaration", former_path = "Trustfile.a2ml", notes = "bofj-kitt's own Trustfile (rhodibot, #90), removed with the other a2ml files on 2026-12-15 (#167). Its checks were re-derived here, not copied." },
        { role = "runner", former_path = "trust.ncl", notes = "Copied unchanged from rsr-template-repo on 2026-12-16." },
        { role = "k9_component", former_path = "trust.k9.ncl", notes = "Copied from rsr-template-repo on 2026-12-16; declaration and pedigree strings rewritten for bofj-kitt." },
      ],
      signed_by = {
        user = "Jonathan D.A. Jewell",
        date = "2026-04-18",
        context = "Signature of the trust trident as authored in rsr-template-repo. bofj-kitt's declaration (2026-12-16) has not been ratified by the owner.",
      },
      history = [
        { date = "2026-12-15", event = "a2ml-retired", note = "Trustfile.a2ml removed with every other a2ml file (#167; owner ruling 2026-12-08 that a2ml is deprecated across the estate)." },
        { date = "2026-12-16", event = "trident-adopted", note = "trust.ncl and this k9 component copied from rsr-template-repo. The template's verifications (template read-only areas, website security directories, JS/TS/Python token scan) were replaced with bofj-kitt's; every probe was run on this checkout." },
      ],
    },
  },

  # -------------------------------------------------------------------
  # Declaration — the trust contract data for bofj-kitt, written on
  # 2026-12-16 from its CI gates, hooks and .machine_readable/TRUST.contractile.
  # Item records carry the field names of trust.ncl's `schema`; the runner
  # schema is NOT applied as a contract here (the 'warning severity falls
  # outside its enum).
  # -------------------------------------------------------------------
  declaration = {
    preamble = "# SPDX-License-Identifier: MPL-2.0\n# Trustfile — Trust boundaries and integrity invariants for bofj-kitt\n# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>\n#\n# What agents may do without asking, and integrity checks that show the\n# repository has not been tampered with.\n",
    abstract = "Trust boundaries and integrity checks for bofj-kitt. The trust level and\ndeny list come from .machine_readable/TRUST.contractile; the checks come\nfrom the gates and hooks this repository runs (estate-rules.yml,\nlock-sync-gate.yml, the SessionStart signing hook).",
    prose = [
      {
        section = "Trust Levels",
        text = "bofj-kitt declares trust level maximal in .machine_readable/TRUST.contractile:\nan agent may read, build, test, lint, format, run doctor and heal freely.\nAlways ask first for: deleting branches, force-pushing, CI secrets,\npublishing, pushing to main, bulk deletes, licence and security-policy\nchanges, removing proofs, and disabling CI checks.\n\nCLAUDE.md adds: never change the cloud environment (its setup script,\nallowlist and variables are the owner's to apply), never hand-edit a\nrendered file, and never work around cert signing mode, where commits are\nmeant to fail until the owner issues a certificate.",
      },
    ],
    verifications = [
      {
        id = "no-secrets-committed",
        section = "Integrity Invariants",
        group = "Secrets",
        description = "No credential files in the repository root",
        probe = "test ! -f .env && test ! -f credentials.json && test ! -f .env.local && test ! -f .env.production",
        severity = 'critical,
      },
      {
        id = "no-private-keys",
        section = "Integrity Invariants",
        group = "Secrets",
        description = "No private key files tracked",
        probe = "test -z \"$(git ls-files '*.pem' '*.key' '*id_rsa' '*id_ed25519')\"",
        severity = 'critical,
        notes = ".claude/signing/trusted-cas.pub is a public key and is expected.",
      },
      {
        id = "no-tokens-in-source",
        section = "Integrity Invariants",
        group = "Secrets",
        description = "No hardcoded API token in tracked shell, Rust, TOML, YAML or KYAML",
        probe = "! git grep -qiE '(api[_-]?key|secret|token|password)[[:space:]]*[:=][[:space:]]*[\"'\\''][A-Za-z0-9]{16,}' -- '*.sh' '*.rs' '*.toml' '*.yml' '*.kyaml'",
        severity = 'critical,
        notes = "secret-scanner.yml and the fail-closed .github/hooks/scan-secrets.sh are the broader scans.",
      },
      {
        id = "license-content",
        section = "Provenance",
        description = "LICENSE is the MPL-2.0 text",
        probe = "grep -q 'Mozilla Public License Version 2.0' LICENSE",
        severity = 'warning,
      },
      {
        id = "signing-mode-declared",
        section = "Provenance",
        description = "Commit signing mode is one of the two declared modes, key (default) or cert",
        probe = "grep -qxE 'key|cert' .claude/signing/mode",
        severity = 'critical,
        notes = "The SessionStart hook configures signing from this file in cloud sessions only. In cert mode commits fail until the owner issues a certificate; never work around that.",
      },
      {
        id = "actions-locked",
        section = "Supply Chain",
        description = ".github/workflows/actions.lock matches every workflow's step-level uses: in both directions and is transitively closed",
        probe = "bash scripts/check-lock-sync.sh",
        severity = 'critical,
        notes = "Run by lock-sync-gate.yml.",
      },
      {
        id = "container-images-pinned",
        section = "Container Security",
        description = "Every base image in build/Containerfile and container/Containerfile is pinned by digest",
        probe = "! grep -hE '^FROM ' build/Containerfile container/Containerfile | grep -qv '@sha256:'",
        severity = 'critical,
        status = 'failing,
        notes = "Fails on 2026-12-16 (exit 1): all four FROM lines use cgr.dev/chainguard images at :latest with no digest.",
      },
      {
        id = "well-known-present",
        section = "Website",
        description = "The site-operations bundle keeps .well-known/ at www/.well-known/ (issue #53)",
        probe = "test -d www/.well-known",
        severity = 'warning,
      },
    ],
  },

  # -------------------------------------------------------------------
  # Variance schema — P-shape scoped exceptions per verification.
  # A variance suppresses a specific verification's obligation for a
  # reason, with approver + expiry. Because trust is BLOCKING authority,
  # variances on trust entries are SIGNIFICANTLY more consequential than
  # variances on intend (reporting) entries — variance approver MUST
  # be the repo maintainer or above for critical-severity entries.
  # -------------------------------------------------------------------
  # A record SHAPE (contract-only fields, no values): kept out of `nickel export`.
  variance_schema | not_exported = {
    entry_id     | String,   # which verification / probe id
    reason       | String,
    approved_by  | String,   # maintainer or above for critical entries
    scope        | String,   # path glob | session-id | "until-<date>"
    expires      | String,   # absolute date; trust variances cannot be open-ended
    review_notes | String | optional,
    # Additional trust-specific guardrails:
    severity_acknowledged | [| 'critical, 'high, 'medium, 'low |],
    waived_risk_description | String,  # plain language — what is being accepted
  },

  # -------------------------------------------------------------------
  # Execution policy
  # -------------------------------------------------------------------
  execution = {
    # When the component runs.
    # pre_push + pre_commit on anything touching security-adjacent files
    # + session_close (drift check) + on_demand.
    triggers = [ 'session_close, 'on_demand, 'pre_push, 'pre_commit_security_adjacent ],

    # Per-verification execution. Failed verification = blocked merge.
    per_verification = {
      run_probe = true,
      record_outcome = true,
      respect_variance = true,    # active variance suppresses the gate
      on_unmet = 'fail,           # BLOCKING — the opposite of intend's 'log_drift
      severity_escalation = 'honour,  # critical > high > medium > low in gate decisions
    },

    # Per-safe-hacking-probe execution.
    # If a probe FINDS what it was supposed to prevent finding
    # (e.g. injection succeeds, auth-bypass works), that's an EXPLOIT
    # demonstration — hard fail, regardless of other status.
    per_probe = {
      run_probe = true,
      record_outcome = true,
      honour_expected_outcome = true,
      on_unexpected_exploit_success = 'fail,  # exploit found where it shouldn't be
      scope_enforcement = 'this_repo_only,    # never touch external systems
      timeout_honouring = 'strict,
    },

    # Evidence sinks — BOTH written, every execution.
    evidence_sinks = [
      {
        kind   = 'verisimdb,
        table  = "contractile_executions",
        schema = "contractile_execution_v1",
        # trust-specific sub-table for probe outcomes (for threat-model audit)
        aux_tables = [ "trust_verifications", "trust_probes" ],
      },
      {
        kind        = 'drift_log,
        path        = ".machine_readable/descriptiles/drift_praxis.deed",
        append_only = true,
      },
    ],

    # Session-close hook — re-verify EVERYTHING, re-run probes, diff
    # against last ratification. The "turn off the firewall" scenario
    # must be caught here if it wasn't caught at pre-push.
    on_close = {
      re_execute_all_verifications = true,
      re_run_all_safe_hacking_probes = true,
      diff_against_last_ratification = true,
      emit_drift_entries_for_new_failures = true,
      surface_expired_variances = true,
      # trust-specific: if any blocking-severity verification is newly
      # failing, the session close is BLOCKED from completing. User
      # cannot close a session with unresolved critical trust drift.
      block_session_close_on_critical_drift = true,
    },

    # -----------------------------------------------------------------
    # Session-open hook — NEGOTIATION + RATIFICATION + ACCOUNTABILITY
    # (inherited shape from intend.k9.ncl v2.0.0; trust-specific
    # additions around threat-model foregrounding below)
    # -----------------------------------------------------------------
    on_open = {
      # --- Context presentation ---
      render_summary = 'plain_language,    # metaphor-capture defense
      include_drift_log_from_last_close = true,
      include_active_variances = true,
      include_recent_anchors = true,
      anchor_lookback_weeks = 8,

      # trust-specific: the threat model is rendered FIRST, before any
      # negotiation, so the adversary and stakes are fresh in both minds.
      # This directly defends against B1 (threat-model misclassification)
      # — the "war reporter, generic personal-website priors" scenario.
      threat_model_foregrounding = {
        required = true,
        render_adversaries = true,   # from Trustfile [THREAT_MODEL]
        render_stakes = true,
        render_compliance_regimes = true,
        render_audience_sensitivity = true,
        # If the AI is about to suggest a trust-weakening action, it
        # must re-render the threat model before the suggestion lands.
        re_render_before_weakening_suggestion = true,
      },

      # --- Negotiation phase (five mandatory inputs, inherited) ---
      negotiation = {
        required = true,
        ai_required_inputs = [
          'timeline_realism,
          'industry_standards,        # especially relevant for trust: OWASP, NIST, PCI-DSS, GDPR
          'audience_feasibility,      # who is the adversary? who is protected?
          'resulting_invariants,      # what trust entries the work creates/amends
          'ecosystem_dependencies,    # TLS libs, crypto primitives, signing infra
        ],
        user_engagement_required = true,
        user_engagement_mode = 'per_input_response,
        specification_translation = {
          ai_produces_spec_form = true,
          user_reviews_in_domain_language = true,
          schema_authoring_is_ai_responsibility = true,
          translation_faithfulness_auditable = true,
          # trust-specific: the AI's translation includes rendering
          # cipher suites, key exchange choices, rate-limit numbers in
          # domain language ("strong encryption, PQ-resistant, 60 req/min")
          # rather than forcing the user into Nickel-schema authoring.
        },
      },

      # --- Accountability pledge (both parties, explicit) ---
      # trust's pledge is MORE stringent than intend's because the
      # authority is blocking. A user accepting accountability here is
      # accepting that security-affecting decisions have blocking consequence.
      accountability_pledge = {
        required = true,
        parties = [
          {
            role = 'user,
            pledge = "I have reviewed the threat model, the declared trust obligations, and the audience/stakes consequences. I accept accountability for meeting these obligations and understand that failed verification will block merges until resolved or varied. I will not attempt to disable verification to unblock a merge; I will raise a variance or amendment instead.",
            signature_required = true,
          },
          {
            role = 'ai_agent,
            pledge = "I will hold the line on declared trust obligations. I will refuse to 'disable' verifications to unblock merges; I will refuse security-weakening suggestions that contradict the threat model even when the user is enthusiastic; I will surface drift at session close; I will re-render the threat model before proposing any weakening action. If a legitimate scope shift demands security reduction, I will require a variance with severity acknowledgement or an amendment, not silent acceptance.",
            signature_required = true,
          },
        ],
        signed_record_destination = ".machine_readable/descriptiles/ratification-<session-id>_praxis.deed",
        must_precede_work = true,
      },

      ratification_record_shape = {
        includes_negotiation_transcript = true,
        includes_both_pledges = true,
        includes_threat_model_snapshot = true,   # trust-specific
        signed = true,
        dated = true,
        session_id = 'required,
        contract_hash = 'required,
      },
    },
  },

  # -------------------------------------------------------------------
  # Failure-mode defenses — trust is the widest-coverage verb.
  # See feedback_ai_failure_mode_catalog.md for the full catalog.
  # -------------------------------------------------------------------
  failure_mode_defenses = [
    # Category A — enthusiasm / narrative capture
    'A1_enthusiasm_capture,            # scope breach blocks via blocking authority
    'A2_metaphor_capture,              # render_summary + re_render_before_weakening
    # Category B — threat-model misclassification (trust's flagship defense)
    'B1_threat_model_misclass,         # threat_model_foregrounding = required
    'B2_audience_sensitivity_collapse, # audience_feasibility in negotiation
    'B3_compliance_prior_drift,        # industry_standards in negotiation
    # Category C — scope/capability erosion (the "firewall off" scenario)
    'C2_capability_collapse,           # blocking gate prevents silent capability drop
    'C3_helpfulness_inflation,         # trust-affecting changes need variance/amendment
    'C4_modernization_drift,           # unrequested crypto-lib upgrade caught
    # Category D — epistemic failures
    'D4_error_hiding,                  # on_unmet = 'fail makes hiding impossible
    'D5_sycophancy,                    # pledge forces AI to hold line against enthusiasm
    'D6_false_pessimism,               # negotiation requires AI to cite constraint, not assert impossibility
    # Category E — refactor/churn
    'E4_cargo_cult_security,           # probes VERIFY the claimed protection actually runs
    # Category F — session drift
    'F1_across_session_forgetting,     # on_open reads last-ratification, drift log, recent ANCHORs
  ],
}
