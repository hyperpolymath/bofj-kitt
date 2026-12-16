K9!
# SPDX-License-Identifier: MPL-2.0
# dust.k9.ncl — K9 trust-tier component of the dust trident
# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>
#
# Pairs with: the `declaration` field of this file + dust.ncl (runner).
#
# Verb:       dust            (rollback / recovery / deprecation)
# Tier:       Yard            (audit + structural checks; destructive
#                              actions gated behind --apply flag +
#                              explicit per-item approval)
# Authority:  advisory        (continue-with-warnings)
#
# dust is the retirement + audit-trail verb. Rollback paths, deprecation
# markers, evidence-preservation semantics. Where bust declares
# "broken, don't run", dust declares "how to safely undo / retire / roll
# back". Complement to bust — bust marks the dead end, dust describes
# the exit ramp.
#
# Cardinality: ONE dust trident per repo.
#
# Failure-mode focus: dust is the audit-trail preservation verb —
# defends against E1 refactor stampede (check audit trail still
# intact) and against silent removal (anything removed must have a
# rollback path; anything retired must preserve the evidence of its
# previous existence).

#
# 2026-10-19 (K9 contract v1.0.0, D173, standards#1058): this record is a
# DECLARATION evaluated at 'Yard. The probes it lists are run by the paired
# runner (dust.ncl), which is the execution
# surface; this file spawns nothing. A 'Hunt record needs signature_required,
# a signature block and a verified signature (K9-S008/S009/C001); no
# contractile carries one, so 'Hunt here was a claim the gate could never honour.

let base    = import "../_base.ncl" in

