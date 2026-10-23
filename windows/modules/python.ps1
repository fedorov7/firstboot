Write-Step "Setting up Python via uv..."

Install-WingetPackage -Id 'astral-sh.uv' -Name 'uv'
Install-WingetPackage -Id 'astral-sh.ruff' -Name 'ruff'

Refresh-Path

if (Test-CommandExists uv) {
    # Install Python 3.12
    $pyVersions = uv python list --installed 2>&1
    if ($pyVersions -notmatch '3\.12') {
        Write-Step "Installing Python 3.12 via uv..."
        uv python install 3.12
        Write-Ok "Python 3.12 installed"
    } else {
        Write-Skip "Python 3.12 already installed"
    }

    # Install global tools
    # ty is available for project pilots; existing type-checker/LSP choices stay intact.
    $uvTools = @('pyright', 'mypy', 'ty', 'black', 'pytest', 'pre-commit', 'tox', 'nox', 'ipython')
    foreach ($tool in $uvTools) {
        if (-not (Test-CommandExists $tool)) {
            Write-Step "Installing $tool via uv tool..."
            uv tool install $tool
            Write-Ok "$tool installed"
        } else {
            Write-Skip "$tool already available"
        }
    }

    # uv tools live outside Python's directory; expose their commands in new shells.
    uv tool update-shell
    if ($LASTEXITCODE -ne 0) { throw 'Failed to configure the uv tool executable directory in PATH' }
    Refresh-Path
} else {
    Write-Warn "uv not found in PATH after install — restart shell and re-run"
}
