# New Project Agent Setup Checklist

Use this when preparing a repository for AI-agent collaboration.

- [ ] Add root `AGENTS.md` from `gi/templates/AGENTS.template.md`.
- [ ] Add `README.md` note: `For AI agents: read AGENTS.md first.`
- [ ] Decide the project documentation layer: use `README.md` and `docs/` for
  overview, visible functionality, stack, setup, commands, operations,
  troubleshooting, examples, screenshots, and release notes.
- [ ] Add `.github/copilot-instructions.md`, `CLAUDE.md`, or `GEMINI.md` only
  as small redirects when needed.
- [ ] Add `gi/tools/AGENT_WORKING_AGREEMENTS.md`.
- [ ] Add `gi/tools/AGENT_RUNBOOK.md`.
- [ ] Add `gi/tools/project-memory/README.md`.
- [ ] Keep `gi/tools/project-memory/` for implementation-driving algorithms,
  business rules, workflow contracts, state machines, invariants, architecture
  decisions, integration contracts, and verification guarantees.
- [ ] Keep raw work results, generated product outputs, screenshots, photos,
  crawled/downloaded files, large logs, model outputs, build artifacts, export
  bundles, and run datasets out of `gi/tools/project-memory/`; store them in a
  project-local artifact/evidence/output/data/docs-asset location and reference
  them from memory only with compact manifests, summaries, checksums, or links.
- [ ] Add `gi/tools/project-memory/architecture-migrations.md` from
  `gi/templates/ARCHITECTURE_MIGRATIONS.template.md`.
- [ ] Create focused project-memory spec folders when the project has
  non-trivial product behavior, for example `specs/features/`,
  `specs/business-rules/`, `specs/data-model/`, and
  `specs/integration-contracts/`.
- [ ] If the project depends on external repositories, cloned examples,
  services, libraries, docs sites, or upstream tools, create
  `gi/tools/project-memory/specs/integration-contracts/connected-projects.md` from
  `gi/templates/CONNECTED_PROJECTS.template.md` with their purpose, local path,
  Git/docs URLs, contracts, owners, boundaries, and reason for use.
- [ ] Add `gi/tools/project-memory/STUDY_PLAN.md`.
- [ ] Copy or adapt `gi/templates/pending-tasks.template.md` into
  `gi/tools/project-memory/pending-tasks.md`.
- [ ] Copy or adapt `gi/templates/instruction-kit.template.json` into
  `gi/tools/project-memory/instruction-kit.json`.
- [ ] Copy or adapt `gi/templates/git-preferences.template.json` into
  `gi/tools/project-memory/git-preferences.json`.
- [ ] Copy or adapt `gi/templates/system-preferences.template.json` into
  `gi/tools/project-memory/system-preferences.json`.
- [ ] Copy or adapt `gi/templates/select-project-language.template.ps1` into
  `gi/tools/select-project-language.ps1`.
- [ ] Copy or adapt `gi/templates/select-git-commit-languages.template.ps1` into
  `gi/tools/select-git-commit-languages.ps1`.
- [ ] Copy or adapt `gi/templates/select-system-language.template.ps1` into
  `gi/tools/select-system-language.ps1`.
- [ ] Do not run language selectors during bootstrap unless the user explicitly
  asks; keep default `git-preferences.json` and match-user system behavior.
- [ ] Copy or adapt `gi/templates/check-instruction-kit-updates.template.ps1` into
  `gi/tools/check-instruction-kit-updates.ps1`.
- [ ] Confirm instruction updates use accepted `migrations/`, `VERSION.md`, and
  `CHANGELOG.md`, not `updates/`.
- [ ] Confirm `Обновись из general-instructions` is idempotent: bootstrap/init
  first when `gi/tools/project-memory/instruction-kit.json` is missing, otherwise
  apply only pending migrations.
- [ ] Decide whether the project needs reusable skills. If yes, use
  `gi/patterns/SKILL_MODULES.md` and `gi/templates/SKILL.template.md`.
