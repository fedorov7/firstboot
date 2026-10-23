$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$source = Get-Content (Join-Path $repoRoot 'windows/modules/claude.ps1') -Raw
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($source, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count) { throw $parseErrors[0] }

# Exercise the actual installation preamble without running MCP/plugin mutations.
$settingsAssignment = $ast.EndBlock.Statements | Where-Object {
    $_ -is [System.Management.Automation.Language.AssignmentStatementAst] -and
    $_.Left.Extent.Text -eq '$claudeDir'
} | Select-Object -First 1
if (-not $settingsAssignment) { throw 'Claude settings boundary not found' }
$installBlock = [scriptblock]::Create($source.Substring(0, $settingsAssignment.Extent.StartOffset))

function Write-Step { param($Message) }
function Write-Skip { param($Message) }
function Write-Ok { param($Message) }
function Write-Warn { param($Message) throw "Unexpected warning: $Message" }
function Initialize-Fnm { throw 'CLI installation must not require Node' }
function Test-CommandExists { param($Command) return $Command -eq 'claude' -and $script:claudeAvailable }
function Install-WingetPackage {
    param($Id, $Name)
    if ($Id -ne 'Anthropic.ClaudeCode') { throw "Unexpected package: $Id" }
    $script:installCount++
}
function Refresh-Path {
    $script:refreshCount++
    $script:claudeAvailable = $script:installationSucceeds
}

$script:claudeAvailable = $true
$script:installCount = 0
$script:refreshCount = 0
$script:installationSucceeds = $true
& $installBlock
if ($script:installCount -or $script:refreshCount) { throw 'Existing CLI should be preserved without reinstalling or requiring npm' }

$script:claudeAvailable = $false
& $installBlock
if ($script:installCount -ne 1 -or $script:refreshCount -ne 1 -or -not $script:claudeAvailable) {
    throw 'Fresh native installation must refresh PATH and discover the CLI'
}

$script:claudeAvailable = $false
$script:installationSucceeds = $false
$failureMessage = ''
try { & $installBlock } catch { $failureMessage = $_.Exception.Message }
if ($failureMessage -notmatch 'Claude CLI not found after installation') {
    throw 'An unavailable CLI must stop setup before settings or MCP mutations'
}

Write-Host 'Claude native installation tests passed'
