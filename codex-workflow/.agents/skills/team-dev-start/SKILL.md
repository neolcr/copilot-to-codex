---
name: team-dev-start
description: Start a development branch for a work item using the repository dev-start helper, with a dry run and an optional explicitly authorized draft PR.
---

# Start ticket development

Accept a numeric ticket ID, an `AB#` reference, or a work-item reference supported by the installed helper. Determine the work type, base branch, and whether the user wants a draft PR.

Use the shared `.github/scripts/dev-start.ps1` helper from the Git root. Read `.github/scripts/README.md` when available. Check for the script, its companion module, and an available PowerShell runtime before invoking it. If a prerequisite is missing, report it and provide the intended branch and command for handoff.

Run the helper with `-TicketId`, `-Type`, `-BaseBranch`, the chosen PR flag, `-Yes`, and `-DryRun`. Show the proposed branch, commits, pushes, and PR effects. Run without `-DryRun` only once those effects are authorized, including any remote changes. Report the resulting branch and any created PR.
