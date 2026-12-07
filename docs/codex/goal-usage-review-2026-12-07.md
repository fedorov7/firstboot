# Codex Goals: context and allowance review — 2026-12-07

Scope: firstboot Windows defaults, the local Codex runtime, and assistant
guidance in `D:\trading\algotrader`. Preserve the active Goal's objective,
lifecycle, budget, approvals, model, research artifacts and quality gates.

## Current evidence

Installed CLI and managed app-server are 0.174.0. This is the December 4 release
listed in the [official changelog](https://learn.chatgpt.com/docs/changelog).
Its tabbed `/status` report exposes live usage, limits and confirmed permissions;
its reasoning-summary controls affect summaries, not a promised reduction in
reasoning effort. No daemon/package restart is needed for this review.

The active algotrader Goal is on GPT-6.2 Sol/high with no configured token budget.
A bounded 3 MB tail read from its approximately 1.23 GB history showed the last
request using 438,675 input tokens, including 436,864 cached tokens, against a
475,000-token usable window. This is a point-in-time baseline, not a bill or a
measurement of current remaining allowance. Replayed cached input remains part
of usage; raw cumulative input cannot be treated as full-price unique input.

The existing small AGENTS.md, optional-MCP disabled state, model profiles,
6000-token tool-output budget and two concurrent project subagents are retained.
The important remaining source of repeated context is the long active thread.

## Selected configuration

```toml
model_post_turn_compact_threshold_percent = 80
```

The [configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference)
defines this as compaction after a final response at the selected percentage
of the usable window. Ordinary auto-compaction remains enabled. It is not a
mid-turn context limit, a Goal token cap, or an instruction to pause a Goal.
No manual `model_context_window` or fixed token threshold is imposed across
models with different windows. Eighty percent follows the official sample;
the actual quality/cost effect still needs observation on completed stages.

Windows provisioning uses this for fresh configs and explicit overrides,
preserving an existing user's omitted/zero/custom setting on ordinary reruns.
The preservation test covers existing configs and disabling the new trigger
without changing any other setting. Local runtime application uses the installed
0.174 schema-supported `config/batchWrite` operation with `reloadUserConfig`.
Model, effort, service tier, sandbox, approvals, app/MCP choices and command
rules must compare equal before/after that operation.

## Persistent Goal workflow

- Finish a bounded, evidence-backed stage, with a specific next check or waiting
  condition. Keep one current handoff containing objective, accepted evidence
  paths/identities, pending approvals, original job identifiers and the next step.
- Update that handoff only after meaningful progress or a changed blocker.
  Avoid creating another report or rediscovering the same evidence on each poll.
- Observe the original long-running job; use a bounded, low-output status check.
  A polling timeout is not a reason to relaunch the job. Respect existing pending
  approval and Goal lifecycle rules rather than inventing unrelated work.
- Keep Sol/high for causal/statistical validity, immutable admission boundaries,
  native/Python parity and monetary/execution semantics. Use existing light roles
  for bounded factual extraction/tests and a short self-contained reviewer brief.
  Do not lower all research decisions to Luna or remove independent acceptance.
- Save exact verification commands and outcome limits before a stage ends so a
  compacted history can recover evidence without rereading the entire journal.

The [official Goals guide](https://developers.openai.com/cookbook/examples/codex/using_goals_in_codex)
describes event-driven continuation at safe idle boundaries, not a scheduler.
A Goal budget is available, but reaching it stops substantive work and is not
completion. This review does not impose a new hard limit on the user's ongoing
Goal. Experimental rollout budgets and arbitrary prefill/sampling weights are
not enabled; they are not established substitutes for plan allowance limits.

## Verification boundaries

Validate the new key with the installed CLI's strict config parser, regression
tests, semantic before/after comparison and the running server's reload/readback.
Read Goal state without writing its database or calling Goal set/clear/turn APIs.
Keep the exact Goal ID, objective and token-budget value intact. A successful
runtime reload is not proof of measured savings or zero compaction information
loss; preserve saved evidence and observe future completed-stage usage.

Repository guidance is durable for future instruction loads; do not claim that
editing AGENTS.md alone injects it into an already running conversation. No new
model prompt, thread resume, forced compaction, or trading authorization should
be submitted merely to apply these settings.

## Applied runtime result

Applied to the already-running managed 0.174.0 daemon through its supported
control socket on December 7. The socket uses WebSocket upgrade/framing;
`app-server proxy` is a byte tunnel, not the standalone server's JSONL transport.
Read-only discovery first verified the exact target Goal thread was loaded.

`config/batchWrite` used the user layer's expected version and
`reloadUserConfig=true`. The server returned `status=ok` with no overriding
layer. A subsequent effective project-config read returned threshold 80.
Semantic comparison of the user TOML confirmed that this was its only changed
key. Model/effort/tier/permissions/apps/MCP values and command-rule bytes matched.
The active thread still reported Sol 6.2/high; the Goal remained active with its
same objective, creation identity and unbounded budget. Its counter was
299,033,658 immediately before and after the operation: no Goal reset or model
turn was used to apply configuration.

The updated project workflow and managed teamwork skill were deployed with
backups. Guidance files need an instruction reload to become visible in an
already loaded conversation; no user prompt was injected. Future completed
stages will establish when compaction actually runs and whether usage improves.

Private before/after snapshots, backups and the reload acknowledgement are in
`%TEMP%\firstboot-codex-goal-review-20261207`. Trading source, running jobs and
the pending trading approval were not modified.
