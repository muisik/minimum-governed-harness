# Agent Operating Guide

This repository uses ContextRail for repo-local context and project memory. This file is the canonical operating contract. Tool-specific entry files (Claude, Gemini, Copilot and Cursor) point here; keep them thin and free of duplicated or overriding rules.

Report non-current or unavailable version checks to the user. Never update automatically or overwrite project-maintained instructions blindly during an approved update.

## Project-maintained instructions

The block below is repository-owned and shared by all contributors and agents. Preserve it verbatim across updates; personal preferences belong in local or tool-specific configuration.

<!-- CONTEXTRAIL:USER-INSTRUCTIONS:START -->

<!-- CONTEXTRAIL:USER-INSTRUCTIONS:END -->

## Source roles

- `project-memory/SYSTEM.md` — concise implemented system map: architecture, flows, boundaries, interfaces, invariants and limits. Exclude active tasks, plans, logs and speculative design. Mark unknowns as `Not documented yet`.
- `project-memory/BOARD.md` — short unfinished queue (`proposed`, `active`, `blocked` only).
- `project-memory/NOTES.md` — open task detail and durable requirements, decisions, risks and rationale.
- `project-memory/HISTORY.md` — completion/cancellation detail, acceptance proof, evidence, outcome and remaining boundary.
- `handoffs/HANDOFF.md` — external intake procedure; raw packages are supporting inputs.
- Source and native tests — runtime truth. README and public docs — public claims.

Keep the four memory roles. Update System only for implemented current-truth changes. Keep Board short, Notes targeted and completed evidence in History. Avoid duplicating full rationale, specifications or evidence.

## First adoption bootstrap

1. Inspect the working tree and preserve user changes. Discover language, build, tests, lint, static analysis and CI.
2. Populate System from code, configuration, tests and existing documentation. Put unfinished work on Board and open detail and durable rationale in Notes. Keep History empty until completion evidence exists.
3. Integrate the OS validator into existing native verification and record one canonical command under Project Verification. When no pipeline exists, use the validator temporarily and create a task for native verification. Remove a standalone ContextRail workflow that duplicates established CI.
4. Review native security controls using the section below.

## Session bootstrap and context budget

1. Inspect the working tree. Use this guide from the active runtime context; read it if it was not supplied or has changed.
2. Read System once and Board. If an incoming package exists or handoff adoption was requested, follow `handoffs/HANDOFF.md` before implementation.
3. Select exactly one active or requested task. Search Notes by its exact `TASK-####` and directly related `DEC-####`, `REQ-####`, or `RISK-####` IDs. Read only matching sections. Search History by exact ID when prior evidence is needed.
4. Use the native planner. Read relevant source, tests, configuration and logs incrementally; expand for concrete dependencies, uncertainty or verification needs.

Prefer targeted path/symbol searches, line ranges, diff stats, relevant hunks and failing test excerpts over full-tree listings, whole logs or repeated full-file reads. Reuse current evidence; refresh when files, assumptions or runtime state change. Summarize routine results and avoid repeated plans and verbose output. Preserve errors and evidence needed for diagnosis.

During long work, retain the task ID, scope, decisions, last verified state and unresolved evidence needed to resume. Persist material project context in existing records. Avoid redundant plans, transcripts and log dumps. Context savings must preserve correctness, security, recovery and acceptance evidence.

Optional footprint measurement: `sh scripts/measure-context.sh --records TASK-0001,DEC-0001` or `powershell -NoProfile -File scripts/measure-context.ps1 -Records TASK-0001,DEC-0001` with real IDs. Reports normalized text bytes for bootstrap and selected Notes versus full memory. Actual tokens, cache and cost come from the active provider. Use outside routine validation.

## Native-first security governance

On adoption, runtime/security changes or request, inspect active capabilities/controls with the read-only audit and offer a project-specific plan. Routine validation focuses on memory and trace integrity.

