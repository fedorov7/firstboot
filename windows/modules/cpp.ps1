Write-Step "Setting up C++ toolchain..."

# Check VS Build Tools
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $vswhere) {
    $vsInstalls = & $vswhere -products * -requires Microsoft.VisualStudio.Workload.VCTools -format json | ConvertFrom-Json
    if ($vsInstalls.Count -gt 0) {
        Write-Ok "VS Build Tools found: $($vsInstalls[0].installationPath)"
    } else {
        Write-Warn "VS Build Tools installed but C++ workload not found. Install 'Desktop development with C++' workload."
    }
} else {
    Write-Warn "Visual Studio Installer not found — VS Build Tools may not be installed"
}

# Build system tools
Install-WingetPackage -Id 'Kitware.CMake' -Name 'CMake'
Install-WingetPackage -Id 'Ninja-build.Ninja' -Name 'Ninja'
Install-WingetPackage -Id 'LLVM.LLVM' -Name 'LLVM (clang, clangd, clang-format)'
Install-WingetPackage -Id 'mesonbuild.meson' -Name 'Meson'
Install-WingetPackage -Id 'Cppcheck.Cppcheck' -Name 'Cppcheck'
Install-WingetPackage -Id 'DimitriVanHeesch.Doxygen' -Name 'Doxygen'
Install-WingetPackage -Id 'Graphviz.Graphviz' -Name 'Graphviz'
Install-WingetPackage -Id 'Ccache.Ccache' -Name 'Ccache'

# Debugging tools
Install-WingetPackage -Id 'Microsoft.WinDbg' -Name 'WinDbg'
Install-WingetPackage -Id 'Microsoft.Sysinternals.Suite' -Name 'Sysinternals Suite'

# vcpkg
$vcpkgRoot = Join-Path $env:USERPROFILE 'vcpkg'
if (-not (Test-Path (Join-Path $vcpkgRoot '.git'))) {
    Write-Step "Cloning vcpkg..."
    git clone https://github.com/microsoft/vcpkg.git $vcpkgRoot
    if ($LASTEXITCODE -ne 0) { throw "vcpkg clone failed with exit code $LASTEXITCODE" }
} else {
    Write-Step "Updating vcpkg ports..."
    git -C $vcpkgRoot pull --ff-only
    if ($LASTEXITCODE -ne 0) { throw "vcpkg update failed with exit code $LASTEXITCODE" }
}

# A prior clone or update can succeed even if the bootstrap step failed.
if (-not (Test-Path (Join-Path $vcpkgRoot 'vcpkg.exe'))) {
    Write-Step "Bootstrapping vcpkg..."
    & (Join-Path $vcpkgRoot 'bootstrap-vcpkg.bat') -disableMetrics
    if ($LASTEXITCODE -ne 0) { throw "vcpkg bootstrap failed with exit code $LASTEXITCODE" }
}
Write-Ok "vcpkg available at $vcpkgRoot"

# Set VCPKG_ROOT if not set
if (-not $env:VCPKG_ROOT) {
    [System.Environment]::SetEnvironmentVariable('VCPKG_ROOT', $vcpkgRoot, 'User')
    $env:VCPKG_ROOT = $vcpkgRoot
    Write-Ok "VCPKG_ROOT set to $vcpkgRoot"
}
