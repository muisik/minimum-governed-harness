# Adoption Guide

## New repository

Create a project from the clean template repository:

[`isikmuhamm/contextrail-template`](https://github.com/isikmuhamm/contextrail-template)

The template contains no ContextRail README, license, changelog, fixtures, or development history. Every distributed file is intended to remain in the new project.

On first use, the coding agent should:

1. inspect and preserve the current working tree;
2. discover the language, build, test, lint, static-analysis, smoke, and CI entrypoints;
3. inspect `handoffs/incoming/` and adopt any explicitly provided external package through `handoffs/HANDOFF.md`;
4. populate `SYSTEM.md` only from repository evidence;
5. record unfinished work in `BOARD.md`;
6. put task detail, durable rationale, requirements, decisions, risks, and source provenance in `NOTES.md`;
7. integrate the matching ContextRail validator into one canonical verification command;
8. record that command in `AGENTS.md`;
9. review the agent's native security controls and offer applicable project-specific improvements (see native-first security governance below).

## Existing repository or pinned version

Download the clean archive from the official GitHub Release in `minimum-governed-harness`:

```text
contextrail-template-vX.Y.Z.zip
```

The release also provides:

```text
contextrail-template-vX.Y.Z.zip.sha256
contextrail-template-vX.Y.Z.manifest.sha256
```

Verify the archive checksum before extracting it. The per-file manifest can be used to audit or compare installed files later.

Copy or extract the clean payload into the repository root. The required payload is:

```text
AGENTS.md
CLAUDE.md
GEMINI.md
.contextrail-version
.github/copilot-instructions.md
.github/workflows/contextrail.yml
.cursor/rules/00-agents.mdc
handoffs/HANDOFF.md
handoffs/incoming/.gitkeep
handoffs/processed/.gitkeep
project-memory/
scripts/validate-linux.sh
scripts/validate-macos.sh
scripts/validate-windows.ps1
```

Convert existing information by role:

- current implemented architecture and boundaries -> `SYSTEM.md`;
- unfinished tasks -> `BOARD.md`;
- task detail and durable rationale -> `NOTES.md`;
- completed work and verification -> `HISTORY.md`;
- external specifications and work packages awaiting adoption -> `handoffs/incoming/`.

Do not migrate every historical note on day one. Start with current truth, active work, decisions required to continue safely, and any external package that directly governs the requested implementation.

## External package adoption

Place each external package under one stable path:

```text
handoffs/incoming/<package-id>/
```

Then instruct the coding agent to follow `handoffs/HANDOFF.md` before implementation. The agent should:

1. search current local records and relevant code;
2. detect overlap and conflicts;
3. preserve external identifiers as provenance;
4. convert durable requirements, decisions, risks, acceptance criteria, and rationale into Notes;
5. create one short local task per independently verifiable unfinished outcome;
6. run canonical validation;
7. move the source package to `processed/` only when retention remains useful, or remove it according to repository policy.

The raw package is not project memory. Board and Notes become the governed working context.

## Task-linked code trace adoption

Use task-linked comments only for durable behavior boundaries, not every edited line.

```text
ContextRail: TASK-0042
Invariant: Persistent mutation requires explicit authorization.
```

Place the comment before the declaration when the task governs the entire symbol, or before the narrow block or statement when it governs only that behavior. Add the same task marker to the principal regression test when the behavior is testable.

The marker identifies the task that best explains the current behavior. Do not append every task that historically touched the function. Mechanical refactors that preserve the behavior contract do not replace the pointer.

Commentless formats, generated output, vendor sources, binaries, and lock files should not be modified for traceability. Record those boundaries in the corresponding Notes task instead.

## Template and release equivalence

The GitHub Template Repository and versioned release ZIP are derived from the same canonical `template/` directory.

For each release, automation verifies:

1. the version tag, changelog heading, and `.contextrail-version` agree;
2. a fresh clone of `contextrail-template` matches the canonical payload;
3. the generated ZIP extracts to the same payload;
4. checksums and the file manifest are attached to the release.

When the source and published repositories declare the same version, normal CI fails on any file difference.

## Verification integration

The standalone `.github/workflows/contextrail.yml` is an initial safety net. It validates memory and task-linked code-reference integrity on push and pull request.

When a repository already has established CI:

1. add the matching ContextRail validator to the existing canonical verification job;
2. ensure the local canonical command runs both native project checks and ContextRail validation;
3. remove the standalone ContextRail workflow if it would duplicate the same validation.

Do not create a second independent test system.

## Direct validation commands

Linux:

```sh
sh scripts/validate-linux.sh --strict
```

macOS:

```sh
sh scripts/validate-macos.sh --strict
```

Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\validate-windows.ps1 -Strict
```

The scripts use operating-system-provided utilities and require no project-language runtime.

## Minimal conceptual core

The bounded project-memory core remains:

```text
AGENTS.md
project-memory/SYSTEM.md
project-memory/BOARD.md
project-memory/NOTES.md
project-memory/HISTORY.md
```

`handoffs/HANDOFF.md` is the generic external-intake contract, and native code comments provide minimal implementation pointers into that core. Neither creates another canonical memory store.

The published template also includes small tool adapters, OS-native validators, a minimal CI safety net, and empty handoff staging directories so users do not need to design the integration surface themselves.


## Native-first security governance

At adoption or a security-control change, run the read-only audit and report applicable project improvements to the user. Linux/macOS: `sh scripts/check-guardrails.sh`; Windows: `powershell -NoProfile -File scripts/check-guardrails.ps1`. Routine memory validation retains its existing contract. Explicit `--require-guardrails` / `-RequireGuardrails` currently returns exit 2 for a valid project because the audit cannot establish independent runtime evidence; configuration matches alone cannot satisfy this requirement.

Generate a plan with `sh scripts/setup-guardrails.sh --agent claude --plan` (or codex/antigravity). On Windows use `powershell -NoProfile -File scripts/setup-guardrails.ps1 -Agent claude -Plan`. Review the installed runtime and proposed changes. For Claude Code and Codex, obtain human approval and use the printed plan fingerprint with `--apply HASH` / `-Apply HASH`. The installer creates new candidate files only. Existing configuration, overrides and hook chains require a reviewed native change. The fingerprint includes exact source-file digests.

| Agent | Setup recommendation | Compatibility |
|---|---|---|
| Claude Code | Project file/command permissions and Bash sandbox candidate | Native sandbox on macOS/Linux/WSL2; review native file and command rules on Windows |
| Codex | Project permissions profile and command rules | Compatible native sandbox backend, project trust and managed policy |
| Antigravity | Native project permission guidance and operator review | Available settings and controls in the installed app/CLI |
| Other agents | Agent-assisted native control review | Runtime-specific documentation and operator approval |

Review [Claude Code permissions](https://code.claude.com/docs/en/permissions) and [sandbox support](https://code.claude.com/docs/en/sandboxing) for the installed version. The candidate includes Bash and PowerShell command rules. Bash sandboxing requires macOS, Linux or WSL2. On native Windows, validate file and command permissions separately. Start the agent in the intended project directory and review settings from all active scopes before applying a candidate.

Codex plan/apply probes startup of the proposed restriction class using a disposable no-op sandbox with the existing backend and managed configuration. A compatible sandbox setup is required for installation. The candidate selects a permission profile and inherits the existing approval policy; review the effective policy and compatibility with any legacy sandbox settings before activation. For an explicit probe without setup, use `sh scripts/check-guardrails.sh --probe-capabilities` or `powershell -NoProfile -File scripts/check-guardrails.ps1 -ProbeCapabilities`. Review [Codex command rules](https://developers.openai.com/codex/rules): the supplied prefix rules concern requests to run outside the sandbox, and only match their specified argument prefixes.

Antigravity returns a read-only operator plan. Use the native project permission UI/CLI to propose selective file Deny and command Ask where supported, preserving the user's preset and existing settings. Explicit rules take precedence over presets, and Turbo disables terminal sandboxing. Review direct file and terminal controls separately using the [Antigravity permission documentation](https://antigravity.google/docs/permissions/). For manual or operator-assisted changes, show the user a minimal proposed change and obtain approval.

The optional `scripts/guardrails/pre-push` protects main/master from rewrites and deletion in its active local hook chain. Have the agent inspect the hook location, review existing hooks and propose integration with user approval. Preserve the chain and verify with a disposable local bare repository. Hosted branch rules provide independent protection.

Test normal and restricted actions with synthetic files and temporary repositories. Record the capability, matching configuration and observed runtime outcome separately. Review legitimate sample-file exceptions such as .env.example with the user. Keep secrets and approval tokens out of committed plan data.

## Context efficiency and measurement

Use the bounded System and Board first, then only the selected task's exact Notes IDs. Reuse current tool evidence, retrieve errors and relevant source in targeted excerpts, and expand when correctness requires it. Keep project-maintained instructions compact and retain durable rationale in the existing records.

For cross-session/model execution, prepare the task's compact brief in Notes or the native handoff: outcome, scope and relevant exact IDs, decided behavior/invariants, acceptance, verification, stop conditions and current recoverable state when resuming. The operator controls model selection; a cheaper model is appropriate when the work is sufficiently bounded and decided. Escalate conflicting requirements, material risk or two distinct unsuccessful attempts on the same failure without meaningful progress; return the observed evidence and next decision to capable ownership. Project-specific retry limits can override this default.

Run the optional local context footprint report from the project root. Replace the example IDs with the selected task and the relevant records, or omit the records argument to measure bootstrap alone.

```sh
sh scripts/measure-context.sh --records TASK-0001,DEC-0001
```

```powershell
powershell -NoProfile -File scripts/measure-context.ps1 -Records TASK-0001,DEC-0001
```

The report counts UTF-8 bytes using one LF per logical line, with BOM and CRLF normalized. Bootstrap includes `AGENTS.md`, `SYSTEM.md` and `BOARD.md`. Targeted context adds exact selected Notes sections; the full-context baseline adds all of Notes and History instead. Duplicate requested IDs count once; missing or ambiguous IDs fail. The report prints sizes and IDs only for errors, and runs separately from canonical validation. Additional instruction files, handoffs, retrieved code, conversation and tool outputs fall outside this baseline.

### Benchmark actual model usage

As an initial reproducible footprint benchmark, the ContextRail development repository's two always-retrieved sources were compacted between the v1.6.0 tag and the 1.7.0 candidate. File sizes below are UTF-8 bytes from the source checkout (LF line endings, excluding other inputs).

| Source | v1.6.0 | 1.7.0 candidate | Reduction |
|---|---:|---:|---:|
| Canonical `template/AGENTS.md` | 27,596 | 15,925 | 42.3% |
| Development `project-memory/SYSTEM.md` | 18,196 | 9,908 | 45.5% |
| Combined | 45,792 | 25,833 | 43.6% |

This benchmark compares recurring source text, with native token/cost experiments defined below.

1. Choose repeatable tasks with fixed initial repository states and equivalent acceptance tests. Compare full-memory retrieval and bounded retrieval using the same model first.
2. Run each scenario in a fresh comparable session. Record provider-reported input, cached input (if available), output tokens, actual billed cost or usage-limit impact, elapsed time and retries. Keep missing metrics unknown.
3. Run the same verification and independent review in both cases. Count corrective work and failed attempts in the totals. Evaluate capability-based model changes as a separate experiment with equivalent task outcomes.
4. Report measured footprint separately from observed model usage. A byte reduction provides a reproducible text-size comparison; token and cost savings depend on the provider tokenizer, caching, retrieved code and execution behavior.
