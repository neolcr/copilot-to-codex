---
name: team-implement
description: Execute an approved implementation plan, resume from its checkboxes, record verification, and archive completed work with a retrospective.
---

# Implement

Read the supplied plan or `implementation_plan.md` at the repository root. If absent, report the missing input and point to `$team-plan`. Inspect the working tree, applicable rules, reference code, and toolchain. Establish the relevant test baseline and record existing failures.

Work through unchecked tasks in dependency order. Implement the planned behavior, run its verification, and review the diff before marking a task complete. Record commands and outcomes in the plan so a fresh session can resume. Preserve existing user changes. Record deviations and resolve material scope or design changes with the user. Leave checkpoints open when their acceptance criteria remain unverified.

At completion, run the plan's final checks and map each acceptance criterion to evidence. Record the assumptions that proved wrong, the resolution, and reusable lessons with source references. Archive the completed plan as `.ai/archive/<ticket>.plan.md`; use a descriptive slug without a ticket and a numeric suffix on collisions. Report verification results and outstanding limitations. Commits, pushes, and PR actions require their own authorization.
