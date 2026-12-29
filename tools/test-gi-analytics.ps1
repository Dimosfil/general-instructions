[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$source = (Resolve-Path "$PSScriptRoot/..").Path
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('gi-analytics-' + [guid]::NewGuid().ToString('N'))
$directory = Join-Path $fixture 'docs/analytics'
$index = Join-Path $directory 'INDEX.md'

function Test-AnalyticsPacket([string]$Command, [string[]]$Expected, [string[]]$Excluded = @()) {
    $packet = & "$fixture/tools/get-gi-context.ps1" -CommandText $Command -SkipUpdateCheck
    foreach ($word in $Expected) { if (!$packet.Contains($word)) { throw "$Command missing $word" } }
    foreach ($word in $Excluded) { if ($packet.Contains($word)) { throw "$Command leaked $word" } }
    if ($packet.Length -gt 36000) { throw 'Context budget exceeded' }
}

try {
    [void][IO.Directory]::CreateDirectory($fixture)
    & "$source/tools/install-instruction-kit.ps1" -Source $source -TargetPath $fixture | Out-Null
    $metadata = Get-Content "$fixture/tools/project-memory/instruction-kit.json" -Raw | ConvertFrom-Json
    if ($metadata.copied_files -notcontains 'patterns/AGENTS_RUNTIME/09-analytics.md') { throw 'Missing runtime module in manifest' }
    Set-Content "$fixture/tools/project-memory/verification-preferences.json" '{"task_completion_review":{"enabled":false}}'
    foreach ($mode in @(@{}, @{Phase='Complete'}, @{MandatoryOnly=$true})) {
        $packet = & "$fixture/tools/get-gi-context.ps1" -SkipUpdateCheck @mode
        foreach ($rule in '09-analytics.md','search prior research','automatically save','no-save') {
            if (!$packet.Contains($rule)) { throw "Missing $rule" }
        }
    }
    foreach ($alias in 'ги аналитика','ги аналит','ги анал','gi аналитика','gi аналит','gi анал','gi analytics') {
        Test-AnalyticsPacket $alias @('GI route: analytics','No default catalog','Before analysis','Dated history')
    }
    if (Test-Path $directory) { throw 'Empty catalog created during lookup' }

    # Replay agent-maintained state. Loading a catalog never runs a writer.
    [void][IO.Directory]::CreateDirectory($directory)
    $note = "$fixture/tools/summary/design_AGENT_WORK_SUMMARY.md"
    Set-Content $note '# Font decision'
    Set-Content $index @('[Расходы](cost.md) 108000','[Garden](garden.md) sunlight','[check](check.md) literal-title')
    Set-Content "$directory/cost.md" '# Расходы. Prior scenario 66000. Current scenario 108000.'
    $before = (Get-Item $note,$index,"$directory/cost.md").LastWriteTimeUtc.Ticks -join ','
    Test-AnalyticsPacket 'ги аналитика' @('108000','sunlight') @('Font decision')
    foreach ($action in 'сохрани','обнови','проверь','продолжим','save','update','check','continue','') {
        $command = "ги анал $action Расходы".Replace('  ',' ')
        Test-AnalyticsPacket $command @("Requested command: $command",'[Расходы](cost.md) 108000') @('sunlight','Font decision','66000')
    }
    Test-AnalyticsPacket 'gi analytics: check' @('literal-title') @('108000')
    Test-AnalyticsPacket 'ги аналит неизвестная' @('No catalog match') @('108000')
    Test-AnalyticsPacket 'ги старт' @('Font decision') @('108000','ANALYTICS CATALOG')
    Test-AnalyticsPacket 'ги саммари' @('GI route: summary') @('ANALYTICS CATALOG')
    if (((Get-Item $note,$index,"$directory/cost.md").LastWriteTimeUtc.Ticks -join ',') -ne $before) { throw 'Loader changed evidence' }
    Set-Content $index (('bounded line' + [Environment]::NewLine) * 4000 + 'forbidden-tail')
    Test-AnalyticsPacket 'gi analytics' @('Showing 20 of','limited to 32768') @('forbidden-tail')
    $lock = [IO.File]::Open($index, 'Open', 'Read', 'None')
    try { Test-AnalyticsPacket 'ги анал' @('Cannot read docs/analytics/INDEX.md') } finally { $lock.Dispose() }
    'Installed analytics routing, catalog isolation, budgets, failure and preservation checks passed.'
} finally {
    $target = [IO.Path]::GetFullPath($fixture)
    if ((Split-Path $target -Parent) -eq [IO.Path]::GetTempPath().TrimEnd([IO.Path]::DirectorySeparatorChar) -and
        (Split-Path $target -Leaf) -match '^gi-analytics-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $target -Recurse -Force
    }
}
