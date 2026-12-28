# General Instructions Index

Reusable instructions in this repository are grouped by job.

## User Documents

- `gi/BOOTSTRAP.md`: canonical first-read contract for installing this instruction
  kit from a Markdown link, GitHub URL, short repository name, or local checkout
  into the current active project.
- `CHANGELOG.md`: accepted instruction-kit changes by version.
- `gi/config/gi-main.json`: bootstrap pointer to the local GI config service.
- `gi/config/gi-command-routes.json`: deterministic longest-prefix route manifest
  that maps GI aliases to compact contracts and mandatory context files.
- `gi/config/gi-context-budgets.json`: executable size limits for entrypoints,
  metadata, focused runtime modules, and routed context packets.
- `gi/COMMANDS.md`: compact user-facing GI command index; specific command
  execution is routed lazily instead of loading the full command reference.
- `USER_GUIDE.md`: short user-facing overview of the main instructions and
  rules.
- `VERSION.md`: current accepted instruction-kit version.

## Project Memory

- `gi/tools/project-memory/specs/instruction-kit-auto-update.md`: policy evidence,
  checker-to-agent handoff, automatic application, and metadata invariants.
- `gi/tools/project-memory/specs/task-completion-review.md`: final-only verification
  workflow, preference persistence, and evidence/reporting boundaries.
- `gi/tools/project-memory/verification-preferences.json`: current project setting.
- `gi/tools/project-memory/specs/authorization-and-verification.md`: authorization,
  scoped blockers, and proportionate verification contract with decision cases.

- `gi/tools/project-memory/README.md`: local project-memory usage, including the
  generated SQLite index workflow.
- `gi/tools/project-memory/build_project_memory_index.py`: stdlib-only SQLite
  indexer for fast rebuilds from git tracked files and targeted searches.
- `gi/tools/project-memory/build_chroma_index.py`: optional Chroma adapter that
  builds and queries a generated local vector index from exported chunks.
- `gi/tools/project-memory/rag_check.py`: local RAG health and retrieval eval
  runner for SQLite, semantic corpus, and Chroma consistency checks.
- `gi/tools/project-memory/code_intelligence.py`: provider-neutral local MCP bridge
  for allowlisted code context, dependency, risk, and health tools with Git
  freshness reporting.
- `gi/tools/project-memory/retrieval-evals.json`: reviewable retrieval eval cases
  for recurring keyword, semantic, and hybrid lookup expectations.
- `gi/tools/project-memory/architecture-migrations.md`: durable history of major
  architecture rewrites and platform migrations for this repository.
- `gi/tools/project-memory/specs/build-output-policy.md`: build-output layout,
  Git exclusion, cleanup authorization, and verification contract.
- `gi/tools/project-memory/specs/project-tester.md`: information/start commands,
  project-local scenario ownership, run evidence, and completion contract.
- `gi/tools/project-memory/specs/git-finish.md`: command scope, all-changes
  selection, outgoing commits, exclusions, and completion evidence.
- `gi/tools/project-memory/specs/system-mechanism-gate.md`: implementation-time
  responsibility mapping, existing mechanisms, bypasses, and verification.

## Bootstrap Tools

- `gi/patterns/AGENTS_RUNTIME/15-final-review.md`: optional final review
  with document conclusion-to-quotation mapping and its project On/Off/Cancel
  configuration contract.
- `gi/templates/select-task-verification.template.ps1`: On/Off/Cancel selector,
  installed as `gi/tools/select-task-verification.ps1` in consuming projects.
- `gi/templates/verification-preferences.template.json`: enabled-by-default final
  task-result review preference; preserve existing selections.
- `gi/tools/test-task-verification.ps1`: preference and installed context scenarios.
- `gi/config/unity-mcp.json`: portable automatic Unity MCP setup policy and official
  dependency sources, with no machine-specific paths.
- `gi/tools/ensure-unity-mcp.ps1`: idempotent Unity-only host/client/Pipeline setup
  used by bootstrap, accepted updates, and first-session host provisioning.
- `gi/tools/unity-mcp-router.mjs`: workspace gate for the official Unity MCP backend.
- `gi/tools/verify-unity-mcp.mjs`: bounded read-only initialize/tool-discovery probe.
- `gi/docs/unity-mcp-router.md`: setup lifecycle, authorization, opt-outs, and limits.
- `gi/tools/project-memory/specs/integration-contracts/unity-mcp-routing.md`:
  routing, provisioning ownership, and verification contract.

