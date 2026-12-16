K9!
# SPDX-License-Identifier: MPL-2.0
# must.k9.ncl — K9 trust-tier component of the must trident
# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>
#
# Pairs with: the `declaration` field of this file + must.ncl (runner).
# Trident completeness is a hard precondition — a repo shipping
# Mustfile without this file AND its runner is an invalid trident;
# the contractile CLI's verify gate refuses partial publication.
#
# Verb:       must            (invariant assertion — release-blocking)
# Tier:       Hunt-read-only  (capability: subprocess probes shell out
#                              for grep/test/file-check; no mutation;
#                              no network; no write)
# Authority:  blocking        (HARD GATE — the canonical gating verb)
#
# must is the concrete + persistent verb — release-blocking invariants
# that must hold. Complement to trust (concrete + ephemeral). Together
# must + trust form the blocking-authority pair in the contractile set.
#
# Cardinality: ONE must trident per repo.
#
# Failure-mode focus: must is the primary catchment for subtle
# invariant-erosion drift. Where trust catches "turn off the firewall"
# (outrageous), must catches "this file that was required is now
# missing" / "this forbidden pattern has reappeared" / "this schema
# version regressed" (subtle). Key defense against A5 (commercial
# fabrication of success "facts" — invariants ground truth against
# marketing copy) and D1 (lore fabrication about what the repo contains).

#
# 2026-10-19 (K9 contract v1.0.0, D173, standards#1058): this record is a
# DECLARATION evaluated at 'Yard. The probes it lists are run by the paired
# runner (must.ncl), which is the execution
# surface; this file spawns nothing. A 'Hunt record needs signature_required,
# a signature block and a verified signature (K9-S008/S009/C001); no
# contractile carries one, so 'Hunt here was a claim the gate could never honour.

let base    = import "../_base.ncl" in

