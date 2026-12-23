param([string]$Root = "", [string]$Records = "")
# Read-only context footprint. Text bytes are not provider token counts.
$ErrorActionPreference = "Stop"
if (-not $Root) { $Root = Join-Path $PSScriptRoot ".." }
$Root = (Resolve-Path -LiteralPath $Root).Path
$Memory = Join-Path $Root "project-memory"
$Wanted = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
if ($Records) {
    foreach ($Id in $Records.Split(',')) {
        if ($Id -cnotmatch '^(TASK|DEC|REQ|RISK)-[0-9]{4}$') { Write-Output "ERROR invalid context record ID"; exit 2 }
        $null = $Wanted.Add($Id)
    }
}
$Files = @((Join-Path $Root "AGENTS.md"),(Join-Path $Memory "SYSTEM.md"),(Join-Path $Memory "BOARD.md"),(Join-Path $Memory "NOTES.md"),(Join-Path $Memory "HISTORY.md"))
foreach ($File in $Files) {
    if (-not (Test-Path -LiteralPath $File -PathType Leaf)) { Write-Output "ERROR missing context file: $File"; exit 2 }
}

# Normalize BOM and line endings; each logical line has one LF, including the last.
$Bootstrap = 0L; $Notes = 0L; $History = 0L; $Chosen = 0L
$Seen = [Collections.Generic.Dictionary[string,int]]::new([StringComparer]::Ordinal)
foreach ($File in $Files) {
    $Selected = $false
    foreach ($Line in [IO.File]::ReadLines($File,[Text.Encoding]::UTF8)) {
        $Bytes = [Text.Encoding]::UTF8.GetByteCount($Line) + 1
        if ($File -eq $Files[3]) {
            $Notes += $Bytes
            if ($Line.StartsWith('## ')) {
                $Selected = $false
                if ($Line -cmatch '^##\s+(\S+)') {
                    $Id = $Matches[1]
                    $Selected = $Wanted.Contains($Id)
                    if ($Selected) {
                        if (-not $Seen.ContainsKey($Id)) { $Seen[$Id] = 0 }
                        $Seen[$Id]++
                    }
                }
            }
            if ($Selected) { $Chosen += $Bytes }
        } elseif ($File -eq $Files[4]) { $History += $Bytes }
        else { $Bootstrap += $Bytes }
    }
}
foreach ($Id in $Wanted) {
    if (-not $Seen.ContainsKey($Id) -or $Seen[$Id] -ne 1) { Write-Output "ERROR missing or duplicate Notes record: $Id"; exit 2 }
}
Write-Output "METRIC UTF-8 bytes (normalized line endings; provider tokens reported separately)"
Write-Output "BOOTSTRAP_BYTES $Bootstrap"
Write-Output "SELECTED_NOTES_BYTES $Chosen"
Write-Output "FULL_NOTES_BYTES $Notes"
Write-Output "HISTORY_BYTES $History"
Write-Output "TARGETED_CONTEXT_BYTES $($Bootstrap + $Chosen)"
Write-Output "FULL_CONTEXT_BYTES $($Bootstrap + $Notes + $History)"
Write-Output "DIFFERENCE_BYTES $($Notes + $History - $Chosen)"
