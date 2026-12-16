K9!
# SPDX-License-Identifier: MPL-2.0
# adjust.k9.ncl — K9 trust-tier component of the adjust trident
# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>
#
# Pairs with: the `declaration` field of this file + adjust.ncl (runner).
#
# Verb:       adjust          (drift tolerances + corrective actions)
# Tier:       Yard            (validation with subprocess for measurement;
#                              no mutation beyond auto-fix where declared)
# Authority:  advisory        (continue-with-warnings; not blocking)
#
# adjust is the tolerance-band verb. Where must says "this MUST hold"
# and trust says "this MUST verify clean" (both binary), adjust says
# "drift ≤ X is acceptable; drift > X triggers action Y". Between them,
# adjust handles the subtle-drift territory that binary verbs can't.
#
# Cardinality: ONE adjust trident per repo.
#
# Failure-mode focus: adjust catches cumulative-small-drift patterns
# (E2 cosmetic churn accumulating into real regression, F2 context
# erosion causing gradual parameter drift). Where must flags "broken
# now", adjust flags "drifting toward broken".

#
# 2026-10-19 (K9 contract v1.0.0, D173, standards#1058): this record is a
# DECLARATION evaluated at 'Yard. The probes it lists are run by the paired
# runner (adjust.ncl), which is the execution
# surface; this file spawns nothing. A 'Hunt record needs signature_required,
# a signature block and a verified signature (K9-S008/S009/C001); no
# contractile carries one, so 'Hunt here was a claim the gate could never honour.

let base    = import "../_base.ncl" in

