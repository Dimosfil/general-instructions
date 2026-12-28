# Connected Projects

This register tracks external projects and sources that the shared
`general-instructions` library depends on, publishes to, or coordinates with.
Agents should read it before changing instruction-kit propagation, update flows,
or cross-project integration guidance.

The `gi custom` route selects only entries that opt in through the
`GI custom aliases` field in the active project's registry. The route and
its project-local documentation and access contract are defined in
`gi/patterns/API_KEY_SECRET_SAFETY.md`.

## Canonical GitHub Source Repository

- Purpose: public source of truth for the shared reusable instruction library.
- Business or architectural role: distributes accepted GI rules, templates,
  migrations, and project-memory patterns to consuming projects.
- Local folder: current checkout at repository root.
- Canonical Git URL: `https://github.com/Dimosfil/general-instructions.git`.
- Service ID or runtime endpoints: none.
- Owner or source of truth: Git history and accepted release artifacts in this
  repository.
- Data/API contract: consuming projects read accepted files such as `AGENTS.md`,
  `gi/COMMANDS.md`, `gi/patterns/`, `gi/templates/`, `migrations/`, `VERSION.md`, and
  `CHANGELOG.md`.
- Setup, sync, build, test, or update commands: use project-local `gi обновить`
  semantics and verification checks; do not treat `gi ...` as a shell command.
- Version, branch, or update cadence: `VERSION.md` records the accepted
  instruction-kit version; `migrations/` records ordered propagation steps.
- Privacy, secret, license, and access boundaries: do not commit secrets,
  private project data, generated indexes, local paths outside documented
  examples, or unrelated consuming-project state.
- Status and caveats: active.
- Reason this dependency still exists: it is the canonical distribution channel
  for reusable GI behavior.

## Consuming Project Instruction Kits

- Purpose: project-local copies of the shared instructions in downstream
  repositories.
- Business or architectural role: let each project restore context, commands,
  project memory, and accepted rules without rereading this whole source repo.
- Local folder: project-specific and not part of this repository by default.
- Canonical Git/package/docs URLs: configured per project, normally pointing to
  `https://github.com/Dimosfil/general-instructions.git` through
  `gi/tools/project-memory/instruction-kit.json`.
- Service ID or runtime endpoints: none by default.
- Owner or source of truth: each consuming project's local instructions govern
  its behavior after migration; this repository provides accepted defaults.
- Data/API contract: `gi обновить` applies accepted migrations and updates local
  metadata only after file changes are applied.
- Setup, sync, build, test, or update commands: consuming projects use their own
  local bootstrap/update flow and must not rely on this repository's dirty
  worktree or private state.
- Version, branch, or update cadence: compare project-local
  `gi/tools/project-memory/instruction-kit.json` with this repository's
  `VERSION.md`.
- Privacy, secret, license, and access boundaries: do not read, edit, or scan
  consuming project folders unless the user gives an explicit path and task.
- Status and caveats: distributed integration pattern, not one fixed workspace.
- Reason this dependency still exists: reusable GI guidance is valuable only if
  consuming projects can find and apply accepted changes safely.

## Repowise

- Purpose: optional external code-intelligence provider and evaluation source.
- Business or architectural role: supplies symbol context, call/dependency
  relationships, Git-aware change risk, and code-health findings behind GI's
  provider-neutral adapter.
- Local folder: none in this repository; consuming projects keep their generated
  indexes in their own ignored `.repowise/` folder.
- Canonical Git URL: `https://github.com/repowise-dev/repowise`.
- Service ID or runtime endpoints: local MCP over stdio when explicitly enabled.
- Owner or source of truth: Repowise upstream owns the provider; current source
  code and GI project memory remain authoritative for project work.
- Data/API contract: GI invokes only project-allowlisted MCP tools and preserves
  provider results with commit/dirty-worktree freshness metadata.
- Setup, sync, build, test, or update commands: project-specific; GI never
  installs or indexes Repowise automatically.
- Version, branch, or update cadence: pin or review the provider version in the
  consuming project's setup instructions when reproducibility matters.
- Privacy, secret, license, and access boundaries: review AGPL-3.0 obligations;
  keep generated indexes ignored; do not send private source to an unapproved
  remote service; do not expose code-generation or mutation tools by default.
- Status and caveats: first tested adapter. Context, symbol, risk, and health
  queries are useful evidence; inferred wiki/decision text and broad dead-code
  findings require source verification.
- Reason this dependency still exists: it provided evidence for the neutral
  adapter contract and is a usable opt-in implementation without becoming a GI
  hard dependency.

## OpenCode

- Purpose: an alternative agent host for the same project-local GI rules and
  lifecycle verification engine.
- Source of truth: [upstream](https://github.com/anomalyco/opencode) owns its
  plugin/SDK/response-loop API; GI owns `.opencode/plugins/gi-lifecycle.js` and
  [its contract](opencode-gi-lifecycle.md).
- Local folder and credentials: no source checkout, external model credential,
  remote endpoint or user-global configuration is required by the adapter.
- Setup/update: install the instruction kit or apply migration
  `2026.10.25.1__add_opencode_gi_lifecycle_hooks`; reload the target OpenCode host.
- Verification: `node --test tests/test_opencode_gi_hooks.mjs` and
  `node --test tests/test_opencode_gi_live.mjs` (installed CLI, local HTTP fixture).
- Status: response-loop continuation verified on 1.15.7, normal text only;
  OpenCode 2 and other versions require separate validation. Streamed preliminary
  text is not retractable. Context budgets and task-check requirements remain GI-owned.
- Privacy/scope: project-local files and ignored hash-only state; preserve other
  plugins, permissions and config. Do not inspect other projects or account state.
