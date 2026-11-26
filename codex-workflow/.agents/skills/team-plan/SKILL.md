---
name: team-plan
description: Create or update a repository-root implementation_plan.md for a substantive ticket or feature, including task-level verification and acceptance criteria.
---

# Plan

Use exploration findings, the ticket and decision comments, applicable repo rules, and source evidence to establish effective scope. Include acceptance criteria, out-of-scope items, open assumptions, the canonical implementation, and relevant compatibility and rollout concerns. Compare approaches when they present a meaningful decision and resolve material scope choices before finalizing the plan.

Write `implementation_plan.md` at the repository root. For an existing plan for the same work, preserve completed checkpoints and their evidence. Ask before replacing an unrelated active plan.

Each ordered checkbox task specifies **Files**, **Changes**, **Tests**, **Verify**, **Dependencies**, and **AC**. Use concrete paths and commands supported by the build configuration. Tie every acceptance criterion to verification. Include rollback when the change warrants it.

Review the draft for missing acceptance criteria, incorrect paths, dependency ordering, and unverified assumptions. Use an independent critic when requested and available. This phase writes the plan only.
