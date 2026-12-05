# Install Windows-side tools used by this Emacs configuration.
# Run from PowerShell; winget must be available.
param([switch]$IncludeOptional)

$ErrorActionPreference = 'Stop'

function Test-WingetAvailable {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'winget was not found. Install App Installer from Microsoft Store first.'
    }
}

function Install-WingetPackage {
    param([Parameter(Mandatory = $true)][string]$Id)

    $list = winget list --id $Id --exact --accept-source-agreements `
        --disable-interactivity 2>$null | Out-String
    if ($list -match [regex]::Escape($Id)) {
        Write-Host "SKIP    $Id (already installed)"
        return
    }

    Write-Host "INSTALL $Id"
    winget install --id $Id --exact --accept-package-agreements `
        --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Failed to install $Id (exit code $LASTEXITCODE)"
    }
}

$required = @(
    # Terminal and archive tools.
    '7zip.7zip'
    'Microsoft.WindowsTerminal'
    'Alacritty.Alacritty'

    # Command-line tools used by Ivy, Projectile and counsel-fzf.
    'Git.Git'
    'sharkdp.fd'
    'junegunn.fzf'
    'BurntSushi.ripgrep.GNU'
    'ajeetdsouza.zoxide'
    'gokcehan.lf'
    'ezwinports.make'

    # Markdown preview/export.
    'JohnMacFarlane.Pandoc'

    # Language runtimes.
    'OpenJS.NodeJS.22'
    'Python.Python.3.12'
    'Python.Launcher'
    'Python.PythonInstallManager'
    'GoLang.Go'
    'Rustlang.Rustup'
    'EclipseAdoptium.Temurin.11.JDK'

    # Build tools.
    'Kitware.CMake'
    'Ninja-build.Ninja'
    'LLVM.LLVM'
    'Ccache.Ccache'

    # Visual C++ runtime libraries required by many Windows binaries.
    'Microsoft.VCRedist.2015+.x64'
    'Microsoft.VCRedist.2015+.x86'
    'Microsoft.VCRedist.2010.x64'
    'Microsoft.VCRedist.2010.x86'
)

# Large or optional tools from the reference machine. Install with
# -IncludeOptional only if needed.
$optional = @(
    'Microsoft.VisualStudio.2022.Community'
    'TheQtCompanyLtd.QtCreator'
    'Nvidia.CUDA'
    'Nvidia.Nsight.Compute'
    'WiresharkFoundation.Wireshark'
    'Microsoft.WSL'
    'Microsoft.WinDbg'
    'Tencent.WorkBuddy'
)

Test-WingetAvailable

Write-Host '==> Installing required Windows tools'
foreach ($id in $required) {
    Install-WingetPackage -Id $id
}

if ($IncludeOptional) {
    Write-Host '==> Installing optional Windows tools'
    foreach ($id in $optional) {
        Install-WingetPackage -Id $id
    }
} else {
    Write-Host '==> Optional tools skipped; rerun with -IncludeOptional if needed.'
}

Write-Host '==> Done. Verify with: fd --version; pandoc --version; git --version'
