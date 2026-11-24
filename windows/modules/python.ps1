Write-Step "Setting up Python via uv..."

Install-WingetPackage -Id 'astral-sh.uv' -Name 'uv'
Install-WingetPackage -Id 'astral-sh.ruff' -Name 'ruff'

Refresh-Path

if (Test-CommandExists uv) {
    Write-Step "Ensuring Python $PythonVersion via uv..."
    uv python install $PythonVersion
    if ($LASTEXITCODE -ne 0) {
        throw "uv python install $PythonVersion returned exit code $LASTEXITCODE"
    }

    # Install global tools
    # ty is available for project pilots; existing type-checker/LSP choices stay intact.
    $uvTools = @('pyright', 'mypy', 'ty', 'black', 'pytest', 'pre-commit', 'tox', 'nox', 'ipython')
    foreach ($tool in $uvTools) {
        if (-not (Test-CommandExists $tool)) {
            Write-Step "Installing $tool via uv tool..."
            uv tool install $tool
            if ($LASTEXITCODE -ne 0) { throw "uv tool install $tool returned exit code $LASTEXITCODE" }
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
