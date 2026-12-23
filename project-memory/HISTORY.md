# History

The canonical record of completed or cancelled ContextRail tasks.

Allowed statuses: `completed`, `cancelled`.

## TASK-0000 — Bootstrap Minimum Governed Harness
- Status: completed
- Completed: 2026-06-28
- Related: DEC-0001
- Evidence: GitHub Actions validated Linux, macOS, and Windows and rejected the original invalid fixture.
- Outcome: Added the initial system map, Board, Notes, History, canonical agent guide, adapters, OS-native validators, fixture, and cross-platform CI.

## TASK-0001 — Publish ContextRail v0.5 clean template distribution
- Status: completed
- Completed: 2026-07-01
- Related: DEC-0002, DEC-0003
- Evidence: GitHub Actions run 28520073108 passed clean-template validation, source-repository memory validation, and invalid-fixture rejection on Linux, macOS, and Windows.
- Outcome: Established `template/` as the canonical distribution source, added the v0.5 agent contract and required-field validation, documented the two-repository model, and prepared automated publication to the clean template repository.

## TASK-0002 — Add synchronized template and release distribution
- Status: completed
- Completed: 2026-07-01
- Related: DEC-0004
- Evidence: Pull-request Actions run 28522311524 passed Linux, macOS, Windows, and published-template consistency jobs; the gated release workflow created tag `v0.5.0`, whose tagged tree declares version `0.5.0` and contains the synchronized release workflow.
- Outcome: Added official clean GitHub Release archives in parallel with the Template Repository, with tag/version/changelog agreement, fresh-clone and archive round-trip equality gates, ZIP checksum, per-file manifest, and same-version drift detection.

## TASK-0003 — Add handoff adoption and task-linked code trace
- Status: completed
- Completed: 2026-07-01
- Related: DEC-0005, DEC-0006
- Evidence: Pull-request Actions run 28544540035 passed clean-template validation, source-repository validation, the valid implementation/test trace fixture, exact invalid-fixture assertions, and the published-template version guard on Linux, macOS, and Windows.
- Outcome: Added generic external handoff adoption, minimal TASK-plus-invariant code trace for implementation and principal tests, normalized-title identity guards, code-pointer validation, cross-platform fixtures, stable 1.0 documentation, and synchronized 1.0.0 release preparation.

## TASK-0004 — Harden published version synchronization
- Status: completed
- Completed: 2026-07-01
- Related: DEC-0004
- Evidence: The first release attempt stopped before tag creation when fresh-clone equality detected the stale mirror version; pull-request Actions run 28545034563 then passed Linux, macOS, Windows, and the published-template version guard after workflow hardening.
- Outcome: The release workflow now explicitly copies and stages `.contextrail-version`, checks worktree and staged values against the requested release, and retains fresh-clone plus archive round-trip gates.

## TASK-0005 — Add governed agent delegation policy
- Status: completed
- Completed: 2026-08-14
- Related: DEC-0007
- Evidence: Main distribution validation run 31808775511 passed; release workflow run 31808775525 synchronized and round-trip verified the published template and created GitHub Release `v1.1.0` with ZIP, SHA-256 checksum, and per-file manifest; the published mirror declares `.contextrail-version` `1.1.0`.
- Outcome: Added provider-independent governed delegation to the canonical agent contract, allowing bounded verifiable worker use while keeping durable judgment, canonical-memory integration, review, completion authority, and paid-usage control with the primary agent.

## TASK-0006 — Add reuse-first engineering policy
- Status: completed
- Completed: 2026-08-16
- Related: DEC-0008
- Evidence: The ContextRail 1.3.0 change set updates the canonical template policy, governance documentation, changelog, and current system/decision records while leaving validator schemas and lifecycle formats unchanged; repository CI and release verification provide the publication gate.
- Outcome: Added proportional research-before-building guidance, license-aware reuse boundaries, independent implementation rules for incompatible source code, replaceable adapter boundaries, minimal-fork guidance, and the requirement that substantial custom infrastructure be justified instead of assumed.

