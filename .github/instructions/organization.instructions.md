---
applyTo: '**'
---

# Organization Development Standards

## Company Context
You are working for a global organization that operates across multiple markets.

## Repository Structure

Repositories usually include:
- `api` - API specifications
- `conf` - Configuration files
- `dashboards` - Monitoring dashboards (in observability repos)
- `alerts` - Alerting rules
- `web` - Application source code (Java, Kotlin, etc.)

## Organization and development tooling
-- TODO: Complete this section when MCPs are available

| Context | Tool |
|---------|------|
|         |      |

## Docker and Images
- Use organization container registry for all images: `registry.example.invalid`
- Never infer platform-specific image names; always look them up.
- Use Docker CLI v2 commands (`docker compose ...`), not v1 (`docker-compose ...`).

## Language Policy
- Write code, comments, SQL and technical documentation in English.

## Atlassian
- Confluence URL: <confluence-url>

## Work Item Field Mappings
- Initiative: `Initiative`
- Epic: `Épica`
- User Story: `Historia`
- Task: `Tarea`
- Request: `Solicitud`
- Bug: `Bug`

Status field: `status`
- `New`, `Active`, `Pending`, `Doing`, `Blocked`, `QA`
- `Resolved`, `Closed`, `Removed`

Priority field: `priority`
- Blocker: `P1`
- Critical: `P2`
- Very Important: `P3`
- Important: `P4`
- Minor: `P5`

## GitHub MCP and CLI Scope
When using GitHub MCP across repositories, scope queries to org `example-org` when possible.
The `gh` CLI is available in the terminal; when using it, always scope queries to org `example-org` (`--repo example-org/<repo>` or `--owner example-org`).

## DevOps platform CLI Scope
The `az` CLI (with the `azure-devops` extension) is available in the terminal; when using it, always scope queries to org `example-org` and project `example-project` (`--organization https://dev.azure.com/example-org --project example-project`).
Use `az` and `gh` for read-only operations only (show, list, get). Never run create, update, delete, vote, queue or run operations, nor `az rest`/`gh api` with a method other than GET, unless the user explicitly asks for it.
