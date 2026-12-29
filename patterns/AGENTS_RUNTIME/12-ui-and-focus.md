## UI And Focus

- Launch applications in the background so focus does not jump away from the
  user's current window.
- Follow Computer Use in `03-rule-precedence.md` for browser and desktop work.
  Target the built-in browser directly. Use an external browser only if the
  user explicitly requests it by name for this task, including for UI tests.
  Never switch automatically on login failure or missing browser support.
- After implementing a frontend, backend, API, or full-stack feature, restart
  the affected dev server or backend process when local run instructions provide
  a restart command or when hot reload is uncertain. Refresh the verification
  client through an authorized method so checks use current HTML, JavaScript,
  routes, schemas, and responses.
