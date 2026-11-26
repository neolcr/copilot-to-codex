# Developer scripts

## `dev-start.ps1` — start a development from an issue tracker ticket

Creates the branch `<type>/<id>` from the up-to-date `origin/<base>`, checks it out, creates an empty initial
commit `chore: <id> - initial commit` and, optionally, pushes it and opens a **draft** pull request against the
base branch, titled `[AB#<id>] <work item title>` and linked to the work item.

The ticket is always read from **issue tracker**. The pull request is created on the platform that hosts `origin`
(**the code hosting platform** or **GitHub**), detected automatically from the remote URL.

Also available from Copilot chat as `/team-dev-start` (it runs this script, with a dry run first).

### Prerequisites

- Windows PowerShell 5.1 (bundled with Windows).
- `git`, with `origin` pointing to an the code hosting platform or a `github.com` repository.
- Azure CLI with the `azure-devops` extension (`az extension add --name azure-devops`) and an active session
  (`az login`). Always required: the ticket lives in issue tracker.
- GitHub CLI (`gh`) with an active session (`gh auth login`). Only required for GitHub repositories when a pull
  request is requested.

### Platform detection

The platform is derived from `git remote get-url origin`; nothing else in the repository is inspected.

| `origin` URL | Platform | Pull request created with |
|---|---|---|
| `https://[user@]dev.azure.com/<org>/<project>/_git/<repo>` | the code hosting platform | `az repos pr create` |
| `https://[user@]<org>.visualstudio.com/[DefaultCollection/]<project>/_git/<repo>` | the code hosting platform | `az repos pr create` |
| `[ssh://]git@ssh.dev.azure.com:v3/<org>/<project>/<repo>` | the code hosting platform | `az repos pr create` |
| `https://[user@]github.com/<owner>/<repo>[.git]` | GitHub | `gh pr create` |
| `git@github.com:<owner>/<repo>[.git]` | GitHub | `gh pr create` |
| `ssh://git@github.com/<owner>/<repo>[.git]` | GitHub | `gh pr create` |

Any other URL (for example GitHub Enterprise or GitLab) stops the script before any change.
The issue tracker organization does not depend on `origin`: it is `example-org` unless `-BoardsOrganization` is given.

### Parameters

| Parameter | Values | Default / when omitted |
|---|---|---|
| `-TicketId` | `15125273`, `#15125273`, `AB#15125273` | Asked interactively |
| `-Type` | `feature`, `chore`, `hotfix`, `bugfix` | Asked interactively (menu) |
| `-BaseBranch` | `develop`, `master` | `master` for `hotfix`, `develop` otherwise; asked for confirmation unless `-Yes` |
| `-CreatePullRequest` | switch | Push with upstream and open a draft PR |
| `-NoPullRequest` | switch | Keep the branch local (no push) |
| `-Yes` | switch | No confirmations; accept the default base; without a PR switch, no PR is created |
| `-DryRun` | switch | Print every git/az/gh command that changes something instead of running it |
| `-BoardsOrganization` | Organization name or `https://dev.azure.com/<org>` | `example-org` |

Without `-CreatePullRequest`/`-NoPullRequest` (and without `-Yes`) the script asks whether to open the PR (default: no).

### Examples

```powershell
# Interactive: asks for everything that is missing
.\.github\scripts\dev-start.ps1

# Fully non-interactive: branch feature/15125273 from origin/develop, push and draft PR
.\.github\scripts\dev-start.ps1 -TicketId AB#15125273 -Type feature -BaseBranch develop -CreatePullRequest -Yes

# Hotfix from origin/master, local only
.\.github\scripts\dev-start.ps1 -TicketId 15125273 -Type hotfix -NoPullRequest -Yes

# Dry run: show what would be executed, change nothing
.\.github\scripts\dev-start.ps1 -TicketId 15125273 -Type feature -CreatePullRequest -Yes -DryRun
```

If the execution policy blocks the script, run it as:
`powershell -NoProfile -ExecutionPolicy Bypass -File .github/scripts/dev-start.ps1 ...`

### Behaviour

Nothing in git changes until every validation has passed:

1. Validates the ticket ID and the issue tracker organization.
2. Checks that `az` is available and that `origin` is an DevOps platform or GitHub (`github.com`) repository; otherwise it stops.
3. Aborts if tracked files have uncommitted changes (untracked files are ignored).
4. Reads the work item title from issue tracker (`example-org` or `-BoardsOrganization`); aborts if it cannot be read.
5. Resolves type, base and PR. For GitHub with PR, checks that `gh` is installed and logged in on `github.com`
   (`gh auth status`). Checks that `origin/<base>` exists and that `<type>/<id>` does not exist locally nor in `origin`.
6. Shows a summary (ticket, Boards organization, repository platform, branch, base, commit, PR) and asks for
   confirmation (skipped with `-Yes` or `-DryRun`).
7. `git fetch origin <base>` → `git checkout --no-track -b <type>/<id> origin/<base>` → `git commit --allow-empty -m "chore: <id> - initial commit"`.
8. With PR: `git push -u origin <type>/<id>`, then, depending on the platform:
   - the code hosting platform: `az repos pr create --draft true --work-items <id> ...`
   - GitHub: `gh pr create --repo <owner>/<repo> --draft --base <base> --head <type>/<id> --title "[AB#<id>] ..." --body AB#<id>`

   and prints the PR URL. Without PR: nothing is pushed and `gh` is not required.

For `hotfix` it reminds the `CONTRIBUTING.md` rules (QA Test Plan, owner team review, Squash Merge).

In `-DryRun` the read-only lookups (`git status`, `git ls-remote`, `az boards work-item show`, `gh auth status`) still run.

Exit codes: `0` success (also dry run and user cancellation), `1` any validation or execution error.
If a run fails after the branch was created, the script prints the commands to publish or undo it, or to retry
the pull request on the right platform.

### Troubleshooting

| Symptom | Fix |
|---|---|
| `No se encuentra 'az'` | Install Azure CLI and run `az extension add --name azure-devops` |
| `No se pudo leer el ticket ...` | Check the ID (and `-BoardsOrganization`, if given) and run `az login` |
| `Organización de issue tracker no válida` | Use the organization name (e.g. `example-org`) or `https://dev.azure.com/<org>` |
| `El remoto 'origin' no es un repositorio de DevOps platform ni de GitHub` | `origin` must be the code hosting platform or `github.com` (see *Platform detection*) |
| `No se encuentra 'gh'` | Install GitHub CLI (https://cli.github.com) and run `gh auth login` |
| `No hay sesión de GitHub CLI en github.com` | Run `gh auth login` |
| GitHub PR not linked to the work item | The issue tracker app must be installed in the GitHub organization (`AB#<id>` links the PR) |
| `Hay cambios sin commitear` | Commit or stash your changes |
| `... ya existe en local / en origin` | The branch already exists; check it out instead |
| Script blocked by execution policy | Use `powershell -NoProfile -ExecutionPolicy Bypass -File ...` |
| Accents shown as `Ã³` | The `.ps1`/`.psm1` files must be saved as **UTF-8 with BOM** (required by Windows PowerShell 5.1) |

### Files

| File | Purpose |
|---|---|
| `dev-start.ps1` | Entry point: parameters, prompts, orchestration, exit codes |
| `DevStart.psm1` | Functions: naming, parsing, platform detection, preconditions, git/az/gh wrappers (single execution points, honour `-DryRun`) |
