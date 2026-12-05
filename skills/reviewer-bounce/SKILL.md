---
name: reviewer-bounce
description: Review against acceptance criteria with at most three bounces.
---
# Reviewer bounce

Use a reviewer other than the author. Supply the contract, artifact, and evidence. Review only against the named Done when criteria; report findings without editing.

Return PASS only when every criterion has evidence. Otherwise return BOUNCE with each failed criterion, its location, and reproducible evidence. The author fixes the artifact and supplies fresh evidence for review.

Track returns for the same deliverable without resetting the count by renaming it. After the third bounce, stop and hand unresolved criteria to the human. Include goal, artifact, evidence, status, blocker, next step, and known gaps. Completion claims alone are not evidence. Review never substitutes for human approval of red actions.