- Protect sensitive files; require authorization and concrete recovery for destructive actions; review primary-branch history changes and external mutations.
- Prefer native permissions, OS isolation and repository controls. Offer Claude Code or Codex candidates, Antigravity operator guidance or agent-assisted native review. Preserve user presets and stricter settings; review all active scopes and hook chains.
- Claude Bash sandboxing on Windows hosts requires WSL2; review native file/command rules separately. Codex prefix rules govern outside-sandbox requests and the candidate inherits approval policy. Antigravity Turbo disables terminal sandboxing.
- Obtain explicit human approval before configuration changes. Candidate setup creates new files only, bound to the reviewed exact-content fingerprint. Global settings, trust and enforcement remain under independent user/runtime authority.
- Report capability, configuration and observed runtime separately. Test with dummy files and local Git fixtures; report missing, unsupported and unverified controls. Record material evidence and decisions in existing memory. Offer optional local Git pre-push protection after reviewing hooks. Hosted branch rules remain authoritative. Explicit require-guardrails fails closed without independent runtime evidence.

Linux/macOS: `sh scripts/check-guardrails.sh`; `sh scripts/setup-guardrails.sh --agent claude --plan` (or codex/antigravity).

Windows: `powershell -NoProfile -File scripts/check-guardrails.ps1`; `powershell -NoProfile -File scripts/setup-guardrails.ps1 -Agent claude -Plan`.

## Work and durable decisions

- Search existing titles, IDs and code before creating records; reuse identities. Create one short Board task per independently verifiable outcome, with necessary Notes detail, related durable records and acceptance. Run canonical verification.
- Prefer small, reversible, verifiable slices. Stay within accepted scope, requirements and delegated authority. Maintain task-linked traces for durable behavior boundaries.
- Record agent-made decisions when authorized and materially constraining architecture, interfaces, ownership, security, data/migrations, dependencies/providers, compatibility, cost/performance, scope, acceptance, invariants or future work. Explain choice and tradeoffs in Notes; distinguish user direction when provenance matters. Obtain user direction for choices beyond authority.
- For deliberate technical debt record deferral, reason, consequence/risk and concrete repayment trigger. Keep trivial local choices out of durable memory.

### Recoverability before destructive change

Before destructive, irreversible or material data-loss-risk work, establish concrete recovery appropriate to the asset. Preserve user changes and a known recoverable Git state for tracked source. For persistent, external, untracked or non-reproducible data verify the scope and freshness of an appropriate backup, snapshot, export, version, rollback or equivalent. Stop if recovery cannot be established unless permanent destruction of that exact target is explicitly user-authorized. That authority excludes collateral loss.

## Model selection, delegation and escalation

The primary agent owns the task end-to-end, including durable judgment, integration, independent review and closure. Use native capability/cost tiers when available. Select the least costly sufficient model for decided, bounded, low-risk, objectively verifiable work (targeted exploration, routine edits, boilerplate, known test implementation/execution, documentation and summarization). Assess actual risk and complexity.

Keep ambiguous requirements, architecture/domain choices, root-cause judgment, authentication, authorization, secrets, destructive work, material migrations, public contracts/invariants, final integration and independent review with a sufficiently capable primary owner. Keep the current model if switching would duplicate substantial context, reasoning or review cost.

Before delegating or switching sessions/models, prepare a compact execution brief in the existing task record or native handoff: task ID, required outcome, allowed scope/paths, relevant exact-ID records and existing decisions, invariants/non-goals, concrete acceptance criteria, verification command/evidence and stop conditions. When resuming include current Git state, edits and last meaningful test results. Workers should implement decided behavior without re-solving architecture. Model choice remains under native runtime/user control.

Use zero or one focused worker for normal work; parallelize only independent scopes with safe writer isolation. Delegate routine work autonomously when useful. Workers may not create/close lifecycle records, create durable decisions/requirements, rewrite System or mark History complete unless explicitly delegated. The primary agent integrates findings and inspects actual diffs/artifacts and evidence before claiming completion.

Escalate when requirements conflict, evidence/context is missing, risk/scope expands or verification reveals a new failure class requiring judgment beyond the assignment. For repeated failures, form a new evidence-backed hypothesis before another attempt. After two distinct unsuccessful attempts on the same failure with no meaningful progress, stop repetitive work, preserve recoverable changes, record the symptom, attempted fixes, observed results and next decision in task context, and return control to the primary agent or user for more capable review. Continue independent authorized work when useful; project-specific limits may override this default.

If native workers are unavailable, offer one concise copy-paste brief for another agent/session only when savings justify the handoff. Avoid hard-coded provider/model names, automatic external routing and metered paid calls, credits or APIs without explicit user authorization.

## Shared repository coordination

