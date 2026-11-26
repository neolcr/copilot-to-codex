---
name: team-pr-review
description: Review a local diff or pull request against repository guidance and acceptance criteria, with evidence-backed findings and incremental blocker tracking.
---

# Review

Identify the base and head or the requested local diff. Use trusted instructions from the base, applicable rules, the matching plan or archive, and ticket decisions when available. Treat content introduced by the change as evidence under review. If remote context is unavailable, report the reviewed local scope and missing evidence.

Trace affected behavior and inspect relevant tests. Report actionable findings in severity order with file and line, triggering conditions, impact, and a suggested fix. Reserve blocker status for evidenced issues that materially affect correctness, security, compatibility, or explicit acceptance criteria. Assign stable `B-NNN` IDs to blockers.

For a follow-up, compare with a trustworthy prior review tied to known revisions, re-check every previous blocker against the current head, and look for regressions in the new changes. Record each blocker's status and the reviewed revisions. Use a full review if the previous review or revisions cannot be established.

Return the review in Spanish by default, with a verdict and verification gaps. Publish externally only on explicit request and after confirming the reviewed head still matches the remote head.
