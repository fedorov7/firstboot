# Codex review and algotrader context audit — 2026-11-26

Reviewed recent firstboot commits through `f631093`, the installed Codex CLI
0.172.0 configuration, and Codex guidance in `D:\trading\algotrader`.
This audit changes development-assistant configuration, not trading logic,
datasets, model acceptance criteria, live execution, or existing project work.

## Findings and fixes

| Priority | Finding | Applied correction |
| --- | --- | --- |
| P1 | Algotrader `AGENTS.md` was 497,641 bytes. Basic repository rules began at byte 468,957; the documented default combined project instruction cap is 32 KiB | Replaced startup guidance with about 6.8 kB, retained the full working-tree snapshot as `docs/codex/AGENTS-history-2026-11-26.md`, and extracted the exact runtime-contract section for task-specific reading |
| P1 | Windows CI now runs the PowerShell suite, but the local-preference fixture mixed LF with CRLF and failed exact preservation checks | Exercise both newline styles consistently. Native Windows suite passes |
| P2 | Installed deep profile/reviewer/architect still selected GPT-6.1 Sol, and the teamwork skill hard-coded GPT-5.6 Terra despite updated provisioning defaults | Updated installed deep roles/profile to GPT-6.2 Sol/high; skill now refers to configured roles |
| P2 | All Windows light roles used high effort; there was no separate medium-effort Sol profile for normal work | Windows `routine`: configured Sol/medium/low output. `lean` and light roles: Luna/medium. `deep`: Sol/high. Validate important research/admission decisions with the main or deep agent |

The instruction archive preserves the existing dirty working tree, not only
the last committed version. Its SHA256 is
`548af139a35e87c2bd2383cd94837ef79540d36ac11d57b3a0076f01796de618`.
No project source or prior research artifacts were replaced. Durable build,
testing, permission and configuration sections remain in startup guidance;
family-specific runtime requirements must be read before the matching changes.