{
  pedigree = base.pedigree_schema & {
    contractile_verb = "adjust",
    schema_version   = "1.0.0",
    component_type   = "contractile:adjust",
    semantics        = "drift tolerances + corrective actions",
    side_effects     = [],
    paired_xfile     = "../adjust/adjust.k9.ncl#declaration",
    paired_runner    = "../adjust/adjust.ncl",

    tier      = 'Yard,
    authority = 'advisory,

    metadata = {
      name = "adjust-k9",
      version = "1.0.0",
      description = "Drift-tolerance + corrective-action runner. Fifth trident instance. First (Yard, advisory) authority pattern.",
      paired_xfile = "adjust.k9.ncl#declaration",
      paired_runner = "adjust.ncl",
      author = "Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>",
    },

    security = {
      leash = 'Yard,
      trust_level = "tolerance measurement + declared auto-fix",
      allow_network = false,
      allow_filesystem_write_conditional = true,  # auto_fix_when_available may edit
      allow_subprocess = false,   # the paired runner spawns; this record does not
      probe_scope = 'measurement_plus_declared_fix,
    },

    # Trident manifest. In rsr-template-repo this record was folded in from
    # a retired per-verb manifest; bofj-kitt never had one. The trident is
    # runner (adjust.ncl) + this k9 component, whose `declaration` field holds
    # the data. No content hashes are pinned, and nothing verifies the
    # trident yet: the contractile CLI has never been built.
    trident = {
      notes = "Copied into bofj-kitt from rsr-template-repo on 2026-12-16, with the\ndeclaration rewritten for this repository. adjust holds tolerance bands\nfor drift that is known and measured but not yet a hard gate: two of\nthem (SPDX headers, canonical JSON) are failing today and say by how\nmuch.\n",
      trident_version = "1.0.0",
      semantics = "drift tolerances + corrective actions",
      cardinality = "one per repo",
      authority = "advisory (continue-with-warnings)",
      files = [
      ],
      signed_by = {
        user = "Jonathan D.A. Jewell",
        date = "2026-04-18",
        context = "Signature of the adjust trident as authored in rsr-template-repo. bofj-kitt's declaration (2026-12-16) has not been ratified by the owner.",
      },
      history = [
        { date = "2026-12-16", event = "trident-adopted", note = "adjust.ncl and this k9 component copied from rsr-template-repo. The template's requirements (placeholder and template-version drift, template README and examples) were replaced with bofj-kitt's; every probe was run on this checkout." },
      ],
    },
  },

  # -------------------------------------------------------------------
  # Declaration — the adjust contract data for bofj-kitt, written on
  # 2026-12-16 from CLAUDE.md, root-allow.txt, ROADMAP.adoc and
  # measurements on this checkout. Item records carry the field names of
  # adjust.ncl's `schema` (plus `section`, `tolerance`, `corrective` and
  # `severity`); the runner schema is NOT applied as a contract here.
  # -------------------------------------------------------------------
  declaration = {
    preamble = "# SPDX-License-Identifier: MPL-2.0\n# Adjustfile — Drift-tolerance contract for bofj-kitt\n# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>\n#\n# Cumulative-drift catchment: tolerance bands + corrective actions.\n# Authority: advisory (Yard) — continue-with-warnings.\n# The contractile CLI (`adjust check`) has never been built; run each\n# probe by hand.\n",
    abstract = "Drift tolerances and corrective actions for bofj-kitt. Unlike must (hard\ngate), adjust tracks drift against a tolerance and names the correction.\nAdvisory: it warns, it does not block. Status is as measured on\n2026-12-16.",
    prose = [
    ],
    requirements = [
      {
        id = "spdx-header-coverage",
        section = "Licensing Drift",
        description = "Every tracked shell and Rust file carries an SPDX-License-Identifier header",
        tolerance = "0 tracked *.sh / *.rs files without SPDX-License-Identifier",
        corrective = "Add the MPL-2.0 SPDX header to each file the probe lists",
        probe = "test -z \"$(git ls-files '*.sh' '*.rs' | xargs grep -L 'SPDX-License-Identifier')\"",
        status = 'failing,
        severity = 'advisory,
        notes = "4 files missing on 2026-12-16: .machine_readable/scripts/forge/git-cleanup.sh, scripts/invariant-path.sh, session/dispatch.sh, session/local-hooks.sh.",
      },
      {
        id = "json-canonical-form",
        section = "Format Drift",
        description = "Every tracked .json is JCS-canonical with a final newline (CLAUDE.md)",
        tolerance = "0 tracked .json files that fail provers.sh jcs --check",
        corrective = "tools/proof-toolchain/provers.sh jcs FILE for each plain-JSON file; decide what to do with the JSONC devcontainer.json",
        probe = "git ls-files -z '*.json' | xargs -0 tools/proof-toolchain/provers.sh jcs --check",
        status = 'failing,
        severity = 'advisory,
        notes = "6 files fail on 2026-12-16: .github/label-classifier.json, .github/labels.json, .github/rulesets/Immutable-Tags.json, .github/rulesets/Optimus-Branch.json and examples/web-project-deno.json are not canonical; .devcontainer/devcontainer.json does not parse (it is JSONC with // comments). The gated subset passes (must: gated-json-canonical).",
      },
      {
        id = "doctor-no-drift",
        section = "Environment Drift",
        description = "provers.sh doctor reports no DRIFT and no error; UNAVAILABLE tools are named with a reason",
        tolerance = "0 DRIFT; doctor exit 0 or 3, never 1 or 2",
        corrective = "Re-pin the drifted tool in toolchain.kyaml, run provers.sh render, and apply the rendered setup (owner)",
        probe = "tools/proof-toolchain/provers.sh doctor >/dev/null; rc=$?; test $rc -eq 0 || test $rc -eq 3",
        status = 'verified,
        severity = 'advisory,
        notes = "Measured 2026-12-16 in an agent session: 7 present, 0 drift, 44 unavailable (exit 3). Never present an UNAVAILABLE tool as present.",
      },
      {
        id = "readme-census-matches-ledger",
        section = "Documentation Drift",
        description = "README states the same proof census as PROOF-STATUS (5 obligations, 4 PROVEN, 1 TESTED)",
        tolerance = "README and PROOF-STATUS agree",
        corrective = "Update README.adoc when docs/status/PROOF-STATUS.adoc changes the census",
        probe = "grep -q '5 obligations, 4' README.adoc && grep -qF 'Denominator: 5 obligations; 4 `PROVEN`, 1 `TESTED`.' docs/status/PROOF-STATUS.adoc",
        status = 'verified,
        severity = 'advisory,
      },
      {
        id = "markdown-only-where-allowed",
        section = "Documentation Drift",
        description = "Markdown is tracked only as the root shims (CLAUDE.md, CONTRIBUTING.md, SECURITY.md), under .github/ and in the wiki/ notebook",
        tolerance = "0 tracked .md files outside those places",
        corrective = "Convert the new file to AsciiDoc",
        probe = "test -z \"$(git ls-files '*.md' | grep -vE '^(CLAUDE|CONTRIBUTING|SECURITY)\\.md$|^\\.github/|^wiki/')\"",
        status = 'verified,
        severity = 'advisory,
        notes = "wiki/ is Markdown by owner decision (2026-12-08). Under docs/ the hard gate is must: no-md-under-docs.",
      },
      {
        id = "root-tolerated-entries",
        section = "Structural Drift",
        description = "The root-allow \"tolerated pending follow-up\" list only shrinks",
        tolerance = "No new entry under that heading in .machine_readable/root-allow.txt",
        corrective = "Move the entry to its target directory, or justify it as a permanent root entry",
        probe = "bash scripts/check-root-shape.sh .",
        status = 'partial,
        severity = 'advisory,
        notes = "On 2026-12-16 the heading lists .gitlab-ci.yml, .pre-commit-config.yaml, tools/ and wiki/ (wiki/ by owner decision). The probe only checks the allowlist is obeyed; it does not count that list.",
      },
      {
        id = "requires-initialisation-shrinks",
        section = "Structural Drift",
        description = "REQUIRES_INITIALISATION.adoc lists the tokens deliberately left unfilled; the list only shrinks",
        tolerance = "No token added; each removed when its true value exists (M2, M3 or an owner answer)",
        corrective = "Fill the token where its answer exists and remove it from the list",
        probe = "test -f REQUIRES_INITIALISATION.adoc",
        status = 'partial,
        severity = 'advisory,
        notes = "The file stays until those answers exist (owner ruling 2026-09-18). The probe checks only that the record is present.",
      },
      {
        id = "prover-pins",
        section = "Proof Drift",
        description = "Creusot and Verus match the pins in scripts/rust-proof-check.sh exactly; a proof by another version is not the pinned evidence",
        tolerance = "0 version drift; certificates replay",
        corrective = "Re-pin deliberately, then re-certify with scripts/rust-proof-check.sh certify; never weaken a contract or add admit/assume",
        probe = "bash scripts/rust-proof-check.sh creusot",
        status = 'partial,
        severity = 'advisory,
        notes = "2026-12-16: creusot PASS (13 certificate files replayed, exit 0); verus not checked here (UNAVAILABLE, not on PATH). rust-proofs.yml checks both.",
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
    # adjust-specific: which tolerance band the variance widens
    tolerance_band_widened | String,
    widened_to_value | String,
  },

  execution = {
    triggers = [ 'session_close, 'on_demand, 'pre_push ],

    per_tolerance = {
      measure_drift = true,
      record_outcome = true,
      respect_variance = true,
      # adjust-specific authority: tolerance exceeded → warn, try
      # auto-fix if declared, then continue. Never blocks.
      on_exceeded = 'warn_and_attempt_fix,
      on_auto_fix_applied = 'record_and_continue,
      on_auto_fix_unavailable = 'record_as_advisory_drift,
      # Cumulative-drift detection (adjust's specialty)
      track_drift_trend_over_sessions = true,
      flag_accelerating_drift = true,
    },

    evidence_sinks = [
      { kind = 'verisimdb, table = "contractile_executions",
        schema = "contractile_execution_v1",
        aux_tables = [ "adjust_drift_history" ] },
      { kind = 'drift_log, path = ".machine_readable/descriptiles/drift_praxis.deed",
        append_only = true },
    ],

    on_close = {
      re_measure_all_tolerances = true,
      diff_against_last_ratification = true,
      emit_drift_entries_for_tolerance_exceeded = true,
      surface_expired_variances = true,
      surface_accelerating_drift = true,
      # adjust is advisory — does NOT block session close.
      block_session_close_on_any_drift = false,
    },

    on_open = {
      render_summary = 'plain_language,
      include_drift_log_from_last_close = true,
      include_active_variances = true,
      include_recent_anchors = true,
      anchor_lookback_weeks = 8,
      include_tolerance_trend_summary = true,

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
            pledge = "I have reviewed the tolerance bands and corrective actions. I accept accountability for reviewing drift warnings rather than muting them, and for re-tuning tolerances via amendment when the intended operating envelope changes.",
            signature_required = true,
          },
          {
            role = 'ai_agent,
            pledge = "I will surface tolerance breaches and accelerating-drift patterns at session close; I will propose corrective actions rather than widening tolerances silently; I will require amendment for legitimate tolerance re-tuning, not quiet band-widening.",
            signature_required = true,
          },
        ],
        signed_record_destination = ".machine_readable/descriptiles/ratification-<session-id>_praxis.deed",
        must_precede_work = true,
      },

      ratification_record_shape = {
        includes_negotiation_transcript = true,
        includes_both_pledges = true,
        includes_tolerance_bands_snapshot = true,
        signed = true,
        dated = true,
        session_id = 'required,
        contract_hash = 'required,
      },
    },
  },

  failure_mode_defenses = [
    'A1_enthusiasm_capture,
    'C3_helpfulness_inflation,      # helpful additions surfaced if they widen tolerances silently
    'C4_modernization_drift,
    'E2_cosmetic_churn,             # adjust tracks cumulative churn
    'F2_context_window_erosion,     # parameter drift across sessions detected
  ],
}