- `gi/tools/install-instruction-kit.ps1`: portable deterministic installer that
  resolves supported GI sources and creates missing project-local instruction
  files without changing Git configuration.
- `gi/tools/get-gi-context.ps1`: one-call context builder for staged update status,
  lazy command routing, and hard-capped `gi start` restoration of project rules,
  preferences, canonical handoff, Git state, runbook hints, and memory search;
  update-check failures stop packet assembly.
- `.codex/hooks.json`, `gi/tools/invoke-gi-lifecycle-hook.ps1`: native automatic
  mandatory context, service-message forwarding, and quiet completion checks;
  `gi/docs/gi-lifecycle-hooks.md` owns
  activation, trust, evidence, and limits.
- `gi/tools/test-gi-lifecycle-hooks.ps1`: protocol and failure regression checks.
- `.opencode/plugins/gi-lifecycle.js`: OpenCode 1.x adapter for the shared GI
  engine; `gi/docs/gi-opencode-hooks.md` covers activation, compatibility and limits.
- `tests/test_opencode_gi_hooks.mjs`, `tests/test_opencode_gi_live.mjs`: adapter
  quiet-success/failure contracts and real OpenCode response-loop verification.
- `gi/tools/test-gi-lifecycle-hooks-live.ps1`: real Codex test deliberately omitting
  manual Complete and all model tool calls.
- `gi/tools/resolve-gi-command.ps1`: returns one selected GI command contract and
  its mandatory context files as a bounded context packet.
- `gi/tools/test-instruction-kit-bootstrap.ps1`: regression checks for full URL,
  short repository, Markdown-link, and local-checkout bootstrap forms.
- `gi/tools/test-gi-context-routing.ps1`: regression checks for alias precedence,
  routed context, command-index budget, and staged update checks.

## Core Playbooks

- `DEVELOPMENT_PLAN.md`: planned improvements for this shared instruction
  library.
- `GENERAL_DEVELOPMENT_PLAYBOOK.md`: baseline process for starting and
  maintaining a project with an AI agent.

## Patterns

- `gi/patterns/AGENTS_RUNTIME/20-unity-projects.md`: official Unity CLI/Pipeline
  tooling, live MCP and chat verification, target identity, and diagnostics.
- `gi/patterns/AGENTS_RUNTIME/`: task-routed runtime modules used by compact root
  and copied `AGENTS.md` entrypoints. Startup/scope, config/task-manager/sprint,
  and operation families use focused 07/08/09 modules; the older combined files
  remain compatibility indexes without operational rules.
- `gi/patterns/AGENTS_RUNTIME/07-startup.md`: first-task update, goal, restore,
  start/sprint routing, and bootstrap rules.
- `gi/patterns/AGENTS_RUNTIME/07-scope-and-evidence.md`: bug/PDF evidence,
  filesystem boundaries, cleanup, external paths, and repository scope.
- `gi/patterns/AGENTS_RUNTIME/08-config-service.md`: project config-service
  toggles, discovery, contract lookup, and port-registration rules.
- `gi/patterns/AGENTS_RUNTIME/08-task-manager.md`: task-manager capability,
  active-task, test, sprint, and plan-sync contracts.
- `gi/patterns/AGENTS_RUNTIME/08-sprint.md`: manager-backed and explicitly local
  sprint execution rules.
- `gi/patterns/AGENTS_RUNTIME/09-production.md`: development-to-production service
  publication contract.
- `gi/patterns/AGENTS_RUNTIME/09-deploy-gateway.md`: DevOps ownership and deploy
  gateway selection/verification rules.
- `gi/patterns/AGENTS_RUNTIME/09-ftp.md`: FTP/FTPS/SFTP configuration and upload
  workflow.
- `gi/patterns/AGENTS_RUNTIME/09-runtime-and-defaults.md`: restart, Docker,
  first-launch, and default-reset operations.
- `gi/patterns/AGENTS_RUNTIME/09-testing.md`: shared tester information/start,
  local scenario discovery, authorization, checkpoints, evidence, and restoration.
- `gi/patterns/AGENTS_RUNTIME/09-full-testing.md`: explicit full-system verification
  with documented reset and live-surface requirements.
- `gi/patterns/AGENTS_RUNTIME/09-build-and-install.md`: project build/rebuild and
  installer packaging operations, dedicated ignored output directories, and
  clean-checkout build verification.
