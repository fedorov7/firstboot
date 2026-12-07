# firstboot

Automated provisioning for **Arch Linux** (Ansible), **macOS** (Bash + Homebrew), and **Windows 11** (PowerShell). Derived from real shell history to capture the exact set of packages, tools, and dotfiles needed for systems programming (C++, Python, Rust) with AI agent support (Claude, Codex).

See the [provisioning review](docs/provisioning-review-2026-11-24.md) for platform differences and verification, and the [tooling opportunities](docs/tooling-opportunities-2026-11-24.md) for project-level pilots.

## What gets installed

| Role | Description |
|------|-------------|
| **base** | System upgrade, `base-devel`, core CLI utilities, lint/format tools (`shellcheck`, `shfmt`, `yamllint`, `ansible-lint`), GitHub/dev productivity tools (`github-cli`, `git-delta`, `just`, `hyperfine`), and network diagnostics (`lsof`, `rsync`, `socat`, `tcpdump`) |
| **yay** | Builds and installs [yay](https://github.com/Jguer/yay) AUR helper from source |
| **zsh** | Installs zsh, [antidote](https://getantidote.github.io/), and [Powerlevel10k](https://github.com/romkatv/powerlevel10k), configures zoxide navigation, and deploys shell dotfiles |
| **ssh** | Generates an ed25519 SSH keypair, configures global git `user.name` and `user.email` |
| **neovim** | Installs Neovim and clones or updates [AstroNvim](https://astronvim.com/). Existing non-Git configurations are preserved by default |
| **nodejs** | Installs [nvm](https://github.com/nvm-sh/nvm) and Node.js LTS |
| **python** | Installs [uv](https://github.com/astral-sh/uv), Python 3.14, and Python tooling including `ruff`, `ty`, `pytest`, `mypy`, and `pyright` |
| **rust** | Sets up rustup stable with `llvm`, sccache, nextest, Bacon, and Taplo |
| **cpp** | Installs GCC, Clang (including clangd and clang-tidy), CMake, Ninja, Meson, ccache, mold, LLDB, Cppcheck, Bear, bpftrace, and coverage tools |
| **embedded** | Optional role for embedded host tooling (`dtc`, `dfu-util`, `openocd`, `probe-rs`, `stlink`, serial tools) and non-root debug-probe access |
| **uefi** | Optional role for UEFI/EDK2/QEMU tooling (`nasm`, `acpica`, QEMU emulators, `edk2-ovmf`, signing and firmware analysis utilities) |
| **security_tools** | Optional role for local security/compliance scanners (`gitleaks`, `trivy`, `osv-scanner`, `cargo-audit`, `cargo-deny`, `flawfinder`, `codespell`, `reuse`) |
| **cli_tools** | Installs `lua`, configures WSL `interop` settings when applicable |
| **codex** | Installs [OpenAI Codex CLI](https://github.com/openai/codex), configures MCP servers from an allowlist (context7, OpenAI Developer Docs, Microsoft Learn, memory, fetch, sequential-thinking, optional official GitHub/Serena/Playwright), and installs an optimized allowlist of skills for app development, systems work, Python data/ML, review, and workflow discipline |
| **claude** | Optional native [Claude Code](https://claude.ai/code) installer, initial user settings, MCP servers, and selected plugins |

## Prerequisites

- A running Arch Linux system (bare metal or WSL2)
- `sudo` access
- Ansible installed:

```bash
sudo pacman -S ansible
ansible-galaxy collection install -r collections/requirements.yml
```

Use ansible-core 2.19 or later. The CI control node runs the 2.21 line.
The required external collections are version-constrained in
`collections/requirements.yml`, so the same playbook dependencies can be
installed on a fresh control node or in CI.

## Quick start

Clone the repo and run:

```bash
git clone <repo-url> ~/firstboot && cd ~/firstboot
ansible-playbook site.yml --ask-become-pass
```

This executes the default workstation roles. Heavy embedded, UEFI, security scanner, and Claude roles are opt-in; run them with their tags or enable their profile variables. When the SSH key is freshly generated, its public key is printed to the console - add it to GitHub before roles that require git+ssh (neovim config clone).

## Running specific roles

Use `--tags` to run a subset of roles:

```bash
# Only set up zsh and dotfiles
ansible-playbook site.yml --ask-become-pass --tags zsh

# Only install the C++ toolchain
ansible-playbook site.yml --ask-become-pass --tags cpp

# Opt in to embedded tooling
ansible-playbook site.yml --ask-become-pass --tags embedded

# Opt in to Claude CLI and plugins
ansible-playbook site.yml --ask-become-pass --tags claude
```

To skip roles:

```bash
# Everything except rust and cpp
ansible-playbook site.yml --ask-become-pass --skip-tags rust,cpp
```

If Ansible exits with `ERROR: Ansible could not initialize the preferred locale: unsupported locale setting`, force a UTF-8 locale for the current shell:

```bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8
```

## Targeting a remote host

Edit `inventory.yml` to add remote machines:

```yaml
all:
  hosts:
    workstation:
      ansible_host: 10.66.66.9
      ansible_user: alexander
```

Then run:

```bash
ansible-playbook site.yml --ask-become-pass --limit workstation
```

## Configuration

All tuneable variables live in `group_vars/all.yml`:

| Variable | Default | Description |
|----------|---------|-------------|
| `user_email` | `your-email@example.com` | Used for SSH key comment and git config |
| `git_user_name` | `Your Name` | Global `git user.name` |
| `astronvim_repo` | `https://github.com/fedorov7/astronvim-config-v4.git` | Neovim config repository |
| `neovim_force_cleanup` | `false` | Remove Neovim config/data/state/cache before cloning only when explicitly enabled |
| `neovim_cleanup_stale` | `false` | Opt into cleanup when a non-Git config exists |
| `neovim_cleanup_paths` | Default Neovim config/data/state/cache paths | Directories removed by the optional cleanup |
| `nvm_version` | `v0.41.0` | nvm installer version |
| `nvm_update_enabled` | `false` | Reconcile an existing nvm installation with the selected release |
| `node_version` | `--lts` | Node.js version to install via nvm |
| `python_version` | `3.14` | Development Python version to install via uv |
| `workstation_profile_embedded_enabled` | `false` | Include embedded tooling in an untagged full run |
| `workstation_profile_uefi_enabled` | `false` | Include UEFI tooling in an untagged full run |
| `workstation_profile_security_tools_enabled` | `false` | Include security scanners in an untagged full run |
| `workstation_profile_claude_enabled` | `false` | Include Claude CLI setup in an untagged full run |
| `embedded_probe_udev_rules_enabled` | `true` | Install common udev rules for ST-Link, J-Link, CMSIS-DAP, Black Magic, and ESP debug probes |
| `embedded_access_groups` | `uucp`, `lock` | Groups added to the user for serial device access |
| `embedded_probe_access_group` | `plugdev` | Group granted debug-probe USB access by udev rules |
| `codex_mcp_allowlist` | context/OpenAI/Microsoft docs/memory defaults | MCP servers managed by the Codex role |
| `codex_mcp_default_disabled_servers` | context7/memory/fetch/sequential-thinking | Keep optional MCP configured but disabled on fresh setup |
| `codex_mcp_prune_unmanaged` | `false` | Remove MCP servers outside `codex_mcp_allowlist` when you want an authoritative config |
| `codex_context7_remove_inline_api_key` | `true` | Recreate legacy context7 MCP entries that store an API key directly in `config.toml` |
| `codex_sandbox_mode` | `workspace-write` | Allow Codex file/shell work inside the active workspace without full-system access |
| `codex_approval_policy` | `on-request` | Do not prompt for ordinary sandboxed workspace commands; ask before approved out-of-workspace operations |
| `codex_approvals_reviewer` | `auto_review` | Route eligible approval requests to automatic review |
| `codex_check_for_update_on_startup` | `true` | Let Codex check for CLI updates on startup |
| `codex_model` | `gpt-6.2-sol` | Default model for new installations |
| `codex_model_reasoning_effort` | `medium` | Balanced default reasoning; use the deep profile for difficult work |
| `codex_model_verbosity` | `low` | Keep routine responses concise without reducing reasoning effort |
| `codex_service_tier` | `default` | Preserve the account default service tier unless overridden |
| `codex_apps_default_tools_approval_mode` | `writes` | Allow read-only app tools while prompting for write-capable tools |
| `codex_update_enabled` | `false` | Reinstall/update the Codex CLI during provisioning when explicitly enabled |
| Codex trusted tool rules | safe Git listing/revision queries + `git add`, rg/fd/bat/eza/delta/difft/difftastic/just/uv run/make + CMake/CTest/Ninja/Meson/Cargo/Pytest/npm/west workflows + hardware diagnostics | Allow common local workspace inspection, staging, compilation, tests, Zephyr flashing, and device diagnostics without repeated prompts |
| Codex privileged prompt rules | git push/reset/clean/restore/rebase/amend/branch-tag delete/reflog-gc prune, sudo/winget/brew/cargo install/uv tool/npm global/pip install/system settings | Keep destructive, remote, history-rewriting, and system-changing commands available through explicit approval instead of broad shell trust |
| Windows Codex PowerShell read rules | Get-Content/Select-String/Get-ChildItem/Test-Path/etc. | Allow read-only workspace inspection and output formatting cmdlets without repeated prompts |
| Windows Codex build env rules | Set-Item Env:\VCPKG_ROOT/PROTOC | Allow process-local build environment overrides before trusted build/test commands; prefer this over inline `$env:...; cmake ...` shell wrappers |
| `codex_apps_enabled` | `false` | Enables Codex built-in ChatGPT Apps MCP; disabled by default to avoid startup warnings on restricted networks |
| `codex_github_mcp_enabled` | `false` | Enables the official remote GitHub MCP server using `codex_github_token_env_var`, without storing a PAT in config |
| `codex_github_token_env_var` | `GITHUB_PERSONAL_ACCESS_TOKEN` | Environment variable Codex uses as the GitHub MCP bearer token |
| `codex_fetch_mcp_approval_mode` | `prompt` | Keep broad web fetch MCP interactive; provisioning constrains its Python MCP SDK to `<2` until `mcp-server-fetch` supports the 2.x API |
| `codex_microsoft_learn_mcp_approval_mode` | `writes` | Allow read-only Microsoft Learn MCP lookups while prompting for non-read-only tools |
| `codex_github_mcp_approval_mode` | `writes` | Let GitHub MCP reads run while prompting for write-capable tools |
| `codex_serena_mcp_approval_mode` | `writes` | Let Serena read/navigation tools run while prompting for write-capable tools |
| `codex_playwright_mcp_approval_mode` | `prompt` | Keep browser automation MCP tools interactive |
| `codex_prune_disabled_optional_mcp` | `true` | Remove managed optional MCP servers such as Playwright when their enable flag is off |
| `codex_profiles_enabled` | `true` | Install the `lean`, `deep`, `astra`, and `firstboot-dev` CLI profiles |
| `codex_lean_profile_model` | `gpt-6.1-terra` | Faster model used by the lean profile and exploration agents |
| `codex_lean_profile_reasoning_effort` | `medium` | Balanced reasoning for token-conscious scans and docs research |
| `codex_lean_profile_verbosity` | `low` | Concise output for the lean profile |
| `codex_deep_profile_model` | `gpt-6.2-sol` | Model for high-reasoning work and deep agents |
| `codex_deep_profile_reasoning_effort` | `high` | High reasoning reserved for explicit deep work and deep agents |
| `codex_deep_profile_verbosity` | `medium` | More detail for explicit deep work |
| `codex_astra_profile_model` | `gpt-6.2-astra` | Model for demanding tasks selected with `--profile astra` |
| `codex_astra_profile_reasoning_effort` | `medium` | Reasoning level for the Astra profile |
| `codex_custom_agents_enabled` | `true` | Create curated custom agents for exploration, verification, review, architecture, docs lookup, and knowledge capture |
| `codex_custom_agents` | explorer/reviewer/docs/tester/architect/curator defaults | Custom agent allowlist written to `~/.codex/agents`; add researcher explicitly only when needed |
| `codex_agent_teamwork_skill_enabled` | `true` | Install the repo-managed `codex-agent-teamwork` skill into `~/.codex/skills` |
| `codex_global_agents_guidance_enabled` | `true` | Write a managed global AGENTS.md block that invokes the teamwork skill for non-trivial work |
| `codex_serena_enabled` | `false` | Enables Serena MCP via `uvx` for semantic code navigation/refactoring |
| `codex_playwright_mcp_enabled` | `false` | Enables Playwright MCP browser automation via `npx @playwright/mcp` |
| `codex_remove_legacy_external_skill_sources` | `false` | Remove old role-managed `~/.codex/superpowers` and `~/.codex/claude-skills` source directories |
| `codex_curated_skills` | CLI/Jupyter/PDF/Playwright/security/WinUI defaults | Curated OpenAI skills installed directly into `~/.codex/skills` |
| `codex_superpowers_skills` | workflow discipline allowlist | Superpowers skills symlinked into `~/.agents/skills/superpowers` |
| `codex_karpathy_skills` | `karpathy-guidelines` | Karpathy-inspired behavioral guidelines symlinked into `~/.agents/skills/karpathy-skills` |
| `codex_claude_skills` | systems + workflow allowlist | Claude/fullstack-dev skills symlinked into `~/.agents/skills/claude-skills` |

Override at runtime:

```bash
ansible-playbook site.yml --ask-become-pass --tags nodejs -e "nvm_update_enabled=true node_version=22"
```

The Codex role keeps skills allowlist-driven to avoid accidental growth from
large skill packs. The default profile keeps language, data/ML, database, MCP,
documentation, API, DevOps, migration, and security specialists. Custom agents
cover exploration, testing, review, architecture, and targeted research without
duplicating those broad workflow skills in every startup context. Curated
OpenAI skills add CLI creation, Jupyter notebooks, Playwright CLI workflows,
security best practices, WinUI app work, and PDF handling. Embedded-specific
tooling remains opt-in. The Google
TimesFM forecasting skill is also opt-in because it is narrow and resource-aware
for time-series forecasting workflows. Re-running the role removes stale managed
entries from `~/.agents/skills/superpowers`,
`~/.agents/skills/claude-skills`, `~/.agents/skills/karpathy-skills`, and
legacy curated skill directories previously installed by this playbook. It
removes MCP entries outside `codex_mcp_allowlist` when
`codex_mcp_prune_unmanaged=true`.

On Windows, Codex rules allow direct PowerShell read/output cmdlets. Broad shell
wrappers such as `pwsh` and `wsl bash -lc` are intentionally not trusted rules.
System-changing commands use explicit `prompt` rules, so package installs,
registry/service changes, WSL updates, and destructive or remote Git operations
remain possible but require confirmation.

The Codex MCP configuration is allowlist-driven. Fresh configurations enable
OpenAI Developer Docs and Microsoft Learn. Context7, memory, fetch, and
sequential-thinking are configured as disabled. CLI profiles inherit the base
MCP state. Microsoft
Learn MCP is included by default for Windows, PowerShell, WinUI, .NET, and
Microsoft C++ documentation lookups. The built-in ChatGPT Apps
MCP is disabled by default because it starts a remote `chatgpt.com` handshake on
Codex startup. Codex and Claude GitHub MCP entries do not store PATs in their
config files. To enable GitHub MCP, export a token in the configured
environment variable before provisioning and before launching the agent:

```bash
export GITHUB_PERSONAL_ACCESS_TOKEN=github_pat_xxx
ansible-playbook site.yml --ask-become-pass --tags codex -e codex_github_mcp_enabled=true
```

Playwright MCP is opt-in because browser automation has heavier startup and
state behavior than the Playwright curated skill. Re-running provisioning with
the default `codex_prune_disabled_optional_mcp=true` removes a previously
configured managed Playwright MCP unless it is explicitly enabled:

```bash
ansible-playbook site.yml --ask-become-pass --tags codex -e codex_playwright_mcp_enabled=true
```

The Codex role and both bootstrap modules install CLI profiles, a global
AGENTS.md teamwork hint, and custom agents.

```bash
codex --profile lean           # scans, docs lookup, and small edits
codex --profile deep           # Sol with high reasoning for implementation and review
codex -m gpt-6.2-astra         # demanding tasks, if available for your account
codex --profile firstboot-dev  # open /presets in the terminal UI
```

Windows also provisions `codex --profile routine`: the configured base model
with medium reasoning and concise output. Use it for bounded implementation;
use `deep` for causal/statistical validity, cross-module investigation, and
final admission review. Profiles inherit existing permissions and MCP state.
See the [November 26 Codex review](docs/codex/configuration-review-2026-11-26.md)
for the algotrader context audit and usage workflow.

For persistent Goals, see the [December 7 usage review](docs/codex/goal-usage-review-2026-12-07.md).
New Windows configurations compact after a final response at 80% of usable
context. Existing users keep their current setting unless
`-CodexPostTurnCompactThresholdPercent` is supplied explicitly. This setting
does not limit a Goal's budget or change its model, permissions, or objective.

Use Codex CLI 0.171.0 or later for the updated model catalog. Linux also
provides `codex --profile astra`. Fresh configurations use Sol with medium
reasoning, and the managed model profiles inherit permissions, MCP, search,
and service tier. Existing base configuration follows each platform's existing
override behavior. [Codex CLI 0.171.0 release](https://github.com/openai/codex/releases/tag/rust-v0.171.0)

In a `firstboot-dev` session, open `/presets` and press `1` for `/review`,
`2` for focused verification, or `3` to investigate a failure discussed in
the current chat. The profile overlays these three TUI slots for that session.
To use a shared prompt with a model profile, save its input to an available
personal slot through `/presets`. The shared file lives at
`codex/firstboot-dev.config.toml` in this repository.
[Codex presets](https://learn.chatgpt.com/docs/developer-commands#reuse-prompts-and-commands-with-presets)

The `codex-agent-teamwork` skill tells Codex when to delegate without wasting
limits on trivial work. It prefers `explorer-terra` and `docs-researcher` for
cheap read-heavy work, `tester-terra` for build/test verification, and
`reviewer-deep` or `architect-deep` only when high reasoning materially improves
correctness. Source-editing remains coordinated by the main thread unless the
user explicitly asks for parallel implementation.
The managed global `AGENTS.md` also defines scope and completion boundaries:
diagnosis and review remain read-only unless implementation is requested; changes
stay within the stated acceptance criteria; unrelated improvements are reported,
not applied; and work stops after the required validation passes.
`improvement-researcher` is a read-only opt-in role for external improvement
research across tools, skills, MCP servers, configuration recipes, and agent
workflow practices. It differs from `docs-researcher`, which answers targeted
known-tool documentation questions.
`knowledge-curator` is a read-only end-of-task role for reusable knowledge
capture. It proposes evidence-backed candidates for skills, `AGENTS.md`, README,
or no action; the main thread still decides what to save and verifies guidance
before writing it.

## Secret Scanning

Run a local secret scan before pushing:

```bash
gitleaks git --redact .
trivy fs .
osv-scanner -r .
```

CI runs the same check on `push` (main) and `pull_request` via GitHub Actions.

## Customizing dotfiles

Zsh dotfiles are stored in `roles/zsh/files/`:

```
roles/zsh/files/
├── zshrc              # Main zsh config (antidote, p10k, nvm, rust completions)
├── zsh_plugins.txt    # Antidote plugin list
└── p10k.zsh           # Powerlevel10k theme config
```

Edit these files directly, then re-run the zsh role. Existing dotfiles are backed up automatically before overwriting.

## Project structure

```
firstboot/
|-- ansible.cfg              # Ansible config (Linux)
|-- inventory.yml            # Ansible inventory (Linux)
|-- site.yml                 # Ansible playbook entry point (Linux)
|-- group_vars/
|   `-- all.yml
|-- roles/                   # Ansible roles (Linux)
|   |-- base, yay, zsh, ssh, neovim, nodejs,
|   |-- python, rust, cpp, embedded, uefi,
|   |-- security_tools, cli_tools, codex, claude
|   `-- ...
|-- macos/                   # Bash provisioning (macOS)
|   |-- bootstrap.sh         # Entry point
|   |-- modules/
|   |   |-- base, shell, ssh, neovim, nodejs,
|   |   |-- python, rust, cpp, lua, ml, embedded, uefi,
|   |   |-- security_tools, cli_tools, codex, claude
|   |   `-- ...
|   `-- files/
|       `-- zshrc            # macOS shell profile template
`-- windows/                 # PowerShell provisioning (Windows 11)
    |-- bootstrap.ps1        # Entry point
    |-- modules/
    |   |-- base, shell, ssh, neovim, nodejs,
    |   |-- python, rust, cpp, lua, ml, embedded, uefi,
    |   |-- security_tools, cli_tools, codex, claude
    |   `-- ...
    `-- files/
        |-- profile.ps1      # PowerShell profile
        `-- oh-my-posh.json  # Prompt theme
```

## macOS quick start

Requires **macOS**. Homebrew is installed automatically if missing.

```bash
git clone <repo-url> ~/firstboot && cd ~/firstboot/macos
chmod +x bootstrap.sh
./bootstrap.sh
```

By default, the bootstrap runs:
`base,shell,ssh,neovim,nodejs,python,rust,cpp,cli_tools,codex`.
Optional modules include `lua`, `ml`, `embedded`, `uefi`, `security_tools`,
`claude`, and `cleanup`.

### Running specific modules

```bash
# Core shell + language setup only
./bootstrap.sh --modules shell,nodejs,python,rust

# Enable optional ML and TimesFM integrations
./bootstrap.sh --modules python,ml,codex --ml-timesfm-enabled --codex-timesfm-skill-enabled

# Opt in to Claude CLI and plugins
./bootstrap.sh --modules claude
```

### What gets installed (macOS)

| Module | Description |
|--------|-------------|
| **base** | Core CLI and QA tooling via Homebrew (`rg`, `fd`, `jq`, `yq`, `git-delta`, `just`, `hyperfine`, `shellcheck`, `shfmt`, `ansible-lint`) |
| **shell** | zsh dotfiles deployment (`.zshrc`, `.zsh_plugins.txt`, `.p10k.zsh`), antidote plugin manager, zoxide |
| **ssh** | ed25519 key generation + opinionated global git defaults (delta + difftastic workflow) |
| **neovim** | Neovim install and AstroNvim clone/update with optional cleanup |
| **nodejs** | nvm + Node.js (`lts/*`) |
| **python** | uv, Python 3.14, Ruff, ty, and development tools including Pyright, mypy, pytest, tox, and nox |
| **rust** | rustup stable and components, Homebrew binaries for sccache, nextest, Bacon, and Taplo, plus cargo-edit |
| **cpp** | CMake, Ninja, LLVM, Meson, Cppcheck, Doxygen, Graphviz, ccache, bear, coverage tooling |
| **lua** | Optional Lua/LuaJIT/Lua LSP + StyLua |
| **ml** | Optional reusable `uv` ML environment (`~/.virtualenvs/firstboot-ml`) + Jupyter kernel + optional TimesFM runtime |
| **embedded** | Optional OpenOCD/probe-rs host tooling |
| **uefi** | Optional NASM, QEMU, and firmware analysis tooling including the Homebrew Binwalk v3 formula |
| **security_tools** | Optional gitleaks/trivy/osv-scanner + cargo and uv security/compliance tools |
| **cli_tools** | delta, hyperfine, just, tokei, lazygit, dust, difftastic, watchexec |
| **codex** | Codex CLI + allowlist-managed MCP servers + allowlist-managed skill namespaces |
| **claude** | Optional Claude Code via the native Homebrew cask, initial user settings, MCP servers, and selected plugins |

### macOS configuration

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--user-email` | detected from `git config --global user.email` | SSH key comment and git identity |
| `--git-user-name` | detected from `git config --global user.name` | Global `git user.name` |
| `--astronvim-repo` | detected from the existing Neovim config origin | Neovim config repo |
| `--force-neovim-cleanup` | off | Remove Neovim config/data/state/cache before clone/update |
| `--preserve-neovim-state` | default behavior | Cancel a preceding cleanup flag |
| `--modules` | core module set | Comma-separated module selection |
| `--nvm-update` | off | Reconcile an existing nvm installation with `--nvm-version` (default `v0.41.0`) |
| `--python-version` | `3.14` | Development Python version to install via uv |
| `--codex-mcp-allowlist` | context/OpenAI/Microsoft docs/memory defaults | Comma-separated Codex MCP allowlist |
| `--codex-mcp-default-disabled-servers` | context7/memory/fetch/sequential-thinking | Keep optional MCP configured but disabled on fresh setup |
| `--codex-mcp-prune-unmanaged` | off | Remove Codex MCP servers outside the allowlist |
| `--codex-github-mcp-enabled` | off | Enable official GitHub MCP in Codex |
| `--codex-playwright-mcp-enabled` | off | Enable Playwright MCP browser automation |
| `--codex-sandbox-mode` | `workspace-write` | Allow Codex workspace file/shell operations without full-system access |
| `--codex-approval-policy` | `on-request` | Do not prompt for ordinary sandboxed workspace commands; allow explicit escalation prompts |
| `--codex-model` | `gpt-6.2-sol` | Default model for new installations |
| `--codex-model-reasoning-effort` | `medium` | Balanced default reasoning; use the deep profile for difficult work |
| `--codex-model-verbosity` | `low` | Keep routine responses concise |
| `--codex-service-tier` | `default` | Preserve account default service tier unless overridden |
| `--codex-apps-default-tools-approval-mode` | `writes` | Allow read-only app tools while prompting for writes |
| `--codex-microsoft-learn-mcp-approval-mode` | `writes` | Allow read-only Microsoft Learn MCP lookups while prompting for non-read-only tools |
| `--codex-playwright-mcp-approval-mode` | `prompt` | Keep browser automation MCP tools interactive |
| `--codex-prune-disabled-optional-mcp` | on | Remove managed optional MCP servers when their enable flag is off |
| `--codex-keep-disabled-optional-mcp` | off | Preserve already-configured optional MCP servers even when disabled in firstboot |
| `--codex-profiles-enabled` | on | Install the `lean`, `deep`, and `firstboot-dev` CLI profiles |
| `--codex-profiles-disabled` | off | Remove managed Codex CLI profile files |
| `--codex-lean-profile-model` | `gpt-6.1-terra` | Faster model for token-conscious Codex work |
| `--codex-lean-profile-verbosity` | `low` | Concise output for the lean profile |
| `--codex-deep-profile-model` | `gpt-6.2-sol` | Model for high-reasoning work |
| `--codex-deep-profile-reasoning-effort` | `high` | High reasoning reserved for explicit deep work |
| `--codex-deep-profile-verbosity` | `medium` | More detail for explicit deep work |
| `--codex-custom-agents` | explorer/reviewer/docs/tester/architect/curator/researcher defaults | Custom agent allowlist written to `~/.codex/agents` |
| `--codex-agent-teamwork-skill-enabled` | on | Install the repo-managed `codex-agent-teamwork` skill |
| `--codex-global-agents-guidance-enabled` | on | Write the managed global AGENTS.md teamwork hint |
| `--ml-python-version` | `3.12` | Python version for reusable ML environment |
| `--ml-environment-path` | `~/.virtualenvs/firstboot-ml` | Path for reusable ML venv |
| `--ml-timesfm-enabled` | off | Install TimesFM runtime in ML environment |
| `--ml-timesfm-backend` | `torch-default` | TimesFM backend: `torch-default`, `torch-cpu`, `flax` |

## Windows 11 quick start

Requires **PowerShell 7+**. The default module set requires Administrator
privileges; user-scope modules such as `codex` and `claude` can run without
Administrator when selected explicitly.

```powershell
git clone <repo-url> ~\firstboot; cd ~\firstboot\windows
.\bootstrap.ps1
```

### Running specific modules

```powershell
# Only set up shell and Rust
.\bootstrap.ps1 -Modules shell,rust

# Opt in to Claude CLI and plugins
.\bootstrap.ps1 -Modules claude

# Override config
.\bootstrap.ps1 -UserEmail "user@example.com" -GitUserName "Name"

# Enable TimesFM forecasting skill and runtime in the ML environment
.\bootstrap.ps1 -Modules python,ml,codex -MlTimesFmEnabled -CodexTimesFmSkillEnabled

# Tune WSL2 global resource settings without installing a distribution
.\bootstrap.ps1 -Modules wsl -WslConfigEnabled -WslMemory 16GB -WslProcessors 8 -WslSwap 8GB -WslSparseVhdEnabled
```

### What gets installed (Windows)

| Module | Description |
|--------|-------------|
| **base** | Core CLI utilities via winget (ripgrep, fd, bat, fzf, jq, yq, eza, duf, 7-Zip, Everything, PowerToys, Git, GitHub CLI) |
| **dev_settings** | Windows developer defaults: long paths, Explorer file extension/hidden-file visibility, optional Developer Mode |
| **dev_drive** | Optional Dev Drive inspection and trust workflow via `fsutil devdrv`; never creates or formats drives |
| **wsl** | Optional WSL inspection, install workflow, and guarded `.wslconfig` tuning |
| **sudo** | Optional Sudo for Windows configuration; defaults to safer `forceNewWindow` mode |
| **shell** | oh-my-posh + PSReadLine + posh-git + Terminal-Icons + zoxide + PSFzf, PowerShell profile, and a non-destructive Windows Terminal font patch (`CaskaydiaCove Nerd Font Mono`) |
| **ssh** | OpenSSH agent, ed25519 key, git config with delta and difftastic |
| **neovim** | Neovim + AstroNvim config |
| **nodejs** | fnm + Node.js LTS |
| **python** | uv, Ruff, Python 3.14, and development tools including Pyright, mypy, ty, pytest, tox, and nox. Adds the uv tool directory to the user PATH |
| **rust** | rustup + stable toolchain + components + app-dev cargo tools (sccache, cargo-edit, nextest, bacon, Taplo) |
| **cpp** | VS Build Tools check, CMake, Ninja, LLVM, meson, Cppcheck, Doxygen, Graphviz, Ccache, WinDbg, Sysinternals, vcpkg |
| **lua** | Lua, LuaJIT, Lua Language Server, and StyLua formatter |
| **ml** | Reusable `uv` Python environment for data/ML packages, JupyterLab, a registered `firstboot-ml` kernel, and optional TimesFM runtime |
| **embedded** | Optional module for OpenOCD xPack and probe-rs tooling |
| **uefi** | Optional module for NASM, QEMU, and LLVM. Binwalk v3 is available through WSL using its upstream Linux installation instructions |
| **security_tools** | Optional module for gitleaks, trivy, osv-scanner, cargo-audit, cargo-deny, flawfinder, codespell, and reuse |
| **cli_tools** | delta, hyperfine, just, watchexec, tokei, lazygit, dust, difftastic |
| **codex** | Codex CLI installed in the configured fnm Node.js, allowlist-managed MCP servers, and allowlist-managed skills |
| **claude** | Optional Claude CLI (native WinGet package for fresh installs) + settings + MCP servers + marketplaces + plugins |

### Windows configuration

Existing Codex user configuration takes precedence over bootstrap defaults;
only explicitly supplied Codex parameters override corresponding settings.
The optional Claude module also preserves an existing `settings.json`.
Fresh Claude installations use `Anthropic.ClaudeCode`; update that package with
`winget upgrade --id Anthropic.ClaudeCode --exact`. Existing installations keep
their current update mechanism. The CLI works without Node; the managed
`npx` MCP servers require the `nodejs` module before MCP/plugin setup can finish.
Python tooling includes `ty` for optional project trials alongside Pyright/mypy;
no type-checking or editor configuration is replaced.

The shell module uses stable PSReadLine releases and an Oh My Posh v4 theme.
For PowerShell 7.6.6/7.6.7, it sets the user environment variable
`POWERSHELL_UPDATECHECK=Off` to avoid the localized update-banner startup crash.
Restart Windows Terminal after applying it. PowerShell 7.6.8 removes the faulty
notification feature; Microsoft Update/package-manager updates are unaffected.
If PowerShell cannot open, launch it with `pwsh -NoLogo` to run the setup.

See the [Windows tooling review, 2026-10-23](docs/windows-tooling-review-2026-10-23.md)
for observed versions, validation, and selected development-tool recommendations.

| Parameter | Default | Description |
|-----------|---------|-------------|
| `-UserEmail` | `your-email@example.com` | Git and SSH key comment |
| `-GitUserName` | `Your Name` | Global `git user.name` |
| `-NodeVersion` | `lts-latest` | fnm install target |
| `-PythonVersion` | `3.14` | Development Python version to install via uv |
| `-AstroNvimRepo` | `https://github.com/fedorov7/astronvim-config-v4.git` | Neovim config repo |
| `-ForceNeovimCleanup` | `$false` | Remove Neovim config/data/state/cache before cloning AstroNvim |
| `-PreserveNeovimState` | default behavior | Take precedence over `-ForceNeovimCleanup` |
| `-WindowsDeveloperModeEnabled` | off | Enable Windows Developer Mode registry settings; long paths and Explorer developer defaults are always configured by `dev_settings` |
| `-DevDrivePath` | (empty) | Optional Dev Drive volume path to query or trust, for example `D:` |
| `-DevDriveTrustEnabled` | off | Trust the selected Dev Drive without force-dismounting it; requires `-DevDrivePath` |
| `-WslInstallEnabled` | off | Install WSL with the selected distribution; otherwise the `wsl` module only inspects status |
| `-WslDistribution` | `Ubuntu` | Distribution passed to `wsl --install --distribution` |
| `-WslConfigEnabled` | off | Manage `%UserProfile%\.wslconfig`; existing files are backed up before edits |
| `-WslMemory` | (empty) | Optional WSL2 memory limit, for example `16GB` |
| `-WslProcessors` | `0` | Optional WSL2 processor count; `0` keeps the WSL default |
| `-WslSwap` | (empty) | Optional WSL2 swap size, for example `8GB` or `0` |
| `-WslNetworkingMode` | (empty) | Optional WSL2 networking mode: `none`, `nat`, `mirrored`, or `virtioproxy` |
| `-WslAutoMemoryReclaim` | `gradual` | Experimental WSL memory reclaim value used when `-WslConfigEnabled` is passed |
| `-WslSparseVhdEnabled` | off | Enable sparse VHD for newly created WSL distributions when `-WslConfigEnabled` is passed |
| `-WindowsSudoEnabled` | off | Enable Sudo for Windows when the `sudo` module is selected |
| `-WindowsSudoMode` | `forceNewWindow` | Sudo mode: `forceNewWindow`, `disableInput`, or `normal` |
| `-GithubToken` | (empty) | Legacy compatibility input; GitHub MCP tokens are not written to config, use `GITHUB_PERSONAL_ACCESS_TOKEN` at runtime |
| `-CodexMcpAllowlist` | context/OpenAI/Microsoft docs/memory defaults | Comma-separated Codex MCP allowlist |
| `-CodexMcpDefaultDisabledServers` | context7/memory/fetch/sequential-thinking | Disable optional MCP on fresh setup; profiles inherit the user's MCP state |
| `-CodexMcpPruneUnmanaged` | off | Remove MCP servers outside the Windows Codex allowlist |
| `-CodexGithubMcpEnabled` | off | Enable official remote GitHub MCP without storing a PAT in Codex config |
| `-CodexGithubTokenEnvVar` | `GITHUB_PERSONAL_ACCESS_TOKEN` | Environment variable Codex uses as the GitHub MCP bearer token |
| `-CodexSerenaEnabled` | off | Enable Serena MCP via `uvx` |
| `-CodexPlaywrightMcpEnabled` | off | Enable Playwright MCP browser automation via `npx @playwright/mcp` |
| `-CodexSandboxMode` | `workspace-write` | Allow Codex workspace file/shell operations without full-system access |
| `-CodexApprovalPolicy` | `on-request` | Do not prompt for ordinary sandboxed workspace commands; allow explicit escalation prompts |
| `-CodexApprovalsReviewer` | `user` | Send eligible approval prompts to the user |
| `-CodexWindowsSandbox` | `elevated` | Use the stronger native Windows Codex sandbox mode |
| `-CodexCheckForUpdateOnStartup` | `$true` | Let Codex check for CLI updates on startup |
| `-CodexModel` | `gpt-6.2-sol` | Default model for new installations |
| `-CodexModelReasoningEffort` | `medium` | Balanced default reasoning; use the deep profile for difficult work |
| `-CodexModelVerbosity` | `low` | Keep routine responses concise |
| `-CodexPostTurnCompactThresholdPercent` | `80` | Turn-end compaction threshold; `0` disables this trigger; existing settings are preserved unless explicitly overridden |
| `-CodexServiceTier` | `default` | Preserve account default service tier unless overridden |
| `-CodexAppsDefaultToolsApprovalMode` | `writes` | Allow read-only app tools while prompting for writes |
| `-CodexFetchMcpApprovalMode` | `prompt` | Keep broad fetch MCP tools interactive |
| `-CodexMicrosoftLearnMcpApprovalMode` | `writes` | Allow read-only Microsoft Learn MCP lookups while prompting for non-read-only tools |
| `-CodexGithubMcpApprovalMode` | `writes` | Let GitHub MCP reads run while prompting for writes |
| `-CodexSerenaMcpApprovalMode` | `writes` | Let Serena read/navigation tools run while prompting for writes |
| `-CodexPlaywrightMcpApprovalMode` | `prompt` | Keep browser automation MCP tools interactive |
| `-CodexPruneDisabledOptionalMcp` | `$true` | Remove managed optional MCP servers when their enable flag is off |
| `-CodexProfilesEnabled` | `$true` | Install the `routine`, `lean`, `deep`, and `firstboot-dev` CLI profiles |
| `-CodexLeanProfileModel` | `gpt-6-luna` | Faster model for token-conscious Codex work |
| `-CodexLeanProfileReasoningEffort` | `medium` | Medium reasoning for bounded exploration, docs, and test execution |
| `-CodexLeanProfileVerbosity` | `low` | Concise output for the lean profile |
| `-CodexDeepProfileModel` | `gpt-6.2-sol` | Model for high-reasoning work |
| `-CodexDeepProfileReasoningEffort` | `high` | High reasoning reserved for explicit deep work |
| `-CodexDeepProfileVerbosity` | `medium` | More detail for explicit deep work |
| `-CodexCustomAgentsEnabled` | `$true` | Create curated Codex custom agents |
| `-CodexCustomAgents` | explorer/reviewer/docs/tester/architect/curator defaults | Custom agent allowlist written to `~\.codex\agents`; add researcher explicitly only when needed |
| `-CodexAgentTeamworkSkillEnabled` | `$true` | Install the repo-managed `codex-agent-teamwork` skill |
| `-CodexGlobalAgentsGuidanceEnabled` | `$true` | Write the managed global AGENTS.md teamwork hint |
| `-CodexUpdateEnabled` | off | Update the global Codex CLI package during the Codex module run |
| `-CodexTimesFmSkillEnabled` | off | Enable Google Research TimesFM forecasting skill for Codex |
| `-CodexTimesFmSkillRepo` | `https://github.com/google-research/timesfm.git` | Source repo for the TimesFM skill |
| `-CodexTimesFmSkillPath` | `timesfm-forecasting` | Skill directory inside the TimesFM repo |
| `-MlPythonVersion` | `3.12` | Python version used for the ML virtual environment |
| `-MlEnvironmentPath` | `~\.virtualenvs\firstboot-ml` | Reusable ML virtual environment path |
| `-MlPythonPackages` | NumPy/pandas/sklearn/Jupyter defaults | Comma-separated ML package allowlist installed with `uv pip` |
| `-MlTimesFmEnabled` | off | Install TimesFM runtime into the ML virtual environment |
| `-MlTimesFmBackend` | `torch-cpu` | TimesFM backend: `torch-cpu`, `torch-auto`, `torch-cuda121`, `torch-default`, or `flax` |

## Re-running provisioning

Arch's `base` role performs a full system upgrade. Homebrew and WinGet steps
install missing packages. Upgrade installed packages selectively with
`brew upgrade <formula-or-cask>` or `winget upgrade --id <package-id> --exact`.
Use the selected runtime manager for installed Node.js or Python versions.

Development Python and the ML environment have separate version settings.
The ML environment defaults to Python 3.12 for its wheel ecosystem. Use a new
environment path when changing its interpreter or testing a different PyTorch backend.

Neovim keeps existing non-Git configuration and state by default. Choose the
cleanup option when intentionally replacing it. Dotfile deployments back up
changed files on macOS, and Claude settings are seeded only on first setup.

## License

MIT
