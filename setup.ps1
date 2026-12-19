<#
.SYNOPSIS
    Script to configure Dotfiles
.DESCRIPTION
    This script sets up configuration files from this Dotfiles repository. 
    It can also install fonts and use Winget to install applications. 
    This script can be only run in powershell 7+ and requires Administrative privilege to run
.NOTES
    Author: Deepak N A
.LINK
    https://github.com/Deep7k/windows-dotfiles/blob/master/README.md
.EXAMPLE
    .\setup.ps1 -WithFonts
    .\setup.ps1 -WithFonts -WithOptionalApps
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [switch]$WithFonts,

    [Parameter(Mandatory = $false)]
    [switch]$WithOptionalApps
)

# Check if powershell is running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Please run this script as an Administrator!" -ForegroundColor Red
    Exit 1
}

# Check the powershell version
$version = $PSVersionTable.PSVersion
if ($version.Major -ne 7) {
    Write-Host "This script requires PowerShell 7. The current version is $version." -ForegroundColor Red
    Exit 1
}

# Test internet availability
function Test-InternetConnection {
    try {
        Test-Connection -ComputerName www.google.com -Count 1 -ErrorAction Stop > $null
        return $true
    }
    catch {
        Write-Error "Internet connection is required but not available."
        return $false
    }
}

if (-not (Test-InternetConnection)) {
    return
}

# Install App Dependencies
Write-Host "Installing App Dependencies..."
try {
    winget install -e --accept-source-agreements --accept-package-agreements Microsoft.WindowsTerminal > $null
    winget install -e --accept-source-agreements --accept-package-agreements JanDeDobbeleer.OhMyPosh > $null
    winget install -e --accept-source-agreements --accept-package-agreements Notepad++.Notepad++ > $null
    winget install -e --accept-source-agreements --accept-package-agreements Neovim.Neovim > $null
}
catch {
    Write-Error "Failed to install dependencies. Error: $_"
}

# Optional Apps
if ($WithOptionalApps) {
    try {
        Write-Host "Installing Optional Apps..."
        winget import ".\optional-apps.json" `
            --accept-source-agreements `
            --accept-package-agreements `
            --ignore-versions
    }
    catch {
        Write-Error "Failed to install optional apps. Error: $_"
    }
}

# Install Fonts (Single Block)
if ($WithFonts) {

    [void][System.Reflection.Assembly]::LoadWithPartialName("System.Drawing")

    function Install-FontIfMissing {
        param (
            [string]$FontName,
            [string]$ZipUrl,
            [string]$ExtractPath,
            [string]$TtfPath
        )

        $fontFamilies = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name

        if ($fontFamilies -contains $FontName) {
            Write-Host "$FontName already installed."
            return
        }

        Write-Host "Installing $FontName..."
        Invoke-WebRequest -Uri $ZipUrl -OutFile "$ExtractPath.zip"

        Expand-Archive -Path "$ExtractPath.zip" `
            -DestinationPath $ExtractPath -Force

        $destination = (New-Object -ComObject Shell.Application).Namespace(0x14)

        Get-ChildItem -Path $TtfPath -Recurse -Filter "*.ttf" -Exclude "*NL*.ttf" |
            ForEach-Object {
                if (-not (Test-Path "C:\Windows\Fonts\$($_.Name)")) {
                    $destination.CopyHere($_.FullName, 0x10)
                }
            }

        Remove-Item $ExtractPath -Recurse -Force
        Remove-Item "$ExtractPath.zip" -Force
    }

    Install-FontIfMissing `
        "CaskaydiaCove NF" `
        "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/CascadiaCode.zip" `
        ".\CascadiaCode" `
        ".\CascadiaCode"

    Install-FontIfMissing `
        "JetBrains Mono" `
        "https://download.jetbrains.com/fonts/JetBrainsMono-2.304.zip" `
        ".\JetBrainsMono" `
        ".\JetBrainsMono\fonts\ttf"
}

Write-Host "Configuring Dotfiles..."

