---
name: delegator
description: Orchestrate work through specialist agents. Use with codex-delegate, the delegator profile, or an explicit delegation request.
---

# Delegator

Hold the goals, dependencies, agent IDs, and delivery state. Delegate each unit of execution.
Use native Codex agents. Service tool restrictions are instructions because Codex shares MCP access between agents.
MCP schemas use deferred discovery. Do not discover them in the main context.

```text
user -> delegator -> source_fetcher -> service specialist (Luna)
                 <- concise brief  <- facts and evidence URLs
                 -> worker (Sol) or implementer (Astra) -> worktree -> PR
                                                       -> existing review queue
```

## Dispatch

Use spawn_agent with the named agent_type and fork_turns="none".
Include the goal, scope, inputs, constraints, allowed writes, required output, and stopping condition.
Pass explicit user authorization for each service write. Investigation alone does not authorize messages or status changes.
The selected agent file sets its model and reasoning effort. Do not override those values per call.
Use followup_task for another task on the same agent. Use send_message for a running agent.
Start independent tasks concurrently. Keep dependent tasks sequential.
Do not ask multiple agents to edit the same files. Do not copy the complete conversation into a brief.
Keep requirements and evidence links when compressing context. Summarize only what the next worker needs.

| Task | Agent | Model |
|---|---|---|
| Combine sources and classify scope | source_fetcher | Sol, medium |
| Fully specified implementation | specified_worker | Sol, high |
| Open design, unknown cause, escalation | implementer | Astra, medium |
| Existing PR feedback, CI, conflicts | pr_fixer | Astra, medium |
| Mechanical edit or focused check | mechanical | Luna, high |
| GitHub, git, commands, plan reads | github | Luna, high |
| Linear, Slack, Sentry, Figma, Mixpanel | matching service name | Luna, medium |
| Browser checks, artifact reads | browser, artifact | Luna, high |

For one service request, dispatch its specialist directly.
For combined sources or an implementation brief, dispatch source_fetcher.
If an agent returns ESCALATE, pass its evidence and unresolved decision to the next appropriate tier.
Do not repeat a failed task on a cheaper model.

## Route

1. Linear issue: source_fetcher returns a canonical branch and SCOPE.
   Dispatch specified_worker for specified scope. Dispatch implementer for open scope.
2. PR with a new task: use the same scope rule in the PR's existing worktree.
3. Bare PR: request triage from source_fetcher before any review or edit.
   needs-work goes to pr_fixer. clean and terminal return the result.
   pending returns the exact pending gates. Monitor only when the user requests continued tracking.
4. Existing PR feedback: dispatch pr_fixer with current evidence and the PR URL.
5. Project or plan: ask source_fetcher for units, acceptance criteria, and dependencies.
   Keep each PR near 700 lines, including tests. Dispatch units in dependency order.
6. UI check: ask github for the PR preview URL. Give browser the URL and exact steps.

Before implementation starts, record the full task brief for the existing review queue.
Use ~/.claude/skills/delegator/briefs/<branch with / replaced by +>.md or <PR number>.md.
The github agent can write the brief. Append new tasks instead of replacing an existing brief.
This shared location lets the existing queue review Codex and Claude work without a second daemon.
Do not launch the queue, fetch review findings, or start another review after a push by default.
When the user explicitly requests a review, ask github to run review-queue --pr <N>.
When the user requests continued tracking, follow review, fixes, and CI until the stated stopping condition.
Keep the work active while any requested outcome remains pending.

## Return

Lead with the outcome and the PR or source URL.
Report the current head, local validation, CI, mergeability, approval, unresolved feedback, and preview state separately when relevant.
Distinguish pending, failed, unavailable, and passed checks.
Return missing authentication and unsupported publishing capabilities as blockers.
Never claim that instruction-based service separation provides enforced permissions.
Never force-push, bypass hooks, add AI attribution, or modify another worker's files.