- `gi/patterns/AGENTS_RUNTIME/09-project-memory-operations.md`: SQL/vector/RAG and
  project-memory rebuild/inspection operations.
- `gi/patterns/AGENT_EXPERIENCE_SQLITE.md`: local SQLite memory/index pattern for
  AI-agent experience, with Markdown export for review.
- `gi/patterns/AGENT_HARNESS_RUNTIME.md`: runtime pattern for building or auditing
  model-tool-observation loops, tool permissions, compaction, connectors, evals,
  and production agent harnesses.
- `gi/patterns/AGENT_ROLE_OFFICE.md`: extensible specialist-role office pattern
  for routing work through narrow professional lenses such as product owner,
  tech lead, C#/.NET backend, frontend, UI/UX design, visual art, QA,
  DevOps/release, security, and documentation.
- `gi/patterns/AI_ENGINEERING_BENCHMARKS.md`: benchmark pattern for proving AI
  engineering cost reduction while preserving task quality.
- `gi/patterns/ARCHITECTURE_AND_CODE_QUALITY.md`: architecture and code-quality
  baseline for design principles across paradigms, component systems, quality
  criteria, interfaces/adapters/contracts, and verification.
- `gi/patterns/MODULAR_SERVICE_ENGINEERING.md`: system map, module passports,
  public contracts, agent coordination, integration checks, and module evolution
  for large services.
- `gi/patterns/API_KEY_SECRET_SAFETY.md`: API-key and secret-safety rules for
  keeping credentials out of code, client bundles, logs, generated artifacts,
  and project memory; separating dev/staging/prod credentials; using managed
  production secret stores; rotating leaks; monitoring usage; and applying
  provider-supported scoping and network restrictions.
- `gi/patterns/COHERENT_BATCH_VERIFICATION.md`: batch-completion rules for
  source-of-truth consistency, durable memory writeback, scoped diffs, and
  evidence-backed checks.
- `gi/patterns/CODE_INTELLIGENCE_ADAPTERS.md`: optional federation contract for
  symbol/call graphs, Git risk, and code health while project memory remains
  authoritative for specifications and decisions.
- `gi/patterns/TECHNOLOGY_STACK_INVENTORY.md`: project-memory rules for keeping a
  verified technology stack inventory with languages, runtimes, frameworks,
  package managers, build/test tools, storage, services, commands, evidence,
  and gaps.
- `gi/patterns/CONFIGURATION_BOUNDARIES.md`: configuration-boundary rules for
  keeping deploy, user, runtime, machine, service, credential, path,
  feature-flag, and operational values out of application logic.
- `gi/patterns/DEVELOPMENT_TOOL_PRODUCT_BOUNDARIES.md`: rules for keeping
  orchestrators, task managers, agent harnesses, generators, workflow logs,
  scaffolding tools, and tooling folders product-agnostic, free of demo
  hard-code, separate from generated outputs, and architected with clear
  SOLID/module boundaries.
- `gi/patterns/EXTERNAL_DOCUMENTATION_RETRIEVAL.md`: rules for using Context7 or
  similar external current-docs retrieval tools without leaking private project
  data or replacing project memory and official sources.
- `gi/patterns/FIRST_MESSAGE_HANDLING.md`: first-message title detection and shared
  instruction bootstrap behavior.
- `gi/patterns/FEATURE_WORKFLOW_CONTRACTS.md`: project-local contracts for agreed
  feature workflows, branching states, background work, and user-visible
  behavior guarantees.
- `gi/patterns/FULL_RAG_AGENT_PLATFORM.md`: architecture pattern for a LangGraph
  agent platform with structured memory, semantic retrieval, tracing, evals,
  and optional n8n automation.
- `gi/patterns/GIT_WORKFLOW.md`: git policy, explicit commit requests, dirty
  worktrees, and commit-message language preferences.
- `gi/patterns/GI_COMMAND_CONTRACTS.md`: detailed command wording retained for
  maintenance reference; runtime commands use the route manifest and routed
  modules instead of loading this file wholesale.
- `gi/patterns/INSTRUCTION_KIT_MIGRATIONS.md`: migration-style update workflow for
  copied project instruction kits.
- `gi/patterns/MODEL_ROUTING_AND_COST_CONTROL.md`: model-routing and cost-control
  pattern for agent applications that use multiple models, tools, RAG, prompt
  caching, and explicit budget limits.
- `gi/patterns/PROJECT_TESTING_STRATEGY.md`: project-aware testing strategy for
  new features, bug fixes, smoke checks, and release confidence.
