# Browser selection

## Current answer and scope
GI 2026.12.29.4 requires explicit user selection by name for external browsers. A browser inspection request can be interpreted too broadly after a generic permission prompt. Identify the actual surface by the tool call. Skill names alone are inconclusive.

## Evidence and history
2026-12-29. A reviewed execution selected a desktop window before trying the built-in browser. The later built-in tab call succeeded. This does not establish sign-in status. See patterns/AGENTS_RUNTIME/03-rule-precedence.md, Computer Use.
2026-12-29. The user resolved the ambiguity by requiring built-in browser use by default across projects. General desktop permission cannot select another browser.
