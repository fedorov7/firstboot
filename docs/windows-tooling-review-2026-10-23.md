# Windows tooling review — 2026-10-23

Scope: Windows firstboot configuration and this workstation's user configuration.
This is a configuration review, not a claim that every installed executable or
project dependency was upgraded. Linux/macOS provisioning and application
repositories were not modified. Existing Codex autonomy is authoritative.

## Applied changes

| Area | Change | Local application |
| --- | --- | --- |
| PowerShell | Keep the 7.6.6/7.6.7 update-banner workaround in provisioning for affected machines | Upgraded to 7.6.8 with elevated MSI; full interactive startup passed without the workaround, then the original environment value was restored |
| PSReadLine | Stable minimum 2.4.5; remove `-AllowPrerelease` from provisioning | Bundled 2.4.5 already satisfies this |
| Oh My Posh | Theme schema v4; segment `properties` becomes `options`, preserving appearance | Applied with a timestamped backup; prompt rendering passed |
| Rust utilities | Stop installing dormant Cargo Watch on new Windows setups; Bacon and Watchexec are already in the provisioning list | Existing binaries/scripts are retained |
| Python tools | Add ty alongside Pyright/mypy; configure the uv tool executable directory in user PATH | ty 0.0.91 installed; missing PATH entry repaired with a backup; command resolution verified in a fresh interactive shell |
| Claude | Use native `Anthropic.ClaudeCode` WinGet package for fresh installs; preserve an existing CLI and `settings.json`, including model and permissions | Existing local npm installation/settings retained; no migration needed for this fix |
| Codex | Correct Windows README defaults and remove the obsolete private-desktop parameter | Current user config retained: `gpt-6.1-sol`, `xhigh`, `workspace-write`, `on-request`, reviewer `user`, Windows sandbox `elevated` |

