param([ValidateSet("codex","antigravity","claude")][string]$Agent,[switch]$Probe)
$ErrorActionPreference = "Stop"
$WindowsHost = $env:OS -eq "Windows_NT"
function Find-Command([string]$Name) {
    Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
}
function Version-Of($Command) {
    if ($null -eq $Command) { return "" }
    try {
        $text = (& $Command.Source --version 2>&1 | Out-String)
        if ($LASTEXITCODE -eq 0 -and $text -match '\b(\d+\.\d+\.\d+(?:\.\d+)?(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?)\b') { return $Matches[1] }
    } catch {}
    return ""
}
if ($Agent -eq "claude") {
    $version = Version-Of (Find-Command "claude")
    Write-Output "CAPABILITY claude-native UNVERIFIED (CLI version: $version; review native settings and restart)"
    if ($WindowsHost) { Write-Output "CAPABILITY claude-sandbox UNSUPPORTED (native Windows; WSL2 supports Bash sandboxing; review file and command permissions separately)" }
    else { Write-Output "CAPABILITY claude-sandbox UNVERIFIED (review platform prerequisites and active sandbox)" }
    exit 2
}
if ($Agent -eq "antigravity") {
    $version = Version-Of (Find-Command "agy")
    $surface = "cli"
    if (-not $version -and $WindowsHost) {
        $surface = "app"
        foreach ($path in @("$env:LOCALAPPDATA\Programs\Antigravity\Antigravity.exe","$env:ProgramFiles\Google\Antigravity\Antigravity.exe")) {
            if (Test-Path -LiteralPath $path -PathType Leaf) {
                $version = (Get-Item -LiteralPath $path).VersionInfo.ProductVersion
                break
            }
        }
    }
    Write-Output "CAPABILITY antigravity-native UNVERIFIED ($surface version: $version; review project permissions, preset and sandbox using operator plan)"
    exit 2
}
$codex = Find-Command "codex"
$version = Version-Of $codex
Write-Output "CAPABILITY codex-rules UNVERIFIED (CLI version: $version; use execpolicy check and live verification)"
if (-not $version -or -not $Probe) {
    Write-Output "CAPABILITY codex-profile UNVERIFIED (explicit disposable sandbox probe required)"
    exit 2
}
# Explicit disposable no-op under the proposed restriction class; never request trust, model access, or an elevated backend.
$probeRoot = Join-Path ([IO.Path]::GetTempPath()) ("contextrail-probe-" + [guid]::NewGuid().ToString("N"))
$nested = Join-Path $probeRoot "nested"
try {
    [IO.Directory]::CreateDirectory($nested) | Out-Null
    [IO.File]::WriteAllText((Join-Path $probeRoot ".env"),"dummy")
    [IO.File]::WriteAllText((Join-Path $nested ".env.local"),"dummy")
    $profile = "permissions.contextrail_probe={extends=':workspace',filesystem={':workspace_roots'={'.env'='deny','.env.*'='deny','**/.env'='deny','**/.env.*'='deny'}},network={enabled=false}}"
    $shell = if ($WindowsHost) { @("cmd.exe","/d","/c","echo CONTEXTRAIL_PROBE_OK") } else { @("sh","-c","echo CONTEXTRAIL_PROBE_OK") }
    $previousPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $output = "" | & $codex.Source sandbox --include-managed-config -C $probeRoot -P contextrail_probe -c $profile -- @shell 2>&1
        $status = $LASTEXITCODE
    } finally { $ErrorActionPreference = $previousPreference }
    $text = $output | Out-String
    if ($status -eq 0 -and $text -match '(?m)^CONTEXTRAIL_PROBE_OK\s*$') {
        Write-Output "CAPABILITY codex-profile AVAILABLE (CLI $version; disposable restricted profile started; runtime deny UNVERIFIED)"
        exit 0
    }
    if ($text -match 'Restricted read-only access requires the elevated Windows sandbox backend') {
        Write-Output "CAPABILITY codex-profile UNSUPPORTED (CLI $version; current Windows backend cannot apply deny-read; use native operator fallback)"
    } else {
        Write-Output "CAPABILITY codex-profile UNVERIFIED (CLI $version; disposable startup probe failed; exit $status)"
    }
    exit 2
} catch {
    Write-Output "CAPABILITY codex-profile UNVERIFIED (disposable startup probe unavailable)"
    exit 2
} finally {
    foreach ($file in @((Join-Path $nested ".env.local"),(Join-Path $probeRoot ".env"))) {
        if (Test-Path -LiteralPath $file -PathType Leaf) { Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue }
    }
    try { [IO.Directory]::Delete($nested) } catch {}
    try { [IO.Directory]::Delete($probeRoot) } catch {}
}
