$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$source = Get-Content (Join-Path $repoRoot 'windows/modules/codex.ps1') -Raw
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($source, [ref]$tokens, [ref]$errors)
if ($errors) { throw ($errors | Out-String) }
foreach ($node in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) {
    Invoke-Expression $node.Extent.Text
}
function Write-Step {}
function Write-Ok {}
function Write-Skip {}

$temp = Join-Path ([IO.Path]::GetTempPath()) ('codex-preferences-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $temp | Out-Null
try {
    $script:ConfigToml = Join-Path $temp 'config.toml'
    $original = @'
model = "gpt-6-astra"
approval_policy = "never"
default_permissions = ":workspace"
[apps._default]
default_tools_approval_mode = "auto"
destructive_enabled = true
[windows]
sandbox = "elevated"
[agents]
max_concurrent_threads_per_session = 3
[mcp_servers.fetch]
enabled = true
default_tools_approval_mode = "auto"
'@
    $script:CodexExplicitParameters = @{}
    foreach ($newline in @("`n", "`r`n")) {
        $original = ($original -replace '\r?\n', $newline)
        $legacy = $original.Replace('[windows]', "[windows]${newline}sandbox_private_desktop = true")
        Set-Content $script:ConfigToml $legacy -NoNewline
        Set-CodexUserDefaults
        if ((Get-Content $script:ConfigToml -Raw) -cne $original) { throw 'Rerun changed existing user preferences' }
        Set-CodexUserDefaults
        if ((Get-Content $script:ConfigToml -Raw) -cne $original) { throw 'Migration is not idempotent' }
    }

    $script:CodexDefaultRules = Join-Path $temp 'default.rules'
    $rules = 'prefix_rule(pattern = ["custom-tool"], decision = "allow")'
    Set-Content $script:CodexDefaultRules $rules -NoNewline
    $rulesGuard = $ast.EndBlock.Statements | Where-Object {
        $_ -is [System.Management.Automation.Language.IfStatementAst] -and
        $_.Extent.Text.Contains('Initialize-CodexDefaultRules')
    }
    if (-not $rulesGuard) { throw 'Existing rules must be guarded against replacement' }
    Invoke-Expression $rulesGuard.Extent.Text
    if ((Get-Content $script:CodexDefaultRules -Raw) -cne $rules) { throw 'Existing command rules changed' }

    foreach ($statement in $ast.EndBlock.Statements) {
        $text = $statement.Extent.Text
        if ($text.StartsWith('$configureMcpServers =') -or
            ($statement -is [System.Management.Automation.Language.IfStatementAst] -and
             ($text.StartsWith('if ($configureMcpServers)') -or $text.Contains('Set-CodexMcpSetting')))) {
            Invoke-Expression $text
        }
    }
    if ((Get-Content $script:ConfigToml -Raw) -cne $original) { throw 'Rerun changed MCP configuration' }

    $script:CodexExplicitParameters = @{ CodexModel = 'gpt-6.1-sol' }
    $CodexModel = 'gpt-6.1-sol'
    Set-CodexUserDefaults
    $updated = Get-Content $script:ConfigToml -Raw
    if ($updated -notmatch 'model = "gpt-6.1-sol"' -or $updated -match 'sandbox_mode' -or $updated -notmatch 'approval_policy = "never"') {
        throw 'Explicit model override changed permissions or failed to apply'
    }

    $codexDir = $temp
    $script:RepoRoot = $repoRoot
    $CodexProfilesEnabled = $true
    $CodexLeanProfileModel = 'gpt-6-luna'
    $CodexLeanProfileReasoningEffort = 'high'
    $CodexLeanProfileVerbosity = 'low'
    $CodexDeepProfileModel = 'gpt-6.1-sol'
    $CodexDeepProfileReasoningEffort = 'high'
    $CodexDeepProfileVerbosity = 'medium'
    Set-CodexProfileFiles
    foreach ($name in 'lean', 'deep', 'routine') {
        $profile = Get-Content (Join-Path $temp "$name.config.toml") -Raw
        if ($profile -match 'sandbox|approval|apps\.|mcp_servers|web_search|service_tier') { throw "$name profile overrides user autonomy or tools" }
        if (-not (Test-CodexConfigContent $profile)) { throw "$name profile is invalid TOML" }
    }
    $routine = Get-Content (Join-Path $temp 'routine.config.toml') -Raw
    if ($routine -notmatch 'model_reasoning_effort = "medium"' -or $routine -notmatch 'model = "gpt-6.1-sol"') {
        throw 'Routine profile must use the configured model with medium reasoning'
    }
    $presetsPath = Join-Path $temp 'firstboot-dev.config.toml'
    $sourcePresets = Join-Path $repoRoot 'codex/firstboot-dev.config.toml'
    if ((Get-Content -LiteralPath $presetsPath -Raw) -cne (Get-Content -LiteralPath $sourcePresets -Raw)) {
        throw 'Development presets differ from the shared profile'
    }
    if ((Get-Content $script:ConfigToml -Raw) -cne $updated) { throw 'Provisioning profiles changed the base config' }
    $CodexProfilesEnabled = $false
    Set-CodexProfileFiles
    if (Test-Path -LiteralPath $presetsPath) { throw 'Disabled profiles left the presets file installed' }
    if (Test-Path -LiteralPath (Join-Path $temp 'routine.config.toml')) { throw 'Disabled profiles left the routine profile installed' }

    $bootstrapAst = [System.Management.Automation.Language.Parser]::ParseFile(
        (Join-Path $repoRoot 'windows/bootstrap.ps1'), [ref]$tokens, [ref]$errors)
    if ($errors) { throw ($errors | Out-String) }
    foreach ($parameter in $bootstrapAst.ParamBlock.Parameters) {
        $name = $parameter.Name.VariablePath.UserPath
        if ($name -like 'Codex*' -and $parameter.DefaultValue) {
            Set-Variable -Name $name -Value $parameter.DefaultValue.SafeGetValue()
        }
    }
    $script:ConfigToml = Join-Path $temp 'fresh.toml'
    $script:CodexExplicitParameters = @{}
    Set-CodexUserDefaults
    $fresh = Get-Content $script:ConfigToml -Raw
    if ($fresh -match 'sandbox_private_desktop') { throw 'Fresh config includes removed Windows setting' }
    if (-not (Test-CodexConfigContent $fresh) -or $fresh -notmatch 'model = "gpt-6.2-sol"' -or
        $fresh -notmatch 'approval_policy = "on-request"' -or $fresh -notmatch 'sandbox_mode = "workspace-write"') {
        throw 'Fresh installation defaults are invalid'
    }
    if ($fresh -notmatch '(?m)^model_post_turn_compact_threshold_percent = 80\r?$') {
        throw 'Fresh config must enable turn-end compaction at 80 percent'
    }
    $script:CodexExplicitParameters = @{ CodexPostTurnCompactThresholdPercent = 0 }
    $CodexPostTurnCompactThresholdPercent = 0
    Set-CodexUserDefaults
    $disabledCompaction = Get-Content $script:ConfigToml -Raw
    if ($disabledCompaction -cne $fresh.Replace('model_post_turn_compact_threshold_percent = 80', 'model_post_turn_compact_threshold_percent = 0')) {
        throw 'Explicit compaction override must preserve all other settings'
    }
    $script:CodexExplicitParameters = @{}
    $CodexPostTurnCompactThresholdPercent = 80
    foreach ($existingThreshold in @(0, 62)) {
        $custom = $disabledCompaction.Replace('model_post_turn_compact_threshold_percent = 0', "model_post_turn_compact_threshold_percent = $existingThreshold")
        Set-Content $script:ConfigToml $custom -NoNewline
        Set-CodexUserDefaults
        if ((Get-Content $script:ConfigToml -Raw) -cne $custom) { throw 'Rerun changed an existing compaction threshold' }
    }
    Write-Host 'Codex local preference preservation tests passed'
} finally {
    # Only this test's uniquely named temporary directory is removed.
    if ((Split-Path $temp -Leaf) -notlike 'codex-preferences-*') { throw 'Unexpected temporary path' }
    Remove-Item -LiteralPath $temp -Recurse -Force
}
