# Codex development workflow

Place this layout at the target repository root. If the repository already has an `AGENTS.md`, merge the applicable guidance into it. Check the organization and project identifiers against the target repository before using tracker commands.

| Invocation | Purpose | Output |
| --- | --- | --- |
| `$team-context-init` | Bootstrap or refresh project knowledge | `.ai/context.md`, layer notes, and scoped rules |
| `$team-dev-start AB#15125273` | Prepare ticket development | Dry run, then authorized branch or draft PR |
| `$team-explore AB#15125273` | Investigate scope and precedent | Read-only findings |
| `$team-plan AB#15125273` | Turn scope into verifiable tasks | `implementation_plan.md` |
| `$team-implement implementation_plan.md` | Execute or resume the plan | Verified changes and an archived plan |
| `$team-pr-review` | Review a local diff or supplied PR | Findings and verdict |

For substantive work, explore, plan, implement, and review. Refresh context after meaningful merges so future plans can use verified lessons. Import or verify the service's build commands during context initialization.

`$team-dev-start` uses the shared `.github/scripts/dev-start.ps1` and companion module. The source export includes only their documentation at `.github/scripts/README.md`. Use this skill in a checkout that supplies the helpers. Tracker and PR skills can use the repository's available read tools. A pasted ticket or local diff is sufficient for a local workflow.
