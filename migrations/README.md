# Instruction Kit Migrations

This folder contains accepted, ordered migrations for projects that copied this
instruction kit.

Consuming projects may read this folder when the user asks to check or apply
instruction updates. They must not read `updates/`; that folder is intake only
for maintaining this shared library.

Migration file names use:

```text
YYYY.MM.DD.N__short_description.md
```

Apply migrations in filename order and record applied migration IDs in
`tools/project-memory/instruction-kit.json`.

## Release Order

Assign every new migration a numeric version strictly greater than the last
published `VERSION.md`, even when the underlying work predates that release.
Do not backdate, rename or renumber released IDs. If an older ID was published
late, deliver the omitted changes through a new forward migration: advancing a
checkpoint or an equal-version zero-pending result does not verify file delivery.

Before committing or publishing a source release, run
`tools/test-instruction-kit-release.ps1 -BaseRef
<previous-published-ref>` against the actual previous release commit. The check
includes untracked, staged and committed additions relative to that ref and
rejects removal/renaming of released migration IDs. Keep
the reference fixed through the release; defaulting to the new HEAD after a
commit would hide additions. Run routing, task-verification and bootstrap checks
for the changed delivery contract before recording installation.

## Mandatory Project Preservation

For automatic and explicit updates, read the complete pending batch first.
This procedure supersedes older direct recording or metadata-edit examples.
Checking availability stays read-only. Before the first project write use
the current accepted checker. For a legacy installation without this guard,
invoke the accepted source templates/check-instruction-kit-updates.template.ps1
with explicit project metadata and shared source, including for recording.
Do not install an unguarded batch first. Stop if the guard is unavailable.

1. Verify project, source and scope. Inspect compact Git status and existing
   staged, unstaged, ignored and untracked work. Identify local edits even in
   kit files. Respect excluded/private paths. If inventory is unsafe, stop
   before writing. Preserve an approved recovery copy before any risky merge.
   Never stash, clean, reset, move project trees or restore over user work.
2. Plan each required GI replacement or addition in memory or isolated
   authorized staging outside the target. Review the diff for preserved
   local content. Use a PowerShell hashtable of exact project-relative paths
   with forward slashes and SHA-256 hashes of the intended final bytes,
   including encoding and line endings. Only accepted kit manifest entries
   qualify. Never exempt folders, existing memory, user data or AGENTS.md.
   Keep the metadata unchanged until recording. Newly delivered planned
   paths are added to copied_files by the checker when that list exists.
3. Run the checker with -BeginUpdate -ExpectedFiles $plan. Require a confirmed
   baseline before edits. In tools/summary/gi-update-progress.tmp it stores
   relative paths and hashes, never file contents. Keep it private and out of
   Git. Hashing includes ignored and untracked files. Git HEAD and staged
   entries are checked separately. Root .git internals, updates/, host
   .gi-hook-state directories and the receipt itself are excluded. Compare
   link targets without traversal. Nested checkouts and unreadable files
   block verification. This is a comparison, not a backup.
4. Merge only the planned files. For AGENTS.md use Get-GiEntryPlan from
   tools/gi-progress.ps1 with the existing path and accepted template.
   Preserve the returned bytes exactly. If decoding is lossy, stop before
   copying anything. Do not silently convert legacy encodings.
   Preserve encoding, local lines inside and outside markers and line endings.
   Unknown, conflicting or damaged blocks require independent reconciliation
   before starting. Never replace the whole file or strip local rules.
5. Verify the installed behavior, local decisions, settings, tasks, research
   and history against the plan. Then run the same checker with -RecordApplied.
   It verifies the original project, source, migration batch, Git state,
   planned file hashes and remaining files before writing the checkpoint.
   Recheck version, pending count and Git status before scoped Git finish.
   Do not stage anything during verification.
6. On missing evidence, drift or conflict, report the path and failed check.
   Leave the update pending. Keep the baseline and both versions of any
   disputed work. Do not retry by deleting or overwriting the baseline.
   Resume against the same snapshot after resolving the discrepancy. If
   unrelated new work must stay, reconcile it with the owner before retiring
   the interrupted snapshot and planning a fresh batch. Never publish a
   failed update. No automatic rollback or trust changes.

## Installation And Host Applicability

This contract governs recording for all migrations, including historical
Verify And Record sections. Read the pending batch in order and merge its file
changes, including later host adapters, before recording the completed batch.
Do not stop between migrations solely to wait for another host's activation.

Record installation only after required files, project-preserving merges and
applicable installation checks pass. Missing files, merge conflicts and failed
installation checks remain blockers. Source-library regression suites apply
when maintaining the library; do not copy its development tests into consuming
projects merely to satisfy historical verification text.

Keep runtime evidence separate from installation metadata:

| Check | Applicable runtime | Effect on recording |
| --- | --- | --- |
| Required files and project-preserving merge | Every installation | Must pass before `-RecordApplied` |
| `/hooks`, `hooks/list`, project/definition trust, CLI omission, Desktop create/send | Codex | Report configured/trusted/live-tested separately; unavailable activation does not block installed files |
| Plugin loading and automatic review in the response loop | OpenCode | Report configured/loaded/live-tested separately; unavailable activation does not block installed files |

Unavailable, failed or unperformed runtime checks must remain explicit runtime
gaps with the reason and next action (for example, reload or native trust).
Do not fabricate success, grant trust, or treat the checkpoint/zero pending
count as proof of enforcement. Use manual Work/Complete when automatic hooks
are unverified. A task explicitly requiring runtime activation or live tests
remains unfinished until those requirements pass, even after installation is
recorded. Preserve explicit opt-outs and unresolved file migration blockers.
