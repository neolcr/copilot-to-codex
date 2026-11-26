#!/usr/bin/env bash
set -euo pipefail

fail() { printf '%s\n' "$*" >&2; exit 1; }
confirm() { local answer; read -r -p "$1 [y/N] " answer && [[ $answer == [yY] || $answer == [yY][eE][sS] ]]; }
run() {
    printf '%q ' "$@"
    printf '\n'
    if [[ $dry == false ]]; then "$@"; fi
}

ticket='' type='' base='' boards=example-org pr='' yes=false dry=false
while (( $# )); do
    case "$1" in
        --ticket-id|--type|--base-branch|--boards-organization)
            (( $# >= 2 )) || fail "Missing value for $1"
            case "$1" in
                --ticket-id) ticket=$2 ;;
                --type) type=$2 ;;
                --base-branch) base=$2 ;;
                --boards-organization) boards=$2 ;;
            esac
            shift ;;
        --create-pull-request|--no-pull-request)
            [[ -z $pr ]] || fail 'Choose one pull request option.'
            pr=$1 ;;
        --yes) yes=true ;;
        --dry-run) dry=true ;;
        --help)
            printf '%s\n' 'Usage: dev-start.sh [--ticket-id ID] [--type feature|chore|hotfix|bugfix] [--base-branch develop|master] [--create-pull-request|--no-pull-request] [--boards-organization ORG] [--yes] [--dry-run]'
            exit 0 ;;
        *) fail "Unknown option: $1" ;;
    esac
    shift
done

if [[ -z $ticket && $yes == false ]]; then read -r -p 'Ticket ID: ' ticket || exit 0; fi
if [[ -z $type && $yes == false ]]; then read -r -p 'Type (feature/chore/hotfix/bugfix): ' type || exit 0; fi
[[ $ticket =~ ^(AB#|#)?([0-9]+)$ ]] || fail 'Provide a numeric ticket ID, optionally prefixed by AB# or #.'
ticket=${BASH_REMATCH[2]}
case "$type" in feature|chore|hotfix|bugfix) ;; *) fail 'Invalid work type.' ;; esac
if [[ -z $base ]]; then
    base=develop
    if [[ $type == hotfix ]]; then base=master; fi
    if [[ $yes == false && $dry == false ]] && ! confirm "Use base $base?"; then exit 0; fi
fi
case "$base" in develop|master) ;; *) fail 'Invalid base branch.' ;; esac
if [[ -z $pr && $yes == false && $dry == false ]] && confirm 'Open a draft pull request?'; then pr=--create-pull-request; fi
boards=${boards#https://dev.azure.com/}
boards=${boards%/}
[[ $boards =~ ^[A-Za-z0-9][A-Za-z0-9-]*$ ]] || fail 'Invalid Azure Boards organization.'
boards=https://dev.azure.com/$boards

branch=$type/$ticket
command -v az >/dev/null || fail 'Azure CLI is required.'
cd "$(git rev-parse --show-toplevel)" || fail 'Run from a Git checkout.'
origin=$(git remote get-url origin) || fail 'Missing origin.'
github='^(https://([^/@]+@)?github\.com/|git@github\.com:|ssh://git@github\.com/)([^/]+)/([^/]+)/?$'
azure='^https://([^/@]+@)?dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/?$'
legacy='^https://([^/@]+@)?([A-Za-z0-9-]+)\.visualstudio\.com/(DefaultCollection/)?([^/]+)/_git/([^/]+)/?$'
ssh='^(ssh://)?git@ssh\.dev\.azure\.com[:/]v3/([^/]+)/([^/]+)/([^/]+)/?$'
if [[ $origin =~ $github ]]; then
    platform=github
    repo="${BASH_REMATCH[3]}/${BASH_REMATCH[4]%.git}"
elif [[ $origin =~ $azure ]]; then
    platform=azure org=${BASH_REMATCH[2]} project=${BASH_REMATCH[3]} repo=${BASH_REMATCH[4]}
elif [[ $origin =~ $legacy ]]; then
    platform=azure org=${BASH_REMATCH[2]} project=${BASH_REMATCH[4]} repo=${BASH_REMATCH[5]}
elif [[ $origin =~ $ssh ]]; then
    platform=azure org=${BASH_REMATCH[2]} project=${BASH_REMATCH[3]} repo=${BASH_REMATCH[4]}
else
    fail 'Unsupported origin. Use a GitHub.com or Azure DevOps remote.'
fi
status=$(git status --porcelain --untracked-files=no) || fail 'Could not check working tree.'
[[ -z $status ]] || fail 'Commit or stash tracked changes first.'
title=$(az boards work-item show --id "$ticket" --organization "$boards" --query 'fields."System.Title"' -o tsv) || fail 'Could not read the work item.'
[[ -n $title ]] || fail 'The work item has no title.'
local_ref=$(git for-each-ref --format='%(refname)' "refs/heads/$branch") || fail 'Could not check local branches.'
[[ $local_ref != "refs/heads/$branch" && $local_ref != "refs/heads/$branch"$'\n'* ]] || fail "Local branch already exists: $branch"
remote_refs=$(git ls-remote --heads origin "refs/heads/$base" "refs/heads/$branch") || fail 'Could not read remote branches.'
[[ $remote_refs == *$'\t'"refs/heads/$base" || $remote_refs == *$'\t'"refs/heads/$base"$'\n'* ]] || fail "Missing origin/$base."
[[ $remote_refs != *$'\t'"refs/heads/$branch" && $remote_refs != *$'\t'"refs/heads/$branch"$'\n'* ]] || fail "Remote branch already exists: $branch"

if [[ $pr == --create-pull-request ]]; then
    if [[ $platform == github ]]; then
        command -v gh >/dev/null || fail 'GitHub CLI is required to open a GitHub PR.'
        gh auth status --hostname github.com || fail 'Authenticate to github.com first.'
        create=(gh pr create --repo "$repo" --draft --base "$base" --head "$branch" --title "[AB#$ticket] $title" --body "AB#$ticket")
    else
        create=(az repos pr create --organization "https://dev.azure.com/$org" --project "$project" --repository "$repo" --source-branch "$branch" --target-branch "$base" --draft true --work-items "$ticket" --title "[AB#$ticket] $title" --output json)
    fi
fi

printf 'Ticket %s (%s): %s\nPlatform: %s\nBranch: %s from origin/%s\n' "$ticket" "$boards" "$title" "$platform" "$branch" "$base"
if [[ $type == hotfix ]]; then printf '%s\n' 'Hotfix: follow CONTRIBUTING.md for the QA Test Plan, owner review, and Squash Merge.'; fi
if [[ $dry == false && $yes == false ]] && ! confirm 'Proceed?'; then exit 0; fi
run git fetch origin "refs/heads/$base"
run git checkout --no-track -b "$branch" FETCH_HEAD
trap 'printf "Stopped after creating %s. Inspect git status and the remote before retrying the failed command printed above.\n" "$branch" >&2' ERR
run git commit --allow-empty -m "chore: $ticket - initial commit"
if [[ $pr == --create-pull-request ]]; then
    run git push -u origin "$branch"
    run "${create[@]}"
fi
