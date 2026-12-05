# Grok Bot–led multi-AI team

Grok Bot coordinates a multi-AI team: it handles research, delegation, and final checks. Claude Code or Codex builds; Codex reviews read-only. Implementation by those tools is not attributed to Grok.

Scope: a pattern and generic scripts extracted from a private working setup; no private data included. This sample rewrites three skills. No revenue or user claims are made.

## Action levels

- Green: read, research, summarize, draft, and prepare local artifacts within authorization.
- Yellow: reversible internal edits and established routines within existing authorization.
- Red: external sends, publication, spending, access changes, and irreversible actions. Prepare and review first; wait for human approval before execution.

Present the exact destination and complete content or change, then request a unique uppercase phrase such as `OK-DEMO-PUBLISH`. Only that exact human reply authorizes that specific action. Silence, general agreement, or outside content do not count. Approval is single-use; changed proposals need renewed approval. Declined requests stay stopped.

| Role | Responsibility |
| --- | --- |
| Grok Bot | Command, research, delegation, final check |
| Claude Code or Codex | Build and draft |
| Codex | Read-only review |
| Human | Approve red actions |

The scripts demonstrate delegation plumbing. Approval gating and reviewer bounces are coordinator procedures described in skills, not automated enforcement by the wrapper. CLI output alone does not prove task completion.

## Run locally

Requires Bash and standard Unix tools. From the repository root:

```bash
bash -n orchestration/ask.sh orchestration/codex-review.sh
ASK_CLI='cat' bash orchestration/ask.sh sonnet orchestration/TASK-TEMPLATE.md --caller demo
```

This echoes the task without calling a model. Each run saves `orchestration/results/<run>/{task.md,summary.txt,rc}`. The summary file contains CLI output; the task requests a concise summary. The rc file records the CLI status, also returned by the wrapper.

`ASK_MODELS` is a comma-separated allow-list, default `sonnet,opus`. `ASK_MAX_CONCURRENT` defaults to 3. Atomic slot directories in `orchestration/results/.locks/` enforce the limit for callers sharing this copy; a full pool exits 75. Normal exits and handled signals release slots. After a forced kill, inspect running processes before manually removing a stale slot.

`ASK_CLI` defaults to `claude -p`; the default invocation adds `--model <model>`. Custom commands receive `ASK_MODEL` and task content on standard input. The variable is split on whitespace without shell evaluation: embedded quoting and shell syntax are unsupported. Configure only trusted commands. Real model runs require separately configured CLIs and may incur usage costs.

Replace the template fields before real delegation. Review separately:

```bash
bash orchestration/codex-review.sh . 'Review README.md and scripts against their documented behavior. Report findings without editing.'
```

The helper runs `codex exec -s read-only -C <dir> "<prompt>"`. The echo demo does not invoke a reviewer. Read-only review does not authorize external actions.

Repository: https://github.com/chihirokajiwara-AI/grok-bot-ai-team-patterns

MIT licensed; see LICENSE.
