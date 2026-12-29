# Shared by the installer and the agent-driven migration checker (PowerShell 7).
function Get-GiDigest([string]$Text) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($Text))).Replace('-', '') }
    finally { $sha.Dispose() }
}

function Get-GiEntryBlock([string]$Text) {
    $markers = [regex]::Matches($Text, '(?i)<!--\s*/?\s*gi\s*-->')
    if (!$markers.Count) { return }
    $match = [regex]::Match($Text, '(?s)<!--gi-->.*?<!--/gi-->')
    if ($markers.Count -ne 2 -or !$match.Success) {
        throw 'AGENTS.md has ambiguous or broken GI markers. Preserve the file and resolve the conflict.'
    }
    return $match
}

function Get-GiMergedEntry([string]$Existing, [string]$TemplatePath) {
    $new = Get-GiEntryBlock ([IO.File]::ReadAllText($TemplatePath))
    if (!$new) { throw 'Missing template GI block.' }
    $eol = if ($Existing.Contains("`r`n")) { "`r`n" } else { "`n" }
    $block = $new.Value.Replace("`r`n","`n").Replace("`n",$eol)
    $old = Get-GiEntryBlock $Existing
    if (!$old) { return $Existing + $eol + $eol + $block + $eol }
    if ($old.Value -ceq $block) { return $Existing }

    # Replace only a byte-known historical body, never arbitrary marker contents.
    # Preserve additions above/below a complete shipped body exactly in place.
    $legacy = @'
- Before replication or handoff follow Pilot And Independent Review in
  `patterns/ARCHITECTURE_AND_CODE_QUALITY.md`. A pending review is not clearance.
- Verify the full task, report gaps, and agree material complexity first.
- Active GI hooks load rules; successful checks are silent. Review before final.
  Otherwise run `tools/get-gi-context.ps1` before work and `-Phase Complete`
  before final. Apply its rules; load failure blocks completion.
'@
    $legacy = $eol + $legacy.Replace("`r`n","`n").Replace("`n",$eol) + $eol
    $current = $block.Substring('<!--gi-->'.Length, $block.Length - '<!--gi--><!--/gi-->'.Length)
    if ($old.Value.Contains($current)) { return $Existing }
    # If only local lines were inserted between current rules, retain them in place.
    $lines = $current.Trim().Split($eol, [StringSplitOptions]::None)
    $found = 0
    foreach ($line in $old.Value.Split($eol, [StringSplitOptions]::None)) {
        if ($line.Equals($lines[$found], [StringComparison]::Ordinal)) { $found++ }
        if ($found -eq $lines.Count) { return $Existing }
    }
    $at = $old.Value.IndexOf($legacy, [StringComparison]::Ordinal)
    if ($at -lt 0 -or $at -ne $old.Value.LastIndexOf($legacy,[StringComparison]::Ordinal)) {
        throw 'Unknown or locally edited AGENTS.md GI block. Keep local rules intact and review the merge before updating.'
    }
    return $Existing.Remove($old.Index + $at, $legacy.Length).Insert($old.Index + $at, $current)
}