- [ ] Ask whether to connect task-manager plan sync. Offer available adapters
  from `skills/task-manager-plans/references/managers/` plus `none`.
- [ ] If task-manager sync is enabled, copy `skills/task-manager-plans/` and
  create `gi/tools/project-memory/task-managers.json` from
  `gi/templates/task-managers.template.json`.
- [ ] If the project builds an agentic runtime or model-driven tool loop, use
  `gi/patterns/AGENT_HARNESS_RUNTIME.md` for harness boundaries, permissions,
  compaction, connectors, observability, and evals.
- [ ] Decide whether the project needs local agent memory SQLite/index.
- [ ] If SQLite memory is used, ignore the generated database and commit only
  scripts/schema/docs/Markdown exports.
- [ ] If retrieval may grow into semantic RAG, copy or adapt
  `gi/templates/rag-system.template.json` into
  `gi/tools/project-memory/rag-system.json` and follow
  `gi/patterns/RAG_SYSTEM_STRUCTURE.md`.
- [ ] Before enabling vector retrieval, prepare semantic-ready chunks,
  embedding metadata, and a small eval set from
  `gi/templates/semantic-retrieval-evals.template.md`.
- [ ] If using local Chroma semantic retrieval, copy or adapt
  `gi/tools/project-memory/build_chroma_index.py` and keep
  `gi/tools/project-memory/vector-index/chroma` ignored.
- [ ] Add `gi/tools/summary/`.
- [ ] Copy or adapt `gi/templates/agent-start.template.ps1` into
  `gi/tools/agent-start.ps1`.
- [ ] Confirm the startup script reports instruction-kit updates only from
  accepted release artifacts such as `VERSION.md` and `CHANGELOG.md`, not from
  `updates/`.
- [ ] Add agent-memory ignore rules from
  `gi/templates/gitignore-agent-memory.template` to `.gitignore`.
- [ ] Decide whether the project uses SQLite memory, Markdown-only memory, or
  both.
- [ ] Record the SQL/vector activation limits in `rag-system.json` or accept the
  defaults from `gi/patterns/PROJECT_MEMORY_SPECIFICATIONS.md`.
- [ ] Confirm startup retrieval loads only task-relevant context.
- [ ] Confirm multi-step tasks have a concise durable checklist before editing.
- [ ] Confirm non-trivial features have portable project-memory specifications,
  not only code and handoff summaries.
- [ ] Define run, test, build, smoke-check, and log-inspection commands.
- [ ] On Windows, prepare a stable user-level Codex tools directory before
  relying on common CLI tools:
  - Put trusted helper binaries in `%USERPROFILE%\.codex\bin`.
  - Put that directory before WindowsApps and System32 shims in the user `PATH`.
  - Prefer `rg.exe` from that directory when bundled `rg` or WindowsApps shims
    fail with `Access denied`.
  - Prefer PowerShell-native HTTP commands such as `Invoke-RestMethod` and
    `Invoke-WebRequest` instead of `curl.exe`.
  - Do not diagnose HTTP tooling by probing `curl.exe` with `where.exe curl` or
    `Get-Command curl` unless the user explicitly asks for curl diagnostics.
  - If antivirus blocks agent commands, add narrow exclusions for Codex-owned
    runner/tool folders such as `.codex\.sandbox-bin\` and `.codex\bin\`;
    avoid broad exclusions for System32 or PowerShell itself.
- [ ] Review `.gitignore` for logs, caches, local databases, build outputs, and
  secrets.
- [ ] For repository cleanup/GitHub preparation, preserve `AGENTS.md`,
  `gi/tools/`, `gi/tools/project-memory/`, `skills/`, bootstrap/update/deploy scripts,
  and agent-facing instruction/config files unless the user explicitly confirms
  they are temporary or unrelated.
- [ ] Classify SQLite/database files before deleting or committing them: ignore
  generated/rebuildable agent-memory databases, and commit only reviewable docs,
  Markdown/JSON exports, schema, and indexing scripts.
- [ ] Write the first handoff summary after meaningful setup work.
