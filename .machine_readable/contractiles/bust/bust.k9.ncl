K9!
# SPDX-License-Identifier: MPL-2.0
# bust.k9.ncl — K9 trust-tier component of the bust trident
# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>
#
# Pairs with: the `declaration` field of this file + bust.ncl (runner).
#
# Verb:       bust            (hard-stop / expiry / "must-not-run")
# Tier:       Hunt-read-only  (subprocess probes for expiry/state checks)
# Authority:  blocking        (HARD GATE on declared broken states)
#
# bust is the "this is broken, this has expired, this must not run"
# declarative surface. Where must asserts invariants that must hold,
# bust asserts failure states that must not be re-entered. Complement
# to must: together they bound the "acceptable operating state" from
# above (must) and below (bust).
#
# Cardinality: ONE bust trident per repo.
#
# Failure-mode focus: bust catches deprecated-path-still-called
# patterns (C2 capability collapse attempts where an AI reintroduces
# retired code), expiry-exceeded state (certificates / tokens / grants
# past their expiry), and the "it works, ship it" pattern where a
# caller silently starts using a must-not-run API.

#
# 2026-10-19 (K9 contract v1.0.0, D173, standards#1058): this record is a
# DECLARATION evaluated at 'Yard. The probes it lists are run by the paired
# runner (bust.ncl), which is the execution
# surface; this file spawns nothing. A 'Hunt record needs signature_required,
# a signature block and a verified signature (K9-S008/S009/C001); no
# contractile carries one, so 'Hunt here was a claim the gate could never honour.

let base    = import "../_base.ncl" in