PowerShell application-error events recorded `0x80131623` in ConsoleHost on
7.6.6. The symptom matches the upstream update-notification failure, which
occurs before profiles load. `-NoLogo` bypasses that startup path, so testing
only with that flag is insufficient. See the [upstream issue](https://github.com/PowerShell/PowerShell/issues/28235)
and [notification environment variable documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_update_notifications?view=powershell-7.6).

[PowerShell 7.6.8](https://github.com/PowerShell/PowerShell/releases/tag/v7.6.8),
released October 22, removes update notifications. Its official x64 MSI was
downloaded and verified against the published SHA256 and Microsoft signature.
The first installation rolled back: error 1730 (administrator rights required when
removing the previous installation), final MSI code 1603. Some files were also
in use. A subsequent elevated installation succeeded with MSI result 0.
Installed PowerShell is now **7.6.8**. A fresh interactive process loaded the
profile and ran commands with `POWERSHELL_UPDATECHECK` unset, exiting with code 0.
The temporary user environment override was then restored to its original value.

The installer is `%TEMP%\PowerShell-7.6.8-win-x64.msi`; the successful log is
`%TEMP%\firstboot-powershell-7.6.8-elevated-install.log`. Already running shells
remain on their loaded version; open a new shell to use 7.6.8. Restart Windows
Terminal to inherit the updated user PATH. On affected older installations,
setting the workaround inside `$PROFILE` would be too late. The variable does
not control Microsoft Update.

Theme migration follows the current [Oh My Posh schema](https://ohmyposh.dev/docs/configuration/general).
The stable PSReadLine baseline follows its [release list](https://github.com/PowerShell/PSReadLine/releases).
The [Cargo Watch maintainer](https://github.com/watchexec/cargo-watch/releases)
announced the final release and recommends Bacon for development loops.

## Reviewed configuration retained

| Tool group | Observed state / decision |
| --- | --- |
| Shell integrations | Oh My Posh 29.9.1, zoxide 0.9.9, PSReadLine 2.4.5; retain HistoryAndPlugin, ListView, PSFzf bindings and guarded integrations |
| Git, SSH, CLI | Git 2.53.0.windows.2, delta 0.19.1, difftastic 0.67.0; preserve existing diff/pager, merge, rebase and SSH choices. Base/CLI modules mostly install tools without additional config |
| Node/fnm | fnm 1.39.0, interactive default Node 24.15.0; keep `lts-latest` and `--use-on-cd`. A separate system Node 25.8.1 remains visible without profile initialization; do not remove it automatically |
| Python | uv 0.11.0, Ruff 0.15.7, Python 3.12.10, ty 0.0.91; retain project-specific formatter/type-checker rules, Python pins and lockfiles |
| Rust | Cargo 1.94.0, rustup 1.29.0; retain stable, rust-analyzer, clippy, rustfmt and nextest's locked installation |
| C++ | CMake 4.2.3, Ninja 1.12.1; retain MSVC/LLVM/vcpkg configuration. Toolchain upgrades need builds of the consuming projects |
| Neovim/Lua | Neovim 0.11.6 with an AstroNvim v6 configuration satisfies its Neovim version requirement; retain editor config and plugin lock state. Lua module installs tools without imposing project configuration |
| ML/Jupyter | Keep Python 3.12 and current environments; no mass package upgrades or project lockfile changes |
| Codex/Claude | Retain local permission choices, MCP configuration and installed agents. Fresh Claude provisioning uses the native package; existing installations are preserved |
| Windows/WSL/embedded/security | Reviewed provisioning defaults; optional modules remain opt-in. No distribution/device/storage changes or new global restrictions. Their runtime environments were not comprehensively revalidated |

The retained Node channel follows [Node's LTS policy](https://nodejs.org/en/about/previous-releases).
The AstroNvim version check follows its [requirements](https://docs.astronvim.com/).
Observed versions are a snapshot, not an assertion that each is the latest patch.

## Useful developments and adoption decisions

1. **uv dependency cooldowns — consider per project.** A project setting such as
   `[tool.uv]` with `exclude-newer = "1 week"` avoids resolving very recently
   published registry packages. It also delays urgent fixes unless deliberately
   overridden. Use in production repositories after agreeing the update policy;
   do not impose it globally on every `uvx`/MCP invocation.
   [Documentation](https://docs.astral.sh/uv/concepts/resolution/#dependency-cooldowns).
2. **Astral ty — pilot alongside current checks.** Try `uvx ty check` on a bounded
   Python project and compare diagnostics and runtime with Pyright/mypy. Rule
   mappings and suppressions differ, so replacement requires evidence. ty is now
   installed as an optional CLI; no mandatory check or duplicate LSP was added.
   [Migration guide](https://docs.astral.sh/ty/coming-from-mypy-or-pyright/).
3. **Bacon — use the existing Rust workflow.** Its check/clippy/test jobs provide
   a useful feedback loop. Prefer it for new Rust work instead of adding Cargo
   Watch. Existing scripts using Cargo Watch continue to work.
   [Bacon documentation](https://github.com/Canop/bacon).
4. **Native Claude Code on Windows — adopted for fresh provisioning.** The
   vendor supports native Windows and WinGet; npm remains an alternative.
   Firstboot uses the existing WinGet installation helper for the native package
   and verifies command discovery before continuing. WinGet installations need
   `winget upgrade --id Anthropic.ClaudeCode --exact` for updates; the vendor's
   separate native installer supports automatic updates. Existing local install,
   MCP and permissions were retained. Without Node/npx, CLI/settings setup
   succeeds and MCP/plugin setup is deferred with a clear message.
   [Current setup documentation](https://code.claude.com/docs/en/setup).

## Validation and limits

- Windows PowerShell scripts parsed without syntax errors.
- Existing shell-profile-path, Rust cargo-tool, Claude opt-in and Codex local
  preference tests passed, plus new native Claude installation tests covering
  existing/fresh/unavailable CLI behavior. An isolated runtime check verified that Claude
  preserves existing settings byte-for-byte and creates settings on fresh setup.
- Oh My Posh JSON parsed and rendered with the installed executable.
- Fresh interactive PowerShell 7.6.8 with the normal banner and user profile
  executed `ty --version` and a sentinel command, then exited with code 0;
  `POWERSHELL_UPDATECHECK` was unset during this check.
- Full bootstrap was not rerun: it installs unrelated tools and can update
  vcpkg, editor repositories and environments. No application builds were run.
- No new Codex approval restrictions were introduced.
- `git diff --check` passed. Gitleaks was not available on PATH, so its secret
  scan was not run.
