# Technology Stack

Last reviewed: 2026-08-06

This file is the repository's canonical project documentation for stack facts.
Business rules, feature algorithms, workflow contracts, and verification
guarantees belong in project memory specs, not in this stack inventory.

## Summary

- Primary stack: Markdown instruction library with PowerShell and Python helper
  scripts for project-memory and update workflows.
- Runtime model: source repository for reusable GI rules, templates, migrations,
  and project-memory tooling.
- Current confidence: confirmed from repository files.

## Components

| Layer | Technology | Evidence | Notes |
| --- | --- | --- | --- |
| Documentation/runtime | Markdown instruction kit | `AGENTS.md`, `gi/COMMANDS.md`, `gi/patterns/`, `gi/templates/`, `migrations/` | This repository is the canonical GI source. |
| Agent tooling | PowerShell | `gi/templates/agent-start.template.ps1`, `gi/templates/check-instruction-kit-updates.template.ps1` | Templates are copied into consuming projects. |
| OpenCode GI adapter | JavaScript (Node built-ins), PowerShell 7, OpenCode 1.x | `.opencode/plugins/gi-lifecycle.js`, `gi/docs/gi-opencode-hooks.md`, `tests/test_opencode_gi_live.mjs` | Response-loop continuation verified on 1.15.7 with a local provider; no additional npm dependency. |
| Unity host tooling | PowerShell, Node.js 18+ (built-in modules only), official Unity CLI, Codex CLI | `gi/tools/ensure-unity-mcp.ps1`, `gi/tools/unity-mcp-router.mjs`, `gi/tools/verify-unity-mcp.mjs`, `gi/config/unity-mcp.json` | Automatic Unity-only provisioning; missing Node 24/runtime and CLI use official sources. No npm packages. |
| Project memory tooling | Python | `gi/tools/project-memory/build_project_memory_index.py`, `gi/tools/project-memory/build_chroma_index.py`, `gi/tools/project-memory/rag_check.py`, `gi/tools/project-memory/code_intelligence.py` | Used for optional SQLite, semantic corpus, Chroma, RAG checks, and local MCP code-intelligence federation. |
| Storage/indexes | SQLite, JSONL, Chroma-compatible local vector index | `gi/tools/project-memory/project_memory.sqlite`, `gi/tools/project-memory/semantic-corpus.jsonl`, `gi/tools/project-memory/vector-index/` | Generated/rebuildable local project-memory artifacts. |
| Templates | Markdown, JSON, PowerShell | `gi/templates/` | Source templates for copied instruction kits. |
| Versioning | Git, migration files | `VERSION.md`, `CHANGELOG.md`, `migrations/` | Accepted instruction-kit updates are migration-driven. |

## Commands

| Purpose | Command | Evidence |
| --- | --- | --- |
| Check git state | `git status --short --branch` | Repository workflow rules |
| Validate JSON metadata | `Get-Content -Raw .\gi\tools\project-memory\instruction-kit.json \| ConvertFrom-Json` | Instruction-kit metadata |
| Validate whitespace | `git diff --check` | Coherent batch verification |

## External Services

| Service | Role | Evidence | Boundary |
| --- | --- | --- | --- |
| GitHub repository | Canonical shared instruction distribution | `gi/tools/project-memory/instruction-kit.json` `source_repo` | Public source of GI artifacts; do not store secrets in instructions. |
| Code-intelligence provider | Optional local MCP implementation evidence | `gi/tools/project-memory/rag-system.json` `code_intelligence` | Disabled by default; Repowise is the first tested adapter, not a required dependency. |

## Gaps

- No application runtime is expected for this repository; app stack fields are
  intentionally scoped to instruction-kit tooling.
