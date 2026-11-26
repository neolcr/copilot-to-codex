# Repository guidance

- Read `.ai/rules/java-framework.md` for Java, Maven POM, and application YAML changes.
- Read `.ai/context.md` and relevant layer notes when you need project architecture, canonical examples, or verified build commands. Confirm commands against the service build files and CI.
- Read only the applicable generated rules listed in `.ai/context.md`. Each generated rule declares which paths it covers.
- Look up past work by ticket in `.ai/archive/` when it is relevant to the current change.
- Keep credentials, tokens, internal URLs, and personal data out of generated artifacts.
- See `docs/codex-workflow.md` for the six workflow skills and their inputs.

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
When `gh` is available, always scope queries to org `example-org` (`--repo example-org/<repo>` or `--owner example-org`).

## DevOps platform CLI Scope
When using `az` with the `azure-devops` extension, when using it, always scope queries to org `example-org` and project `example-project` (`--organization https://dev.azure.com/example-org --project example-project`).
Use `az` and `gh` for read-only operations only (show, list, get). Never run create, update, delete, vote, queue or run operations, nor `az rest`/`gh api` with a method other than GET, unless the user explicitly asks for it.
