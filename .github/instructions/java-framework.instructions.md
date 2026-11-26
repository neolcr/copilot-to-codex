---
applyTo: '**/*.java,pom.xml,application*.yml'
---

# Java Framework Rules

## Framework Priority
- Prioritize Java framework components and guidance over generic Spring conventions.
- Never use Java framework components marked as deprecated.

## Maven Workflow
- Use `--quiet` by default; rerun without it only when deeper diagnostics are needed.
- To compile a single module: `mvn clean compile --quiet -amd -pl <module-name>`.
- To resume from a failed module: `mvn clean install --quiet -rf :<module-name>`.
- To run the app locally: `mvn spring-boot:run` from `web/`.

## Java Conventions
- Main application class must be annotated with `@SpringBootApplication`.
- Do not add another class with `@SpringBootApplication` annotation in the same project.
- Use the same base package as the main application class.

## Generated Sources
- If `**Api.yml` openapi files exist, generated sources are under: `target/generated-sources/openapi/src/main/java`
- If expected code is not found in source folders, check `target/generated-sources`.

## Code Conventions
- Write code comments and documentation in English.
- Add Javadoc to public classes and public methods.
- Check `java.version` in POM to select language level; prefer modern Java idioms when compatible.
- Use Mapstruct for mapping between transport and domain objects when applicable.
- Lombok can be used when it improves clarity (for example `@Getter`, `@Setter`, `@Builder`).

## Application Properties
- Keep development-cycle component properties in `application-local.yml`.
- Override values from `application.yml` in `application-local.yml` only when required for the change under development.

## SQL
- Write SQL and SQL comments in English.