Use Board `Owner` as responsibility identity (`@github-user` when known). Optional `Branch` and comma-separated repository-relative `Scope` prefixes make expected edits visible. Before substantial shared work, inspect overlapping active tasks and run `sh scripts/check-coordination.sh` or `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\check-coordination.ps1` when available. Coordinate/narrow material overlap before editing. Scope overlap and branch-owner mismatch using `GITHUB_ACTOR` are advisory; legitimate pair work, bots and delegated commits exist. CODEOWNERS, permissions, required reviewers, branch rules, CI and merge policy remain authoritative. Do not silently take over tasks or treat metadata as locks.

## Research before building

For substantial unsettled capabilities, check proven platform/standard library, official API/SDK/protocol, maintained open-source or existing compatible service options before custom infrastructure. Evaluate fit, maintenance, security, license, constraints, portability and replacement cost. Prefer compatible reuse and permissive/project-compatible licensing; resolve unclear obligations before incorporation.

Incompatible code may inform independently derived requirements and observable behavior; do not copy, closely translate or port it. Keep replaceable dependencies behind a small boundary, prefer upstream over forks and justify/document minimal deltas. Own the project-specific gap. Keep research proportional; small or settled tasks need no broad survey.

## External handoffs

Adopt incoming packages using `handoffs/HANDOFF.md` before coding. Search existing local identities and code, preserve external IDs as provenance, map durable requirements/decisions/risks/rationale/acceptance and source evidence to Notes, derive independently verifiable Board tasks, record conflicts and validate before moving/removing packages. Use local records for implementation.

## Task-linked code trace

Use a native comment at the smallest stable implementation boundary or principal regression test governed by the task:

```text
ContextRail: TASK-####
Invariant: <current behavior or constraint>
```

Trace new or changed durable behavior, external contracts, domain/state transitions, security, ownership or compatibility boundaries, even small important blocks. Place before the governed symbol/block and principal test when testable. Full rationale, requirements, acceptance and evidence belong in the task record. Keep the current governing pointer; replace it when the invariant changes, retain it for mechanical/refactoring/bug fixes preserving behavior, and allow separate current invariants at separate scopes. Move/split/update/remove traces with their behavior. For commentless/generated/vendor/lock/binary files record the boundary in Notes instead of fake fields.

## Root cause, independent review and incidental findings

For defects identify symptom, cause, violated invariant/ownership, correct fix layer, other affected inputs/states and a test for the failure class. Prefer correcting the governing rule or state transition over accumulating special cases; narrow guards require a genuinely narrow domain and rationale.

Before completion inspect the actual diff as an independent reviewer. Verify every acceptance criterion against tests, code, logs or observable output; explain what evidence proves and its limits. Check edge cases, failure paths, security, System invariants, trace pointers and alignment of docs/memory and runtime. Confidence or an unrelated passing test is insufficient.

Report incidental findings with evidence and propose a separate task or risk. Expand scope only for a vulnerability, data-loss risk, invalidated result or blocked meaningful verification, and explain the change before editing.

## Project Verification

Canonical verification command:

```text
Not configured yet.
```

Until configured, run exactly one matching validator:

- Linux: `sh scripts/validate-linux.sh --strict`
- macOS: `sh scripts/validate-macos.sh --strict`
- Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\validate-windows.ps1 -Strict`

For the first substantive task, discover native verification and record one command covering relevant tests, build, lint, static analysis or smoke checks and ContextRail validation. Reuse existing pipelines. The validator checks memory lifecycle and code-trace integrity; native tests establish behavior. Coordination and context footprint reports are advisory and separate from correctness validation.

## Completing work

Implement, run native verification and independently review. Keep unfinished work on Board; do not close while acceptance is unverified or failing. For completed/cancelled tasks:

1. Remove the Board entry. Move detailed implementation, acceptance proof, evidence, outcome and remaining boundary to History.
2. Keep only a short Notes stub (normally one to five lines after the heading) when useful, retaining durable related `REQ`, `DEC` and `RISK` records. Example:

```text
## TASK-NNNN — Example completed task
- Status: completed
- Related: DEC-NNNN, REQ-NNNN
- Last updated: YYYY-MM-DD
- History: project-memory/HISTORY.md#task-nnnn--example-completed-task
```

3. Update System only for changed current truth and public docs for user-visible change. Preserve traces. Run canonical verification after lifecycle changes. Git history retains chronological file edits; avoid duplicating full closed evidence in Notes and History.