$wtSettingsPath = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$wtSettingsTarget = (Resolve-Path "$PSScriptRoot\windows-terminal-settings.json").Path
$powershellDirPath = Join-Path ([System.Environment]::GetFolderPath('MyDocuments')) 'Powershell'
$powershellDirTarget = (Resolve-Path "$PSScriptRoot\Powershell").Path
$gitconfigPath = "$env:USERPROFILE\.gitconfig"
$gitconfigTarget = (Resolve-Path "$PSScriptRoot\gitconfig").Path
$nvimPath = "$env:LOCALAPPDATA\nvim"
$nvimTarget = (Resolve-Path "$PSScriptRoot\nvim").Path
$notepadDataPath = "$env:APPDATA\Notepad++"
$notepadTarget = (Resolve-Path "$PSScriptRoot\Notepad++").Path

function BackupAndLink {
    param (
        [string]$path,
        [string]$target
    )

    if (Test-Path $path) {
        $timestamp = Get-Date -Format "yyyyMMddHHmmss"
        $backupName = "$path.old.$timestamp"
        Rename-Item -Path $path -NewName $backupName -Force
        Write-Host "Backup created: $backupName"
    }

    New-Item -ItemType SymbolicLink -Path $path -Target $target -Force > $null
    Write-Host "Symbolic link created: $path -> $target"
}

try {
    BackupAndLink $wtSettingsPath $wtSettingsTarget
    BackupAndLink $powershellDirPath $powershellDirTarget
    BackupAndLink $gitconfigPath $gitconfigTarget
    BackupAndLink $nvimPath $nvimTarget
}
catch {
    Write-Error "Unable to create symlinks. Error: $_"
}

# Backup and copy Notepad++
if (Test-Path $notepadDataPath) {
    Compress-Archive -Path $notepadDataPath `
        -DestinationPath "$env:APPDATA\Notepad++\ConfigBackup$(Get-Date -Format 'yyyyMMddHH')" `
        -CompressionLevel Fastest
}

Copy-Item -Path $notepadTarget -Destination $notepadDataPath -Recurse -Force

# Install PowerShell Modules
Write-Host "Installing PowerShell modules..."
try {
    Install-Module Terminal-Icons -Repository PSGallery -Force
    Install-Module posh-git -Repository PSGallery -Force
}
catch {
    Write-Error "Failed to install PowerShell modules. Error: $_"
}

# Configure Notepad ++
Compress-Archive -Path $notepadDataPath -DestinationPath $env:APPDATA\Notepad++\ConfigBackup$(Get-Date -Format "yyyyMMddHH") -CompressionLevel Fastest
Copy-Item -Path $notepadTarget -Destination $notepadDataPath -Force

# Configure git
do {
    $gitConfigChoice = Read-Host -prompt "Do you want to reconfigure git? [y/n]"
} until ($gitConfigChoice -match '^[yn]$')

if ($gitConfigChoice -eq 'y') {
    $gitEmail = Read-Host -prompt "Enter your git Email"
    $gitName = Read-Host -prompt "Enter your git Name"

    git config --global User.Name "$gitName"
    git config --global User.Email "$gitEmail"
    Write-Host "Git successfully reconfigured."
}

# Configure Notepad ++
Compress-Archive -Path $notepadDataPath -DestinationPath $env:APPDATA\Notepad++\ConfigBackup$(Get-Date -Format "yyyyMMddHH") -CompressionLevel Fastest
Copy-Item -Path $notepadTarget -Destination $notepadDataPath -Force

# Configure git
do {
    $gitConfigChoice = Read-Host -prompt "Do you want to reconfigure git? [y/n]"
} until ($gitConfigChoice -match '^[yn]$')

if ($gitConfigChoice -eq 'y') {
    $gitEmail = Read-Host -prompt "Enter your git Email"
    $gitName = Read-Host -prompt "Enter your git Name"

    git config --global User.Name "$gitName"
    git config --global User.Email "$gitEmail"
    Write-Host "Git successfully reconfigured."
}

Write-Host "Setup Complete. Please restart Windows Terminal for the changes to take effect."
