# ContextRail: TASK-0013
# Invariant: Context footprint measures exact selected records without printing their contents or claiming token counts.
$ErrorActionPreference = 'Stop'
$Script = Join-Path (Split-Path $PSScriptRoot -Parent) 'template/scripts/measure-context.ps1'
$T = Join-Path ([IO.Path]::GetTempPath()) ('contextrail-context-' + [guid]::NewGuid().ToString('N'))
$Memory = Join-Path $T 'project-memory'
[IO.Directory]::CreateDirectory($Memory) | Out-Null
function Run-Measure([string]$Ids='', [int]$Expected=0) {
    $ScriptArgs = @('-Root',$T)
    if ($Ids) { $ScriptArgs += @('-Records',$Ids) }
    $Output = & powershell -NoProfile -ExecutionPolicy Bypass -File $Script @ScriptArgs 2>&1
    if ($LASTEXITCODE -ne $Expected) { throw "Unexpected exit $LASTEXITCODE; expected $Expected; $Output" }
    return $Output
}
try {
    [IO.File]::WriteAllText((Join-Path $T 'AGENTS.md'),"guide`n")
    [IO.File]::WriteAllText((Join-Path $Memory 'SYSTEM.md'),"system`n")
    [IO.File]::WriteAllText((Join-Path $Memory 'BOARD.md'),"board`n")
    [IO.File]::WriteAllText((Join-Path $Memory 'HISTORY.md'),"old`n")
    $NotesFile = Join-Path $Memory 'NOTES.md'
    $Notes = @('# Notes','## TASK-0001 - chosen','body','### Detail','x','## TASK-0002 - other','other','## DEC-0001 - choice','why') -join "`r`n"
    [IO.File]::WriteAllText($NotesFile,$Notes,[Text.UTF8Encoding]::new($true))
    $Output = Run-Measure 'TASK-0001,DEC-0001,TASK-0001'
    foreach ($Line in @('BOOTSTRAP_BYTES 19','SELECTED_NOTES_BYTES 65','FULL_NOTES_BYTES 100','HISTORY_BYTES 4','TARGETED_CONTEXT_BYTES 84','FULL_CONTEXT_BYTES 123','DIFFERENCE_BYTES 39')) {
        if ($Output -cnotcontains $Line) { throw "Missing $Line" }
    }
    if (($Output | Out-String) -match 'chosen|body|other') { throw 'Context content leaked' }
    Write-Host 'PASS exact record selection, normalization, deduplication and footprint'
    if ((Run-Measure) -cnotcontains 'SELECTED_NOTES_BYTES 0') { throw 'Bootstrap measurement failed' }
    foreach ($Ids in @('TASK-9999','TASK-00010','TASK-0001,')) { $null = Run-Measure $Ids 2 }
    [IO.File]::AppendAllText($NotesFile,"`n## TASK-0001 - duplicate`n")
    if ((Run-Measure 'TASK-0001' 2) -cnotcontains 'ERROR missing or duplicate Notes record: TASK-0001') { throw 'Duplicate accepted' }
    Write-Host 'PASS bootstrap-only, invalid/missing/duplicate record rejection'
} finally {
    # The directory is uniquely created above and contains only test fixtures.
    [IO.Directory]::Delete($T,$true)
}