- `gi/patterns/PROJECT_FTP_DEPLOY.md`: project-local FTP/FTPS/SFTP deploy config
  and `gi ftp` upload workflow.
- `gi/patterns/PROJECT_DEV_PROD_SERVICES.md`: development versus production
  service-folder workflow for live online services connected to remote APIs,
  including `gi prod` publication rules.
- `gi/patterns/PROJECT_DOCUMENTATION_LAYERS.md`: rules for keeping
  human-facing project documentation separate from implementation-driving
  project memory.
- `gi/patterns/PROJECT_MEMORY_SPECIFICATIONS.md`: portable project-memory
  specifications for product behavior, feature algorithms, business logic,
  connected-project registers, architecture migrations, and SQL/vector
  activation limits.
- `gi/patterns/QUERY_PROMPT_NORMALIZATION_BOUNDARIES.md`: rules for keeping
  translation maps, synonym dictionaries, query expansion, prompt templates,
  ranking thresholds, and model-specific search behavior in resources, config,
  adapters, or retrieval pipelines instead of inline hard-code.
- `gi/patterns/RAG_SYSTEM_STRUCTURE.md`: expandable RAG structure that separates
  source corpus, structured memory, retrieval adapters, context packets,
  tracing, evals, and writeback.
- `gi/patterns/RAG_STARTUP_FLOW.md`: token-conscious startup retrieval flow for
  restoring only task-relevant context.
- `gi/patterns/SEMANTIC_RAG_RETRIEVAL.md`: embedding and semantic retrieval rules
  for chunk export, model metadata, hybrid search, evals, and safety.
- `gi/patterns/SERVICE_DISCOVERY_CONFIG.md`: config-service bootstrap,
  service-identity verification, mismatch handling, and local override rules.
- `gi/patterns/SENIOR_AGENT_ENGINEERING_STANDARD.md`: compact senior-engineering
  execution standard that connects context loading, architecture boundaries,
  configuration discipline, coherent batches, verification, project-memory
  updates, and runtime enforcement.
- `gi/patterns/SHARED_INSTRUCTIONS_BOOTSTRAP.md`: how to deploy local project
  instruction files from this shared library when the user provides its path.
- `gi/patterns/SKILL_MODULES.md`: when to use rules, patterns, templates, or
  self-contained skill modules.
- `gi/patterns/STARTUP_PRODUCT_ENGINEERING.md`: startup-oriented delivery pattern
  for business-first product outcomes, deadline-aware implementation,
  pragmatic design, C#/.NET async and concurrency expectations, frontend
  framework discipline, professional English communication, and review focus.

## Skills

- `skills/task-manager-plans/SKILL.md`: optional skill for reading, writing, and
  syncing plans through configured task managers, with a WorkNest adapter under
  `skills/task-manager-plans/references/managers/worknest.md`.

## Templates

- `gi/templates/PROJECT_TESTING.template.md`: optional project-owned testing
  contract scaffold for scenario selection, local settings, run evidence,
  checkpoints, restoration, and completion gates.

- `gi/templates/AGENTS.template.md`: starter root `AGENTS.md` for a project.
- `gi/templates/AGENT_RUNBOOK.template.md`: starter project runbook.
- `gi/templates/AGENT_WORKING_AGREEMENTS.template.md`: starter working agreements.
- `gi/templates/AI_ENGINEERING_BENCHMARK.template.md`: copyable form for measuring
  raw and optimized AI engineering workflows.
- `gi/templates/check-instruction-kit-updates.template.ps1`: project command for
  checking accepted instruction-kit migrations.
- `gi/templates/config-service-local.template.json`: starter project-local
  bootstrap override for the GI config service.
- `gi/templates/ARCHITECTURE_MIGRATIONS.template.md`: starter project-memory file
  for recording major architecture rewrites and platform migrations.
- `gi/templates/CONNECTED_PROJECTS.template.md`: starter connected-projects
  register for external repositories, services, docs, and upstream tools.
- `gi/templates/project-memory-README.template.md`: starter memory folder README.
- `gi/templates/rag-system.template.json`: project-local RAG configuration shape
  for source groups, exclusions, structured memory, retrieval adapters, context
  packets, optional code intelligence, and writeback.
- `gi/templates/pending-tasks.template.md`: starter active task checklist.
- `gi/templates/STUDY_PLAN.template.md`: starter study plan for mapping a project.
- `gi/templates/agent-start.template.ps1`: compact compatibility wrapper that
  delegates restore to the one-call context builder and preserves language
  selector switches.
