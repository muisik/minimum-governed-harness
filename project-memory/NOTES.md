# Notes

Open task detail plus durable rationale, decisions, requirements, and risks for ContextRail itself. Search by exact ID; completed task detail is compacted into `HISTORY.md`.

## TASK-0001 — Publish ContextRail v0.5 clean template distribution
- Status: completed
- Related: DEC-0002, DEC-0003
- Last updated: 2026-07-01
- History: project-memory/HISTORY.md#task-0001--publish-contextrail-v05-clean-template-distribution

## TASK-0002 — Add synchronized template and release distribution
- Status: completed
- Related: DEC-0004
- Last updated: 2026-07-01
- History: project-memory/HISTORY.md#task-0002--add-synchronized-template-and-release-distribution

## TASK-0003 — Add handoff adoption and task-linked code trace
- Status: completed
- Related: DEC-0005, DEC-0006
- Last updated: 2026-07-01
- History: project-memory/HISTORY.md#task-0003--add-handoff-adoption-and-task-linked-code-trace

## TASK-0004 — Harden published version synchronization
- Status: completed
- Related: DEC-0004
- Last updated: 2026-07-01
- History: project-memory/HISTORY.md#task-0004--harden-published-version-synchronization

## TASK-0005 — Add governed agent delegation policy
- Status: completed
- Related: DEC-0007
- Last updated: 2026-08-14
- History: project-memory/HISTORY.md#task-0005--add-governed-agent-delegation-policy

## TASK-0006 — Add reuse-first engineering policy
- Status: completed
- Related: DEC-0008
- Last updated: 2026-08-16
- History: project-memory/HISTORY.md#task-0006--add-reuse-first-engineering-policy

## TASK-0007 — Refresh public README through ContextRail 1.3
- Status: completed
- Related: DEC-0007, DEC-0008
- Last updated: 2026-08-16
- History: project-memory/HISTORY.md#task-0007--refresh-public-readme-through-contextrail-13

## TASK-0008 — Add lightweight shared-work coordination
- Status: completed
- Related: DEC-0009
- Last updated: 2026-08-16
- History: project-memory/HISTORY.md#task-0008--add-lightweight-shared-work-coordination

## TASK-0009 — Add task lifecycle completion compaction
- Status: completed
- Related: DEC-0010
- Last updated: 2026-08-18
- History: project-memory/HISTORY.md#task-0009--add-task-lifecycle-completion-compaction

## TASK-0010 — Add recoverability and durable-rationale guardrails
- Status: completed
- Related: DEC-0011, DEC-0012
- Last updated: 2026-09-04
- History: project-memory/HISTORY.md#task-0010--add-recoverability-and-durable-rationale-guardrails

## DEC-0001 — Separate current truth, work, rationale, and evidence
- Status: accepted
- Related: TASK-0000
- Last updated: 2026-07-01
- Reflected in: project-memory/SYSTEM.md — Boundaries and Sources of Truth

### Decision

Use `SYSTEM.md`, `BOARD.md`, `NOTES.md`, and `HISTORY.md` as four bounded information roles.

## DEC-0002 — Maintain one canonical template payload
- Status: accepted
- Related: TASK-0001
- Last updated: 2026-07-01
- Reflected in: project-memory/SYSTEM.md — Components, Primary Flows, and Invariants

### Decision

Maintain reusable files only under `template/`. Treat `isikmuhamm/contextrail-template` as a published mirror rather than a separate development source.

## DEC-0003 — Integrate memory validation into canonical project verification
- Status: accepted
- Related: TASK-0001
- Last updated: 2026-07-01
- Reflected in: project-memory/SYSTEM.md — Invariants

### Decision

On first substantive use, discover the repository's existing native verification entrypoint and add ContextRail validation to the same canonical command. Use the standalone template workflow only as an initial safety net or when no established CI exists.

## DEC-0004 — Derive template and releases from one verified payload
- Status: accepted
- Related: TASK-0002, TASK-0004
- Last updated: 2026-07-01
- Reflected in: project-memory/SYSTEM.md — Primary Flows and Invariants

### Decision

Keep the GitHub Template Repository as the new-project channel and publish versioned clean ZIP archives from the same `template/` payload. Block release creation unless source, published mirror, and extracted archive are identical.

## DEC-0005 — Adopt external handoffs through local records
- Status: accepted
- Related: TASK-0003
- Last updated: 2026-07-01
- Reflected in: project-memory/SYSTEM.md — Components, Primary Flows, Boundaries and Sources of Truth, and Invariants

### Decision

Treat external handoff packages as non-canonical staging inputs. Before implementation, deduplicate them against current project memory and convert durable meaning into local Notes records and independently verifiable local Board tasks.

## DEC-0006 — Trace durable code boundaries to one governing task
- Status: accepted
- Related: TASK-0003
- Last updated: 2026-07-01
- Reflected in: project-memory/SYSTEM.md — Primary Flows, Invariants, and Known Limits

### Decision

Use a minimal language-native comment containing a local `TASK-####` pointer and short current invariant. The pointer identifies the task that best explains the present behavior, not every task that historically touched the code.

## DEC-0007 — Delegate bounded work without transferring ownership
- Status: accepted
- Related: TASK-0005
- Last updated: 2026-08-14
- Reflected in: project-memory/SYSTEM.md — Purpose and Scope, Components, Primary Flows, Boundaries and Sources of Truth, Invariants, and Known Limits

### Decision

