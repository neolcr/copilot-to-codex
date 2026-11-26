---
name: team-dev-start
description: Start a development branch for a work item using the repository dev-start helper, with a dry run and an optional explicitly authorized draft PR.
---

# Start ticket development

Accept a numeric ticket ID, optionally prefixed by `AB#` or `#`. Determine the work type, base branch, and whether the user wants a draft PR.

Run the bundled helper for the host OS from the target Git checkout. The paths below are relative to the skill directory.

- Linux and macOS use [scripts/dev-start.sh](scripts/dev-start.sh) with Bash.
- Windows uses [scripts/dev-start.ps1](scripts/dev-start.ps1) with Windows PowerShell 5.1 or PowerShell 7.

For example, preview a local-only branch using the corresponding command below. Replace the path with the installed skill path.

```bash
bash .agents/skills/team-dev-start/scripts/dev-start.sh --ticket-id 'AB#15125273' --type feature --base-branch develop --no-pull-request --yes --dry-run
```

```powershell
powershell -NoProfile -File .agents/skills/team-dev-start/scripts/dev-start.ps1 -TicketId 'AB#15125273' -Type feature -BaseBranch develop -NoPullRequest -Yes -DryRun
```

Use `--create-pull-request` or `-CreatePullRequest` to include a push and draft PR in the preview. Both helpers need Git, Azure CLI with the Azure DevOps extension, and access to the ticket and origin. GitHub draft PRs also need an authenticated GitHub CLI.

Show the proposed branch, initial commit, and any push or draft PR. Run without the dry-run flag only once the user has authorized those effects. Report the resulting branch and any created PR.