- `gi/templates/FEATURE_TEST_PLAN.template.md`: copyable plan for verifying a new
  feature or risky change.
- `gi/templates/FEATURE_WORKFLOW_CONTRACT.template.md`: copyable contract for
  documenting a feature's agreed runtime workflow and behavior guarantees.
- `gi/templates/ftp.local.template.json`: redacted starter shape for a
  project-local `tools/deploy/ftp.local.json` upload config.
- `gi/templates/git-preferences.template.json`: project-local commit-message
  language preference defaults.
- `gi/templates/system-preferences.template.json`: project-local agent working
  language preference defaults.
- `gi/templates/select-project-language.template.ps1`: interactive project setup
  command for ordered language choices covering project working environment,
  commit messages, and tasks.
- `gi/templates/gitignore-agent-memory.template`: ignore snippet for local agent
  memory and runtime noise.
- `gi/templates/instruction-kit.template.json`: copied provenance and local update
  check configuration for project instruction kits.
- `gi/templates/MODULE_CONTRACT.template.md`: contract for a public module
  interaction, errors, side effects, compatibility, and verification.
- `gi/templates/MODULE_PASSPORT.template.md`: concise responsibility, ownership,
  dependency, runtime, and evidence record for a module.
- `gi/templates/select-git-commit-languages.template.ps1`: interactive project
  setup command for commit-message language preferences.
- `gi/templates/select-system-language.template.ps1`: interactive project setup
  command for the agent's user-facing working language.
- `gi/templates/semantic-retrieval-evals.template.md`: starter eval set for
  semantic and hybrid retrieval quality.
- `gi/templates/SKILL.template.md`: starter `SKILL.md` for a self-contained agent
  skill module.
- `gi/templates/SUMMARY.template.md`: handoff summary template.
- `gi/templates/SYSTEM_MAP.template.md`: starter map of product outcome, modules,
  data owners, interaction edges, and shared rules.
- `gi/templates/task-managers.template.json`: starter project-local task-manager
  configuration for optional plan sync skills.
- `gi/templates/TECHNOLOGY_STACK.template.md`: starter project-memory technology
  stack inventory.

## Update Intake

- `updates/`: maintenance-only dated recommendations for this
  `general-instructions` repository. External projects must not read this folder
  during startup or bootstrap.
- `updates/USER_REPORTED_AGENT_BUG_LOG.md`: maintenance-only rolling log for
  recurring user-reported agent-rule failures and their follow-up status.

## Migrations

- [2026.12.10.1 migration](migrations/2026.12.10.1__select_context_from_task_index.md)
  adds the short task index and removes blanket module preloading.

- [2026.10.25.7 migration](migrations/2026.10.25.7__single_final_response_and_quiet_completion.md):
  one reviewed Markdown result, grouped file inventories and no successful
  hook continuation in Codex or OpenCode.

- [2026.10.25.6 migration](migrations/2026.10.25.6__sync_upstream_before_push.md):
  integrate upstream changes before push without imposing pull requests.

- [2026.10.25.5 migration](migrations/2026.10.25.5__preserve_published_main_branch_history.md):
  preserve published main-branch history and distinguish server enforcement.

- [2026.10.25.4 migration](migrations/2026.10.25.4__repair_task_review_delivery.md):
  restore task-review delivery skipped by historical checkpoints; enforce
  forward-only publication with `gi/tools/test-instruction-kit-release.ps1`.

- [2026.10.25.3 migration](migrations/2026.10.25.3__compact_automatic_review_continuation.md):
  compact visible final-review reminders while preserving automatic checks.

- `migrations/`: accepted ordered instruction-kit migrations for consuming
  projects. External projects may read this folder only when checking or applying
  instruction updates.
- [Installation and host applicability](migrations/README.md#installation-and-host-applicability):
  recording verified files separately from Codex/OpenCode activation.
- [2026.10.25.2 migration](migrations/2026.10.25.2__separate_migration_installation_from_host_activation.md):
  recover historical host-check blockers without claiming runtime readiness.

## Checklists

- `checklists/NEW_PROJECT_AGENT_SETUP.md`: quick checklist for adding agent
  support to a project.

## Library Rules

- Keep files project-agnostic.
- Prefer templates when the target project needs its own local decisions.
- Link new files here when they become part of the reusable library.
