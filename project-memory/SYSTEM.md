# System

Current implemented ContextRail development and distribution system.

## Purpose and Scope

ContextRail is a repo-local governance layer for coding agents: a bounded system map, task memory, durable rationale, external intake, traceability, coordination, safe execution and native security adoption. It supports context-efficient work, provider-independent handoffs and capability-based model selection under native runtime/user authority.

This repository develops, tests, documents and publishes the reusable template. Runtime execution, security enforcement, verification, model selection and operational safeguards belong to the project's existing tools and authorities.

## Components

- `template/` — canonical distribution source; `AGENTS.md` is the shared operating contract with thin agent adapters.
- `template/project-memory/` — four bounded memory roles; `template/handoffs/HANDOFF.md` is the external intake procedure.
- `template/scripts/validate-linux.sh`, `validate-macos.sh`, `validate-windows.ps1` — memory lifecycle and trace validation.
- `template/scripts/check-coordination.sh` and `check-coordination.ps1` — advisory active-task overlap/branch-owner checks.
- `template/scripts/check-guardrails.sh` and `check-guardrails.ps1` — native capability/configuration audit with explicit runtime evidence limits.
- `template/scripts/setup-guardrails.sh` and `setup-guardrails.ps1` — human-reviewed exact-content candidate plans, no-overwrite creation and operator guidance. `guardrails/` contains assets and optional Git pre-push protection.
- `template/scripts/measure-context.sh` and `measure-context.ps1` — optional read-only context footprint report for bootstrap, exact selected Notes sections and full-memory baseline.
- `project-memory/` — this repository's governance records. `README.md` and `docs/` — public product/adoption guidance.
- `tests/fixtures/` — valid-trace, invalid, lifecycle-compaction and coordination fixtures; standalone guardrail and context-budget regression scripts.
- `.github/workflows/validate-memory.yml` — Linux, macOS, Windows validation and regression checks plus same-version template consistency.
- `.github/workflows/release.yml` — synchronized mirror, ZIP, manifest, checksum and GitHub Release publication after validation/regression checks.
- `muisik/contextrail-template` — clean published mirror (historical `isikmuhamm` URL redirects); GitHub Releases contain versioned archives.

## Primary Flows

1. Reusable edits occur under `template/`. Agents load the bounded System/Board and exact relevant Notes records, then only necessary source/tests. History and raw handoffs are retrieved for specific evidence.
2. External packages under `handoffs/incoming/` are deduplicated and adopted into local Notes and independently verifiable Board outcomes before coding.
3. Work uses small reversible slices and verified acceptance. Record authorized material decisions, technical debt and recoverability evidence in the appropriate task/decision/risk records.
4. Select sufficient native capability for the task's complexity and risk. For bounded workers or cross-session handoff, carry exact scope, accepted decisions, invariants, acceptance, verification, recoverable current state and stop conditions. Escalate conflict, expanded risk/scope or repeated non-progress to capable ownership. Primary ownership, review and closure remain with the primary agent.
5. Close tasks by removing Board entries and moving detail/evidence to History, retaining compact Notes stubs and durable records. Update System for implemented current-truth changes only. Trace comments link current durable implementation/test boundaries to local task IDs.
6. In shared work, inspect Board ownership/branch/path-prefix overlaps and coordinate material conflicts; native repo rules govern access and merges.
7. On adoption or relevant runtime/security changes, audit native controls, review candidate plans with the user and verify actual runtime behavior independently. Routine validation omits the guardrail audit and context measurement.
8. Run OS-native validators and regression fixtures; canonical verification remains integrated with native project tests.
9. A release tag supplied by manual dispatch or a main commit marker must match the changelog and `.contextrail-version`. The workflow synchronizes the published mirror, compares a fresh clone and extracted clean ZIP to source, and publishes verified assets. Users adopt the template or versioned archive.

## Boundaries and Sources of Truth

- Distribution source — `template/`; published template — generated mirror. Releases derive from the canonical payload.
- Current implemented truth — System; unfinished work — Board; open detail and durable rationale — Notes; completed evidence — History.
- Agent behavior policy — canonical AGENTS; intake — HANDOFF; raw external packages — supporting source evidence.
- Runtime behavior — source and native tests; public claims — README and docs; repository access/merge authority — CODEOWNERS, permissions, branch rules and CI.
- Runtime/model capability, tokens, cost and approvals — native execution environment/provider and operator. Footprint measurement is advisory.