function Get-GiEntryPlan([string]$Path, [string]$TemplatePath) {
    $raw = [IO.File]::ReadAllBytes($Path)
    $reader = [IO.StreamReader]::new([IO.MemoryStream]::new($raw),[Text.UTF8Encoding]::new($false),$true)
    try { $text = $reader.ReadToEnd(); $encoding = $reader.CurrentEncoding }
    finally { $reader.Dispose() }
    $preamble = $encoding.GetPreamble()
    $roundTrip = [byte[]]($preamble + $encoding.GetBytes($text))
    if ($text.Contains([char]0) -or ![Linq.Enumerable]::SequenceEqual($raw,$roundTrip)) {
        throw 'AGENTS.md encoding is not lossless UTF-8 or BOM-marked Unicode. Preserve the file and resolve encoding first.'
    }
    $merged = Get-GiMergedEntry $text $TemplatePath
    $bytes = [byte[]]($preamble + $encoding.GetBytes($merged))
    $stream = [IO.MemoryStream]::new($bytes)
    try { $digest = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
    finally { $stream.Dispose() }
    return @{ original=$raw; bytes=$bytes; hash=$digest; changed=(!$merged.Equals($text,[StringComparison]::Ordinal)) }
}

function Get-GiProjectState([string]$Root) {
    $files = [Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
    $dirs = [Collections.Generic.Stack[string]]::new()
    $dirs.Push($Root)
    while ($dirs.Count) {
        foreach ($item in Get-ChildItem -LiteralPath $dirs.Pop() -Force -ErrorAction Stop) {
            $name = [IO.Path]::GetRelativePath($Root,$item.FullName).Replace([IO.Path]::DirectorySeparatorChar,'/')
            if ($name -ieq 'updates' -or $name -ieq '.git') { continue }
            $reserved = if ($IsWindows) { $name.ToLowerInvariant() } else { $name }
            if ($reserved -cin @('.codex/.gi-hook-state','.opencode/.gi-hook-state',
                    'tools/summary/gi-update-progress.tmp')) { continue }
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                if (!$item.LinkTarget) { throw "Cannot verify link: $name" }
                $files.Add($name, 'link:' + (Get-GiDigest $item.LinkTarget))
            } elseif ($item.PSIsContainer) {
                if (Test-Path -LiteralPath (Join-Path $item.FullName '.git')) {
                    throw "Nested repository outside update scope: $name"
                }
                $dirs.Push($item.FullName)
            } else {
                $files.Add($name,(Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256 -ErrorAction Stop).Hash)
            }
        }
    }
    $git = ''
    if (Test-Path -LiteralPath (Join-Path $Root '.git')) {
        $head = Invoke-SourceGit 'Check project HEAD' @('-C',$Root,'rev-parse','--revs-only','HEAD')
        $index = Invoke-SourceGit 'Check staged project files' @('-C',$Root,'ls-files','--stage','-z')
        $git = Get-GiDigest "$head`n$index"
    }
    return @{files=$files; git=$git}
}

function Protect-GiProgress {
    param([string]$Root,[string]$Source,[string]$Batch,[switch]$Begin,[hashtable]$ExpectedFiles)
    $folder = Join-Path $Root 'tools/summary'
    $path = Join-Path $folder 'gi-update-progress.tmp'
    foreach ($candidate in @($Root,(Join-Path $Root 'tools'),(Join-Path $Root 'tools/project-memory'),$folder,$path)) {
        if ((Test-Path -LiteralPath $candidate) -and
            ((Get-Item -LiteralPath $candidate -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Linked progress path: $candidate"
        }
    }
    $identity = Get-GiDigest "$Root`n$Source`n$Batch"
    if ($Begin) {
        if (Test-Path -LiteralPath $path) { throw "Unfinished update. Do not overwrite progress baseline: $path" }
        $state = Get-GiProjectState $Root
        $state.identity = $identity
        $state.expected = @{}
        if ($ExpectedFiles.Count) {
            $manifest = Join-Path $Source 'templates/instruction-kit.template.json'
            $owned = (Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json).copied_files
        }
        foreach ($key in $ExpectedFiles.Keys) {
            # No directory, glob, arbitrary product path or memory exception.
            if ($key -isnot [string] -or $key -cnotin $owned -or
                $key -match '^(AGENTS\.md|tools/summary/|tools/project-memory/instruction-kit\.json)' -or
                ($key -match '^tools/project-memory/' -and $state.files.ContainsKey($key)) -or
                $ExpectedFiles[$key] -isnot [string] -or
                $ExpectedFiles[$key] -notmatch '^[a-f0-9]{64}$' -or
                ($state.files.ContainsKey($key) -and $state.files[$key].StartsWith('link:'))) {
                throw "Invalid planned GI change: $key"
            }
            $state.expected[$key] = $ExpectedFiles[$key]
        }
        $entry = Join-Path $Root 'AGENTS.md'
        $template = Join-Path $Source 'templates/AGENTS.template.md'
        if ((Test-Path -LiteralPath $template) -and $Root -ne $Source -and !$state.files.ContainsKey('AGENTS.md')) {
            $state.newEntry = (Get-FileHash -LiteralPath $template).Hash
        }
        if ((Test-Path -LiteralPath $template) -and $Root -ne $Source -and $state.files.ContainsKey('AGENTS.md')) {
            if ($state.files['AGENTS.md'].StartsWith('link:')) { throw 'Linked AGENTS.md' }
            $state.entry = (Get-GiEntryPlan $entry $template).hash
        }
        [void][IO.Directory]::CreateDirectory($folder)
        $payload = $state | ConvertTo-Json -Depth 6 -Compress
        $bytes = [Text.Encoding]::UTF8.GetBytes((Get-GiDigest $payload) + "`n" + $payload)
        $stream = [IO.File]::Open($path,'CreateNew','Write','None')
        try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
        Write-Host "Progress baseline captured: $($state.files.Count) files."
        return
    }

    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw 'Missing progress baseline. Run -BeginUpdate before any migration writes.' }
    $parts = [IO.File]::ReadAllText($path) -split "`n",2
    if ($parts.Count -ne 2 -or $parts[0] -cne (Get-GiDigest $parts[1])) { throw 'Damaged progress baseline.' }
    $before = ConvertFrom-Json -InputObject $parts[1] -AsHashtable
    if ($before.identity -cne $identity) { throw 'Project, source or migration batch changed. Keep original baseline.' }
    $after = Get-GiProjectState $Root
    if ($before.git -cne $after.git) { throw 'Project HEAD or staged content changed during GI update.' }
    foreach ($key in $before.files.Keys) {
        if (!$after.files.ContainsKey($key)) { throw "Missing project file: $key" }
        if ($before.files[$key] -ceq $after.files[$key]) { continue }
        if ($key -ceq 'AGENTS.md' -and $before.Contains('entry') -and $before.entry -ceq $after.files[$key]) { continue }
        if (!$before.expected.Contains($key)) { throw "Unexpected project change: $key" }
    }
    foreach ($key in $after.files.Keys) {
        if ($before.files.Contains($key) -or $before.expected.Contains($key)) { continue }
        if ($key -ceq 'AGENTS.md' -and $before.Contains('newEntry') -and $before.newEntry -eq $after.files[$key]) { continue }
        throw "Unplanned project file: $key"
    }
    foreach ($key in $before.expected.Keys) {
        if (!$after.files.ContainsKey($key) -or $before.expected[$key] -ne $after.files[$key]) {
            throw "Planned GI result differs: $key"
        }
    }
    Write-Host "Project preservation verified: $($before.files.Count) original files."
    return @{path=$path; planned=@($before.expected.Keys)}
}