{
  pedigree = base.pedigree_schema & {
    contractile_verb = "bust",
    schema_version   = "1.0.0",
    component_type   = "contractile:bust",
    semantics        = "hard-stop / expiry / must-not-run declarations",
    side_effects     = [],
    paired_xfile     = "../bust/bust.k9.ncl#declaration",
    paired_runner    = "../bust/bust.ncl",

    tier      = 'Yard,
    authority = 'blocking,

    metadata = {
      name = "bust-k9",
      version = "1.0.0",
      description = "Hard-stop / expiry / must-not-run gate. Fourth trident instance. Completes the blocking-authority triple (must + trust + bust).",
      paired_xfile = "bust.k9.ncl#declaration",
      paired_runner = "bust.ncl",
      author = "Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>",
    },

    security = {
      leash = 'Yard,
      signature_required = false,
      trust_level = "read-only expiry + state-check with subprocess",
      allow_network = false,
      allow_filesystem_write = false,
      allow_subprocess = false,   # the paired runner spawns; this record does not
      probe_scope = 'read_only,
    },

    # Trident manifest. In rsr-template-repo this record was folded in from
    # a retired per-verb manifest; bofj-kitt never had one. The trident is
    # runner (bust.ncl) + this k9 component, whose `declaration` field holds
    # the data. No content hashes are pinned, and nothing verifies the
    # trident yet: the contractile CLI has never been built.
    trident = {
      notes = "Copied into bofj-kitt from rsr-template-repo on 2026-12-16, with the\ndeclaration rewritten for this repository. Completes the blocking triple\n(must + trust + bust). Each failure mode below is drilled by a self-test\nthat plants the failure in a temporary copy and requires the gate to\ncatch it; the recovery probe is the gate on the real tree.\n",
      trident_version = "1.0.0",
      semantics = "hard-stop / expiry / must-not-run declarations",
      cardinality = "one per repo",
      authority = "blocking (hard gate)",
      files = [
        { role = "declaration", former_path = "Bustfile.a2ml", notes = "bofj-kitt's own Bustfile (rhodibot, #90): submodule-pointer rollback scenarios for a meta-repo. bofj-kitt has no submodules, so none were carried over. Removed 2026-12-15 (#167)." },
        { role = "runner", former_path = "bust.ncl", notes = "The earlier bust.ncl paired with Bustfile.a2ml, named report_format \"a2ml\" and imported a ../_base.ncl that did not exist. Replaced on 2026-12-16 by the rsr-template-repo runner, unchanged." },
        { role = "k9_component", former_path = "bust.k9.ncl", notes = "Copied from rsr-template-repo on 2026-12-16; declaration and pedigree strings rewritten for bofj-kitt." },
      ],
      signed_by = {
        user = "Jonathan D.A. Jewell",
        date = "2026-04-18",
        context = "Signature of the bust trident as authored in rsr-template-repo. bofj-kitt's declaration (2026-12-16) has not been ratified by the owner.",
      },
      history = [
        { date = "2026-12-15", event = "a2ml-retired", note = "Bustfile.a2ml removed with every other a2ml file (#167; owner ruling 2026-12-08 that a2ml is deprecated across the estate). The orphan bust.ncl was left behind." },
        { date = "2026-12-16", event = "trident-adopted", note = "_base.ncl, bust.ncl and this k9 component copied from rsr-template-repo (owner decision 2026-12-16), replacing the orphan runner. The template's failure modes (template substitution, cross-repo sync drift) were replaced with bofj-kitt's; every probe was run on this checkout." },
      ],
    },
  },

  # -------------------------------------------------------------------
  # Declaration — the bust contract data for bofj-kitt, written on
  # 2026-12-16 from the self-tests estate-rules.yml and rust-proofs.yml
  # run. Item records carry the field names of bust.ncl's `schema`; the
  # runner schema is NOT applied as a contract here (the classes below
  # fall outside its enum).
  # -------------------------------------------------------------------
  declaration = {
    preamble = "# SPDX-License-Identifier: MPL-2.0\n# Bustfile — failure mode contractile for bofj-kitt\n# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>\n#\n# Paired runner: bust.ncl\n# Verb:          bust\n# Semantics:     Every declared failure mode must have a working recovery path\n#                that has been exercised. Status moves:\n#                  declared → drilled (probe run) → verified (recovery confirmed)\n#                  or → failing (recovery broken)\n#\n# The contractile CLI (`contractile bust drill`) has never been built; the\n# probes below are the self-tests and gates CI runs.\n",
    abstract = "Bustfile for bofj-kitt. Lists what must not come back or run unsigned:\nretired a2ml files, hand-edited rendered environment files, unsigned\ncommits after a refused certificate request, weakened provers-core\ncontracts, and malformed k9 declarations. Each has a drill that plants\nthe failure and a gate that shows the tree is clean.",
    prose = [
    ],
    failure_modes = [
      {
        id = "a2ml-reintroduced",
        section = "Failure Modes",
        class = 'deprecated_reintroduction,
        description = "A .a2ml file comes back (tracked, upper-case or untracked) after the 2026-12-08 deprecation",
        injection_probe = "bash tests/workflows/check_no_a2ml_test.sh",
        recovery_probe = "bash scripts/check-no-a2ml.sh .",
        expected_recovery_time_seconds = 5,
        status = 'verified,
        notes = "Drilled 2026-12-16: both probes exit 0. The self-test plants .a2ml files in temporary copies and requires check-no-a2ml.sh to fail on each. Both run in estate-rules.yml.",
      },
      {
        id = "rendered-settings-hand-edited",
        section = "Failure Modes",
        class = 'drift,
        description = "A file under tools/environments/rendered/ is hand-edited or left stale instead of re-rendered from the manifests",
        injection_probe = "bash tests/provers_test.sh",
        recovery_probe = "tools/proof-toolchain/provers.sh render --check",
        expected_recovery_time_seconds = 10,
        status = 'verified,
        notes = "Drilled 2026-12-16: both probes exit 0. The test checks that render --check catches drift and stale files both ways. Recovery is provers.sh render after editing environments.kyaml or toolchain.kyaml.",
      },
      {
        id = "unsigned-after-refused-cert",
        section = "Failure Modes",
        class = 'signing,
        description = "A refused cert-signing request (no CA key listed, no identity) leaves commits unsigned instead of failing",
        injection_probe = "bash tests/session_signing_cert_test.sh",
        recovery_probe = "grep -qxE 'key|cert' .claude/signing/mode",
        expected_recovery_time_seconds = 5,
        status = 'verified,
        notes = "Drilled 2026-12-16: both probes exit 0. cert-signing.sh request locks git before any check that can exit, and the test fails on the old script. The recovery probe only shows the mode is a declared one; real recovery in cert mode is the owner issuing a certificate.",
      },
      {
        id = "proof-contract-weakened",
        section = "Failure Modes",
        class = 'proof_regression,
        description = "A bug planted in provers-core is not rejected by both provers (a weakened contract would let it through)",
        injection_probe = "bash scripts/rust-proof-check.sh mutants",
        recovery_probe = "bash scripts/rust-proof-check.sh creusot equiv",
        expected_recovery_time_seconds = 900,
        status = 'declared,
        notes = "Not drilled in the session that wrote this: the mutants leg exits 3 (Verus UNAVAILABLE, not on PATH). The recovery probe exits 0 (about 95 s). rust-proofs.yml runs mutants weekly and on dispatch; receipts on 2026-12-13 and 2026-12-14 show 11 of 11 rejected by each prover.",
      },
      {
        id = "malformed-k9-declaration",
        section = "Failure Modes",
        class = 'contractile_format,
        description = "A k9 declaration loses its K9! line, pedigree, security level or SPDX header",
        injection_probe = "bash tests/workflows/validate_k9_test.sh",
        recovery_probe = "INPUT_PATH=.machine_readable/contractiles bash .github/hooks/validate-k9.sh",
        expected_recovery_time_seconds = 5,
        status = 'verified,
        notes = "Drilled 2026-12-16: both probes exit 0. dogfood-gate.yml runs validate-k9.sh on every *.k9.ncl; the self-test is not run by CI. Every k9.ncl here must also typecheck with nickel after its K9! line is stripped.",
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
    severity_acknowledged | [| 'critical, 'high, 'medium |],
    waived_consequence_description | String,
  },

  execution = {
    triggers = [ 'session_close, 'on_demand, 'pre_push, 'pre_merge ],

    per_hard_stop = {
      run_probe = true,
      record_outcome = true,
      respect_variance = true,
      on_triggered = 'fail,        # BLOCKING — bust condition hit = block
      severity_escalation = 'honour,
      # bust-specific: detect re-introduction of deprecated calls
      flag_deprecated_reintroduction = true,
    },

    evidence_sinks = [
      { kind = 'verisimdb, table = "contractile_executions",
        schema = "contractile_execution_v1",
        aux_tables = [ "bust_triggers_history" ] },
      { kind = 'drift_log, path = ".machine_readable/descriptiles/drift_praxis.deed",
        append_only = true },
    ],

    on_close = {
      re_execute_all_hard_stops = true,
      diff_against_last_ratification = true,
      emit_drift_entries_for_new_triggers = true,
      surface_expired_variances = true,
      block_session_close_on_critical_bust = true,
    },

    on_open = {
      render_summary = 'plain_language,
      include_drift_log_from_last_close = true,
      include_active_variances = true,
      include_recent_anchors = true,
      anchor_lookback_weeks = 8,
      include_silent_regressions = true,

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
            pledge = "I have reviewed the declared hard-stop / expiry / must-not-run conditions. I accept accountability for not calling into must-not-run code paths, not ignoring expired tokens/grants, and not silently reintroducing deprecated patterns. I will raise a variance with severity acknowledgement if an exception is needed.",
            signature_required = true,
          },
          {
            role = 'ai_agent,
            pledge = "I will refuse suggestions that reintroduce must-not-run patterns; I will surface bust triggers at session close; I will require variance-with-severity for any legitimate reintroduction of a deprecated path rather than silently allowing it.",
            signature_required = true,
          },
        ],
        signed_record_destination = ".machine_readable/descriptiles/ratification-<session-id>_praxis.deed",
        must_precede_work = true,
      },

      ratification_record_shape = {
        includes_negotiation_transcript = true,
        includes_both_pledges = true,
        signed = true,
        dated = true,
        session_id = 'required,
        contract_hash = 'required,
      },
    },
  },

  failure_mode_defenses = [
    'A1_enthusiasm_capture,
    'C2_capability_collapse,       # prevents reintroduction of retired capability
    'C4_modernization_drift,       # bust prevents silent re-adoption of deprecated libs
    'D4_error_hiding,
    'E1_refactor_stampede,         # refactor that reintroduces deprecated path caught
    'F1_across_session_forgetting, # bust triggers persist across sessions
  ],
}
