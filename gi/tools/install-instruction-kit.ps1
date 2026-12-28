[CmdletBinding()]
param(
    [string]$Source = "https://github.com/Dimosfil/general-instructions.git",
    [string]$TargetPath = (Get-Location).Path,
    [string]$SourceRoot = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$CanonicalSource = "https://github.com/Dimosfil/general-instructions.git"
$TemporaryCheckout = $null

function Resolve-GiSource {
    param([Parameter(Mandatory = $true)][string]$Value)

    $candidate = $Value.Trim()
    $markdownMatch = [regex]::Match(
        $candidate,
        '\[[^\]]+\]\((?<href>https://github\.com/Dimosfil/general-instructions(?:\.git)?(?:/)?(?:[?#][^)]*)?)\)',
        [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
    )
    if ($markdownMatch.Success) {
        $candidate = $markdownMatch.Groups['href'].Value
    }

    if ($candidate -match '^(?:https://github\.com/)?Dimosfil/general-instructions(?:\.git)?/?$') {
        return [pscustomobject]@{
            Kind = "git"
            Canonical = $CanonicalSource
            LocalPath = ""
        }
    }

    if (Test-Path -LiteralPath $candidate -PathType Container) {
        return [pscustomobject]@{
            Kind = "local"
            Canonical = $CanonicalSource
            LocalPath = (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    throw "Unsupported GI source '$Value'. Use the canonical GitHub repository, its Markdown link, the short repo form, or a local checkout."
}

function Assert-SourceRoot {
    param([Parameter(Mandatory = $true)][string]$Path)

    $required = @(
        "gi/BOOTSTRAP.md",
        "gi/COMMANDS.md",
        "gi/config/gi-command-routes.json",
        "gi/config/gi-context-budgets.json",
        "gi/config/unity-mcp.json",
        "gi/tools/ensure-unity-mcp.ps1",
        "gi/tools/unity-mcp-router.mjs",
        "gi/tools/verify-unity-mcp.mjs",
        "gi/docs/unity-mcp-router.md",
        "gi/tools/get-gi-context.ps1",
        ".codex/hooks.json",
        ".opencode/plugins/gi-lifecycle.js",
        "gi/docs/gi-opencode-hooks.md",
        "gi/tools/invoke-gi-lifecycle-hook.ps1",
        "gi/docs/gi-lifecycle-hooks.md",
        "gi/tools/resolve-gi-command.ps1",
        "gi/patterns/GI_COMMAND_CONTRACTS.md",
        "VERSION.md",
        "gi/templates/AGENTS.template.md",
        "gi/templates/instruction-kit.template.json",
        "gi/patterns/SHARED_INSTRUCTIONS_BOOTSTRAP.md"
    )
    foreach ($relativePath in $required) {
        $fullPath = Join-Path $Path $relativePath
        if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
            throw "The GI source checkout is incomplete: missing '$relativePath' under '$Path'."
        }
    }
}

function Ensure-Directory {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        [void](New-Item -ItemType Directory -Path $Path -Force)
    }
}

function Copy-MissingFile {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$DestinationPath,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Created,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Preserved
    )

    $destinationDirectory = Split-Path -Parent $DestinationPath
    Ensure-Directory -Path $destinationDirectory
    if (Test-Path -LiteralPath $DestinationPath -PathType Leaf) {
        $Preserved.Add($DestinationPath)
        return
    }

    Copy-Item -LiteralPath $SourcePath -Destination $DestinationPath
    $Created.Add($DestinationPath)
}

function Merge-MandatoryContextEntry {
    param([string]$TemplatePath, [string]$DestinationPath)

    $pattern = '(?s)<!--gi-->.*?<!--/gi-->'
    $templateText = [System.IO.File]::ReadAllText($TemplatePath)
    $blocks = [regex]::Matches($templateText, $pattern)
    if ($blocks.Count -ne 1) { throw 'Template must contain exactly one mandatory GI context block.' }
    if ((Get-Item -LiteralPath $DestinationPath).Attributes -band [System.IO.FileAttributes]::ReparsePoint) { throw 'Cannot merge GI context into a linked AGENTS.md without explicit target authorization.' }
    $reader = [System.IO.StreamReader]::new($DestinationPath, [System.Text.UTF8Encoding]::new($false), $true)
    try { $existing = $reader.ReadToEnd(); $encoding = $reader.CurrentEncoding }
    finally { $reader.Dispose() }
    $newline = if ($existing.Contains("`r`n")) { "`r`n" } else { "`n" }
    $block = $blocks[0].Value.Replace("`r`n", "`n").Replace("`n", $newline)
    $owned = [regex]::Matches($existing, $pattern)
    if ($owned.Count -gt 1) { throw 'Multiple mandatory GI context blocks require a scoped merge.' }
    $merged = if ($owned.Count -eq 1) {
        $existing.Remove($owned[0].Index, $owned[0].Length).Insert($owned[0].Index, $block)
    } else { $existing + $newline + $newline + $block + $newline }
    if ($merged -ceq $existing) { return $false }
    [System.IO.File]::WriteAllText($DestinationPath, $merged, $encoding)
    return $true
}

function Merge-LifecycleHooks {
    param([string]$SourcePath, [string]$DestinationPath)

    if (Test-Path -LiteralPath $DestinationPath) {
        if ((Get-Item -LiteralPath $DestinationPath).Attributes -band [System.IO.FileAttributes]::ReparsePoint) { throw 'Cannot merge linked hooks.json without explicit target authorization.' }
        $existing = [System.IO.File]::ReadAllText($DestinationPath)
        $target = ConvertFrom-Json -InputObject $existing -AsHashtable
    } else { $existing = ''; $target = [ordered]@{} }
    $source = Get-Content -LiteralPath $SourcePath -Raw | ConvertFrom-Json -AsHashtable
    if (-not $target.Contains('hooks')) { $target['hooks'] = [ordered]@{} }
    foreach ($eventName in $source.hooks.Keys) {
        $groups = @($target.hooks[$eventName]) | Where-Object { $null -ne $_ }
        $ownedCommands = @($source.hooks[$eventName].hooks | ForEach-Object { $_.command; $_.command.Replace('/gi/tools/', '/tools/') })
        $preservedGroups = @(
            foreach ($group in $groups) {
                $handlers = @($group.hooks | Where-Object { $_['command'] -notin $ownedCommands })
                if ($handlers.Count -gt 0) { $group.hooks = $handlers; $group }
            }
        )
        $target.hooks[$eventName] = @($preservedGroups) + @($source.hooks[$eventName])
    }
    $json = ($target | ConvertTo-Json -Depth 100) + [Environment]::NewLine
    if ($existing -ceq $json) { return $false }
    Ensure-Directory -Path (Split-Path -Parent $DestinationPath)
    [System.IO.File]::WriteAllText($DestinationPath, $json, [System.Text.UTF8Encoding]::new($false))
    return $true
}

function Merge-GitIgnoreRules {
    param(
        [Parameter(Mandatory = $true)][string]$TemplatePath,
        [Parameter(Mandatory = $true)][string]$DestinationPath
    )

    $utf8 = [System.Text.UTF8Encoding]::new($false)
    $templateLines = [System.IO.File]::ReadAllLines($TemplatePath, $utf8)
    $existingLines = if (Test-Path -LiteralPath $DestinationPath -PathType Leaf) {
        [System.IO.File]::ReadAllLines($DestinationPath, $utf8)
    } else {
        @()
    }

    $result = [System.Collections.Generic.List[string]]::new()
    foreach ($line in $existingLines) {
        $result.Add($line)
    }
    $missingLines = @($templateLines | Where-Object { $_ -ne "" -and -not ($result -contains $_) })
    if ($missingLines.Count -eq 0) {
        return
    }
    if ($result.Count -gt 0 -and $result[$result.Count - 1] -ne "") {
        $result.Add("")
    }
    foreach ($line in $missingLines) {
        $result.Add($line)
    }

    [System.IO.File]::WriteAllLines($DestinationPath, $result, $utf8)
}

try {
    $sourceDescriptor = Resolve-GiSource -Value $Source
    $resolvedTarget = (Resolve-Path -LiteralPath $TargetPath).Path

    if ($SourceRoot) {
        $resolvedSourceRoot = (Resolve-Path -LiteralPath $SourceRoot).Path
    } elseif ($sourceDescriptor.Kind -eq "local") {
        $resolvedSourceRoot = $sourceDescriptor.LocalPath
    } else {
        $TemporaryCheckout = Join-Path ([System.IO.Path]::GetTempPath()) ("gi-bootstrap-" + [guid]::NewGuid().ToString("N"))
        & git clone --depth 1 -- $sourceDescriptor.Canonical $TemporaryCheckout
        if ($LASTEXITCODE -ne 0) {
            throw "Unable to clone the GI source repository."
        }
        $resolvedSourceRoot = (Resolve-Path -LiteralPath $TemporaryCheckout).Path
    }

    Assert-SourceRoot -Path $resolvedSourceRoot
    if ($resolvedSourceRoot.TrimEnd('\', '/') -ieq $resolvedTarget.TrimEnd('\', '/')) {
        throw "The source checkout and target project are the same directory. Use GI start/restore for the general-instructions repository itself."
    }

    if (Test-Path -LiteralPath (Join-Path $resolvedTarget 'tools/project-memory/instruction-kit.json')) {
        throw 'Existing GI installation in tools/. Apply the gi/ layout migration before bootstrapping to preserve project settings.'
    }
    $created = [System.Collections.Generic.List[string]]::new()
    $preserved = [System.Collections.Generic.List[string]]::new()
    $mappings = @(
        @{ Source = "gi/BOOTSTRAP.md"; Target = "gi/BOOTSTRAP.md" },
        @{ Source = "gi/templates/AGENTS.template.md"; Target = "AGENTS.md" },
        @{ Source = "gi/COMMANDS.md"; Target = "gi/COMMANDS.md" },
        @{ Source = "gi/config/gi-command-routes.json"; Target = "gi/config/gi-command-routes.json" },
        @{ Source = "gi/config/gi-context-budgets.json"; Target = "gi/config/gi-context-budgets.json" },
        @{ Source = "gi/config/unity-mcp.json"; Target = "gi/config/unity-mcp.json" },
        @{ Source = "gi/tools/ensure-unity-mcp.ps1"; Target = "gi/tools/ensure-unity-mcp.ps1" },
        @{ Source = "gi/tools/unity-mcp-router.mjs"; Target = "gi/tools/unity-mcp-router.mjs" },
        @{ Source = "gi/tools/verify-unity-mcp.mjs"; Target = "gi/tools/verify-unity-mcp.mjs" },
        @{ Source = "gi/docs/unity-mcp-router.md"; Target = "gi/docs/unity-mcp-router.md" },
        @{ Source = "gi/tools/get-gi-context.ps1"; Target = "gi/tools/get-gi-context.ps1" },
        @{ Source = "gi/tools/invoke-gi-lifecycle-hook.ps1"; Target = "gi/tools/invoke-gi-lifecycle-hook.ps1" },
        @{ Source = "gi/docs/gi-lifecycle-hooks.md"; Target = "gi/docs/gi-lifecycle-hooks.md" },
        @{ Source = ".opencode/plugins/gi-lifecycle.js"; Target = ".opencode/plugins/gi-lifecycle.js" },
        @{ Source = "gi/docs/gi-opencode-hooks.md"; Target = "gi/docs/gi-opencode-hooks.md" },
        @{ Source = "gi/tools/resolve-gi-command.ps1"; Target = "gi/tools/resolve-gi-command.ps1" },
        @{ Source = "gi/templates/AGENT_WORKING_AGREEMENTS.template.md"; Target = "gi/tools/AGENT_WORKING_AGREEMENTS.md" },
        @{ Source = "gi/templates/AGENT_RUNBOOK.template.md"; Target = "gi/tools/AGENT_RUNBOOK.md" },
        @{ Source = "gi/templates/agent-start.template.ps1"; Target = "gi/tools/agent-start.ps1" },
        @{ Source = "gi/templates/select-project-language.template.ps1"; Target = "gi/tools/select-project-language.ps1" },
        @{ Source = "gi/templates/select-git-commit-languages.template.ps1"; Target = "gi/tools/select-git-commit-languages.ps1" },
        @{ Source = "gi/templates/select-system-language.template.ps1"; Target = "gi/tools/select-system-language.ps1" },
        @{ Source = "gi/templates/select-task-verification.template.ps1"; Target = "gi/tools/select-task-verification.ps1" },
        @{ Source = "gi/templates/verification-preferences.template.json"; Target = "gi/tools/project-memory/verification-preferences.json" },
        @{ Source = "gi/templates/check-instruction-kit-updates.template.ps1"; Target = "gi/tools/check-instruction-kit-updates.ps1" },
        @{ Source = "gi/templates/project-memory-README.template.md"; Target = "gi/tools/project-memory/README.md" },
        @{ Source = "gi/templates/ARCHITECTURE_MIGRATIONS.template.md"; Target = "gi/tools/project-memory/architecture-migrations.md" },
        @{ Source = "gi/templates/STUDY_PLAN.template.md"; Target = "gi/tools/project-memory/STUDY_PLAN.md" },
        @{ Source = "gi/templates/pending-tasks.template.md"; Target = "gi/tools/project-memory/pending-tasks.md" },
        @{ Source = "gi/templates/git-preferences.template.json"; Target = "gi/tools/project-memory/git-preferences.json" },
        @{ Source = "gi/templates/system-preferences.template.json"; Target = "gi/tools/project-memory/system-preferences.json" },
        @{ Source = "gi/templates/rag-system.template.json"; Target = "gi/tools/project-memory/rag-system.json" },
        @{ Source = "gi/tools/project-memory/code_intelligence.py"; Target = "gi/tools/project-memory/code_intelligence.py" },
        @{ Source = "gi/templates/TECHNOLOGY_STACK.template.md"; Target = "gi/tools/project-memory/specs/technology-stack.md" },
        @{ Source = "gi/templates/CONNECTED_PROJECTS.template.md"; Target = "gi/templates/CONNECTED_PROJECTS.template.md" },
        @{ Source = "gi/templates/SYSTEM_MAP.template.md"; Target = "gi/templates/SYSTEM_MAP.template.md" },
        @{ Source = "gi/templates/MODULE_PASSPORT.template.md"; Target = "gi/templates/MODULE_PASSPORT.template.md" },
        @{ Source = "gi/templates/MODULE_CONTRACT.template.md"; Target = "gi/templates/MODULE_CONTRACT.template.md" },
        @{ Source = "gi/templates/PROJECT_TESTING.template.md"; Target = "gi/templates/PROJECT_TESTING.template.md" }
    )

    foreach ($mapping in $mappings) {
        Copy-MissingFile `
            -SourcePath (Join-Path $resolvedSourceRoot $mapping.Source) `
            -DestinationPath (Join-Path $resolvedTarget $mapping.Target) `
            -Created $created `
            -Preserved $preserved
    }

    $runtimeSource = Join-Path $resolvedSourceRoot "gi/patterns/AGENTS_RUNTIME"
    foreach ($runtimeFile in Get-ChildItem -LiteralPath $runtimeSource -File -Filter "*.md") {
        Copy-MissingFile `
            -SourcePath $runtimeFile.FullName `
            -DestinationPath (Join-Path $resolvedTarget ("gi/patterns/AGENTS_RUNTIME/" + $runtimeFile.Name)) `
            -Created $created `
            -Preserved $preserved
    }

    $builderTarget = Join-Path $resolvedTarget 'gi/tools/get-gi-context.ps1'
    $builderAst = [System.Management.Automation.Language.Parser]::ParseFile($builderTarget, [ref]$null, [ref]$null)
    $builderParameters = @($builderAst.ParamBlock.Parameters | ForEach-Object { $_.Name.VariablePath.UserPath })
    $targetRules = [System.IO.File]::ReadAllText((Join-Path $resolvedTarget 'gi/patterns/AGENTS_RUNTIME/03-rule-precedence.md'))
    if ($builderParameters -notcontains 'Phase' -or $builderParameters -notcontains 'MandatoryOnly' -or
        -not $targetRules.Contains('## Whole-Task Completion Gate') -or
        -not $targetRules.Contains('## Simplicity And Material Complexity')) {
        throw 'Existing GI files need the accepted context-delivery migration (including mandatory-only service context) before bootstrap can finish; preserve local hooks and update the helper and module 03.'
    }
    $contextEntryUpdated = Merge-MandatoryContextEntry `
        -TemplatePath (Join-Path $resolvedSourceRoot 'gi/templates/AGENTS.template.md') `
        -DestinationPath (Join-Path $resolvedTarget 'AGENTS.md')
    $installedHook = [System.IO.File]::ReadAllText((Join-Path $resolvedTarget 'gi/tools/invoke-gi-lifecycle-hook.ps1')).Replace("`r`n", "`n")
    $sourceHook = [System.IO.File]::ReadAllText((Join-Path $resolvedSourceRoot 'gi/tools/invoke-gi-lifecycle-hook.ps1')).Replace("`r`n", "`n")
    if ($installedHook -cne $sourceHook) {
        throw 'Preserved lifecycle hook differs from source; merge the accepted lifecycle migration before reporting hooks configured.'
    }
    $hooksUpdated = Merge-LifecycleHooks -SourcePath (Join-Path $resolvedSourceRoot '.codex/hooks.json') `
        -DestinationPath (Join-Path $resolvedTarget '.codex/hooks.json')
    $openCodePluginPath = '.opencode/plugins/gi-lifecycle.js'
    if ((Get-Item -LiteralPath (Join-Path $resolvedTarget $openCodePluginPath)).Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        throw 'Cannot inspect a linked OpenCode GI plugin without explicit target authorization.'
    }
    $installedPlugin = [System.IO.File]::ReadAllText((Join-Path $resolvedTarget $openCodePluginPath)).Replace("`r`n", "`n")
    $sourcePlugin = [System.IO.File]::ReadAllText((Join-Path $resolvedSourceRoot $openCodePluginPath)).Replace("`r`n", "`n")
    if ($installedPlugin -cne $sourcePlugin) {
        throw 'Preserved OpenCode GI plugin differs from source; merge the accepted OpenCode lifecycle migration before reporting hooks configured.'
    }

    $patternFiles = @(
        "AGENT_ROLE_OFFICE.md",
        "API_KEY_SECRET_SAFETY.md",
        "ARCHITECTURE_AND_CODE_QUALITY.md",
        "MODULAR_SERVICE_ENGINEERING.md",
        "COHERENT_BATCH_VERIFICATION.md",
        "CODE_INTELLIGENCE_ADAPTERS.md",
        "CONFIGURATION_BOUNDARIES.md",
        "DEVELOPMENT_TOOL_PRODUCT_BOUNDARIES.md",
        "EXTERNAL_DOCUMENTATION_RETRIEVAL.md",
        "GI_COMMAND_CONTRACTS.md",
        "GIT_WORKFLOW.md",
        "PROJECT_DOCUMENTATION_LAYERS.md",
        "PROJECT_DEV_PROD_SERVICES.md",
        "QUERY_PROMPT_NORMALIZATION_BOUNDARIES.md",
        "SENIOR_AGENT_ENGINEERING_STANDARD.md",
        "STARTUP_PRODUCT_ENGINEERING.md",
        "TECHNOLOGY_STACK_INVENTORY.md"
    )
    foreach ($patternFile in $patternFiles) {
        Copy-MissingFile `
            -SourcePath (Join-Path $resolvedSourceRoot ("gi/patterns/" + $patternFile)) `
            -DestinationPath (Join-Path $resolvedTarget ("gi/patterns/" + $patternFile)) `
            -Created $created `
            -Preserved $preserved
    }

    Ensure-Directory -Path (Join-Path $resolvedTarget "gi/tools/summary")
    Merge-GitIgnoreRules `
        -TemplatePath (Join-Path $resolvedSourceRoot "gi/templates/gitignore-agent-memory.template") `
        -DestinationPath (Join-Path $resolvedTarget ".gitignore")

    $instructionKitTarget = Join-Path $resolvedTarget "gi/tools/project-memory/instruction-kit.json"
    if (Test-Path -LiteralPath $instructionKitTarget -PathType Leaf) {
        $preserved.Add($instructionKitTarget)
    } else {
        $instructionKitTemplate = Join-Path $resolvedSourceRoot "gi/templates/instruction-kit.template.json"
        $metadata = Get-Content -Raw -LiteralPath $instructionKitTemplate | ConvertFrom-Json
        $metadata.installed_at = [DateTimeOffset]::UtcNow.ToString("o")
        $metadata.source = $CanonicalSource
        $metadata.update_check.source_repo = $CanonicalSource
        if ($sourceDescriptor.Kind -eq "local") {
            $metadata.update_check.source_cache_path = $resolvedSourceRoot
            $metadata.update_check.shared_library_path = $resolvedSourceRoot
        } else {
            $metadata.update_check.source_cache_path = ""
            $metadata.update_check.shared_library_path = ""
        }
        $json = $metadata | ConvertTo-Json -Depth 100
        $utf8 = [System.Text.UTF8Encoding]::new($false)
        [System.IO.File]::WriteAllText($instructionKitTarget, $json + [Environment]::NewLine, $utf8)
        $created.Add($instructionKitTarget)
    }

    $unityMcp = & (Join-Path $resolvedTarget 'gi/tools/ensure-unity-mcp.ps1') -ProjectPath $resolvedTarget

    [pscustomobject]@{
        source_repo = $CanonicalSource
        source_checkout = $resolvedSourceRoot
        target_project = $resolvedTarget
        created_count = $created.Count
        preserved_count = $preserved.Count
        context_entry_updated = $contextEntryUpdated
        hooks_updated = $hooksUpdated
        hooks_status = 'configured; project and hook trust must be checked in the running Codex host (/hooks); copying files does not prove activation'
        opencode_hooks_status = 'configured; reload OpenCode 1.x with plugins enabled and verify quiet completion checks; see gi/docs/gi-opencode-hooks.md'
        created = $created
        preserved = $preserved
        unity_mcp = $unityMcp
        next_step = "Inspect TODO placeholders, merge any preserved instruction files, then ask about task-manager plan sync."
    }
} finally {
    if ($TemporaryCheckout -and (Test-Path -LiteralPath $TemporaryCheckout -PathType Container)) {
        $resolvedTemporaryCheckout = (Resolve-Path -LiteralPath $TemporaryCheckout).Path
        $resolvedTempRoot = (Resolve-Path -LiteralPath ([System.IO.Path]::GetTempPath())).Path
        if (-not $resolvedTemporaryCheckout.StartsWith($resolvedTempRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to remove temporary checkout outside the system temp directory: $resolvedTemporaryCheckout"
        }
        Remove-Item -LiteralPath $resolvedTemporaryCheckout -Recurse -Force
    }
}