Allow the primary coding agent to use native workers for bounded, low-risk, objectively verifiable work while retaining durable project judgment, canonical-memory integration, independent review, completion authority, and control over any paid external usage. ContextRail specifies the boundary but does not choose providers, models, or implement a multi-agent runtime.

## DEC-0008 — Prefer proven integration before custom implementation
- Status: accepted
- Related: TASK-0006
- Last updated: 2026-08-16
- Reflected in: project-memory/SYSTEM.md — Purpose and Scope, Primary Flows, Invariants, and Known Limits

### Decision

For non-trivial capabilities likely to have proven existing solutions, require proportional research before bespoke implementation. Prefer compatible reuse or integration, incorporate code only under compatible terms, use incompatible sources only as engineering knowledge for an independent implementation, keep replaceable dependencies behind small project-owned boundaries, and treat substantial custom infrastructure as a decision that requires justification rather than the default starting point.

## DEC-0009 — Keep team coordination advisory and repository-native
- Status: accepted
- Related: TASK-0008
- Last updated: 2026-08-16
- Reflected in: project-memory/SYSTEM.md — Components, Primary Flows, Invariants, and Known Limits; template/AGENTS.md — Canonical instruction file, Project-maintained instructions, Shared repository coordination

### Decision

Use existing Board ownership plus optional branch and path-scope metadata to make parallel work visible. Detect active scope overlap and GitHub branch-owner mismatch as advisory findings, while leaving permissions, ownership enforcement, review, locking, and merge authority to repository-native systems such as CODEOWNERS and branch protection. Keep `AGENTS.md` as the repository-shared project contract, keep contributors' personal preferences local, preserve the protected project-instruction block across updates, and retain tool-specific repository files only as thin adapters into the canonical contract.

## DEC-0010 — Compact closed task detail into History
- Status: accepted
- Related: TASK-0009
- Last updated: 2026-08-18
- Reflected in: project-memory/SYSTEM.md — Primary Flows, Boundaries and Sources of Truth, Invariants, and Known Limits; template/AGENTS.md — Source roles, Task lifecycle and completion compaction, Completing work

### Decision

Keep the four-file memory model but make closure asymmetric: Board contains unfinished tasks, Notes contains open/planned task detail plus durable `REQ`/`DEC`/`RISK` rationale, and History owns detailed completion/cancellation evidence. Closed tasks may retain only a short Notes index stub. Cross-platform validators warn when a closed Notes task remains long or duplicates completion-detail sections already represented in History; strict validation treats those warnings as failures so stale memory is repaired instead of silently accumulating.

## DEC-0011 — Require proven recoverability before destructive change
- Status: accepted
- Related: TASK-0010
- Last updated: 2026-09-04
- Reflected in: project-memory/SYSTEM.md — Primary Flows, Invariants, and Known Limits; template/AGENTS.md — Recoverability before destructive change; docs/SAFETY-GUARDRAILS.md — Proven recoverability before destructive change

### Decision

Before a destructive, irreversible, or material data-loss-risk operation, require a concrete recovery path appropriate to the affected asset rather than assuming that a backup exists. Tracked source may rely on a known recoverable Git state when existing user changes are preserved; databases, persistent data, external resources, untracked files, and non-reproducible assets require an appropriate backup, snapshot, export, version, rollback, or equivalent recovery mechanism whose scope and freshness are understood. If recoverability cannot be established, stop instead of executing, except when permanent destruction of the exact target is itself the explicitly user-authorized outcome; that authorization does not permit collateral loss outside the stated scope.

## DEC-0012 — Preserve rationale for material agent decisions and technical debt
- Status: accepted
- Related: TASK-0010
- Last updated: 2026-09-04
- Reflected in: project-memory/SYSTEM.md — Primary Flows, Boundaries and Sources of Truth, Invariants, and Known Limits; template/AGENTS.md — Durable decision rationale and technical debt; template/project-memory/NOTES.md; docs/SAFETY-GUARDRAILS.md — Durable rationale for material agent decisions

### Decision

Keep the agent within the selected task and delegated authority, and keep project memory current when a material decision changes future behavior, constraints, risk, interfaces, architecture, security, dependencies, compatibility, cost/performance tradeoffs, scope interpretation, or deliberate technical debt. When the user has not made that material technical choice and the agent is authorized to decide it, record the decision's durable rationale and material constraints/tradeoffs in the appropriate Notes record rather than leaving the explanation only in chat, private reasoning, scratchpad, or commit prose. If the decision exceeds delegated scope or authority, seek user direction instead of documenting a unilateral choice as though rationale granted permission. Deliberate technical debt must state what was deferred, why, its consequence or risk, and a concrete repayment trigger or condition. Do not create durable records for trivial local implementation choices that do not constrain future work.

## TASK-0011 — Refresh public README through ContextRail 1.5.1
- Status: completed
- Related: DEC-0010, DEC-0011, DEC-0012
- Last updated: 2026-10-12
- History: project-memory/HISTORY.md#task-0011--refresh-public-readme-through-contextrail-151


## TASK-0012 — Add native-first security baseline
- Status: active
- Related: DEC-0011, DEC-0012
- Last updated: 2026-12-23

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
- Source version, changelog and README now agree. A local Git-tree ZIP round trip verified 30 byte-identical template files, the version marker, executable pre-push mode in the Git tree, and strict validation of the extracted template. The release workflow runs the guardrail regression suite before synchronizing the published mirror. Native Linux/macOS and hosted CI results, mirror synchronization and publication remain release acceptance gates; local tests alone do not claim those gates.