## TASK-0007 — Refresh public README through ContextRail 1.3
- Status: completed
- Completed: 2026-08-16
- Related: DEC-0007, DEC-0008
- Evidence: Pull-request distribution validation run `31940965873` passed Linux, macOS, Windows, and published-template consistency after the README refresh; the diff was reviewed against the current changelog, canonical agent contract, validators, governance/adoption docs, and project-memory truth.
- Outcome: Replaced the stale 1.0-era public overview with a current 1.3 entry point covering governed delegation, version awareness and user-owned instruction preservation, reuse-first engineering, current validator/release boundaries, and current `muisik` repository links.

## TASK-0008 — Add lightweight shared-work coordination
- Status: completed
- Completed: 2026-08-16
- Related: DEC-0009
- Evidence: Branch run `31959778062` and pull-request run `31959806202` passed Linux, macOS, Windows, deterministic scope-overlap and GitHub actor-mismatch assertions, invalid-fixture assertions, and published-template consistency; PR #14 was squash-merged to `main` as `b6048737df07be9e1e68be411a0e44b9868741ab`.
- Outcome: Added ContextRail 1.4.0 shared-work coordination with optional `Branch` and path-prefix `Scope` around the required `Owner`, advisory cross-platform collision checks, GitHub actor hints, repository-native ownership boundaries, repository-shared project-instruction semantics, and thin mixed-agent entry adapters without changing the core validator semantics.

## TASK-0009 — Add task lifecycle completion compaction
- Status: completed
- Completed: 2026-08-18
- Related: DEC-0010
- Evidence: The 1.5.0 candidate updates the canonical agent lifecycle contract, template Notes/History guidance, Linux/macOS and Windows validator parity, a deterministic lifecycle-compaction fixture, CI assertions, governance documentation, changelog, and ContextRail's own memory. The source repository's previously long completed TASK-0001 through TASK-0008 Notes sections are compacted to short History-linked stubs so strict self-validation exercises the same rule distributed to user repositories.
- Outcome: Closed-task evidence now has one canonical home in `HISTORY.md`; `NOTES.md` remains focused on open/planned task detail and durable `REQ`/`DEC`/`RISK` rationale. Validators warn when completed/cancelled Notes sections remain long or duplicate completion-detail sections already represented in History, and strict validation fails on those warnings.

### Acceptance proof

- The canonical `template/AGENTS.md` defines source-role lifecycle semantics, exact-ID Notes retrieval, completion compaction, durable record preservation, conditional System updates, and the unchanged four-file model.
- The Linux/macOS and Windows validators implement the same completed-task compaction warning and keep existing Board closed-status failures unchanged.
- The lifecycle fixture contains one deliberately bloated completed Notes task and one compact completed stub; CI requires the bloated task warning under strict validation without warning on the compact stub.
- No new canonical memory file or runtime dependency is introduced.

### Remaining boundary

The warning is intentionally heuristic: it detects closed Notes sections over eight non-empty lines and shorter duplicated completion-detail sections when the same task exists in History. It does not attempt semantic prose equivalence between Notes and History.

## TASK-0010 — Add recoverability and durable-rationale guardrails
- Status: completed
- Completed: 2026-09-04
- Related: DEC-0011, DEC-0012
- Evidence: Source validation run `33857951568` completed successfully on the `v1.5.1` release commit `320fa2921220c78b62e0576b20002a057be83ad7`; release workflow run `33857951664` completed successfully, synchronized the canonical template payload to the published mirror, round-trip verified it, and published GitHub Release `v1.5.1` with ZIP, SHA-256 checksum, and manifest. The published mirror declares `.contextrail-version` `1.5.1`.
- Outcome: Added two semantic agent guardrails to the canonical template: destructive or material data-loss-risk work requires proven asset-appropriate recoverability unless permanent destruction of the exact target is explicitly authorized, and material agent-made technical decisions plus deliberate technical debt preserve durable rationale without creating noise for trivial local choices. Rationale does not expand delegated authority. The template Notes guidance, public safety documentation, changelog, release payload, and ContextRail's current system model reflect the same behavior.

