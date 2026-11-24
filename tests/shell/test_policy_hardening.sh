#!/usr/bin/env bash
# shellcheck disable=SC2016
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

require_contains() {
  local file="$1"
  local needle="$2"
  local message="$3"

  if ! grep -Fq -- "$needle" "$repo_root/$file"; then
    printf 'FAIL: %s\nMissing in %s: %s\n' "$message" "$file" "$needle" >&2
    exit 1
  fi
}

require_not_contains() {
  local file="$1"
  local needle="$2"
  local message="$3"

  if grep -Fq -- "$needle" "$repo_root/$file"; then
    printf 'FAIL: %s\nUnexpected in %s: %s\n' "$message" "$file" "$needle" >&2
    exit 1
  fi
}

require_contains "group_vars/all.yml" "neovim_force_cleanup: false" \
  "Neovim cleanup must be opt-in by default."
require_contains "macos/bootstrap.sh" 'FORCE_NEOVIM_CLEANUP="${FORCE_NEOVIM_CLEANUP:-0}"' \
  "macOS Neovim cleanup must be opt-in by default."
require_contains "windows/bootstrap.ps1" '[bool]$ForceNeovimCleanup = $false' \
  "Windows Neovim cleanup must be opt-in by default."

require_not_contains "roles/claude/files/settings.json" '"Read(**)"' \
  "Claude must not globally bypass file-read prompts."
require_not_contains "roles/claude/files/settings.json" '"Bash(node:*)"' \
  "Claude must not auto-approve arbitrary Node execution."
require_not_contains "roles/claude/files/settings.json" '"Bash(npm:*)"' \
  "Claude must not auto-approve arbitrary npm execution."
require_contains "roles/claude/tasks/main.yml" "no_log: true" \
  "Claude GitHub token handling must be redacted from Ansible logs."
require_contains "roles/claude/tasks/main.yml" "Remove Claude MCP — github with inline token" \
  "Linux Claude recipe must remove legacy GitHub MCP entries with inline tokens."
for recipe in roles/claude/tasks/main.yml macos/modules/claude.sh windows/modules/claude.ps1; do
  require_contains "$recipe" '"url":"https://api.githubcopilot.com/mcp/"' \
    "Claude must use the official remote GitHub MCP for new entries."
  require_contains "$recipe" '"Authorization":"Bearer ${GITHUB_PERSONAL_ACCESS_TOKEN}"' \
    "Claude must use a runtime GitHub token placeholder."
done
require_contains "roles/claude/tasks/main.yml" "expand_argument_vars: false" \
  "Ansible must pass the GitHub runtime token placeholder literally."
require_not_contains "roles/claude/tasks/main.yml" 'GITHUB_PERSONAL_ACCESS_TOKEN: "{{ github_token }}"' \
  "Linux Claude recipe must not pass PAT values into MCP config."
require_not_contains "roles/claude/tasks/main.yml" '"GITHUB_PERSONAL_ACCESS_TOKEN":"${GITHUB_PERSONAL_ACCESS_TOKEN:-}"' \
  "Linux Claude recipe must not configure an always-empty fallback token."
require_not_contains "macos/modules/claude.sh" 'GITHUB_PERSONAL_ACCESS_TOKEN=$GITHUB_TOKEN' \
  "macOS Claude recipe must not write PAT values into MCP config."
require_not_contains "windows/modules/claude.ps1" 'GITHUB_PERSONAL_ACCESS_TOKEN=$GithubToken' \
  "Windows Claude recipe must not write PAT values into MCP config."
require_not_contains "macos/modules/codex.sh" 'export "$CODEX_GITHUB_TOKEN_ENV_VAR=$GITHUB_TOKEN"' \
  "macOS Codex recipe must not export legacy GitHub token values into MCP setup."
require_not_contains "windows/modules/codex.ps1" '[System.Environment]::SetEnvironmentVariable($CodexGithubTokenEnvVar, $GithubToken' \
  "Windows Codex recipe must not persist legacy GitHub token values."
