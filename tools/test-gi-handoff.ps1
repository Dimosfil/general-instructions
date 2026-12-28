[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$source = (Resolve-Path "$PSScriptRoot/..").Path
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('gi-handoff-' + [guid]::NewGuid().ToString('N'))
$notes = Join-Path $fixture 'tools/summary'

function Assert-Packet([string]$Packet, [string[]]$Expected, [string[]]$Excluded = @()) {
    foreach ($word in $Expected) { if (!$Packet.Contains($word)) { throw "Missing $word" } }
    foreach ($word in $Excluded) { if ($Packet.Contains($word)) { throw "Unexpected $word" } }
    if ($Packet.Length -gt 35000) { throw 'Startup budget exceeded' }
}

function Read-Packet([string]$Command) {
    & "$fixture/tools/get-gi-context.ps1" -CommandText $Command -SkipUpdateCheck
}

try {
    [void][IO.Directory]::CreateDirectory($fixture)
    & "$source/tools/install-instruction-kit.ps1" -Source $source -TargetPath $fixture | Out-Null
    Set-Content "$fixture/tools/project-memory/verification-preferences.json" '{"task_completion_review":{"enabled":false}}'
    foreach ($phase in 'Work','Complete') {
        $packet = & "$fixture/tools/get-gi-context.ps1" -Phase $phase -SkipUpdateCheck
        Assert-Packet $packet @('automatically save','even without code','no-save','greetings, repeats','01-purpose.md')
    }
    Set-Content "$notes/README.md" '# Never select me'
    Assert-Packet (Read-Packet 'gi start') @('No handoff summary found.') @('Never select me')
    Set-Content "$notes/topic-analysis.md" "# А`nOld estimate 20"
    Assert-Packet (Read-Packet 'ги старт') @('Legacy candidate: tools/summary/topic-analysis.md','Old estimate 20') @('Never select me')

    # Replay the answering agent's Markdown output. Neither the loader nor
    # a quiet Stop has authority to derive decisions from raw prompts.
    $a = "$notes/2026_AGENT_WORK_SUMMARY.md"
    Set-Content $a "# А`n12 vs 15 min excluding questions. Corrected after recount.`nOpen: include questions? [Lecture](../../docs/lecture.md)"
    (Get-Item "$notes/topic-analysis.md").LastWriteTimeUtc = [datetime]::UtcNow.AddDays(-2)
    (Get-Item $a).LastWriteTimeUtc = [datetime]::UtcNow.AddDays(-1)
    $state = @('12 vs 15 min excluding questions','Corrected after recount','Open: include questions?', 'docs/lecture.md')
    Assert-Packet (Read-Packet 'gi start') $state @('Old estimate')
    Set-Content "$notes/garden_AGENT_WORK_SUMMARY.md" "# Б`nOpen: sunlight?"
    $timestamps = (Get-ChildItem $notes).LastWriteTimeUtc.Ticks -join ','
    Assert-Packet (Read-Packet 'ги старт, продолжим А') $state @('sunlight','Old estimate')
    Assert-Packet (Read-Packet 'gi restore Lecture') $state
    Assert-Packet (& "$fixture/tools/agent-start.ps1" -Topic А) $state
    Assert-Packet (& "$fixture/tools/agent-start.ps1") @('Open: sunlight?') @('12 vs 15')
    Assert-Packet (Read-Packet 'gi start Unknown') @('No matching topic') @('sunlight')
    if (((Get-ChildItem $notes).LastWriteTimeUtc.Ticks -join ',') -ne $timestamps) { throw 'Restore changed notes' }

    Set-Content "$notes/a-analysis.md" '# Debate one'
    Set-Content "$notes/b-analysis.md" '# Debate two'
    Assert-Packet (Read-Packet 'gi start Debate') @('Ambiguous topic','Debate one','Debate two')
    Set-Content "$notes/one_AGENT_WORK_SUMMARY.md" "# Agent Work Summary`n## Survey cost"
    Set-Content "$notes/two_AGENT_WORK_SUMMARY.md" "# Agent Work Summary`n## Survey quality"
    Assert-Packet (Read-Packet 'gi start Survey') @('Ambiguous topic','Survey cost','Survey quality')
    1..60 | ForEach-Object { Set-Content "$notes/$_-analysis.md" ('x' * 20000) }
    Set-Content "$notes/index.md" '[Agenda](2026_AGENT_WORK_SUMMARY.md)'
    Assert-Packet (Read-Packet 'gi start Agenda') ($state + 'Search limited to 40 notes')
    Assert-Packet (Read-Packet 'gi start garden') @('sunlight','Search limited')
    $locked = [IO.File]::Open($a, 'Open', 'Read', 'None')
    try {
        $blocked = $false
        try { [IO.File]::WriteAllText($a, 'forbidden') }
        catch [IO.IOException] { $blocked = $_.Exception.Message.Contains([IO.Path]::GetFullPath($a)) }
        if (!$blocked) { throw 'Exclusive lock did not surface the failed write path' }
        Assert-Packet (Read-Packet 'gi start Agenda') @('Cannot read tools/summary/2026_AGENT_WORK_SUMMARY.md')
    } finally { $locked.Dispose() }
    Assert-Packet (Read-Packet 'gi start Agenda') $state
    'Installed handoff rules, restore, wrapper, limits and failure cases passed.'
} finally {
    $target = [IO.Path]::GetFullPath($fixture)
    if ((Split-Path $target -Parent) -eq [IO.Path]::GetTempPath().TrimEnd([IO.Path]::DirectorySeparatorChar) -and
        (Split-Path $target -Leaf) -match '^gi-handoff-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $target -Recurse -Force
    }
}