### Acceptance proof

- `template/AGENTS.md` contains dedicated sections for durable decision rationale/technical debt and recoverability before destructive change.
- `template/project-memory/NOTES.md` explains when agent-made rationale and technical-debt context belong in durable project memory.
- `docs/SAFETY-GUARDRAILS.md` documents the public semantic contract and explains why it is not represented as a brittle keyword validator.
- `project-memory/SYSTEM.md` reflects the two guardrails in current purpose, flows, boundaries, invariants, known limits, and decision references.
- `CHANGELOG.md` and the distributed `.contextrail-version` identify release `1.5.1`; the published mirror and release archive were verified by the synchronized release workflow.
- No new canonical memory file, runtime dependency, or validator schema was introduced.

### Remaining boundary

ContextRail records and instructs these semantic guardrails but does not prove backup restoreability, decision materiality, or technical-debt rationale quality mechanically. Project-native backup/restore controls, authorization, tests, CI, and operational safeguards remain authoritative.

## TASK-0011 — Refresh public README through ContextRail 1.5.1
- Status: completed
- Completed: 2026-10-12
- Related: DEC-0010, DEC-0011, DEC-0012
- Evidence: README commit `d826ebd51cd3a07acaf98aa6bf8ea39453aeebc1` updated the public entry point; validation workflow run `38223396649` completed successfully across Linux, macOS, Windows, and published-template consistency; release workflow run `38223396633` was skipped, so no release was republished.
- Outcome: Updated the public README from the stale v1.4.0 overview to current v1.5.1 behavior, including closed-task lifecycle compaction, durable rationale and technical-debt traceability, proven recoverability before destructive change, expanded validation limits, safety-documentation links, and the 1.5.0/1.5.1 evolution summary. Clarified that `muisik/contextrail-template` intentionally remains README-free because it is the clean byte-equivalent mirror of canonical `template/`.
- Remaining boundary: The published template repository intentionally does not carry a repository README; public product/adoption documentation remains in `minimum-governed-harness`.

## TASK-0012 — Add native-first security baseline
- Status: completed
- Related: DEC-0011, DEC-0012
- Completed: 2026-12-23
- Evidence: PR #17 and validation runs `51444486522`, `51444552599`, `51444768739` passed. Release run `51444941101` passed and published `v1.6.0`; the mirror Git tree equals canonical source.
- Outcome: Released native-first security governance, reviewed native setup plans, optional Git protection and regression coverage, with capability/configuration/runtime boundaries preserved.

### Scope

User approved the 1.6.0 governance baseline with dependency-free sh/PowerShell discovery, Claude Code/Codex candidate configuration, Antigravity operator guidance, agent-assisted fallback and optional local Git protection. Report capability/configuration/runtime separately. New file creation requires a human-reviewed plan. Preserve existing configuration and presets. Keep the normal canonical memory validator focused on memory and trace integrity.

### Verification boundary

Earlier cloud verification could not run live agents or Windows PowerShell. Local Windows verification demonstrated passing canonical tests and a Codex deny-read capability limit. User clarified that unsupported native controls are platform compatibility results, with review and fallback required rather than a mandatory sandbox installation. Do not claim unobserved enforcement. Release remains a user decision.

Windows local validation exposed a plan identity defect: decoding UTF-8 with BOM and shell command substitution could normalize candidate bytes while installation copied the original bytes. Include candidate file digests in the reviewed plan and install only the approved bytes (PowerShell captures the bytes; POSIX verifies the staged copy before linking). This does not provide an independent approval or filesystem authority.


