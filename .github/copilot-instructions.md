<!-- team-context-init:start -->
## Rules
`.github/instructions/*.instructions.md` — conventions by file type via `applyTo` globs.
## Build & Test
- Build: `mvn clean install --quiet` · Single test: `mvn -pl web clean test -Dtest=<Class> -Dsurefire.failIfNoSpecifiedTests=false` · Format/Lint: Checkstyle (`ING_dailyBanking_checkstyle.xml`)
## Project Context
`.ai/context.md` (index) and `.ai/context/*.md` (layer detail) — prompt-directed, NOT always loaded.
## Workflow
- `/team-dev-start` — start a development from an issue tracker ticket (branch `<type>/<id>`, optional draft PR)

- `/team-context-init` — bootstrap/update project context and instructions
- `/team-explore` — investigate ideas, tickets, architecture (read-only)
- `/team-plan` — generate `implementation_plan.md` at repo root (NOT in `.ai/`)
- `/team-implement` — execute the plan task-by-task; archives to `.ai/archive/` on completion
- `/team-pr-review` — in-depth Pull Request review
## History
`.ai/archive/` — completed plans named `{TICKET-ID}.plan.md`.
## Loading Rules
Do NOT read `.ai/` during normal coding. Load only the relevant layer files when running `/team-explore`, `/team-plan`, `/team-implement`, `/team-pr-review` or `/team-context-init`.
## Security
NEVER include credentials, tokens, API keys, internal hostnames/URLs, or PII in generated files.
<!-- team-context-init:end -->
