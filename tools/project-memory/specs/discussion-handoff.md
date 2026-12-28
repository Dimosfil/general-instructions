# Discussion handoff

Checked 2026-12-28. The answering agent applies Discussion Handoff in
patterns/AGENTS_RUNTIME/01-purpose.md on new substantive discussion state.
The mandatory 03 module delivers that trigger through Work, Complete and both
host adapters. Stop checks cannot infer a decision from a transcript.
No-save, read-only and unchanged state suppress all handoff writes.

tools/get-gi-context.ps1 resolves exact chat input through the route manifest.
Bare restore takes the newest readable eligible file by modification time.
Explicit restore checks at most 40 prefixes, reserving eight recent positions
before filename and optional index matches. Exact names or headings precede
word matches, then link matches. Within equal rank prefer newer evidence for
the same topic and clarify distinct topics. Check up to three related sources
under 07-startup.md. The index is a hint, never permission to follow a path.
The wrapper and active hooks use this same route. See tools/test-gi-handoff.ps1
and the native and OpenCode lifecycle tests for behavioral coverage.
