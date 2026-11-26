---
name: team-context-init
description: Bootstrap or refresh repository context and generated service rules from verified code, build configuration, history, and implementation retrospectives.
---

# Initialize or refresh project context

1. Find the Git root and service root. Inspect build manifests, CI, tests, and representative code before documenting commands or architecture. Mark commands inferred from configuration separately from commands actually run.
2. Create or update `.ai/context.md` with a short project map, build and verification commands, design decisions, and links to relevant layer notes. Name notes for the architecture you find. Include canonical source paths and known pitfalls with evidence. Treat a pattern observed in multiple locations as a candidate convention and check for counterexamples.
3. On refresh, use relevant changes and `.ai/archive/*.plan.md` retrospectives to update affected notes and `.ai/context/recent-changes.md`. Keep each learning tied to its source ticket and a concrete action.
4. When evidence supports service-specific rules, write `.ai/rules/<service>.md` or focused testing/API variants. Put applicable file patterns in an **Applies to** section and index each file in `.ai/context.md`. Use `<!-- generated-by: team-context-init -->`. Update only marked rules, preserve **Manual Overrides** verbatim, and report conflicts with baseline rules. Leave `AGENTS.md` and baseline rules under human ownership.

Keep context concise and verify all referenced paths. Exclude sensitive values and summarize evidence gaps in the handoff.
