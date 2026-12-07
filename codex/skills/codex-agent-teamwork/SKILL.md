---
name: codex-agent-teamwork
description: Coordinate Codex subagents for software work. Use when a task is non-trivial, spans multiple files or domains, needs investigation plus implementation, involves debugging, code review, architecture planning, documentation research, or would benefit from parallel read-only exploration while preserving token and approval budgets.
---

# Codex Agent Teamwork

## Core Rule

Do not delegate simple tasks. Handle one-file edits, direct questions, tiny config changes, and obvious mechanical fixes in the main thread.

For non-trivial development, delegate read-heavy or independently verifiable work to specialized agents, then keep the main thread responsible for decisions, edits, integration, and final verification.

Start with at most one subagent. Add a second only when independent verification or research materially reduces risk, and a third only for high-risk work with a separate domain. Spawn more only when the user explicitly asks.

## Routing Matrix

Use `explorer-terra` for fast read-only repository exploration, log triage, large-file scanning, and locating relevant code paths.

Use `docs-researcher` for current API, SDK, framework, platform, or Codex behavior research. Prefer official docs and configured documentation MCP servers.

Use `improvement-researcher` for external improvement research: better tools, skills, MCP servers, configuration recipes, process upgrades, developer-experience tuning, or agent workflow practices. Require sources, repo fit, risk, and suggested next steps.

Use `tester-terra` for running focused build, lint, typecheck, and test commands, then summarizing failures. It may write normal build/test artifacts but must not edit source files.

Use `reviewer-deep` for final or risky review: correctness, regressions, security, edge cases, and missing tests.

Use `architect-deep` for ambiguous architecture, migration, cross-module design, or high-impact tradeoff analysis before implementation.

Use `knowledge-curator` near the end of non-trivial work when the session discovered a reusable command, debugging path, cross-platform provisioning fix, Codex permission rule, or workflow pattern that may be worth saving as a skill or repository guidance.

## Delegation Patterns

For medium implementation tasks, start one `explorer-terra` only when context is unclear. The main thread implements after reading the summary.

For debugging, choose either `explorer-terra` to map unclear code and logs or `tester-terra` to reproduce failures. Add the other only when those tasks are independent; add `docs-researcher` only when external behavior or current tool docs materially affect the fix.

For improvement research, spawn `improvement-researcher` only when the user asks to improve processes, tooling, skills, MCP, Codex configuration, or developer experience using current external information. Do not use it for direct API lookup; use `docs-researcher` instead.

For code review, spawn `reviewer-deep`; add `tester-terra` only when test selection or failures are independently unclear. Ask for findings first, sorted by severity.

For architecture, spawn `architect-deep` and optionally `explorer-terra` for codebase constraints. Do not edit until the main thread selects the approach.

## Improvement Research

Use `improvement-researcher` as an opt-in or intent-triggered role, not as a default step. It is appropriate for questions like "what can we improve", "find new useful skills or MCP servers", "update our Codex workflow", or "research current best practices before provisioning changes".

Ask it to return ranked proposals in this shape:

```text
Finding: short title
Source: link or exact source name
Why It Matters: concrete benefit
Fit For This Repo: how it maps to current firstboot scripts, skills, agents, or docs
Risk Or Cost: security, maintenance, runtime, token, or compatibility concern
Suggested Next Step: adopt, test, document, defer, or reject
```

The researcher is advisory. The main thread filters proposals, verifies sources, and decides what to implement. After a change proves useful, use `knowledge-curator` to decide whether to preserve it as a skill or repository guidance.

## Knowledge Capture

Use `knowledge-curator` at most once per task, after the main fix or investigation is understood. Do not use it for simple one-file edits, direct answers, mechanical formatting, or one-off findings.

Ask it to return only evidence-backed candidates in this shape:

```text
Candidate: short title
Evidence: files, commands, errors, or artifacts that prove this was useful
Reuse Trigger: when future Codex sessions should remember this
Recommended Target: skill, AGENTS.md, README, or no action
Draft Guidance: 3-6 lines of reusable instruction
```

The curator is advisory. The main thread decides whether to write or update a skill, and must verify the proposed guidance before saving it.

## Task Contract

For non-trivial development, debugging, multi-platform, or deployment work, state a compact task contract before acting:

- Deliverable and acceptance checks.
- In-scope files or platforms, plus explicitly excluded adjacent work.
- The smallest diagnostic path needed to establish a cause or blocker.
- Stop when the acceptance checks pass; report unrelated findings separately and do not fix them.

Do not require a task contract for direct questions, simple one-file edits, or mechanical fixes.

## Prompt Contract

Give each subagent a self-contained prompt with scope, files or commands to inspect, constraints, and required output. Tell agents to return concise evidence, not raw logs.

For read-only investigation, include: `Do not broaden into adjacent features. Return evidence, affected files, the smallest viable next step, and separate out-of-scope observations. Stop once the question is answered.`

Keep subagents read-only unless their job is testing or an explicitly independent implementation. Avoid parallel source edits to the same files.

Wait for all spawned agents before making integration decisions. Verify important claims in the main thread before reporting completion.

## Budget Guardrails

Use the configured explorer, docs, and tester roles for bounded evidence gathering; do not override their models from a hard-coded model name in this skill. Use the configured deep roles for review, architecture, security, causal/statistical validity, or ambiguous root-cause work.

Skip delegation when setup time, token cost, or approval overhead is likely higher than doing the work directly.

Give a fresh reviewer the task, relevant paths and constraints, and the diff or evidence references; avoid inheriting a long investigation when a self-contained brief is sufficient. Reuse a specialist for follow-ups on the same question.

Check file sizes and headings before reading research histories, large AGENTS.md files, datasets, or logs. Search by task and read bounded ranges; keep full logs in artifacts and return exit codes plus the relevant failure excerpt. Narrow a truncated query before drawing conclusions from it.

Keep durable repository instructions separate from chronological run journals. Save a short handoff with the current objective, verified evidence, unresolved questions, and exact next step when changing work stages. Retain the same thread while observing an active job; check its original process/session instead of launching another job on a polling timeout.

Preserve required validation gates. Stop after the scoped checks pass; add another review, benchmark, or test run only for a new change, failure, or unresolved risk. Do not claim a percentage cost reduction without comparable measured tasks and outcomes.

For a persistent Goal, finish one evidence-backed stage per continuation and keep a short handoff with objective, verified artifacts, pending approvals, original job identifiers, and the next check. While waiting for a job or external event, reuse the existing observation and avoid repeating unchanged audits. A continuation is not authorization for a new experiment, trade, or budget. Never reset a Goal's counters or impose a hard budget without the user's chosen limit.
