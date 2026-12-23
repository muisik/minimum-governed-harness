param([string]$Root="",[string]$Agent="",[switch]$Plan,[string]$Apply="")
# Distribution trace: development repository task 0012 (not a user-project task).
# Invariant: New candidate files are created only after approval of an unchanged plan; never overwrite existing settings.
$ErrorActionPreference="Stop"
if (-not $Agent -or ($Plan -and $Apply) -or (-not $Plan -and -not $Apply)) { Write-Output "Specify -Agent and -Plan or -Apply PLAN_HASH"; exit 2 }
if (-not $Root) { $Root = Join-Path $PSScriptRoot ".." }
$Root=(Resolve-Path -LiteralPath $Root).Path
$Defaults=Join-Path $PSScriptRoot "guardrails"
function Present([string]$Path) { return ($null -ne (Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue)) }
function Linked([string]$Path) {
    $item=Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    return ($null -ne $item -and (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0))
}
function Safe-Dir([string]$Path) { return (-not (Linked $Path) -and (-not (Present $Path) -or (Test-Path -LiteralPath $Path -PathType Container))) }
$ExtraTarget=""; $ExtraSource=""
switch ($Agent) {
    "claude" { $Dir=".claude"; $Target="settings.json"; $Source="claude-settings.json" }
    "codex" { $Dir=".codex"; $Target="config.toml"; $Source="codex-config.toml"; $ExtraTarget="rules/contextrail.rules"; $ExtraSource="codex.rules" }
    "antigravity" {
        Write-Output "GUARDRAIL antigravity NATIVE_OPERATOR_PLAN (no automatic config mutation)"
        & (Join-Path $Defaults "capabilities.ps1") -Agent antigravity
        Get-Content -LiteralPath (Join-Path $Defaults "antigravity-plan.txt")
        if ($Plan) { exit 0 }; exit 2
    }
    default { Write-Output "GUARDRAIL fallback: discover documented native controls, prepare diff, request user approval, verify canaries; unsupported stays UNVERIFIED"; if ($Plan) { exit 0 }; exit 2 }
}
$Folder=Join-Path $Root $Dir
if (-not (Safe-Dir $Folder)) { Write-Output "ERROR target directory unsafe"; exit 2 }
$Dest=Join-Path $Folder $Target
$SourcePath=Join-Path $Defaults $Source
if ($Agent -eq "claude" -and (Present (Join-Path $Folder "settings.local.json"))) {
    Write-Output "GUARDRAIL fallback: existing local settings preserved"; if ($Plan) { exit 0 }; exit 2
}
if (Present $Dest) {
    $matchesCandidate=$false
    if (-not (Linked $Dest) -and (Test-Path -LiteralPath $Dest -PathType Leaf)) {
        try { $matchesCandidate=(Get-FileHash -LiteralPath $Dest).Hash -eq (Get-FileHash -LiteralPath $SourcePath).Hash } catch {}
    }
    if ($matchesCandidate) {
        Write-Output "GUARDRAIL unchanged: candidate already exists (runtime UNVERIFIED)"
    } else { Write-Output "GUARDRAIL fallback: existing configuration preserved; prepare a user-reviewed native merge" }
    if ($Plan) { exit 0 }; exit 2
}
$ExtraDest=$null
if ($ExtraTarget) {
    $ExtraDest=Join-Path $Folder $ExtraTarget
    if (-not (Safe-Dir (Split-Path -Parent $ExtraDest))) { Write-Output "ERROR secondary directory unsafe"; exit 2 }
    if (Present $ExtraDest) {
        Write-Output "GUARDRAIL fallback: existing rules preserved"; if ($Plan) { exit 0 }; exit 2
    }
}
if ($Apply -and $env:CI) { Write-Output "ERROR setup disabled in CI"; exit 2 }
if ($Agent -eq "claude") { & (Join-Path $Defaults "capabilities.ps1") -Agent claude }
if ($Agent -eq "codex") {
    $capability = & (Join-Path $Defaults "capabilities.ps1") -Agent codex -Probe
    $status = $LASTEXITCODE
    Write-Output $capability
    if ($status -ne 0) {
        Write-Output "GUARDRAIL fallback: native candidate not installed; review applicable controls with operator"
        Write-Output "GUARDRAIL codex fallback: review codex.rules separately, optional Git pre-push and AGENTS.md; no profile activated"
        if ($Plan) { exit 0 }; exit 2
    }
}
$sha=[Security.Cryptography.SHA256]::Create()
try {
    function Digest-Bytes([byte[]]$Bytes) { return ([BitConverter]::ToString($sha.ComputeHash($Bytes))).Replace("-","").ToLowerInvariant() }
    $SourceBytes=[IO.File]::ReadAllBytes($SourcePath)
    $SourceHash=Digest-Bytes $SourceBytes
    $Text="ROOT $Root`nAGENT $Agent`nCREATE $Dir/$Target`nSHA256 $SourceHash`n" + [Text.Encoding]::UTF8.GetString($SourceBytes)
    if ($ExtraTarget) {
        $ExtraBytes=[IO.File]::ReadAllBytes((Join-Path $Defaults $ExtraSource))
        $ExtraHash=Digest-Bytes $ExtraBytes
        $Text+="`nCREATE $Dir/$ExtraTarget`nSHA256 $ExtraHash`n"+[Text.Encoding]::UTF8.GetString($ExtraBytes)
    }
    $Hash=Digest-Bytes ([Text.Encoding]::UTF8.GetBytes($Text))
} finally { $sha.Dispose() }
if ($Plan) { Write-Output $Text; Write-Output "PLAN_HASH $Hash"; Write-Output "Review candidate and installed version; approval must be obtained from a human. Never trust/activate automatically."; exit 0 }
if ($Apply -cne $Hash) { Write-Output "ERROR plan changed or approval hash incorrect"; exit 2 }
function Create-New([string]$Destination,[byte[]]$Bytes) {
    $parent=Split-Path -Parent $Destination
    if (-not (Safe-Dir $parent)) { throw "Unsafe destination" }
    [IO.Directory]::CreateDirectory($parent) | Out-Null
    if (-not (Safe-Dir $parent)) { throw "Unsafe destination" }
    $temp=Join-Path $parent (".contextrail-plan."+[Guid]::NewGuid().ToString("N"))
    try {
        $stream=[IO.File]::Open($temp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($Bytes,0,$Bytes.Length) } finally { $stream.Dispose() }
        [IO.File]::Move($temp,$Destination)
    } finally {
        if (Test-Path -LiteralPath $temp -PathType Leaf) { Remove-Item -LiteralPath $temp -Force }
    }
}
try {
    Create-New $Dest $SourceBytes
    if ($Agent -eq "codex") { Create-New $ExtraDest $ExtraBytes }
} catch { Write-Output "ERROR candidate installation failed or partial; review files without overwrite"; exit 2 }
Write-Output "GUARDRAIL candidate installed; runtime trust and external authority UNVERIFIED. Restart/review and run live tests."
exit 0
