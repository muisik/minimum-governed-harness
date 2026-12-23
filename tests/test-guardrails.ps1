# ContextRail: TASK-0012
# Invariant: Candidate setup and audit never claim runtime enforcement or overwrite existing config.
$ErrorActionPreference = "Stop"
$Base = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$S = Join-Path $Base "template/scripts"
$Setup = Join-Path $S "setup-guardrails.ps1"
$Check = Join-Path $S "check-guardrails.ps1"
$Validator = Join-Path $S "validate-windows.ps1"
$T = Join-Path ([IO.Path]::GetTempPath()) ("contextrail-test-"+[Guid]::NewGuid().ToString("N"))
$null = [IO.Directory]::CreateDirectory($T)
$SavedCI = $env:CI
$SavedPath = $env:PATH
$SavedProbe = $env:CONTEXTRAIL_FIXTURE_PROBE
$script:N = 0
function Pass([string]$Message) { $script:N++; Write-Host "PASS $Message" }
function Run-Script([string]$File,[string[]]$Arguments,[int]$Expected=0) {
    $Output = & powershell -NoProfile -ExecutionPolicy Bypass -File $File @Arguments 2>&1
    $Status = $LASTEXITCODE
    $Text = $Output | Out-String
    if ($Status -ne $Expected) { throw "Unexpected code $Status, expected $Expected; $Text" }
    return $Text
}
function Has([string]$Text,[string]$Needle) { if (-not $Text.Contains($Needle)) { throw "Missing $Needle" } }
function Digest([string]$Root,[string]$Agent) {
    $Output=Run-Script $Setup @("-Root",$Root,"-Agent",$Agent,"-Plan")
    if ($Output -notmatch '(?m)^PLAN_HASH ([0-9a-f]{64})\s*$') { throw "Plan hash missing" }
    return $Matches[1]
}
function Same([string]$A,[string]$B) { if ((Get-FileHash -LiteralPath $A).Hash -ne (Get-FileHash -LiteralPath $B).Hash) { throw "File mismatch" } }
try {
    $env:CI=""
    # Executable doubles are restricted to this fixture. They do not prove native enforcement.
    $mock=Join-Path $T "mock-bin"; $null=[IO.Directory]::CreateDirectory($mock)
    [IO.File]::WriteAllText((Join-Path $mock "codex.cmd"), @'
@echo off
if "%~1"=="--version" (
  echo codex-cli 0.180.0
  exit /b 0
)
if "%CONTEXTRAIL_FIXTURE_PROBE%"=="unsupported" (
  echo Restricted read-only access requires the elevated Windows sandbox backend 1>&2
  exit /b 1
)
echo CONTEXTRAIL_PROBE_OK
exit /b 0
'@)
    [IO.File]::WriteAllText((Join-Path $mock "agy.cmd"),(@("@echo off","echo agy 1.5.22","exit /b 0") -join [Environment]::NewLine))
    $env:PATH="$mock;$SavedPath"
    $env:CONTEXTRAIL_FIXTURE_PROBE="available"
    $R=Join-Path $T "project with spaces"; $null=[IO.Directory]::CreateDirectory($R)
    $H=Digest $R claude
    if (Test-Path (Join-Path $R ".claude")) { throw "Plan mutated project" }
    if ($H -ne (Digest $R claude)) { throw "Non-deterministic hash" }
    Pass "read-only deterministic plan with spaces"
    $null=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply","wrong") 2
    if (Test-Path (Join-Path $R ".claude")) { throw "Invalid approval mutated project" }
    Pass "incorrect approval refused"
    $ByteScripts=Join-Path $T "byte-scripts"
    Copy-Item -LiteralPath $S -Destination $ByteScripts -Recurse
    $ByteSetup=Join-Path $ByteScripts "setup-guardrails.ps1"
    $ByteRoot=Join-Path $T "byte-identity"; $null=[IO.Directory]::CreateDirectory($ByteRoot)
    $OriginalPlan=Run-Script $ByteSetup @("-Root",$ByteRoot,"-Agent","codex","-Plan")
    if ($OriginalPlan -notmatch '(?m)^PLAN_HASH ([0-9a-f]{64})\s*$') { throw "Plan hash missing" }
    $StaleHash=$Matches[1]
    $ByteSource=Join-Path $ByteScripts "guardrails/codex-config.toml"
    [IO.File]::WriteAllText($ByteSource,[IO.File]::ReadAllText($ByteSource),[Text.UTF8Encoding]::new($true))
    $Text=Run-Script $ByteSetup @("-Root",$ByteRoot,"-Agent","codex","-Apply",$StaleHash) 2
    Has $Text "plan changed or approval hash incorrect"
    if (Test-Path (Join-Path $ByteRoot ".codex")) { throw "Stale byte approval mutated project" }
    Pass "approval binds exact candidate bytes"
    $env:CI="true"
    $null=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply",$H) 2
    $env:CI=""
    if (Test-Path (Join-Path $R ".claude")) { throw "CI mutated project" }
    Pass "CI install refused"
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply",$H)
    $Dest=Join-Path $R ".claude/settings.json"; Same $Dest (Join-Path $S "guardrails/claude-settings.json")
    Has $Text "UNVERIFIED"; Pass "Claude candidate created, no runtime claim"
    $Text=Run-Script $Check @("-Root",$R); Has $Text "claude CONFIGURED"; Has $Text "UNVERIFIED"
    Pass "audit candidate and unverified boundary"
    $Text=Run-Script $Check @("-Root",$R,"-RequireGuardrails") 2; Has $Text "required runtime evidence is unavailable"
    Pass "require fails without runtime evidence"
    $null=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply",$H) 2
    Same $Dest (Join-Path $S "guardrails/claude-settings.json")
    Pass "repeat refuses overwrite"
    [IO.File]::WriteAllText($Dest,'{"custom":"dummy-sensitive-data"}')
    $Hash=(Get-FileHash -LiteralPath $Dest).Hash
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Plan")
    Has $Text "existing configuration preserved"
    if ($Text.Contains("dummy-sensitive-data")) { throw "Config leak" }
    $null=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply",$H) 2
    if ((Get-FileHash -LiteralPath $Dest).Hash -ne $Hash) { throw "Altered custom config" }
    $Text=Run-Script $Check @("-Root",$R); Has $Text "claude UNVERIFIED"
    if ($Text.Contains("dummy-sensitive-data")) { throw "Config leak" }
    Pass "custom configuration preserved"
    $LockedFile=[IO.File]::Open($Dest,[IO.FileMode]::Open,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    try {
        $Text=Run-Script $Check @("-Root",$R)
        Has $Text "configuration could not be compared"; Has $Text "RUNTIME independent-authority UNVERIFIED"
        $Text=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Plan")
        Has $Text "existing configuration preserved"
        $null=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply",$H) 2
    } finally { $LockedFile.Dispose() }
    if ((Get-FileHash -LiteralPath $Dest).Hash -ne $Hash) { throw "Locked configuration changed" }
    Pass "locked configuration remains advisory and unchanged"
    [IO.File]::Copy((Join-Path $S "guardrails/claude-settings.json"),$Dest,$true)
    [IO.File]::WriteAllText((Join-Path $R ".claude/settings.local.json"),'{}')
    $Text=Run-Script $Check @("-Root",$R)
    Has $Text "claude-local-override UNVERIFIED"; Has $Text "claude-sandbox UNSUPPORTED"
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Plan")
    Has $Text "existing local settings preserved"
    if ($Text.Contains("PLAN_HASH")) { throw "Override offered approval" }
    $null=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Apply",$H) 2
    Pass "native Windows Claude sandbox boundary and local override reported"
    $R=Join-Path $T "codex"; $null=[IO.Directory]::CreateDirectory($R)
    $H=Digest $R codex
    $null=Run-Script $Setup @("-Root",$R,"-Agent","codex","-Apply",$H)
    Same (Join-Path $R ".codex/config.toml") (Join-Path $S "guardrails/codex-config.toml")
    Same (Join-Path $R ".codex/rules/contextrail.rules") (Join-Path $S "guardrails/codex.rules")
    $Text=Run-Script $Check @("-Root",$R); Has $Text "codex CONFIGURED"; Has $Text "codex-rules CONFIGURED"
    if ((Get-Content -LiteralPath (Join-Path $R ".codex/config.toml") -Raw) -match '(?m)^\s*approval_policy\s*=') { throw "Candidate overrides operator approval policy" }
    Pass "Codex candidate and rules created"
    $R=Join-Path $T "unsupported"; $null=[IO.Directory]::CreateDirectory($R)
    $H=Digest $R codex
    $env:CONTEXTRAIL_FIXTURE_PROBE="unsupported"
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","codex","-Plan")
    Has $Text "codex-profile UNSUPPORTED"
    if ($Text.Contains("PLAN_HASH")) { throw "Unsupported candidate offered approval" }
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","codex","-Apply",$H) 2
    Has $Text "codex-profile UNSUPPORTED"
    if (Test-Path (Join-Path $R ".codex")) { throw "Unsupported candidate mutated project" }
    $Text=Run-Script $Check @("-Root",$R,"-ProbeCapabilities")
    Has $Text "codex-profile UNSUPPORTED"; Has $Text "RUNTIME codex UNVERIFIED"
    $env:CONTEXTRAIL_FIXTURE_PROBE="available"
    Pass "unsupported capability blocks candidate apply and remains advisory"
    $R=Join-Path $T "conflict"; $null=[IO.Directory]::CreateDirectory((Join-Path $R ".codex/rules"))
    [IO.File]::WriteAllText((Join-Path $R ".codex/rules/contextrail.rules"),"# existing")
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","codex","-Plan"); Has $Text "existing rules preserved"
    if (Test-Path (Join-Path $R ".codex/config.toml")) { throw "Conflicting setup altered project" }
    Pass "existing rules conflict preserved"
    $R=Join-Path $T "linked"; $Outside=Join-Path $T "outside"
    $null=[IO.Directory]::CreateDirectory($R); $null=[IO.Directory]::CreateDirectory($Outside)
    $Junction=Join-Path $R ".claude"
    $null=New-Item -ItemType Junction -Path $Junction -Target $Outside
    try {
        $Text=Run-Script $Setup @("-Root",$R,"-Agent","claude","-Plan") 2
        Has $Text "target directory unsafe"
        $Text=Run-Script $Check @("-Root",$R); Has $Text "linked configuration"
        if (Test-Path -LiteralPath (Join-Path $Outside "settings.json")) { throw "Junction target changed" }
    } finally { [IO.Directory]::Delete($Junction,$false) }
    Pass "Windows junctioned agent configuration rejected"
    $R=Join-Path $T "operator"; $null=[IO.Directory]::CreateDirectory($R)
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","antigravity","-Plan"); Has $Text "NATIVE_OPERATOR_PLAN"
    if ($Text.Contains("PLAN_HASH ")) { throw "Operator plan offered automatic installation" }
    $null=Run-Script $Setup @("-Root",$R,"-Agent","antigravity","-Apply","arbitrary") 2
    if (Test-Path (Join-Path $R ".agents")) { throw "Operator plan mutated project" }
    Pass "Antigravity native operator plan"
    $null=[IO.Directory]::CreateDirectory((Join-Path $R ".agents"))
    $existing=Join-Path $R ".agents/hooks.json"
    [IO.File]::WriteAllText($existing,'{"custom":"dummy-sensitive-data"}')
    $hash=(Get-FileHash -LiteralPath $existing).Hash
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","antigravity","-Plan")
    Has $Text "NATIVE_OPERATOR_PLAN"
    if ($Text.Contains("PLAN_HASH ") -or $Text.Contains("dummy-sensitive-data")) { throw "Operator plan offered mutation or exposed configuration" }
    $null=Run-Script $Setup @("-Root",$R,"-Agent","antigravity","-Apply","arbitrary") 2
    $Text=Run-Script $Check @("-Root",$R)
    Has $Text "antigravity UNVERIFIED"
    if ($Text.Contains("dummy-sensitive-data") -or (Get-FileHash -LiteralPath $existing).Hash -ne $hash) { throw "Existing Antigravity configuration exposed or changed" }
    if ((Get-ChildItem -LiteralPath (Join-Path $R ".agents") -Force).Count -ne 1) { throw "Antigravity setup added executable configuration" }
    Pass "Antigravity existing settings preserved with advisory review"
    $Text=Run-Script $Setup @("-Root",$R,"-Agent","unknown","-Plan"); Has $Text "fallback"
    $null=Run-Script $Setup @("-Root",$R,"-Agent","unknown","-Apply","arbitrary") 2
    Pass "unknown agent fallback"
    $R=Join-Path $T "trace"; $null=[IO.Directory]::CreateDirectory($R)
    Copy-Item -LiteralPath (Join-Path $Base "template/project-memory") -Destination $R -Recurse
    Copy-Item -LiteralPath (Join-Path $Base "template/.contextrail-version") -Destination $R
    [IO.File]::WriteAllText((Join-Path $R ".env"),("ContextRail"+": TASK-9998 dummy"))
    [IO.File]::WriteAllText((Join-Path $R "private.pem"),("ContextRail"+": TASK-9999 dummy"))
    [IO.File]::WriteAllText((Join-Path $R "id_rsa"),("ContextRail"+": TASK-9999 dummy"))
    [IO.File]::WriteAllText((Join-Path $R ".ENV.UPPER"),("ContextRail"+": TASK-9999 dummy"))
    [IO.File]::WriteAllText((Join-Path $R "uppercase.PEM"),("ContextRail"+": TASK-9999 dummy"))
    $Junction=Join-Path $R "linked-source"
    [IO.File]::WriteAllText((Join-Path $Outside "outside.py"),("ContextRail"+": TASK-9999 dummy"))
    $null=New-Item -ItemType Junction -Path $Junction -Target $Outside
    try { $Text=Run-Script $Validator @("-Root",$R,"-Strict") }
    finally { [IO.Directory]::Delete($Junction,$false) }
    if ($Text.Contains("CAPABILITY ") -or $Text.Contains("GUARDRAIL ")) { throw "Normal validation invoked guardrail audit" }
    Pass "known sensitive paths excluded from trace scan"
    $Text=Run-Script $Validator @("-Root",$R,"-Strict","-RequireGuardrails") 2
    Has $Text "required runtime evidence is unavailable"
    Pass "canonical guardrail audit remains explicit and fail-closed"
    [IO.File]::WriteAllText((Join-Path $R "source.py"),("ContextRail"+": TASK-9998 dummy"))
    $Text=Run-Script $Validator @("-Root",$R,"-Strict") 1
    Has $Text "source.py:1 references TASK-9998"
    Pass "ordinary source trace remains enforced"
    Write-Host "PASS $script:N PowerShell guardrail regression scenarios"
} finally {
    $env:CI=$SavedCI
    $env:PATH=$SavedPath
    $env:CONTEXTRAIL_FIXTURE_PROBE=$SavedProbe
    if (Test-Path -LiteralPath $T) { Remove-Item -LiteralPath $T -Recurse -Force }
}
