[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$installer = Join-Path $repoRoot "tools/install-instruction-kit.ps1"
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("gi-bootstrap-test-" + [guid]::NewGuid().ToString("N"))
$forms = @(
    "https://github.com/Dimosfil/general-instructions.git",
    "Dimosfil/general-instructions.git",
    "[Dimosfil/general-instructions.git](https://github.com/Dimosfil/general-instructions.git)",
    $repoRoot
)
$requiredFiles = @(
    "tools/select-task-verification.ps1",
    "tools/project-memory/verification-preferences.json",
    "AGENTS.md",
    "BOOTSTRAP.md",
    "COMMANDS.md",
    "config/gi-command-routes.json",
    "config/gi-context-budgets.json",
    "config/unity-mcp.json",
    "tools/ensure-unity-mcp.ps1",
    "tools/unity-mcp-router.mjs",
    "tools/verify-unity-mcp.mjs",
    "docs/unity-mcp-router.md",
    "tools/AGENT_WORKING_AGREEMENTS.md",
    "tools/AGENT_RUNBOOK.md",
    "tools/agent-start.ps1",
    "tools/get-gi-context.ps1",
    "tools/gi-progress.ps1",
    ".codex/hooks.json",
    ".opencode/plugins/gi-lifecycle.js",
    "docs/gi-opencode-hooks.md",
    "tools/invoke-gi-lifecycle-hook.ps1",
    "tools/resolve-gi-command.ps1",
    "tools/project-memory/instruction-kit.json",
    "tools/project-memory/rag-system.json",
    "tools/project-memory/code_intelligence.py",
    "patterns/CODE_INTELLIGENCE_ADAPTERS.md",
    "patterns/GI_COMMAND_CONTRACTS.md",
    "patterns/API_KEY_SECRET_SAFETY.md",
    "patterns/GIT_WORKFLOW.md",
    "patterns/ARCHITECTURE_AND_CODE_QUALITY.md",
    "patterns/SENIOR_AGENT_ENGINEERING_STANDARD.md",
    "patterns/COHERENT_BATCH_VERIFICATION.md",
    "patterns/MODULAR_SERVICE_ENGINEERING.md",
    "templates/SYSTEM_MAP.template.md",
    "templates/CONNECTED_PROJECTS.template.md",
    "templates/MODULE_PASSPORT.template.md",
    "templates/MODULE_CONTRACT.template.md",
    "templates/PROJECT_TESTING.template.md",
    "patterns/AGENTS_RUNTIME/07-startup.md",
    "patterns/AGENTS_RUNTIME/07-scope-and-evidence.md",
    "patterns/AGENTS_RUNTIME/08-config-service.md",
    "patterns/AGENTS_RUNTIME/08-task-manager.md",
    "patterns/AGENTS_RUNTIME/08-sprint.md",
    "patterns/AGENTS_RUNTIME/09-production.md",
    "patterns/AGENTS_RUNTIME/09-deploy-gateway.md",
    "patterns/AGENTS_RUNTIME/09-ftp.md",
    "patterns/AGENTS_RUNTIME/09-runtime-and-defaults.md",
    "patterns/AGENTS_RUNTIME/09-testing.md",
    "patterns/AGENTS_RUNTIME/09-full-testing.md",
    "patterns/AGENTS_RUNTIME/09-build-and-install.md",
    "patterns/AGENTS_RUNTIME/09-project-memory-operations.md",
    "patterns/AGENTS_RUNTIME/20-unity-projects.md"
)

try {
    [void](New-Item -ItemType Directory -Path $testRoot)
    $registryPath = 'tools/project-memory/specs/integration-contracts/connected-projects.md'
    $integrationRegistry = @'
# Connected Projects

### Sample API
- GI custom aliases: Test API Name, duplicate
- API reference: https://docs.example.invalid/api
- API runbook: docs/sample.md
- Credential source: env:GI_TEST_API_LOGIN, env:GI_TEST_API_PASSWORD
- Private fixture metadata: do-not-print-fixture

## Other API
- GI custom aliases: duplicate
- API reference: https://user:do-not-print-fixture@docs.example.invalid/api
- API runbook: ../missing.md
- Credential source: do-not-print-fixture

### Unregistered library
- Purpose: ordinary dependency
'@
    for ($index = 0; $index -lt $forms.Count; $index++) {
        $target = Join-Path $testRoot ("case-" + $index)
        [void](New-Item -ItemType Directory -Path $target)

        if ($index -eq 2) {
            $registry = Join-Path $target $registryPath
            [void][System.IO.Directory]::CreateDirectory((Split-Path -Parent $registry))
            [System.IO.File]::WriteAllText($registry, $integrationRegistry)
            [void][System.IO.Directory]::CreateDirectory((Join-Path $target 'docs'))
            [System.IO.File]::WriteAllText((Join-Path $target 'docs/sample.md'), 'Use the approved authenticated client for the requested endpoint.')
            [void][System.IO.Directory]::CreateDirectory((Join-Path $target '.opencode/plugins'))
            [System.IO.File]::WriteAllText((Join-Path $target '.opencode/plugins/project-owned.js'), 'export default async () => ({})')
            [void][System.IO.Directory]::CreateDirectory((Join-Path $target '.codex'))
            [System.IO.File]::WriteAllText((Join-Path $target '.codex/hooks.json'),
                '{"description":"project-owned","hooks":{"Stop":[{"hooks":[{"type":"command","command":"echo project-owned"}]}]}}')
            [System.IO.File]::WriteAllText(
                (Join-Path $target "AGENTS.md"),
                "# Existing project instructions",
                [System.Text.UTF8Encoding]::new($false)
            )
        }

        & $installer -Source $forms[$index] -SourceRoot $repoRoot -TargetPath $target | Out-Null
        $customBuilder = Join-Path $target 'tools/get-gi-context.ps1'
        if ($index -eq 2) {
            if ([System.IO.File]::ReadAllText($registry) -cne $integrationRegistry) { throw 'Bootstrap changed the project integration registry.' }
            $previousPassword = $env:GI_TEST_API_PASSWORD
            $env:GI_TEST_API_PASSWORD = 'do-not-print-fixture'
            try {
                $customPacket = & {
                    function Invoke-WebRequest { throw 'Activation attempted a network request.' }
                    function Invoke-RestMethod { throw 'Activation attempted an API request.' }
                    & $customBuilder -CommandText 'ГИ   КАСТОМ  Test  API Name' -SkipUpdateCheck
                } | Out-String
            } finally { $env:GI_TEST_API_PASSWORD = $previousPassword }
            foreach ($line in @('Custom integration status: selected', 'Integration: Sample API',
                'API runbook: docs/sample.md', 'API reference: https://docs.example.invalid/api',
                'Credential source: env:GI_TEST_API_LOGIN, env:GI_TEST_API_PASSWORD')) {
                if (-not $customPacket.Contains($line)) { throw "Missing custom integration context: $line" }
            }
            $cases = @(
                @{ Command = 'gi custom'; Status = 'list' },
                @{ Command = 'gi custom duplicate'; Status = 'ambiguous' },
                @{ Command = 'gi custom test api'; Status = 'unknown' },
                @{ Command = 'gi custom Unregistered library'; Status = 'unknown' },
                @{ Command = 'gi custom other API'; Status = 'selected' }
            )
            foreach ($case in $cases) {
                $packet = & $customBuilder -CommandText $case.Command -SkipUpdateCheck | Out-String
                if (-not $packet.Contains("Custom integration status: $($case.Status)") -or
                    $packet.Contains('do-not-print-fixture')) { throw "Unexpected custom context: $($case.Command)" }
                if ($case.Status -in @('list', 'ambiguous') -and
                    ($packet -notmatch '(?m)^- Sample API \(registry line' -or
                     $packet -notmatch '(?m)^- Other API \(registry line' -or
                     $packet -match '(?m)^Integration:')) { throw 'Expected names without an activated integration.' }
                if ($case.Status -eq 'selected') {
                    foreach ($key in @('API reference', 'API runbook', 'Credential source')) {
                        if (-not $packet.Contains("${key}: invalid or unavailable in the current project")) {
                            throw "Invalid reference was not reported: $key"
                        }
                    }
                }
            }
            if ($customPacket.Contains('do-not-print-fixture')) { throw 'Activation exposed a credential value.' }
        } else {
            $customPacket = & $customBuilder -CommandText 'gi custom Test API Name' -SkipUpdateCheck | Out-String
            if (-not $customPacket.Contains('Custom integration status: registry unavailable')) {
                throw 'Custom integration resolved outside its registered project.'
            }
        }
        if ($index -eq 2 -and [System.IO.File]::ReadAllText((Join-Path $target '.opencode/plugins/project-owned.js')) -cne 'export default async () => ({})') {
            throw 'Bootstrap replaced a project-owned OpenCode plugin.'
        }
        $nativeHooks = Get-Content -LiteralPath (Join-Path $target '.codex/hooks.json') -Raw | ConvertFrom-Json
        if ($index -eq 2 -and ($nativeHooks.description -ne 'project-owned' -or $nativeHooks.hooks.Stop[0].hooks[0].command -ne 'echo project-owned')) {
            throw 'Bootstrap replaced a project-owned hook.'
        }
        foreach ($name in @('UserPromptSubmit', 'SessionStart', 'PreToolUse', 'Stop')) {
            $giHandlers = @($nativeHooks.hooks.$name.hooks | Where-Object command -like '*invoke-gi-lifecycle-hook.ps1*')
            if ($giHandlers.Count -ne 1) { throw "Missing or duplicated native hook: $name" }
        }

        foreach ($requiredFile in $requiredFiles) {
            $requiredPath = Join-Path $target $requiredFile
            if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
                throw "Bootstrap form '$($forms[$index])' did not create '$requiredFile'."
            }
        }
        if (Test-Path -LiteralPath (Join-Path $target ".git")) {
            throw "Bootstrap form '$($forms[$index])' created a Git repository."
        }
        if ($index -eq 2) {
            $agentsText = [System.IO.File]::ReadAllText((Join-Path $target "AGENTS.md"))
            $projectText = ($agentsText -replace '(?s)\s*<!--gi-->.*?<!--/gi-->\s*', '')
            if ($projectText -ne "# Existing project instructions") {
                throw "The installer overwrote existing project instructions."
            }
        }

        $metadata = Get-Content -Raw -LiteralPath (Join-Path $target "tools/project-memory/instruction-kit.json") | ConvertFrom-Json
        if ($metadata.update_check.source_repo -ne "https://github.com/Dimosfil/general-instructions.git") {
            throw "Bootstrap form '$($forms[$index])' did not record the canonical source repository."
        }
        if ($metadata.update_check.auto_apply_pending_migrations -ne $true) {
            throw "Bootstrap form '$($forms[$index])' did not enable startup migration auto-application."
        }
        if ($metadata.config_service.enabled -ne $false) {
            throw "Bootstrap form '$($forms[$index])' did not default config-service integration to off."
        }
        if ($metadata.migration_state.schema_version -ne 2) {
            throw "Bootstrap form '$($forms[$index])' did not install migration-state schema v2."
        }
        $acceptedVersionText = [System.IO.File]::ReadAllText((Join-Path $repoRoot "VERSION.md"))
        $acceptedVersion = [regex]::Match($acceptedVersionText, '\d{4}\.\d{2}\.\d{2}\.\d+').Value
        if ($metadata.instruction_kit_version -ne $acceptedVersion -or
            -not $metadata.migration_state.applied_through.StartsWith($acceptedVersion + '__')) {
            throw "Bootstrap form '$($forms[$index])' did not record the accepted migration checkpoint."
        }
        if ($metadata.PSObject.Properties.Name -contains 'applied_migrations') {
            throw "Bootstrap form '$($forms[$index])' retained the legacy migration array."
        }

        $mechanismFiles = @(
            "patterns/ARCHITECTURE_AND_CODE_QUALITY.md",
            "patterns/SENIOR_AGENT_ENGINEERING_STANDARD.md",
            "patterns/COHERENT_BATCH_VERIFICATION.md",
            "patterns/AGENTS_RUNTIME/15-verification.md"
        )
        foreach ($relativePath in $mechanismFiles) {
            if ($metadata.copied_files -notcontains $relativePath) {
                throw "Bootstrap omitted mechanism-gate dependency from metadata: $relativePath"
            }
        }
        $architectureText = [System.IO.File]::ReadAllText((Join-Path $target $mechanismFiles[0]))
        foreach ($needle in @('## System Mechanism And Responsibility Gate',
            '## Pilot And Independent Review', 'separate non-author agent',
            'A pending review leaves dependent work paused', 'without editing or commissioning another review',
            'scenario -> mechanism -> contract owner -> change location ->',
            'owns the bypass', 'removal', 'side effects')) {
            if (-not $architectureText.Contains($needle)) {
                throw "Bootstrap omitted mechanism-gate contract: $needle"
            }
        }
        if ($index -ne 2) {
            $entryText = [System.IO.File]::ReadAllText((Join-Path $target "AGENTS.md"))
            foreach ($needle in @('## Choose Context By Task', 'Choose only the rows relevant to the task',
                'reuse context already supplied by a hook or route', 'Code-Change Gate',
                'patterns/ARCHITECTURE_AND_CODE_QUALITY.md', '15-final-review.md')) {
                if (-not $entryText.Contains($needle)) {
                    throw "Fresh entrypoint lacks task-based context selection or a required guardrail: $needle"
                }
            }
            if ($entryText.Contains('load modules 04, 06, and 15') -or
                $entryText.Contains('Broad or unclear work requires')) {
                throw 'Fresh entrypoint still requires blanket module loading.'
            }
        }
        $mechanismBeforeReinstall = [System.IO.File]::ReadAllText((Join-Path $target $mechanismFiles[0]))

        $ragConfig = Get-Content -Raw -LiteralPath (Join-Path $target "tools/project-memory/rag-system.json") | ConvertFrom-Json
        if ($ragConfig.code_intelligence.enabled -ne $false) {
            throw "Bootstrap form '$($forms[$index])' did not default code intelligence to off."
        }

        $configRuleText = [System.IO.File]::ReadAllText(
            (Join-Path $target "patterns/AGENTS_RUNTIME/08-config-service.md")
        )
        $commandsText = [System.IO.File]::ReadAllText((Join-Path $target "COMMANDS.md"))
        foreach ($needle in @(
            'config_service.enabled',
            'Fresh GI bootstraps must create',
            'gi config on',
            'gi config off'
        )) {
            if (-not (($configRuleText + "`n" + $commandsText).Contains($needle))) {
                throw "Bootstrap form '$($forms[$index])' is missing config-service toggle rule text: $needle"
            }
        }

        $startupRuleText = [System.IO.File]::ReadAllText(
            (Join-Path $target "patterns/AGENTS_RUNTIME/07-startup.md")
        )
        foreach ($needle in @(
            'update_check.enabled: true',
            'auto_apply_pending_migrations',
            'apply them before task-specific work',
            'If the versions are equal',
            'stop the update check without reading'
        )) {
            if (-not $startupRuleText.Contains($needle)) {
                throw "Bootstrap form '$($forms[$index])' is missing startup auto-application rule text: $needle"
            }
        }

        $agentStartText = [System.IO.File]::ReadAllText((Join-Path $target "tools/agent-start.ps1"))
        if (-not $agentStartText.Contains('tools/get-gi-context.ps1')) {
            throw "Bootstrap form '$($forms[$index])' did not delegate startup to the one-call context builder."
        }

        $resolverOutput = (& (Join-Path $target "tools/resolve-gi-command.ps1") `
            -CommandText "gi start sprint" -PathsOnly | Out-String)
        if (-not $resolverOutput.Contains("GI route: start-sprint")) {
            throw "Bootstrap form '$($forms[$index])' did not install a working longest-prefix GI resolver."
        }
        $installedManifest = Get-Content -Raw -LiteralPath (Join-Path $target "config/gi-command-routes.json") | ConvertFrom-Json
        foreach ($route in $installedManifest.routes) {
            $routeOutput = (& (Join-Path $target "tools/resolve-gi-command.ps1") `
                -CommandText ([string]$route.aliases[0]) -PathsOnly | Out-String)
            if (-not $routeOutput.Contains("GI route: $($route.id)")) {
                throw "Bootstrap form '$($forms[$index])' could not resolve installed route '$($route.id)'."
            }
        }

        $installedGitPacket = (& (Join-Path $target "tools/resolve-gi-command.ps1") `
            -CommandText "ги пуш всё" | Out-String)
        foreach ($needle in @(
            "Requested command: ги пуш всё",
            "explicit all-changes selection overrides active task scope",
            "command-defined scope also applies in a new chat",
            "still pushes existing outgoing commits",
            "An eligible selected remainder makes the finish incomplete"
        )) {
            if (-not $installedGitPacket.Contains($needle)) {
                throw "Bootstrap form '$($forms[$index])' lost Git finish contract: $needle"
            }
        }
        $installedGitWorkflow = [System.IO.File]::ReadAllText((Join-Path $target "patterns/GIT_WORKFLOW.md"))
        $sourceGitWorkflow = [System.IO.File]::ReadAllText((Join-Path $repoRoot "patterns/GIT_WORKFLOW.md"))
        if ($installedGitWorkflow -cne $sourceGitWorkflow -or
            $metadata.copied_files -notcontains "patterns/GIT_WORKFLOW.md") {
            throw "Bootstrap form '$($forms[$index])' did not copy and record the accepted Git workflow."
        }
        $installedAgreements = [System.IO.File]::ReadAllText((Join-Path $target "tools/AGENT_WORKING_AGREEMENTS.md"))
        foreach ($needle in @("ги пуш всё", "still push existing outgoing commits", "Eligible selected residue")) {
            if (-not $installedAgreements.Contains($needle)) {
                throw "Bootstrap form '$($forms[$index])' lost Git working agreement: $needle"
            }
        }

        $summaryDirectory = Join-Path $target "tools/summary"
        $olderSummaryPath = Join-Path $summaryDirectory "2026-09-20_OLDER_AGENT_WORK_SUMMARY.md"
        $newerSummaryPath = Join-Path $summaryDirectory "2026-09-21_NEWER_AGENT_WORK_SUMMARY.md"
        $ignoredSummaryPath = Join-Path $summaryDirectory "9999-12-31_IGNORED.md"
        [System.IO.File]::WriteAllText($olderSummaryPath, "OLDER SUMMARY", [System.Text.UTF8Encoding]::new($false))
        [System.IO.File]::WriteAllText($newerSummaryPath, ("NEWER SUMMARY " + ("x" * 50000)), [System.Text.UTF8Encoding]::new($false))
        [System.IO.File]::WriteAllText($ignoredSummaryPath, "IGNORED SUMMARY", [System.Text.UTF8Encoding]::new($false))
        (Get-Item -LiteralPath $olderSummaryPath).LastWriteTime = (Get-Date).AddHours(-2)
        (Get-Item -LiteralPath $newerSummaryPath).LastWriteTime = (Get-Date).AddHours(-1)
        (Get-Item -LiteralPath $ignoredSummaryPath).LastWriteTime = Get-Date
        [System.IO.File]::WriteAllText(
            (Join-Path $target "tools/project-memory/index_project.py"),
            "# startup hint fixture",
            [System.Text.UTF8Encoding]::new($false)
        )

        Push-Location $testRoot
        try {
            $contextOutput = (& (Join-Path $target "tools/get-gi-context.ps1") `
                -CommandText "gi start" -SkipUpdateCheck | Out-String)
        }
        finally {
            Pop-Location
        }
        foreach ($needle in @(
            "GI route: start",
            "===== PROJECT ENTRYPOINT =====",
            "===== WORKING AGREEMENTS =====",
            "showing first 80 lines only.",
            "===== GIT COMMIT PREFERENCES =====",
            "===== AGENT SYSTEM LANGUAGE =====",
            "===== LATEST HANDOFF SUMMARY =====",
            "NEWER SUMMARY",
            "===== GIT SNAPSHOT =====",
            "===== RUNBOOK COMMAND HINTS =====",
            "===== PROJECT MEMORY =====",
            "Startup restore complete."
        )) {
            if (-not $contextOutput.Contains($needle)) {
                throw "Bootstrap form '$($forms[$index])' context builder omitted: $needle"
            }
        }
        if ($contextOutput.Contains("IGNORED SUMMARY")) {
            throw "Bootstrap form '$($forms[$index])' selected an unrelated summary Markdown file."
        }
        $contextBudgets = Get-Content -LiteralPath (Join-Path $target "config/gi-context-budgets.json") -Raw | ConvertFrom-Json
        $contextOutput = $contextOutput.Replace("`r`n", "`n")
        $installedRules = [System.IO.File]::ReadAllText((Join-Path $target 'patterns/AGENTS_RUNTIME/03-rule-precedence.md')).Replace("`r`n", "`n").TrimEnd()
        if (-not $contextOutput.Contains($installedRules)) { throw 'Installed work context omitted mandatory task rules.' }
        $installedEntry = [System.IO.File]::ReadAllText((Join-Path $target 'AGENTS.md'))
        $managed = [regex]::Matches($installedEntry, '(?s)<!--gi-->(.*?)<!--/gi-->')
        if ($managed.Count -ne 1) { throw 'Expected a single managed entry block.' }
        $sourceEntry = [IO.File]::ReadAllText((Join-Path $repoRoot 'AGENTS.md')).Replace("`r`n","`n")
        $block = $managed[0].Groups[1].Value.Replace("`r`n","`n").Trim()
        if (!$sourceEntry.Contains($block)) { throw 'Source and installed entry rules diverged.' }
        foreach ($needle in @('Even without hooks','patterns/AGENTS_RUNTIME/09-analytics.md',
            'search prior work','docs/analytics/INDEX.md','save and verify substantive new results',
            'Respect no-save, read-only and privacy','pwsh -NoProfile -File ./tools/get-gi-context.ps1',
            '-Phase Complete','never for ordinary questions')) {
            if (!$block.Contains($needle)) { throw "Missing hook-independent instruction: $needle" }
        }
        if (!(Test-Path -LiteralPath (Join-Path $target 'patterns/AGENTS_RUNTIME/09-analytics.md') -PathType Leaf)) {
            throw 'Missing analytics rule referenced by AGENTS.md.'
        }
        $completionContext = (& (Join-Path $target 'tools/get-gi-context.ps1') -Phase Complete | Out-String).Replace("`r`n", "`n")
        if (-not $completionContext.Contains($installedRules) -or $completionContext.Contains('GI UPDATE STATUS')) { throw 'Installed completion phase omitted rules or ran startup.' }
        if ($completionContext.Length -gt [int]$contextBudgets.route_packet_default_max_chars) { throw 'Installed completion phase exceeded its unchanged budget.' }
        $entryBeforeReinstall = $installedEntry
        if ($index -eq 2) {
            # Refresh an old managed block in place without touching either neighbor.
            $path = Join-Path $target 'AGENTS.md'
            $previous = @'
<!--gi-->
- Local rule first.
- Before replication or handoff follow Pilot And Independent Review in
  `patterns/ARCHITECTURE_AND_CODE_QUALITY.md`. A pending review is not clearance.
- Verify the full task, report gaps, and agree material complexity first.
- Active GI hooks load rules; successful checks are silent. Review before final.
  Otherwise run `tools/get-gi-context.ps1` before work and `-Phase Complete`
  before final. Apply its rules; load failure blocks completion.
- Keep this local rule too.
<!--/gi-->
'@
            [IO.File]::WriteAllText($path, "# Local policy`n$($previous.Replace("`r`n","`n"))`nLocal footer")
            & $installer -Source $forms[$index] -SourceRoot $repoRoot -TargetPath $target | Out-Null
            $entryBeforeReinstall = [IO.File]::ReadAllText($path)
            $expected = $managed[0].Value.Replace("`r`n","`n")
            $expected = $expected.Replace('<!--gi-->',"<!--gi-->`n- Local rule first.").Replace('<!--/gi-->',"- Keep this local rule too.`n<!--/gi-->")
            if ($entryBeforeReinstall -cne "# Local policy`n$expected`nLocal footer") {
                throw 'Managed block upgrade left stale rules or changed local instructions.'
            }
        }
        $hooksBeforeReinstall = [System.IO.File]::ReadAllText((Join-Path $target '.codex/hooks.json'))
        $openCodeBeforeReinstall = [System.IO.File]::ReadAllText((Join-Path $target '.opencode/plugins/gi-lifecycle.js'))
        & $installer -Source $forms[$index] -SourceRoot $repoRoot -TargetPath $target | Out-Null
        if ([System.IO.File]::ReadAllText((Join-Path $target 'AGENTS.md')) -cne $entryBeforeReinstall) { throw 'Reinstall duplicated or changed the mandatory context block.' }
        if ([System.IO.File]::ReadAllText((Join-Path $target '.codex/hooks.json')) -cne $hooksBeforeReinstall) { throw 'Reinstall duplicated or changed lifecycle hooks.' }
        if ([System.IO.File]::ReadAllText((Join-Path $target '.opencode/plugins/gi-lifecycle.js')) -cne $openCodeBeforeReinstall) { throw 'Reinstall changed the OpenCode plugin.' }
        if ($contextOutput.Length -gt [int]$contextBudgets.start_packet_max_chars) {
            throw "Bootstrap form '$($forms[$index])' exceeded the installed start-packet budget: $($contextOutput.Length) chars."
        }
        if (-not $contextOutput.Contains("context truncated:")) {
            throw "Bootstrap form '$($forms[$index])' did not mark truncated oversized startup context."
        }

        if ($index -eq 0) {
            $pluginPath = Join-Path $target '.opencode/plugins/gi-lifecycle.js'
            [System.IO.File]::WriteAllText($pluginPath, '// Project-owned GI customization')
            $pluginRejected = $false
            try { & $installer -Source $forms[$index] -SourceRoot $repoRoot -TargetPath $target | Out-Null }
            catch { $pluginRejected = $_.Exception.Message.Contains('OpenCode GI plugin differs') }
            if (-not $pluginRejected -or [System.IO.File]::ReadAllText($pluginPath) -cne '// Project-owned GI customization') {
                throw 'Conflicting OpenCode plugin was overwritten or silently accepted.'
            }
            [System.IO.File]::WriteAllText($pluginPath, $openCodeBeforeReinstall)
            $legacyTarget = Join-Path $testRoot 'legacy-context-target'
            [void](New-Item -ItemType Directory -Path (Join-Path $legacyTarget 'tools') -Force)
            [System.IO.File]::WriteAllText((Join-Path $legacyTarget 'AGENTS.md'), '# Legacy project content', [System.Text.UTF8Encoding]::new($false))
            $legacyBuilder = Join-Path $legacyTarget 'tools/get-gi-context.ps1'
            [System.IO.File]::WriteAllText($legacyBuilder, 'param([string]$CommandText)', [System.Text.UTF8Encoding]::new($false))
            $legacyRejected = $false
            try { & $installer -SourceRoot $repoRoot -TargetPath $legacyTarget | Out-Null }
            catch { $legacyRejected = $_.Exception.Message.Contains('context-delivery migration') }
            if (-not $legacyRejected -or [System.IO.File]::ReadAllText((Join-Path $legacyTarget 'AGENTS.md')) -cne '# Legacy project content' -or
                [System.IO.File]::ReadAllText($legacyBuilder) -cne 'param([string]$CommandText)' -or
                (Test-Path -LiteralPath (Join-Path $legacyTarget 'tools/project-memory/instruction-kit.json'))) {
                throw 'Legacy files were overwritten or bootstrap falsely reported current context delivery.'
            }
            $budgetFile = Join-Path $target "config/gi-context-budgets.json"
            $budgetText = [System.IO.File]::ReadAllText($budgetFile)
            $tightBudgets = $budgetText | ConvertFrom-Json
            $tightCap = $installedRules.Length + 300
            $tightBudgets.start_packet_max_chars = $tightCap
            [System.IO.File]::WriteAllText(
                $budgetFile,
                (($tightBudgets | ConvertTo-Json -Depth 100) + [Environment]::NewLine),
                [System.Text.UTF8Encoding]::new($false)
            )
            try {
                $tightContext = (& (Join-Path $target "tools/get-gi-context.ps1") -CommandText "gi start" -SkipUpdateCheck | Out-String)
            }
            finally {
                [System.IO.File]::WriteAllText($budgetFile, $budgetText, [System.Text.UTF8Encoding]::new($false))
            }
            $tightContext = $tightContext.Replace("`r`n", "`n")
            if (-not $tightContext.Contains($installedRules)) { throw 'Final startup cap removed mandatory task rules.' }
            if ($tightContext.Length -gt $tightCap) { throw "Final startup packet hard cap was not enforced." }
            if (-not $tightContext.Contains("context packet truncated:") -or -not $tightContext.Contains("Startup restore complete.")) {
                throw "Hard-capped startup packet omitted its truncation or completion marker."
            }

            & git -C $target init --quiet
            & git -C $target config core.autocrlf true
            $crlfFixture = Join-Path $target "crlf-fixture.txt"
            [System.IO.File]::WriteAllText($crlfFixture, "first`r`nsecond`r`n", [System.Text.UTF8Encoding]::new($false))
            & git -C $target add -- crlf-fixture.txt
            & git -C $target -c user.name="GI Test" -c user.email="gi-test@example.invalid" commit --quiet -m "Add CRLF fixture"
            $crlfContext = (& (Join-Path $target "tools/get-gi-context.ps1") -CommandText "gi start" -SkipUpdateCheck | Out-String)
            if ($crlfContext.Contains(" M crlf-fixture.txt") -or $crlfContext.Contains("crlf-fixture.txt |")) {
                throw "Context builder reported a clean CRLF file as modified."
            }

            $metadataPath = Join-Path $target "tools/project-memory/instruction-kit.json"
            $metadataBeforeFailureTest = [System.IO.File]::ReadAllText($metadataPath)
            $brokenSource = Join-Path $testRoot "broken-update-source"
            [void](New-Item -ItemType Directory -Path $brokenSource -Force)
            $failureMetadata = $metadataBeforeFailureTest | ConvertFrom-Json
            $failureMetadata.update_check.shared_library_path = $brokenSource
            $failureMetadata.update_check.source_repo = ""
            [System.IO.File]::WriteAllText(
                $metadataPath,
                (($failureMetadata | ConvertTo-Json -Depth 100) + [Environment]::NewLine),
                [System.Text.UTF8Encoding]::new($false)
            )
            $failureText = ""
            try {
                $failureText = (& (Join-Path $target "tools/get-gi-context.ps1") -CommandText "gi start" *>&1 | Out-String)
                throw "Context builder did not fail when the update check failed."
            }
            catch {
                $failureText = ($failureText + "`n" + $_.Exception.Message)
            }
            finally {
                [System.IO.File]::WriteAllText($metadataPath, $metadataBeforeFailureTest, [System.Text.UTF8Encoding]::new($false))
            }
            if (-not $failureText.Contains("Instruction update check failed")) {
                throw "Context builder did not propagate the update-check failure."
            }
            if ($failureText.Contains("Startup restore complete.")) {
                throw "Context builder reported startup completion after a failed update check."
            }
        }

        $secretRuleText = [System.IO.File]::ReadAllText(
            (Join-Path $target "patterns/API_KEY_SECRET_SAFETY.md")
        )
        $workingAgreementsText = [System.IO.File]::ReadAllText(
            (Join-Path $target "tools/AGENT_WORKING_AGREEMENTS.md")
        )
        foreach ($needle in @(
            'but do not treat that fact',
            'mark only the affected authenticated operation blocked or unverified'
        )) {
            if (-not $secretRuleText.Contains($needle)) {
                throw "Bootstrap form '$($forms[$index])' is missing non-blocking secret rule text: $needle"
            }
        }
        if (-not $workingAgreementsText.Contains('Do not treat a credential pasted into chat as an automatic blocker')) {
            throw "Bootstrap form '$($forms[$index])' is missing the working-agreement secret rule."
        }

        $gitIgnorePath = Join-Path $target ".gitignore"
        $gitIgnoreBefore = [System.IO.File]::ReadAllText($gitIgnorePath)
        $metadata.PSObject.Properties.Remove("config_service")
        $metadataJson = $metadata | ConvertTo-Json -Depth 100
        [System.IO.File]::WriteAllText(
            (Join-Path $target "tools/project-memory/instruction-kit.json"),
            $metadataJson + [Environment]::NewLine,
            [System.Text.UTF8Encoding]::new($false)
        )
        & $installer -Source $forms[$index] -SourceRoot $repoRoot -TargetPath $target | Out-Null
        $gitIgnoreAfter = [System.IO.File]::ReadAllText($gitIgnorePath)
        if ([System.IO.File]::ReadAllText((Join-Path $target $mechanismFiles[0])) -ne $mechanismBeforeReinstall) {
            throw "Reinstall changed the already installed mechanism-gate contract."
        }
        if ($gitIgnoreAfter -ne $gitIgnoreBefore) {
            throw "Bootstrap form '$($forms[$index])' is not idempotent for .gitignore."
        }
        $legacyMetadata = Get-Content -Raw -LiteralPath (Join-Path $target "tools/project-memory/instruction-kit.json") | ConvertFrom-Json
        if ($legacyMetadata.PSObject.Properties.Name -contains "config_service") {
            throw "Bootstrap form '$($forms[$index])' changed a legacy project's absent config-service toggle."
        }
    }

    $readmeText = [System.IO.File]::ReadAllText((Join-Path $repoRoot "README.md"))
    $bootstrapText = [System.IO.File]::ReadAllText((Join-Path $repoRoot "BOOTSTRAP.md"))
    foreach ($needle in @(
        '[Dimosfil/general-instructions.git](https://github.com/Dimosfil/general-instructions.git)',
        'patterns/SHARED_INSTRUCTIONS_BOOTSTRAP.md',
        'never means ordinary `git init`'
    )) {
        if (-not ($readmeText + "`n" + $bootstrapText).Contains($needle)) {
            throw "Bootstrap entrypoint is missing required text: $needle"
        }
    }

    Write-Output "GI bootstrap contract checks passed for $($forms.Count) source forms."
} finally {
    if (Test-Path -LiteralPath $testRoot -PathType Container) {
        $resolvedTestRoot = (Resolve-Path -LiteralPath $testRoot).Path
        $resolvedTempRoot = (Resolve-Path -LiteralPath ([System.IO.Path]::GetTempPath())).Path
        if (-not $resolvedTestRoot.StartsWith($resolvedTempRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to remove test data outside the system temp directory: $resolvedTestRoot"
        }
        Remove-Item -LiteralPath $resolvedTestRoot -Recurse -Force
    }
}