{
  pedigree = base.pedigree_schema & {
    contractile_verb = "dust",
    schema_version   = "1.0.0",
    component_type   = "contractile:dust",
    semantics        = "rollback / recovery / deprecation / audit-trail preservation",
    side_effects     = [],
    paired_xfile     = "../dust/dust.k9.ncl#declaration",
    paired_runner    = "../dust/dust.ncl",

    tier      = 'Yard,
    authority = 'advisory,

    metadata = {
      name = "dust-k9",
      version = "1.0.0",
      description = "Rollback + deprecation + audit-trail runner. Sixth trident instance — completes the full verb set.",
      paired_xfile = "dust.k9.ncl#declaration",
      paired_runner = "dust.ncl",
      author = "Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>",
    },

    security = {
      leash = 'Yard,
      trust_level = "audit-trail verification + structural checks",
      allow_network = false,
      # dust is the verb that ACTUALLY wants filesystem write — to
      # execute declared rollback/removal — but only behind explicit
      # --apply flag + per-item approval. Default is dry-run.
      allow_filesystem_write_conditional = true,
      allow_subprocess = false,   # the paired runner spawns; this record does not
      destructive_action_gating = {
        default_mode = 'dry_run,
        requires_flag = "--apply",
        requires_per_item_approval = true,
        approval_mechanism = 'explicit_user_signature,
      },
    },

    # Trident manifest. In rsr-template-repo this record was folded in from
    # a retired per-verb manifest; bofj-kitt never had one. The trident is
    # runner (dust.ncl) + this k9 component, whose `declaration` field holds
    # the data. No content hashes are pinned, and nothing verifies the
    # trident yet: the contractile CLI has never been built.
    trident = {
      notes = "Copied into bofj-kitt from rsr-template-repo on 2026-12-16, with the\ndeclaration rewritten for this repository. dust records what has been\nretired and what is a candidate for removal, so nothing is removed\nsilently. For a candidate, the probe confirms it is still there to\nremove; for a removed item, it confirms it stays removed.\n",
      trident_version = "1.0.0",
      semantics = "rollback / recovery / deprecation / audit-trail preservation",
      cardinality = "one per repo",
      authority = "advisory (continue-with-warnings)",
      files = [
        { role = "declaration", former_path = "Dustfile.a2ml", notes = "bofj-kitt's own Dustfile (rhodibot, #90), removed with the other a2ml files on 2026-12-15 (#167). Its items were re-derived here, not copied." },
        { role = "runner", former_path = "dust.ncl", notes = "Copied unchanged from rsr-template-repo on 2026-12-16." },
        { role = "k9_component", former_path = "dust.k9.ncl", notes = "Copied from rsr-template-repo on 2026-12-16; declaration and pedigree strings rewritten for bofj-kitt." },
      ],
      signed_by = {
        user = "Jonathan D.A. Jewell",
        date = "2026-04-18",
        context = "Signature of the dust trident as authored in rsr-template-repo. bofj-kitt's declaration (2026-12-16) has not been ratified by the owner.",
      },
      history = [
        { date = "2026-12-15", event = "a2ml-retired", note = "Dustfile.a2ml removed with every other a2ml file (#167; owner ruling 2026-12-08 that a2ml is deprecated across the estate)." },
        { date = "2026-12-16", event = "trident-adopted", note = "dust.ncl and this k9 component copied from rsr-template-repo. The template's items (template-test artefacts, placeholders, a Justfile mirror, template references) were replaced with bofj-kitt's; every probe was run on this checkout." },
      ],
    },
  },

  # -------------------------------------------------------------------
  # Declaration — the dust contract data for bofj-kitt, written on
  # 2026-12-16 from ROADMAP.adoc, CLAUDE.md and root-allow.txt. Item
  # records carry the field names of dust.ncl's `schema` (plus `section`
  # and `severity`); the runner schema is NOT applied as a contract here.
  # -------------------------------------------------------------------
  declaration = {
    preamble = "# SPDX-License-Identifier: MPL-2.0\n# Dustfile — Cleanup and retirement contract for bofj-kitt\n# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>\n#\n# Paired runner: dust.ncl\n# Verb:          dust\n# Semantics:     What has been retired and what should be cleaned up.\n#                Housekeeping, not blockers. Nothing here is removed\n#                without the owner's approval.\n",
    abstract = "Retirement record and cleanup candidates for bofj-kitt. Two items are\nalready removed (the a2ml contractile declarations and the orphan bust\nrunner). The rest are candidates: generated or transitional files whose\nreplacement or removal is waiting on a decision or a pinned tool.",
    prose = [
    ],
    removal_candidates = [
      {
        id = "a2ml-contractile-declarations",
        section = "Retired",
        description = "No .a2ml (or older .contractile / .hs) declaration remains under contractiles/",
        target = ".machine_readable/contractiles/{must/Mustfile,trust/Trustfile,bust/Bustfile,dust/Dustfile}.a2ml",
        reason = "a2ml is deprecated across the estate (owner ruling 2026-12-08); the declarations now live in each <verb>.k9.ncl",
        probe = "test -z \"$(find .machine_readable/contractiles \\( -name '*.a2ml' -o -name '*.contractile' -o -name '*.hs' \\))\"",
        status = 'removed,
        approver = "owner (ruling 2026-12-08; removed in #167 on 2026-12-15)",
        severity = 'warning,
      },
      {
        id = "orphan-bust-runner",
        section = "Retired",
        description = "The earlier bust.ncl (paired with the removed Bustfile.a2ml, report_format \"a2ml\", importing a missing ../_base.ncl) is gone",
        target = ".machine_readable/contractiles/bust/bust.ncl (pre-2026-12-16 content)",
        reason = "No runner could load it; replaced by the rsr-template-repo runner",
        probe = "! grep -q 'a2ml' .machine_readable/contractiles/bust/bust.ncl",
        status = 'removed,
        approver = "owner (decision 2026-12-16 to adopt the template contractile set)",
        severity = 'info,
      },
      {
        id = "generated-contractile-just",
        section = "Stale Generated Files",
        description = "build/contractile.just was generated by `contractile gen-just` from the removed a2ml declarations",
        target = "build/contractile.just",
        reason = "Its source files are gone and the generator has never been built, so it cannot be regenerated. Its must-spdx-headers recipe is the fixed-glob `head -20` check, and dust-source-rollback runs `git checkout HEAD -- .`.",
        probe = "test -f build/contractile.just",
        status = 'declared,
        severity = 'warning,
        notes = "The root Justfile imports it with `import? \"build/contractile.just\"`, so removing it means editing the Justfile too.",
      },
      {
        id = "legacy-dot-contractile-files",
        section = "Stale Files",
        description = "The S-expression contractiles at .machine_readable/ (ADJUST, INTENT, MUST, TRUST .contractile) predate the k9 declarations",
        target = ".machine_readable/{ADJUST,INTENT,MUST,TRUST}.contractile",
        reason = "Superseded by contractiles/<verb>/<verb>.k9.ncl. INTENT.contractile still carries unfilled placeholder tokens (DEP1, CONSUMER1).",
        probe = "ls .machine_readable/*.contractile >/dev/null 2>&1",
        status = 'declared,
        severity = 'info,
        notes = "trust's Trust Levels prose and intend's purpose were taken from TRUST.contractile and INTENT.contractile; check nothing else is lost before removal.",
      },
      {
        id = "root-gitlab-ci",
        section = "Root Shape",
        description = ".gitlab-ci.yml sits at the root on the root-allow tolerated list",
        target = ".gitlab-ci.yml",
        reason = "root-allow.txt: relocate to ci/.gitlab-ci.yml after the GitLab project setting is updated",
        probe = "test -f .gitlab-ci.yml",
        status = 'declared,
        severity = 'info,
      },
      {
        id = "root-pre-commit-config",
        section = "Root Shape",
        description = ".pre-commit-config.yaml sits at the root on the root-allow tolerated list",
        target = ".pre-commit-config.yaml",
        reason = "root-allow.txt: relocate to ci/.pre-commit-config.yaml once the invocation pattern is decided",
        probe = "test -f .pre-commit-config.yaml",
        status = 'declared,
        severity = 'info,
      },
      {
        id = "transitional-kyaml-reader",
        section = "Transitional Code",
        description = "The Rust KYAML reader stands in for kyq",
        target = "tools/proof-toolchain/provers/src/kyaml.rs",
        reason = "CLAUDE.md: transitional until a pinned kyq passes its tests. kyq has no pinned release and reports UNAVAILABLE.",
        probe = "test -f tools/proof-toolchain/provers/src/kyaml.rs",
        status = 'declared,
        severity = 'info,
      },
      {
        id = "template-proofs",
        section = "Template Leftovers",
        description = "The generic template proofs under verification/ are not product proofs",
        target = "verification/proofs/",
        reason = "ROADMAP M4: replace them with product proofs. PROOF-STATUS: they prove nothing about this repository and are kept so the template proof gates have something to check.",
        probe = "test -d verification/proofs",
        status = 'declared,
        severity = 'info,
      },
      {
        id = "placeholder-fuzz-readme",
        section = "Template Leftovers",
        description = "tests/fuzz/ holds only a scaffold README (no fuzz harness is configured)",
        target = "tests/fuzz/README.adoc",
        reason = "ROADMAP M4: replace the placeholder fuzz README with a real harness",
        probe = "test -f tests/fuzz/README.adoc",
        status = 'declared,
        severity = 'info,
      },
    ],
  },

  # A record SHAPE (contract-only fields, no values): kept out of `nickel export`.
  variance_schema | not_exported = {
    entry_id     | String,
    reason       | String,
    approved_by  | String,
    scope        | String,
    expires      | String,
    review_notes | String | optional,
    rollback_path_preserved | Bool,    # dust-specific: did the variance preserve rollback?
  },

  execution = {
    triggers = [ 'session_close, 'on_demand ],

    per_retirement = {
      verify_rollback_path_documented = true,
      verify_audit_trail_preserved = true,
      respect_variance = true,
      on_rollback_path_missing = 'warn,          # advisory, not block
      on_audit_trail_broken = 'warn,             # advisory, not block
      # dust-specific: flag any retirement that has been requested but
      # lacks proper rollback documentation
      flag_unsafe_retirement = true,
    },

    evidence_sinks = [
      { kind = 'verisimdb, table = "contractile_executions",
        schema = "contractile_execution_v1",
        aux_tables = [ "dust_retirement_history" ] },
      { kind = 'drift_log, path = ".machine_readable/descriptiles/drift_praxis.deed",
        append_only = true },
    ],

    on_close = {
      re_verify_all_retirement_paths = true,
      diff_against_last_ratification = true,
      emit_drift_entries_for_missing_rollback = true,
      emit_drift_entries_for_broken_audit_trail = true,
      surface_expired_variances = true,
      block_session_close_on_any_drift = false,   # advisory
    },

    on_open = {
      render_summary = 'plain_language,
      include_drift_log_from_last_close = true,
      include_active_variances = true,
      include_recent_anchors = true,
      anchor_lookback_weeks = 8,

      negotiation = {
        required = true,
        ai_required_inputs = [
          'timeline_realism,
          'industry_standards,
          'audience_feasibility,
          'resulting_invariants,
          'ecosystem_dependencies,
        ],
        user_engagement_required = true,
        user_engagement_mode = 'per_input_response,
        specification_translation = {
          ai_produces_spec_form = true,
          user_reviews_in_domain_language = true,
          schema_authoring_is_ai_responsibility = true,
          translation_faithfulness_auditable = true,
        },
      },

      accountability_pledge = {
        required = true,
        parties = [
          {
            role = 'user,
            pledge = "I have reviewed the declared rollback paths and deprecation markers. I accept accountability for preserving audit trails when retiring code, and for ensuring every retired capability has a documented rollback path. I will not silently delete evidence of prior state.",
            signature_required = true,
          },
          {
            role = 'ai_agent,
            pledge = "I will verify audit-trail preservation in any retirement / rollback / deprecation I perform; I will refuse silent deletion of prior-state evidence; I will require rollback-path documentation before accepting a retirement request; I will operate in dry-run mode by default and require explicit --apply + per-item approval for destructive actions.",
            signature_required = true,
          },
        ],
        signed_record_destination = ".machine_readable/descriptiles/ratification-<session-id>_praxis.deed",
        must_precede_work = true,
      },

      ratification_record_shape = {
        includes_negotiation_transcript = true,
        includes_both_pledges = true,
        includes_retirement_schedule = true,
        signed = true,
        dated = true,
        session_id = 'required,
        contract_hash = 'required,
      },
    },
  },

  failure_mode_defenses = [
    'A1_enthusiasm_capture,
    'C2_capability_collapse,        # retirement without rollback path = capability collapse
    'D5_sycophancy,                 # AI won't agree to silent deletion
    'E1_refactor_stampede,          # audit trail preservation check
    'E2_cosmetic_churn,
    'F1_across_session_forgetting,  # retirement history tracked cross-session
  ],
}
