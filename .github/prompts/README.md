# Java Microservice AI Workflow — Prompt Suite

Five GitHub Copilot prompt files for the full development lifecycle of a Java microservice. They don't depend on any framework, company, or proprietary MCP server.

| File | Command | Purpose | Writes |
|---|---|---|---|
| `team-context-init.prompt.md` | `/team-context-init` | Scans the service and generates/updates the `.ai/` knowledge base plus slim Copilot instructions. Feeds back learnings from past executions. | `.ai/**`, `.github/copilot-instructions.md` (delimited block), `.github/instructions/{service}*.instructions.md` |
| `team-explore.prompt.md` | `/team-explore` | Read-only thinking partner: ideas, tickets, problems, option comparisons, grounded in the code | Nothing |
| `team-plan.prompt.md` | `/team-plan` | Produces `implementation_plan.md` with approaches, concrete tasks (Files/Changes/Tests/Verify/Dependencies/AC), rollout/rollback and a critic sub-agent gate | `implementation_plan.md` |
| `team-implement.prompt.md` | `/team-implement` | Executes the plan task-by-task with Maven/Gradle-aware test loops, milestone reviews, an execution retrospective and archiving | Source code, tests, plan checkboxes, `.ai/archive/` |
| `team-pr-review.prompt.md` | `/team-pr-review` | Evidence-based Principal-Engineer PR review with stable blocker IDs, deterministic incremental re-reviews, automatic unblocking approval and controlled GitHub publication | GitHub reviews only (per decision table) |
| `team-dev-start.prompt.md` | `/team-dev-start` | Creates `<type>/<id>` from develop/master, empty initial commit and optional draft PR linked to the work item (runs `.github/scripts/dev-start.ps1`, see [scripts README](../scripts/README.md)) | Git branch, draft PR on the code hosting platform or GitHub (on confirmation) |

## Lifecycle

```
/team-context-init ──► /team-explore ──► /team-plan ──► /team-implement ──► /team-pr-review
        ▲                                                     │
        └──────────── retrospectives in .ai/archive/ ◄────────┘
```

## Installation

1. Copy the `*.prompt.md` files to `.github/prompts/` in the repository (or to your user prompts folder to use them across repositories).
2. Run `/team-context-init` once. Re-run it after significant merges to refresh context and pick up retrospective learnings.

## Optional integrations

- **GitHub MCP server**: required by `/team-pr-review` to publish reviews. The other prompts use it to read PRs and issues. Without it, the prompts fall back to local `git`, the `gh` CLI when available, or asking the user.
- **Issue tracker**: no specific tracker is required. If the session has an issue-tracker tool (any MCP server or extension), the prompts use it read-only. Otherwise they use GitHub issues or ask you to paste the ticket content.
- **Pre-existing instruction files**: any `.github/instructions/*.instructions.md` without the `generated-by: team-context-init` marker is treated as human-maintained baseline rules. It is read and never modified.

## Shared conventions

- Plan file: `implementation_plan.md` at the repository root.
- Archive: `.ai/archive/{TICKET-ID}.plan.md`. Without a ticket, the file gets a kebab-case descriptive name.
- Ticket IDs: `[A-Z][A-Z0-9]+-[0-9]+` or `#[0-9]+`.
- Generated files carry `<!-- generated-by: team-context-init -->`. Content in `## Manual Overrides` survives regeneration.
- Reviews published by `/team-pr-review` end with a hidden `<!-- team-pr-review:v2; ... -->` marker that records the reviewed head and the active/closed blocker IDs (`B-NNN`). It drives incremental re-reviews; legacy v1 markers are still accepted. Only markers in submitted reviews by repository collaborators other than the PR author are trusted.
- When a re-review verifies that every previous blocker is resolved and finds no new blockers, `/team-pr-review` submits `APPROVE` automatically. An approval only clears the change request of the identity that submits it; change requests from other reviewers remain until they re-review or dismiss them.
- `/team-pr-review` writes its output in Spanish (Spain) by default. Ask for another language in the input to change it.