### Local implementation evidence

- OS-native audit and explicit plan/apply candidate scripts; byte comparison never asserts live verification, existing config is preserved, linked paths are refused.
- Native candidate assets for Claude Code/Codex, Codex capability-gated plan/apply and a read-only Antigravity permission operator plan. Explicit require remains fail-closed.
- Actual local Git pre-push guard for main/master ancestry and deletion; user must explicitly integrate it with existing hooks; external server branch rules remain authoritative.
- Distribution scripts omit development-specific task markers so clean user-project template validation remains valid; principal development tests carry the governing task pointer.
- User decided to remove the distributed Antigravity workspace hook implementation and its loader configurations from 1.6.0. The earlier Turbo canaries and independent hash/ref checks demonstrated the limits of the candidate in that runtime. Preserve historical evidence; the final release uses the native permission operator plan.
- User approved an explicit audit at adoption/security-control changes to keep routine validator output compact. Sensitive trace path exclusions and explicit require behavior remain.

### Observed local verification, 2026-12-23

- 23 POSIX/Linux guardrail scenarios passed, including six actual local Git push cases (branch creation, fast-forward, force rewrite, force-with-lease rewrite, deletion, feature push).
- Linux clean template, development repo and valid trace fixture exited 0; invalid fixture exited 1; lifecycle strict fixture exited 2 with TASK-0200 warning and no TASK-0201 warning; team coordination emitted expected two advisories.
- Earlier cloud verification ran the macOS wrapper on Linux; local Windows verification later exercised the PowerShell suite.
- JSON/TOML candidate syntax and CI YAML parsed in development tooling (not a distributed dependency).
- Codex 0.172.0-alpha.2: positive normal-file sandbox probe exited 1 with bwrap NETLINK_ROUTE permission failure; no actual deny proof. Claude Code and Antigravity binaries unavailable. No live model calls, no real remote push, no trust or global policy modifications.
- Required-guardrails mode deliberately fails closed while independent verification evidence is absent. 1.6.0 release readiness requires final local regressions, OS CI validation, version/parity preparation and user approval.

### Final simplified candidate verification

- Windows PowerShell 5.1 and pwsh 7.7 canonical assertions passed, including strict clean roots/fixtures, invalid/lifecycle findings, coordination and explicit require exit 2. PowerShell guardrail suite: 18/18. Routine validation produced no guardrail inventory.
- Git Bash on Windows: complete suite exited 0 in default and native-strict modes, 26 executed scenarios passed and one native symlink fixture was explicitly skipped because the host lacks link creation capability. Linux/macOS still require the real symlink fixture. Windows junction checks passed separately. Six actual local bare Git hook tests passed. Linux/macOS wrapper assertions passed on Git Bash; true OS CI remains pending.
- Codex 0.180.0-alpha.5.1 on the current Windows backend reported UNSUPPORTED and returned an operator-only plan, Apply exit 2, with no config written. Antigravity App 2.43.0.0 produced a read-only operator plan, Apply exit 2, with no .agents files written.
- That local release preparation set the template marker and changelog to 1.6.0. No mirror synchronization or publication occurred.

### Final release review