require_not_contains "windows/modules/codex.ps1" 'Set-Item -Path "Env:\$CodexGithubTokenEnvVar" -Value $GithubToken' \
  "Windows Codex recipe must not copy legacy GitHub token values into process env."

require_contains "roles/codex/tasks/main.yml" "Remove misplaced Codex top-level settings from Codex-owned tables" \
  "Linux Codex recipe must clean invalid top-level keys from Codex-owned tables."
require_contains "macos/modules/codex.sh" "remove_codex_misplaced_top_level_settings" \
  "macOS Codex recipe must clean invalid top-level keys from Codex-owned tables."
require_contains "windows/modules/codex.ps1" "Remove-CodexMisplacedTopLevelSettings" \
  "Windows Codex recipe must clean invalid top-level keys from Codex-owned tables."
require_contains "roles/codex/tasks/main.yml" "Remove incompatible Codex fetch MCP dependency resolution" \
  "Linux Codex recipe must migrate fetch away from incompatible MCP 2.x resolution."
require_contains "roles/codex/tasks/main.yml" "codex mcp add fetch -- uvx --with 'mcp<2' mcp-server-fetch" \
  "Linux Codex fetch MCP must constrain the incompatible MCP SDK major version."
require_contains "macos/modules/codex.sh" "remove_codex_incompatible_fetch_mcp" \
  "macOS Codex recipe must migrate fetch away from incompatible MCP 2.x resolution."
require_contains "macos/modules/codex.sh" "codex mcp add fetch -- uvx --with 'mcp<2' mcp-server-fetch" \
  "macOS Codex fetch MCP must constrain the incompatible MCP SDK major version."
require_contains "windows/modules/codex.ps1" "Remove-CodexIncompatibleFetchMcp" \
  "Windows Codex recipe must migrate fetch away from incompatible MCP 2.x resolution."
require_contains "windows/modules/codex.ps1" "codex mcp add fetch -- uvx --with 'mcp<2' mcp-server-fetch" \
  "Windows Codex fetch MCP must constrain the incompatible MCP SDK major version."

require_contains "roles/codex/tasks/main.yml" 'src: default.rules' \
  "Linux Codex role must install its reviewed rules baseline."
require_contains "roles/codex/tasks/main.yml" 'codex_reset_rules | default(false)' \
  "Linux Codex rule reset must be opt-in."
require_not_contains "roles/codex/files/default.rules" 'pattern = ["git"],' \
  "Codex must not allow every git command outside the sandbox."
require_not_contains "macos/modules/codex.sh" "ensure_codex_prefix_rule '[\"git\"]'" \
  "macOS Codex must not allow every git command outside the sandbox."
require_not_contains "windows/modules/codex.ps1" "Add-CodexPrefixRuleIfMissing '[\"git\"]'" \
  "Windows Codex must not allow every git command outside the sandbox."

# Runtime command decisions and rule preservation are exercised by
# test_codex_rules.sh, test_codex_platform_rules.py and the preferences tests.
require_not_contains "macos/modules/codex.sh" \
  'upsert_codex_table_setting agents max_threads "$CODEX_AGENTS_MAX_THREADS"' \
  "macOS Codex recipe must not write legacy agents.max_threads."
require_not_contains "windows/modules/codex.ps1" \
  "Set-CodexTableSetting 'agents' 'max_threads' \$CodexAgentsMaxThreads" \
  "Windows Codex recipe must not write legacy agents.max_threads."
require_not_contains "README.md" "codex_agents_max_threads" \
  "Linux README must not document removed Codex agents setting."

require_not_contains "roles/codex/tasks/main.yml" '(?ms)^\[agents\]' \
  "Codex agents cleanup regex must not use dotall across TOML tables."
require_not_contains "macos/modules/codex.sh" '(?ms)^\[agents\]' \
  "macOS agents cleanup regex must not use dotall across TOML tables."
require_not_contains "windows/modules/codex.ps1" '(?ms)^\[agents\]' \
  "Windows agents cleanup regex must not use dotall across TOML tables."
printf 'policy hardening tests passed\n'