## Invariants

- Distribution excludes this development repository's README, license, changelog, contribution guide, fixtures and history. Same-version source and mirror must be byte-equivalent; release requires fresh clone and extracted ZIP equivalence, matching tag/version/changelog.
- Stable record identities do not reuse normalized titles. Closed tasks leave Board, with evidence in History and only compact discoverability stubs in Notes; durable REQ/DEC/RISK records remain. External packages are adopted before implementation.
- Task-linked traces resolve to a local lifecycle record and Notes detail, protecting the current invariant rather than accumulating edit history. Commentless/generated/vendor/lock/binary boundaries are mapped in Notes/History.
- Stay within selected scope and authority. Preserve material authorized rationale and debt deferral, reason, risk and repayment trigger; trivial choices stay local. A rationale never grants broader authority.
- Establish concrete recovery appropriate to destructive/data-loss-risk work, preserving user changes and known Git state or verified asset-specific backup/rollback. Explicit permanent destruction authority excludes collateral loss.
- Board Owner is responsibility; Branch/Scope and actor mismatch are advisory visibility signals, never locks or authorization.
- Research proportional to unsettled substantial work; favor compatible proven capability. Evaluate license, fit, maintenance/security, constraints, portability and replacement cost. Use independently derived knowledge from incompatible implementations; prefer upstream and small replaceable boundaries.
- Model selection and handoffs are provider-independent. Bounded workers receive scoped, decided work and stop conditions; primary review and closure require actual evidence. Paid APIs/credits require explicit authority. Context efficiency preserves acceptance, correctness, safety and recovery; repeat attempts need a new evidence-backed hypothesis.
- Native security audit reports capability, candidate configuration and observed runtime separately. New candidate files require exact-content approval and preserve existing settings. Native trust, sandbox, effective hooks and hosted rules govern enforcement.
- OS validators implement the same contract; coordination and context footprint reports are advisory. Clean template/valid traces pass; invalid fixtures prove duplicate, orphan and code-reference failures. Lifecycle fixtures prove warning/strict exit without false positives; coordination proves two advisory findings; guardrail/context fixtures prove candidate scope and exact measurement.

## External Interfaces

- GitHub Actions Linux/macOS/Windows runners; GitHub Releases API/`gh`; `muisik/contextrail-template`; `CONTEXTRAIL_TEMPLATE_TOKEN` for mirror publication.
- GitHub Actions `GITHUB_ACTOR`, `GITHUB_HEAD_REF`, `GITHUB_REF_NAME` for advisory branch identity.
- Native project test/verification tools, agent permission settings/CLI and provider-reported usage metrics.

## Known Limits

- Existing projects update only through explicit adoption/update. ContextRail provides policy and local evidence, leaving execution and authority to native controls.
- Lifecycle compaction is structural/heuristic; recoverability sufficiency, decision materiality, delegation authority, debt rationale, semantic correctness and test adequacy require judgment. Code traces prove pointer integrity.
- Security matching/startup probes cannot prove independent enforcement; explicit required protection fails without evidence. Coordination uses declared path prefixes and cannot prove conflict freedom, ownership or account existence.
- Reuse guidance cannot prove dependency/license suitability. ContextRail supplies no model router, multi-agent runtime, paid execution or token billing system. The optional footprint report excludes code/tool output and measures normalized text bytes; provider tokens, cache and total cost require observed usage.
- OS-native script implementations require parity maintenance.

## Decision References

- `DEC-0001`–`DEC-0006` — bounded memory roles, canonical distribution, native validation, synchronized releases, external intake and trace integrity.
- `DEC-0007` — bounded delegation under primary ownership and paid-usage control.
- `DEC-0008`–`DEC-0010` — reuse first, advisory coordination and closed-task compaction.
- `DEC-0011`–`DEC-0012` — proven recoverability and durable authorized rationale.
- `DEC-0013` — minimize recurring context, select sufficient capability by risk, evidence-driven escalation and measured footprint.
