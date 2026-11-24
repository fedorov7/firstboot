Write-Step "Setting up Neovim..."

Install-WingetPackage -Id 'Neovim.Neovim' -Name 'Neovim'

$nvimConfig = Join-Path $env:LOCALAPPDATA 'nvim'
$nvimCleanupPaths = @(
    $nvimConfig
    (Join-Path $env:LOCALAPPDATA 'nvim-data')
    (Join-Path $env:LOCALAPPDATA 'nvim-state')
    (Join-Path $env:TEMP 'nvim')
)
if ($ForceNeovimCleanup) {
    foreach ($path in $nvimCleanupPaths) {
        if (Test-Path $path) {
            Remove-Item -LiteralPath $path -Recurse -Force
            Write-Ok "Removed stale Neovim path: $path"
        }
    }
}

if (-not (Test-Path $nvimConfig)) {
    Write-Step "Cloning AstroNvim config..."
    git clone $AstroNvimRepo $nvimConfig
    if ($LASTEXITCODE -ne 0) { throw "AstroNvim clone failed with exit code $LASTEXITCODE" }
    Write-Ok "AstroNvim config cloned to $nvimConfig"
} elseif (Test-Path (Join-Path $nvimConfig '.git')) {
    Write-Step "Updating AstroNvim config..."
    git -C $nvimConfig pull --ff-only
    if ($LASTEXITCODE -ne 0) { throw "AstroNvim update failed with exit code $LASTEXITCODE" }
    Write-Ok "AstroNvim config updated"
} else {
    Write-Warn "$nvimConfig exists but is not a git repo — skipping"
}