{
  pedigree = base.pedigree_schema & {
    contractile_verb = "must",
    schema_version   = "1.0.0",
    component_type   = "contractile:must",
    semantics        = "invariant assertion — release-blocking",
    side_effects     = [],
    paired_xfile     = "../must/must.k9.ncl#declaration",
    paired_runner    = "../must/must.ncl",

    # α two-axis: Yard tier (the runner shells out for grep/test/etc.;
    # this record only declares) and read-only operations. Blocking authority because
    # must is the canonical gating verb.
    tier      = 'Yard,
    authority = 'blocking,

    metadata = {
      name = "must-k9",
      version = "1.0.0",
      description = "Evaluates release-blocking invariants as a hard gate. Third trident instance. Complements trust (ephemeral blocking) with persistent invariant blocking.",
      paired_xfile = "must.k9.ncl#declaration",
      paired_runner = "must.ncl",
      author = "Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>",
    },

    security = {
      leash = 'Yard,
      signature_required = false,
      trust_level = "read-only invariant verification with subprocess",
      allow_network = false,
      allow_filesystem_write = false,
      allow_subprocess = false,   # the paired runner spawns; this record does not
      probe_scope = 'read_only,              # must probes NEVER mutate
      probe_kinds_allowed = [
        'file_existence,
        'pattern_presence,
        'pattern_absence,
        'schema_match,
        'version_equality,
        'count_threshold,
      ],
      probe_kinds_denied = [
        'network_call,
        'filesystem_mutation,
        'external_api,
        'exploit_attempt,          # that's trust's safe_hacking territory
      ],
    },

    # Trident manifest. In rsr-template-repo this record was folded in from
    # a retired per-verb manifest; bofj-kitt never had one. The trident is
    # runner (must.ncl) + this k9 component, whose `declaration` field holds
    # the data. No content hashes are pinned, and nothing verifies the
    # trident yet: the contractile CLI has never been built.
    trident = {
      notes = "Copied into bofj-kitt from rsr-template-repo on 2026-12-16, with the\ndeclaration rewritten for this repository. must + trust form the\nblocking-authority pair: must holds persistent invariants, trust holds\nintegrity and provenance. Every probe below is the command the CI gate\nruns, or a direct test of the file the invariant names. Nothing runs\nthis file yet: enforcement rides on the CI workflows it cites.\n",
      trident_version = "1.0.0",
      semantics = "invariant assertion — release-blocking",
      cardinality = "one per repo",
      authority = "blocking (hard gate)",
      files = [
        { role = "declaration", former_path = "Mustfile.a2ml", notes = "bofj-kitt's own Mustfile (rhodibot, #90), removed with the other a2ml files on 2026-12-15 (#167). Its checks were not carried over: they were re-derived from the gates that run today." },
        { role = "runner", former_path = "must.ncl", notes = "Copied unchanged from rsr-template-repo on 2026-12-16." },
        { role = "k9_component", former_path = "must.k9.ncl", notes = "Copied from rsr-template-repo on 2026-12-16; declaration and pedigree strings rewritten for bofj-kitt." },
      ],
      signed_by = {
        user = "Jonathan D.A. Jewell",
        date = "2026-04-18",
        context = "Signature of the must trident as authored in rsr-template-repo. bofj-kitt's declaration (2026-12-16) has not been ratified by the owner.",
      },
      history = [
        { date = "2026-12-15", event = "a2ml-retired", note = "Mustfile.a2ml removed with every other a2ml file (#167; owner ruling 2026-12-08 that a2ml is deprecated across the estate)." },
        { date = "2026-12-16", event = "trident-adopted", note = "_base.ncl, must.ncl and this k9 component copied from rsr-template-repo. The template's invariants described rsr-template-repo (placeholders, deed, governance docs, template integrity) and were replaced with bofj-kitt's; every probe was run on this checkout." },
      ],
    },
  },

  # -------------------------------------------------------------------
  # Declaration — the must contract data for bofj-kitt, written on
  # 2026-12-16 from the gates this repository runs today (estate-rules.yml,
  # rust-proofs.yml, CLAUDE.md). Item records carry the field names of
  # must.ncl's `schema`; the runner schema is NOT applied as a contract
  # here (the 'warning severity falls outside its enum).
  # -------------------------------------------------------------------
  declaration = {
    preamble = "# SPDX-License-Identifier: MPL-2.0\n# Mustfile — Physical state contract for bofj-kitt\n# Author: Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>\n#\n# What MUST be true about this repository. Hard requirements.\n# The contractile CLI that would run `must check` has never been built;\n# each probe below is run by the CI workflow named in its notes.\n",
    abstract = "Physical-state invariants for bofj-kitt, the pre-alpha Developer Environment\nExtension Kit for the BoJ server. There is no product code yet; the\ninvariants cover the governance shape, the environment tooling under\ntools/, and the Rust proof lane of provers-core. A failing invariant\nfails the CI job that runs its probe.",
    prose = [
      {
        section = "Scope",
        text = "Probes run from the repository root. The slow ones are marked in their\nnotes: rust-proof-check.sh creusot equiv takes about 95 s here, and the\nverus leg needs the pinned Verus on PATH. A prover that is not on PATH is\nUNAVAILABLE (exit 3), never a pass.",
      },
    ],
    invariants = [
      {
        id = "license-present",
        section = "File Presence",
        description = "LICENSE (MPL-2.0) and the REUSE licence texts exist",
        probe = "test -f LICENSE && test -f LICENSES/MPL-2.0.txt && test -f LICENSES/CC-BY-SA-4.0.txt",
        severity = 'critical,
      },
      {
        id = "readme-present",
        section = "File Presence",
        description = "README.adoc must exist",
        probe = "test -f README.adoc",
        severity = 'critical,
      },
      {
        id = "security-policy",
        section = "File Presence",
        description = "SECURITY.adoc (current policy) and the SECURITY.md shim that openssf-compliance.yml checks both exist",
        probe = "test -f SECURITY.adoc && test -f SECURITY.md",
        severity = 'critical,
      },
      {
        id = "project-rules-present",
        section = "File Presence",
        description = "CLAUDE.md, the agent rules for this repository, exists at the root",
        probe = "test -f CLAUDE.md",
        severity = 'critical,
      },
      {
        id = "root-shape",
        section = "Repository Shape",
        description = "Every tracked root entry is in .machine_readable/root-allow.txt",
        probe = "bash scripts/check-root-shape.sh .",
        severity = 'critical,
        notes = "Run by estate-rules.yml (Root shape allowlist).",
      },
      {
        id = "no-md-under-docs",
        section = "Repository Shape",
        description = "No Markdown file under docs/ (AsciiDoc by default)",
        probe = "bash scripts/check-no-md-in-docs.sh .",
        severity = 'critical,
        notes = "Run by estate-rules.yml.",
      },
      {
        id = "no-a2ml",
        section = "Repository Shape",
        description = "No .a2ml file exists (a2ml deprecated estate-wide, owner ruling 2026-12-08; files removed 2026-12-15)",
        probe = "bash scripts/check-no-a2ml.sh .",
        severity = 'critical,
        notes = "Run by estate-rules.yml, together with its planted-positive self-test (see bust).",
      },
      {
        id = "no-banned-build-files",
        section = "Repository Shape",
        description = "No Dockerfile or Makefile (Containerfile and Justfile are used)",
        probe = "test ! -f Dockerfile && test ! -f Makefile",
        severity = 'critical,
      },
      {
        id = "languages-shell-and-rust",
        section = "Languages",
        description = "No tracked Python, TypeScript, ReScript, Go or Nix source (CLAUDE.md: POSIX shell or Rust only)",
        probe = "test -z \"$(git ls-files '*.py' '*.ts' '*.tsx' '*.res' '*.go' '*.nix')\"",
        severity = 'critical,
      },
      {
        id = "rendered-environment-in-sync",
        section = "Environment Tooling",
        description = "tools/environments/rendered/ matches environments.kyaml and toolchain.kyaml (rendered files are never hand-edited)",
        probe = "tools/proof-toolchain/provers.sh render --check",
        severity = 'critical,
        notes = "Run by estate-rules.yml through tests/provers_test.sh.",
      },
      {
        id = "gated-json-canonical",
        section = "Environment Tooling",
        description = "The JSON files a gate already checks are JCS-canonical with a final newline: .claude/settings.json and the Creusot certificates",
        probe = "tools/proof-toolchain/provers.sh jcs --check .claude/settings.json tools/proof-toolchain/provers/core/why3find.proofs/*.json",
        severity = 'critical,
        notes = "CLAUDE.md says every .json is JCS-canonical; six tracked files are not (see adjust: json-canonical-form). This invariant holds only the subset that passes today.",
      },
      {
        id = "provers-engine-tests",
        section = "Environment Tooling",
        description = "The provers workspace (engine and provers-core) passes its unit and equivalence tests",
        probe = "cargo test --locked --workspace --manifest-path tools/proof-toolchain/provers/Cargo.toml",
        severity = 'critical,
        notes = "Run by estate-rules.yml (with cargo fmt and clippy).",
      },
      {
        id = "rust-proofs-creusot",
        section = "Proofs",
        description = "provers-core proves in Creusot from the committed certificates, and behaves as the engine code it replaced",
        probe = "bash scripts/rust-proof-check.sh creusot equiv",
        severity = 'critical,
        notes = "Slow (about 95 s here). Run by rust-proofs.yml. Prover versions must match the pins in the script.",
      },
      {
        id = "rust-proofs-verus",
        section = "Proofs",
        description = "provers-core proves in Verus at the pinned version",
        probe = "bash scripts/rust-proof-check.sh verus",
        severity = 'critical,
        status = 'declared,
        notes = "Not passing in the session that wrote this (2026-12-16): exit 3, Verus UNAVAILABLE (not on PATH). Run by rust-proofs.yml in CI.",
      },
      {
        id = "no-proof-escape-hatches",
        section = "Proofs",
        description = "No admit or assume in provers-core (never weaken a contract to get green)",
        probe = "! grep -rnE '\\badmit\\b|\\bassume\\b' tools/proof-toolchain/provers/core/src",
        severity = 'critical,
      },
      {
        id = "proof-census-recorded",
        section = "Proofs",
        description = "PROOF-STATUS records the census as counts: 5 obligations, 4 PROVEN, 1 TESTED",
        probe = "grep -qF 'Denominator: 5 obligations; 4 `PROVEN`, 1 `TESTED`.' docs/status/PROOF-STATUS.adoc",
        severity = 'warning,
        notes = "A census change must amend this invariant, not just the ledger.",
      },
      {
        id = "contractiles-complete",
        section = "Contractiles",
        description = "All six verbs have a runner (<verb>.ncl) and a k9 declaration (<verb>.k9.ncl)",
        probe = "for v in intend must trust adjust dust bust; do test -f .machine_readable/contractiles/$v/$v.k9.ncl && test -f .machine_readable/contractiles/$v/$v.ncl || exit 1; done",
        severity = 'critical,
      },
      {
        id = "contractiles-k9-valid",
        section = "Contractiles",
        description = "Every k9 declaration passes the K9 validator that dogfood-gate.yml runs",
        probe = "INPUT_PATH=.machine_readable/contractiles bash .github/hooks/validate-k9.sh",
        severity = 'critical,
      },
      {
        id = "session-output-untracked",
        section = "Git State",
        description = "Nothing under .session/ (SessionStart hook output) is tracked",
        probe = "test -z \"$(git ls-files .session)\"",
        severity = 'warning,
      },
    ],
  },

  # -------------------------------------------------------------------
  # Variance schema — trust-style severity acknowledgement.
  # Because must is BLOCKING, variances carry real weight. Critical-
  # severity invariants can only be varied by maintainer-or-above.
  # -------------------------------------------------------------------
  # A record SHAPE (contract-only fields, no values): kept out of `nickel export`.
  variance_schema | not_exported = {
    entry_id     | String,   # which invariant id the variance applies to
    reason       | String,
    approved_by  | String,   # maintainer or above for critical-severity
    scope        | String,   # path glob | session-id | "until-<date>"
    expires      | String,   # absolute date; must variances cannot be open-ended
    review_notes | String | optional,
    severity_acknowledged     | [| 'critical, 'high, 'medium |],
    waived_consequence_description | String,  # plain language — what breaking the invariant actually does
  },

  execution = {
    triggers = [ 'session_close, 'on_demand, 'pre_push, 'pre_merge ],

    # Per-invariant execution. Failed invariant = blocked merge.
    per_invariant = {
      run_probe = true,
      record_outcome = true,
      respect_variance = true,    # active variance suppresses the gate
      on_unmet = 'fail,           # BLOCKING
      severity_escalation = 'honour,
      # Subtle-erosion defense: track per-invariant trend over sessions.
      # An invariant that passes once and then starts failing in a
      # later session without explicit amendment = suspect drift;
      # surface as high-priority drift log entry.
      track_per_session_trend = true,
      flag_suspicious_regressions = true,
    },

    evidence_sinks = [
      {
        kind   = 'verisimdb,
        table  = "contractile_executions",
        schema = "contractile_execution_v1",
        aux_tables = [ "must_invariant_history" ],  # per-invariant trend record
      },
      {
        kind        = 'drift_log,
        path        = ".machine_readable/descriptiles/drift_praxis.deed",
        append_only = true,
      },
    ],

    # Session-close hook — re-evaluate all invariants. Block close on
    # critical drift (same policy as trust).
    on_close = {
      re_execute_all_invariants = true,
      diff_against_last_ratification = true,
      emit_drift_entries_for_new_failures = true,
      surface_expired_variances = true,
      # Critical must drift blocks session close — consistent with trust.
      block_session_close_on_critical_drift = true,
      # Must-specific: if a previously-passing invariant is now failing
      # without an associated variance or amendment, that's suspected
      # silent regression — surface prominently at next session open.
      flag_silent_regression = true,
    },

    # -----------------------------------------------------------------
    # Session-open hook — NEGOTIATION + RATIFICATION + ACCOUNTABILITY
    # (inherited from intend.k9.ncl v2.0.0 + trust.k9.ncl extensions)
    # -----------------------------------------------------------------
    on_open = {
      # --- Context presentation ---
      render_summary = 'plain_language,
      include_drift_log_from_last_close = true,
      include_active_variances = true,
      include_recent_anchors = true,
      anchor_lookback_weeks = 8,

      # Must-specific: surface any silent regressions flagged at last
      # close so they can't quietly persist across sessions.
      include_silent_regressions = true,

      # --- Negotiation phase (five mandatory inputs) ---
      negotiation = {
        required = true,
        ai_required_inputs = [
          'timeline_realism,
          'industry_standards,      # what invariants derive from external standards
          'audience_feasibility,    # who is the invariant protecting
          'resulting_invariants,    # what NEW must entries result from the work
          'ecosystem_dependencies,  # what the invariants depend on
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

      # --- Accountability pledge ---
      # Must's pledge parallels trust's but around invariants rather
      # than threat model. User pledges not to disable invariants to
      # unblock merges; AI pledges to hold the line on declared
      # invariants even against enthusiastic scope expansion.
      accountability_pledge = {
        required = true,
        parties = [
          {
            role = 'user,
            pledge = "I have reviewed the declared invariants and the consequences of breaching them. I accept accountability for meeting these invariants and understand that failed invariants block merges. I will raise a variance (with severity acknowledgement) or an amendment rather than disabling a probe to unblock a merge.",
            signature_required = true,
          },
          {
            role = 'ai_agent,
            pledge = "I will hold the declared invariants. I will refuse to weaken probes to unblock merges; I will refuse scope-creep suggestions that would remove an invariant silently; I will surface silent regressions at session close; I will require variance-with-severity or amendment for any legitimate scope shift, not quiet probe disablement.",
            signature_required = true,
          },
        ],
        signed_record_destination = ".machine_readable/descriptiles/ratification-<session-id>_praxis.deed",
        must_precede_work = true,
      },

      ratification_record_shape = {
        includes_negotiation_transcript = true,
        includes_both_pledges = true,
        includes_invariant_summary = true,       # must-specific
        signed = true,
        dated = true,
        session_id = 'required,
        contract_hash = 'required,
      },
    },
  },

  # -------------------------------------------------------------------
  # Failure-mode defenses — must's specialisation is subtle-invariant
  # erosion. Overlaps with trust on blocking authority but focused on
  # persistent invariants rather than ephemeral transactional state.
  # -------------------------------------------------------------------
  failure_mode_defenses = [
    # Category A — enthusiasm capture
    'A1_enthusiasm_capture,          # scope breach via blocking authority
    'A5_grandiose_scale_hype,        # invariants are ground truth vs commercial hype
    # Category C — scope/capability erosion
    'C1_scope_creep,                 # feature-adjacent changes flagged if they break invariants
    'C2_capability_collapse,         # invariant removal requires amendment
    'C3_helpfulness_inflation,       # added features must respect declared invariants
    # Category D — epistemic failures
    'D1_lore_fabrication,            # invariants are verifiable truth, not AI-recollection
    'D2_completeness_illusion,       # invariant probe must cite behavioural check, not build-success
    'D3_test_theatre,                # invariants require real verification not mock-passing
    'D4_error_hiding,                # on_unmet = 'fail makes hiding impossible
    # Category E — refactor/churn
    'E1_refactor_stampede,           # refactor must preserve invariants
    'E3_premature_abstraction,       # abstraction must not violate invariants
    # Category F — session drift
    'F1_across_session_forgetting,   # track_per_session_trend catches re-introduction
  ],
}
