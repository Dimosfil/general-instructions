# Agent Instructions

## Project

TODO: describe the product, users, and primary runtime surface.

## Start Work

- Choose only the rows relevant to the task. Open the needed files or sections
  and reuse context already supplied by a hook or route. Expand reading when a
  decision, contract, or check needs more evidence.
- Set an observable completion criterion. Resolve routine choices from project
  context. Agree on material complexity before implementation.
- On the first concrete task, check accepted updates under `07-startup.md`.
  Equal versions without skipped migrations mean `pending migrations: 0`.
  Apply pending migrations unless explicitly disabled or blocked and report the
  count. Keep installation and host activation separate. Never inspect `updates/`.
- Pass explicit GI commands verbatim to `tools/get-gi-context.ps1 -CommandText`.
  Use `COMMANDS.md` for help. Stop a state-changing GI operation if its context
  builder, route manifest, resolver, or mandatory routed file is missing.
- For GI bootstrap, read `BOOTSTRAP.md` first. For Unity work and automatic
  setup, load `20-unity-projects.md` before proceeding.

<!--gi-->
- Before replication or handoff follow Pilot And Independent Review in
  `patterns/ARCHITECTURE_AND_CODE_QUALITY.md`. A pending review is not clearance.
- Verify the full task, report gaps, and agree material complexity first.
- Even without hooks, code or a GI command, before any analysis or comparison
  read `patterns/AGENTS_RUNTIME/09-analytics.md` and search prior work in
  project research (default `docs/analytics/INDEX.md` and topic files).
  Before replying, save and verify substantive new results in the topic
  and index. Preserve history. Leave handoffs unchanged for research alone.
  Respect no-save, read-only and privacy. Skip repeats. Report access failures.
- Unless hook delivery is verified, use PowerShell 7 from project root.
  Run `pwsh -NoProfile -File ./tools/get-gi-context.ps1` before work and
  again with `-Phase Complete` before final. Use `-CommandText` for GI routes
  per `07-startup.md`, never for ordinary questions. Apply the rules.
  Load failure blocks completion.
  Review before final. Successful hooks stay silent.
<!--/gi-->

## Rules For Every Task

- Verify the project root and preserve unrelated edits. Require explicit
  authorization for external path operations, destructive actions, or external
  sends. Keep secrets and private data out of output and Git. Warn before
  starting third-party services. Use windowless Git on Windows.
- Trace a change to the owner of the affected contract. Apply the Code-Change
  Gate for contract approval and SQL verification. Verify through the normal
  entry points and align affected tests, docs, and project memory.
- Keep generated outputs in documented ignored locations. Keep durable
  development tooling in `tools/` and large artifacts in approved storage.
- Apply all relevant rules when the user requests strict GI compliance. Report
  the blocked operation precisely and continue independent authorized work.

## Choose Context By Task

| Situation | Start here |
| --- | --- |
| Resume prior work | `07-startup.md` and the requested or latest topic in `tools/summary/`. |
| Find a module, contract, or business rule | Project README and the relevant specification in `tools/project-memory/`. Use `01-purpose.md` or `02-repository-map.md` for orientation. |
| Implement, fix, or refactor | The affected contract and owner. Use the Code-Change Gate in `03-rule-precedence.md` and the relevant section of `patterns/ARCHITECTURE_AND_CODE_QUALITY.md`. |
| Author reusable content or manage context | `04-content-and-authoring.md` or `06-tool-usage-and-token-economy.md`. |
| Run a test, verify a result, or finish a task | Project runbook and the relevant section of `09-testing.md`, `15-verification.md`, or `15-final-review.md`. Use `09-full-testing.md` for full-system verification. |
| Operate the project | Pick the matching `08-*.md` for configuration, tasks, or sprints and `09-*.md` for runtime, builds, publication, or memory operations. |
| Git, Windows, scope, or access | `16-git-policy.md`, `05-windows-command-policy.md`, `07-scope-and-evidence.md`, or `10-private-scope-and-missing-context.md` for the relevant boundary. |
| Update the kit, use UI, or work on Unity | `14-update-intake.md`, `12-ui-and-focus.md`, or `20-unity-projects.md`. |

Numbered modules are in `patterns/AGENTS_RUNTIME/`. Use its filenames or the
command route to find a more specific module for other tasks.

## Project Files

- Source, tests, and generated outputs: TODO.
- Use `tools/AGENT_RUNBOOK.md` for project commands and
  `tools/AGENT_WORKING_AGREEMENTS.md` for applicable local agreements.
- Keep handoff notes in `tools/summary/` and durable behavior, architecture,
  and business rules in `tools/project-memory/`.