The default instruction cap and lean-guidance recommendation come from
[AGENTS.md discovery](https://learn.chatgpt.com/docs/agent-configuration/agents-md)
and [GPT-6.2 prompting guidance](https://learn.chatgpt.com/docs/prompting).
Reducing the file by about 98.6% is a measured **file-size** reduction. It is not
a measured 98.6% token/billing reduction: the old file was already capped on load.
The primary gain is that relevant rules now fit in the startup instruction chain.

## Effective configuration and autonomy

The main user `config.toml` was retained byte-for-byte: GPT-6.2 Sol/high,
`workspace-write`, `on-request`, reviewer `user`, Windows sandbox `elevated`,
default service tier, existing app/MCP choices and command rules.
Performance profiles change model, reasoning and verbosity only.

The algotrader project config contains only:

```toml
tool_output_token_limit = 6000

[agents]
max_concurrent_threads_per_session = 2
```

The concurrency value excludes the main agent and is not a total agent or token
budget. The output setting limits each retained tool result, not the total
conversation cost; save complete logs and narrow queries rather than reasoning
from a truncated result. Project config deliberately omits model/reasoning:
project settings override user profile files and would prevent their selection
from working as intended. See the [configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference)
and [profile precedence](https://learn.chatgpt.com/docs/config-file/config-advanced#profiles).

Existing optional Context7, memory, fetch and sequential-thinking MCP servers
remain disabled. Official documentation servers remain available. No bulk
plugin/skill removal, permission migration, or new approval rules were applied.
Context-window and auto-compaction values remain model defaults rather than
forcing one model's limits onto every profile.

## How to use the profiles

```powershell
Set-Location D:\trading\algotrader
codex --profile routine # Sol/medium: bounded implementation and documentation
codex --profile deep    # Sol/high: complex debugging, causal/statistical review
codex --profile lean    # Luna/medium: locating files, extracting facts, running checks
```

For the app, use the model/effort picker to make the equivalent selection;
CLI profiles do not automatically select an app chat's model. Astra or higher
efforts are explicit escalation choices for a difficult unresolved problem.
Keep standard/default speed for budget-sensitive work: Fast/Ultrafast use more
allowance. See [model selection](https://learn.chatgpt.com/docs/model-selection)
and [speed settings](https://learn.chatgpt.com/docs/agent-configuration/speed).

Start each work stage with objective, relevant evidence/protocol paths, required
checks, and a concrete completion condition. Give an independent reviewer a
self-contained brief and diff/artifact references. Reuse that specialist for
follow-ups rather than repeatedly forking a large chat. Save dated progress in
research/knowledge docs and a short handoff, not another AGENTS.md preamble.
Continue observing an active job in the original session to terminal; a polling
timeout is not evidence that a replacement run is needed. Open a fresh chat for
a new stage after saving evidence and handing off exact identifiers.

Use `/status` and the [usage dashboard](https://chatgpt.com/codex/settings/usage)
for current allowance. A bounded sample of saved algotrader session metadata
included one cumulative counter with 46,044,073 input tokens, of which 43,080,576
were cached. Repeated/cached input is included in that total; forked counters
must not be summed indiscriminately. This is historical telemetry, not current
remaining quota or a bill. It supports reducing repeated context, but does not
establish savings from the new settings. Model calls were not launched just to
benchmark this configuration. See [usage and credits](https://learn.chatgpt.com/docs/pricing).

## Validation

- All 17 PowerShell test scripts passed natively, including preference
  preservation, profile generation and teamwork checks.
- The preference test covers LF and CRLF. Routine profile selection and inherited
  autonomy are covered by the existing runtime profile-generation test.
- Installed routine/lean/deep profiles loaded through `codex --profile NAME mcp list --json`.
- `codex app-server --strict-config --print-startup-config` accepted base/project
  settings. The local app-server `config/read` confirmed the project output and
  concurrency settings and the unchanged base approval/sandbox/reviewer values.
- Archive hash and extracted runtime-contract equality were checked. Global plus
  project startup guidance fits within the default combined byte cap.
- Independent review found no blocking issue in the final guidance/config delta.
- No trading runs, training, or project-data downloads were performed. The
  runtime configuration probes did not start any model turn.

Local deployment backups and manifests are under
`%TEMP%\firstboot-codex-audit-20261126`. Updated instructions/role definitions
apply to new sessions; an existing chat retains its earlier loaded context.

## Application verification

The actual Windows entry point was run after the staged deployment:

```powershell
pwsh -NoProfile -File .\windows\bootstrap.ps1 -Modules codex -NodeVersion 24.15.0
```

Both the application run and a repeat run completed successfully. The second
run reported all managed files and skill entries current, with no warnings or
removals. The main user config and `rules/default.rules` retained their original
SHA256 values. Installed profile/agent definitions and the managed teamwork
skill now come from the provisioning implementation rather than only the
earlier direct deployment.

The first run repaired 16 Claude-skill symlinks to the upstream `plugin/skills`
layout. All 23 managed namespace entries resolve to a readable `SKILL.md`.
Routine/lean/deep/firstboot-dev profiles all load; only the existing Microsoft
Learn and OpenAI documentation MCP servers are enabled in each.

The effective project-layer query was verified in the ordinary user context;
the sandboxed app-server probe could not read those user layers. Likewise, an
interactive CLI startup outside that isolation reached Ready in algotrader
with GPT-6.2 Sol/medium and no configuration/skill warning. The test CLI was
closed normally without submitting a model prompt. A fresh PowerShell profile
loaded successfully on the currently installed PowerShell 7.6.10 and resolved
Node 24.15.0, Codex 0.172.0 and ty 0.0.91.

Application logs and pre-application snapshots are under
`%TEMP%\firstboot-codex-application-20261126`. This applies the Codex module;
the full workstation bootstrap and trading pipelines were not executed.
