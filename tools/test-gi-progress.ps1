[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$source = (Resolve-Path "$PSScriptRoot/..").Path
$dir = Join-Path ([IO.Path]::GetTempPath()) ('gi-progress-' + [guid]::NewGuid().ToString('N'))
$project = Join-Path $dir 'project'
$installer = "$source/tools/install-instruction-kit.ps1"
$metadata = "$project/tools/project-memory/instruction-kit.json"
$receipt = "$project/tools/summary/gi-update-progress.tmp"
$check = "$project/tools/check-instruction-kit-updates.ps1"
$options = @{InstructionKitPath=$metadata; SharedLibraryPath=$source}

function Assert-Blocked([scriptblock]$Step,[string]$Reason) {
    $message = ''
    try { & $Step *> $null } catch { $message = $_.Exception.Message }
    if (!$message.Contains($Reason)) { throw "Expected '$Reason', got '$message'." }
}

function Invoke-TestGit([string[]]$Arguments) {
    $binary = (Get-Command git -CommandType Application | Select-Object -First 1).Source
    if ($IsWindows -and $binary -notmatch '[\\/](mingw64|mingw32|clangarm64)[\\/]bin[\\/]git\.exe$') {
        $base = Split-Path (Split-Path $binary)
        $binary = 'mingw64','mingw32','clangarm64' | ForEach-Object { "$base/$_/bin/git.exe" } |
            Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
        if (!$binary) { throw 'Native Git required.' }
    }
    $start = [Diagnostics.ProcessStartInfo]::new($binary)
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $nullPath = if ($IsWindows) { 'NUL' } else { '/dev/null' }
    foreach ($arg in @('--no-pager','-C',$project,'-c','core.fsmonitor=false','-c',"core.hooksPath=$nullPath") + $Arguments) {
        $start.ArgumentList.Add($arg)
    }
    $proc = [Diagnostics.Process]::Start($start)
    try {
        $stdout = $proc.StandardOutput.ReadToEndAsync()
        $stderr = $proc.StandardError.ReadToEndAsync()
        $proc.WaitForExit()
        if ($proc.ExitCode) { throw $stderr.Result }
        return $stdout.Result
    } finally { $proc.Dispose() }
}

try {
    [void][IO.Directory]::CreateDirectory($project)
    $entry = "$project/AGENTS.md"
    foreach ($bad in @("<!--gi-->custom<!--/gi-->", "<!--gi-->broken", "<!--gi--><!--gi--><!--/gi--><!--/gi-->")) {
        [IO.File]::WriteAllText($entry,$bad)
        Assert-Blocked { & $installer -Source $source -TargetPath $project } 'AGENTS.md'
        if ([IO.File]::ReadAllText($entry) -cne $bad -or @(Get-ChildItem $project -Force).Count -ne 1) {
            throw 'Bootstrap mutated a project before resolving an entry conflict.'
        }
    }
    [IO.File]::WriteAllBytes($entry,[byte[]](207,240,224,226,232,235,224))
    $hash = (Get-FileHash $entry).Hash
    Assert-Blocked { & $installer -Source $source -TargetPath $project } 'AGENTS.md encoding'
    if ((Get-FileHash $entry).Hash -ne $hash -or @(Get-ChildItem $project -Force).Count -ne 1) { throw 'Lossy entry merge' }
    [IO.File]::WriteAllText($entry,"# Local project",[Text.Encoding]::Unicode)
    & $installer -Source $source -TargetPath $project | Out-Null
    if ([IO.File]::ReadAllBytes($entry)[0] -ne 255) { throw 'Lost UTF-16 BOM' }
    $custom = [IO.File]::ReadAllText($entry).Replace('- Verify the full task',"- Local policy: keep my drawings.`n- Verify the full task")
    [IO.File]::WriteAllText($entry,$custom)
    & $installer -Source $source -TargetPath $project | Out-Null
    if ([IO.File]::ReadAllText($entry) -cne $custom) { throw 'Local rule inside current block changed.' }

    $kit = Get-Content $metadata -Raw | ConvertFrom-Json
    $kit.instruction_kit_version = '2026.12.29.1'
    $kit.migration_state.applied_through = '2026.12.29.1__project_analytics'
    $kit | Add-Member -NotePropertyName project_only -NotePropertyValue @{active='manual'}
    $initial = $kit | ConvertTo-Json -Depth 20
    [IO.File]::WriteAllText($metadata,$initial)
    [void][IO.Directory]::CreateDirectory("$project/docs/analytics")
    $paths = 'app.txt','scratch.txt','ignored.log','docs/analytics/results.md','tools/summary/topic.md',
        'tools/project-memory/pending-tasks.md','tools/project-memory/system-preferences.json'
    foreach ($name in $paths) { [IO.File]::WriteAllText("$project/$name","private fixture $name") }
    Invoke-TestGit @('init','--quiet')
    Invoke-TestGit @('add','--','app.txt')
    [IO.File]::AppendAllText("$project/app.txt",' local edit')
    $staged = Invoke-TestGit @('ls-files','--stage')
    $delivery = 'patterns/AGENTS_RUNTIME/09-analytics.md'
    $plan = @{$delivery=(Get-FileHash "$source/$delivery").Hash}
    [IO.File]::WriteAllText("$project/$delivery",'earlier version')
    $record = { & $check @options -RecordApplied }
    Assert-Blocked $record 'Missing progress baseline'
    Assert-Blocked { & $check @options -BeginUpdate -ExpectedFiles @{'app.txt'=('a'*64)} } 'Invalid planned'
    & $check @options -BeginUpdate -ExpectedFiles $plan *> $null
    if ([IO.File]::ReadAllText($receipt).Contains('private fixture')) { throw 'Baseline copied file content.' }
    Assert-Blocked { & $check @options -BeginUpdate } 'Unfinished update'
    Assert-Blocked $record 'Planned GI result differs'
    Copy-Item "$source/$delivery" "$project/$delivery"
    foreach ($name in $paths + @('AGENTS.md')) {
        $path = "$project/$name"
        $contents = [IO.File]::ReadAllText($path)
        if ($name -eq 'AGENTS.md') {
            [IO.File]::WriteAllText($path,$contents.Replace('- Local policy: keep my drawings.', ''))
        } else { [IO.File]::WriteAllText($path,'lost work') }
        Assert-Blocked $record $name
        [IO.File]::WriteAllText($path,$contents)
    }
    Move-Item "$project/scratch.txt" "$dir/held.txt"
    Assert-Blocked $record 'Missing project file: scratch.txt'
    Copy-Item "$project/ignored.log" "$project/extra.log"
    Move-Item "$dir/held.txt" "$project/scratch.txt"
    Assert-Blocked $record 'Unplanned project file: extra.log'
    Move-Item "$project/extra.log" "$dir/extra.log"
    [IO.File]::WriteAllText($metadata,$initial.Replace('2026.12.29.1', (Get-Content "$source/templates/instruction-kit.template.json" -Raw | ConvertFrom-Json).instruction_kit_version))
    Assert-Blocked $record 'No actionable migration batch'
    [IO.File]::WriteAllText($metadata,$initial)
    Invoke-TestGit @('add','--','scratch.txt')
    Assert-Blocked $record 'staged content changed'
    Invoke-TestGit @('update-index','--force-remove','--','scratch.txt')
    if ([IO.File]::ReadAllText($metadata) -cne $initial -or !(Test-Path $receipt)) { throw 'Failed comparison advanced the checkpoint or discarded evidence.' }
    & $check @options -RecordApplied *> $null
    $result = & $check @options *>&1 | Out-String
    if (!$result.Contains('Pending instruction migrations: 0') -or (Test-Path $receipt) -or
        (Invoke-TestGit @('ls-files','--stage')) -cne $staged -or
        (Get-Content $metadata -Raw | ConvertFrom-Json).project_only.active -ne 'manual') {
        throw 'Verified recording failed to preserve Git or local metadata.'
    }
    'GI progress checks passed for local rules, Git, ignored and untracked files, memory, analytics and recording.'
} finally {
    $target = [IO.Path]::GetFullPath($dir)
    if ((Split-Path $target -Parent) -eq [IO.Path]::GetTempPath().TrimEnd([IO.Path]::DirectorySeparatorChar) -and
        (Split-Path $target -Leaf) -match '^gi-progress-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $target -Recurse -Force
    }
}
