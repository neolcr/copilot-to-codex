[CmdletBinding()]
param(
    [string]$TicketId,
    [ValidateSet('feature', 'chore', 'hotfix', 'bugfix')][string]$Type,
    [ValidateSet('develop', 'master')][string]$BaseBranch,
    [string]$BoardsOrganization = 'example-org',
    [switch]$CreatePullRequest,
    [switch]$NoPullRequest,
    [switch]$Yes,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$branchCreated = $false
$pushedLocation = $false

function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program failed with exit code $LASTEXITCODE." }
}

function Invoke-Change {
    param([string]$Program, [string[]]$Arguments)
    $displayArguments = $Arguments | ForEach-Object { "'" + $_.Replace("'", "''") + "'" }
    Write-Host "$Program $($displayArguments -join ' ')"
    if (-not $DryRun) { Invoke-Checked $Program $Arguments }
}

try {
    if ($CreatePullRequest -and $NoPullRequest) { throw 'Choose one pull request option.' }
    if (-not $TicketId -and -not $Yes) { $TicketId = Read-Host 'Ticket ID' }
    if (-not $Type -and -not $Yes) { $Type = Read-Host 'Type (feature/chore/hotfix/bugfix)' }
    if ($TicketId -notmatch '^(?:AB#|#)?([0-9]+)$') { throw 'Provide a numeric ticket ID, optionally prefixed by AB# or #.' }
    $TicketId = $Matches[1]
    if ($Type -notin @('feature', 'chore', 'hotfix', 'bugfix')) { throw 'Invalid work type.' }
    $Type = $Type.ToLowerInvariant()
    if (-not $BaseBranch) {
        $BaseBranch = if ($Type -eq 'hotfix') { 'master' } else { 'develop' }
        if (-not $Yes -and -not $DryRun -and (Read-Host "Use base ${BaseBranch}? [y/N]") -notmatch '^y(es)?$') { exit 0 }
    }
    $BaseBranch = $BaseBranch.ToLowerInvariant()
    if (-not $Yes -and -not $DryRun -and -not $CreatePullRequest -and -not $NoPullRequest) {
        $CreatePullRequest = (Read-Host 'Open a draft pull request? [y/N]') -match '^y(es)?$'
    }
    if ($BoardsOrganization -notmatch '^(?:https://dev\.azure\.com/)?([A-Za-z0-9][A-Za-z0-9-]*)/?$') {
        throw 'Invalid Azure Boards organization.'
    }
    $boards = "https://dev.azure.com/$($Matches[1])"
    $branch = "$Type/$TicketId"

    Get-Command az -ErrorAction Stop | Out-Null
    $root = Invoke-Checked git @('rev-parse', '--show-toplevel')
    Push-Location -LiteralPath $root
    $pushedLocation = $true
    $origin = Invoke-Checked git @('remote', 'get-url', 'origin')
    $platform = 'Azure DevOps'
    switch -Regex ($origin) {
        '^(?:https://(?:[^/@]+@)?github\.com/|git@github\.com:|ssh://git@github\.com/)([^/]+)/([^/]+)/?$' {
            $platform = 'GitHub'
            $repo = "$($Matches[1])/$($Matches[2] -replace '\.git$', '')"
            break
        }
        '^https://(?:[^/@]+@)?dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/?$' {
            $org, $project, $repo = $Matches[1], $Matches[2], $Matches[3]
            break
        }
        '^https://(?:[^/@]+@)?([A-Za-z0-9-]+)\.visualstudio\.com/(?:DefaultCollection/)?([^/]+)/_git/([^/]+)/?$' {
            $org, $project, $repo = $Matches[1], $Matches[2], $Matches[3]
            break
        }
        '^(?:ssh://)?git@ssh\.dev\.azure\.com[:/]v3/([^/]+)/([^/]+)/([^/]+)/?$' {
            $org, $project, $repo = $Matches[1], $Matches[2], $Matches[3]
            break
        }
        default { throw 'Unsupported origin. Use a GitHub.com or Azure DevOps remote.' }
    }
    if (Invoke-Checked git @('status', '--porcelain', '--untracked-files=no')) {
        throw 'Commit or stash tracked changes first.'
    }
    # Use the full fields object to avoid PowerShell native quoting differences in JMESPath.
    $item = Invoke-Checked az @('boards', 'work-item', 'show', '--id', $TicketId, '--organization', $boards, '-o', 'json') | ConvertFrom-Json
    $title = $item.fields.'System.Title'
    if (-not $title) { throw 'The work item has no title.' }
    $localRefs = Invoke-Checked git @('for-each-ref', '--format=%(refname)', "refs/heads/$branch")
    if ($localRefs -ccontains "refs/heads/$branch") { throw "Local branch already exists: $branch" }
    $remoteRefs = Invoke-Checked git @('ls-remote', '--heads', 'origin', "refs/heads/$BaseBranch", "refs/heads/$branch")
    $remoteNames = $remoteRefs | ForEach-Object { ($_ -split "`t", 2)[1] }
    if ($remoteNames -cnotcontains "refs/heads/$BaseBranch") { throw "Missing origin/$BaseBranch." }
    if ($remoteNames -ccontains "refs/heads/$branch") { throw "Remote branch already exists: $branch" }

    if ($CreatePullRequest) {
        if ($platform -eq 'GitHub') {
            Get-Command gh -ErrorAction Stop | Out-Null
            Invoke-Checked gh @('auth', 'status', '--hostname', 'github.com')
            $prProgram = 'gh'
            $prArguments = @('pr', 'create', '--repo', $repo, '--draft', '--base', $BaseBranch, '--head', $branch, '--title', "[AB#$TicketId] $title", '--body', "AB#$TicketId")
        } else {
            $prProgram = 'az'
            $prArguments = @('repos', 'pr', 'create', '--organization', "https://dev.azure.com/$org", '--project', $project, '--repository', $repo, '--source-branch', $branch, '--target-branch', $BaseBranch, '--draft', 'true', '--work-items', $TicketId, '--title', "[AB#$TicketId] $title", '--output', 'json')
        }
    }

    Write-Host "Ticket $TicketId ($boards): $title"
    Write-Host "Platform: $platform. Branch: $branch from origin/$BaseBranch."
    if ($Type -eq 'hotfix') { Write-Host 'Hotfix: follow CONTRIBUTING.md for the QA Test Plan, owner review, and Squash Merge.' }
    if (-not $DryRun -and -not $Yes -and (Read-Host 'Proceed? [y/N]') -notmatch '^y(es)?$') { exit 0 }
    Invoke-Change git @('fetch', 'origin', "refs/heads/$BaseBranch")
    Invoke-Change git @('checkout', '--no-track', '-b', $branch, 'FETCH_HEAD')
    $branchCreated = -not $DryRun
    Invoke-Change git @('commit', '--allow-empty', '-m', "chore: $TicketId - initial commit")
    if ($CreatePullRequest) {
        Invoke-Change git @('push', '-u', 'origin', $branch)
        Invoke-Change $prProgram $prArguments
    }
    exit 0
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    if ($branchCreated) {
        [Console]::Error.WriteLine("Stopped after creating $branch. Inspect git status and the remote before retrying the failed command printed above.")
    }
    exit 1
} finally {
    if ($pushedLocation) { Pop-Location }
}
