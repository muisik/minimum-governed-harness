param([string]$Root = "", [switch]$RequireGuardrails, [switch]$ProbeCapabilities)
# Distribution trace: development repository task 0012 (not a user-project task).
# Invariant: A local candidate is never evidence of active enforcement.
$ErrorActionPreference = "Stop"
if (-not $Root) { $Root = Join-Path $PSScriptRoot ".." }
$Root = (Resolve-Path -LiteralPath $Root).Path
$Defaults = Join-Path $PSScriptRoot "guardrails"
function Present([string]$Path) { return ($null -ne (Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue)) }
function Linked([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    return ($null -ne $item -and (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0))
}
function Compare-Candidate([string]$Path,[string]$Reference,[string]$Parent,[string]$Name) {
    if ((Linked $Parent) -or (Linked $Path) -or ((Present $Path) -and -not (Test-Path -LiteralPath $Path -PathType Leaf))) {
        Write-Output "GUARDRAIL $Name UNVERIFIED (non-regular or linked configuration)"
    } elseif (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Output "GUARDRAIL $Name MISSING (candidate not present)"
    } else {
        try {
            if ((Get-FileHash -LiteralPath $Path).Hash -eq (Get-FileHash -LiteralPath $Reference).Hash) {
                Write-Output "GUARDRAIL $Name CONFIGURED (candidate matches; runtime trust and enforcement UNVERIFIED)"
            } else {
                Write-Output "GUARDRAIL $Name UNVERIFIED (existing custom configuration; agent-assisted review)"
            }
        } catch {
            Write-Output "GUARDRAIL $Name UNVERIFIED (configuration could not be compared; agent-assisted review)"
        }
    }
}
$found = $false
$claude = Join-Path $Root ".claude"; $codex = Join-Path $Root ".codex"
if ((Get-Command claude -ErrorAction SilentlyContinue) -or (Present $claude)) {
    $found = $true
    & (Join-Path $Defaults "capabilities.ps1") -Agent claude
    Compare-Candidate (Join-Path $claude "settings.json") (Join-Path $Defaults "claude-settings.json") $claude "claude"
    if (-not (Linked $claude) -and (Present (Join-Path $claude "settings.local.json"))) {
        Write-Output "GUARDRAIL claude-local-override UNVERIFIED (existing local settings require review)"
    }
    Write-Output "RUNTIME claude UNVERIFIED (native trust, active permissions and independent authority)"
}
if ((Get-Command codex -ErrorAction SilentlyContinue) -or (Present $codex)) {
    $found = $true
    & (Join-Path $Defaults "capabilities.ps1") -Agent codex -Probe:$ProbeCapabilities
    Compare-Candidate (Join-Path $codex "config.toml") (Join-Path $Defaults "codex-config.toml") $codex "codex"
    if (Linked $codex) { Write-Output "GUARDRAIL codex-rules UNVERIFIED (linked directory)" }
    else {
        $rules = Join-Path $codex "rules"
        Compare-Candidate (Join-Path $rules "contextrail.rules") (Join-Path $Defaults "codex.rules") $rules "codex-rules"
    }
    Write-Output "RUNTIME codex UNVERIFIED (profile startup alone is not deny evidence; independent authority unverified)"
    Write-Output "RUNTIME codex-rules UNVERIFIED (command evaluation and native trust require separate evidence)"
}
$agents = Join-Path $Root ".agents"
$antigravityApp = $env:OS -eq "Windows_NT" -and (
    (Test-Path -LiteralPath "$env:LOCALAPPDATA\Programs\Antigravity\Antigravity.exe" -PathType Leaf) -or
    (Test-Path -LiteralPath "$env:ProgramFiles\Google\Antigravity\Antigravity.exe" -PathType Leaf))
if ($antigravityApp -or (Get-Command agy -ErrorAction SilentlyContinue) -or (Get-Command antigravity -ErrorAction SilentlyContinue) -or (Present $agents)) {
    $found = $true
    & (Join-Path $Defaults "capabilities.ps1") -Agent antigravity
    Write-Output "GUARDRAIL antigravity UNVERIFIED (review existing project rules, inherited permissions and preset; use setup -Agent antigravity -Plan)"
    Write-Output "RUNTIME antigravity UNVERIFIED (verify direct file, command and sandbox behavior separately)"
}
if (-not $found) { Write-Output "GUARDRAIL discovery UNVERIFIED (no recognized agent; agent-assisted fallback)" }
if (Get-Command git -CommandType Application -ErrorAction SilentlyContinue) {
    Write-Output "CAPABILITY git-pre-push AVAILABLE (local candidate; review actual hook chain)"
    $gitDir=Join-Path $Root ".git"
    if ((Test-Path -LiteralPath $gitDir -PathType Container) -and -not (Linked $gitDir)) {
        $hooks=Join-Path $gitDir "hooks"
        Compare-Candidate (Join-Path $hooks "pre-push") (Join-Path $Defaults "pre-push") $hooks "git-default-pre-push"
    } else { Write-Output "GUARDRAIL git-pre-push UNVERIFIED (custom or absent Git directory)" }
    Write-Output "RUNTIME git-pre-push UNVERIFIED (effective hooksPath and remote branch rules require independent checks)"
}
Write-Output "RUNTIME independent-authority UNVERIFIED (external authority, live runtime and remote rules require verification)"
if ($RequireGuardrails) { Write-Output "GUARDRAIL required runtime evidence is unavailable"; exit 2 }
exit 0