- A locked Windows settings file previously interrupted the read-only audit and plan. Treat comparison failures as unverified, preserve existing bytes and continue discovery. Both OS implementations now surface a Claude local override even when the shared candidate matches. Regression fixtures cover locked config and native Windows junctions.
- Sensitive trace exclusions are case-insensitive across POSIX and PowerShell; native Windows junctions are skipped by the trace scanner. Verified with uppercase dummy files and a linked source outside the fixture project.
- Reviewed current official Claude Code, Codex and Antigravity permission documentation. The Claude candidate includes documented Bash and PowerShell command rules and reports the native Windows sandbox limitation. Codex inherits the user's approval policy rather than imposing on-request; the candidate remains subject to compatible native isolation and effective-settings review. Antigravity stays operator-assisted, with explicit permission precedence and the Turbo sandbox boundary documented.
- Fresh root-checkout tests: PowerShell 21/21, Git Bash 27 passed plus one native symlink capability skip; six local Git push cases passed. Windows and shell canonical assertions passed for the clean template, repository, valid trace, invalid trace, lifecycle compaction and coordination. The real Codex execpolicy evaluator matched the force-push forbidden rule and normal push prompt rule; git status matched neither. The installed Windows Codex backend still reports deny-read unsupported, so its native candidate is not activated.
- Source version, changelog and README now agree. A local Git-tree ZIP round trip verified 30 byte-identical template files, the version marker, executable pre-push mode in the Git tree, and strict validation of the extracted template. The release workflow runs the guardrail regression suite before synchronizing the published mirror. Native Linux/macOS and hosted CI, mirror synchronization and publication were subsequently verified as recorded below.

### Published release evidence

- Pull request #17 merged as `0a1448dc8271c0e05f2b0e75c13dbb8093afcc4c` after all four jobs passed in runs `51444486522` and `51444552599`. Main run `51444768739` passed all four jobs.
- Release run `51444941101` passed every step, including regression tests, fresh mirror clone, ZIP round trip, official release creation and asset verification. GitHub Release `v1.6.0` contains the ZIP, checksum and manifest. The published mirror commit `129d0a135a48e04af91667666119e9b024561921` has the identical Git tree `82bbc12d2cbcc536534ed194358cb5bed6021873` and declares `1.6.0`.
- Remaining boundary: Native runtime enforcement remains subject to operator settings, trust and independent verification.

## TASK-0013 — Optimize context and model handoffs
- Status: completed
- Completed: 2026-12-23
- Related: DEC-0007, DEC-0010, DEC-0013
- Evidence: PR #18 merged as `88352ecd1f78dcbdbd6b3af8de7aaa7ce7a5b7e8` after push/PR runs `51446992183` and `51447019446` passed all four jobs. Main run `51447250507` passed all OS and template consistency checks. Release run `51447439584` passed every step and published official `v1.7.0` ZIP, checksum and manifest. Published template commit `c216f8e71c76e2ec41f1309fee718a326d06bb1e` has identical source tree `7b6566295ec1bb4755b3939617107754d5a43db5` and declares version 1.7.0.
- Outcome: Released compact recurring context, capability-based model selection, portable execution briefs, evidence-driven escalation and optional OS-native read-only context footprint measurement. Preserved the four memory roles and verified that the 1.6.0 native guardrail and validator implementation files are unchanged.

### Acceptance proof

- Source footprint against the v1.6.0 tag: canonical guide 27,596 → 15,925 UTF-8 bytes; development System 18,196 → 9,908 bytes; combined 45,792 → 25,833 bytes (43.6% reduction). This measures recurring source text. The project-owned AGENTS block is preserved.
- Both context footprint scripts produced identical results for an active-task measurement and passed normalized BOM/CRLF, exact selection, duplicate-request and missing/ambiguous record regression assertions. The report is opt-in, read-only and outside routine validation.
- Windows and Git Bash canonical assertions returned 0/0/0/1/2 for template, root, valid, invalid and lifecycle fixtures. PowerShell guardrails 21/21; Git Bash 27 pass plus the existing Windows native symlink capability skip; six local Git push cases passed. Native Linux/macOS/Windows CI, published consistency, and the release workflow verified the new fixtures and existing contract.
- README, adoption and governance docs document model selection, escalation, scope/evidence handoff, measurement and native usage benchmark methodology. The published template contains 32 files and has no new mandatory dependency or new memory role.

### Remaining boundary

The footprint benchmark reports normalized source text bytes; actual provider tokens, cache, cost and quality on equivalent tasks require observed A/B execution. No external paid model calls or automated routing were used. Model choice and enforcement remain under native/user authority.
