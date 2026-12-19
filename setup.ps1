<#
.SYNOPSIS
    Menu-driven script to configure Dotfiles
.DESCRIPTION
    Installs apps, fonts, PowerShell modules and links the configuration files
    from this Dotfiles repository. It can also verify and remove the setup.
    Run without parameters for the interactive menu, or pass -Action to run one
    step non-interactively.
    Requires PowerShell 7+ and Administrative privilege.
.NOTES
    Author: Deepak N A
.LINK
    https://github.com/Deep7k/windows-dotfiles
.EXAMPLE
    .\setup.ps1
    .\setup.ps1 -Action Install -WithFonts
    .\setup.ps1 -Action Verify
#>

#Requires -Version 7
#Requires -RunAsAdministrator

[CmdletBinding()]
param (
    [ValidateSet('Install', 'Verify', 'Remove', 'Help')]
    [string]$Action,

    [switch]$WithFonts,

    [switch]$WithOptionalApps
)

$RepoUrl = 'https://github.com/Deep7k/windows-dotfiles'

$Apps = @(
    'Microsoft.WindowsTerminal'
    'JanDeDobbeleer.OhMyPosh'
    'Notepad++.Notepad++'
    'Neovim.Neovim'
)

$Modules = @('Terminal-Icons', 'posh-git')

$Fonts = @(
    @{
        Name    = 'CaskaydiaCove NF'
        Url     = 'https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/CascadiaCode.zip'
        Folder  = 'CascadiaCode'
        TtfPath = '.'
    }
    @{
        Name    = 'JetBrains Mono'
        Url     = 'https://download.jetbrains.com/fonts/JetBrainsMono-2.304.zip'
        Folder  = 'JetBrainsMono'
        TtfPath = 'fonts\ttf'
    }
)

$Links = @(
    @{ Name = 'Windows Terminal settings'
       Path = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
       Target = Join-Path $PSScriptRoot 'windows-terminal-settings.json' }
    @{ Name = 'PowerShell profile folder'
       Path = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Powershell'
       Target = Join-Path $PSScriptRoot 'Powershell' }
    @{ Name = 'gitconfig'
       Path = "$env:USERPROFILE\.gitconfig"
       Target = Join-Path $PSScriptRoot 'gitconfig' }
    @{ Name = 'Neovim config'
       Path = "$env:LOCALAPPDATA\nvim"
       Target = Join-Path $PSScriptRoot 'nvim' }
)

$NotepadDataPath = "$env:APPDATA\Notepad++"
$NotepadSource = Join-Path $PSScriptRoot 'Notepad++'

# ---------------------------------------------------------------- UI helpers

function Show-Banner {
    Clear-Host
    Write-Host @'

     _       _    __ _ _
  __| | ___ | |_ / _(_) | ___  ___
 / _` |/ _ \| __| |_| | |/ _ \/ __|
| (_| | (_) | |_|  _| | |  __/\__ \
 \__,_|\___/ \__|_| |_|_|\___||___/
'@ -ForegroundColor Cyan
    Write-Host "   .dotfiles  -  $RepoUrl" -ForegroundColor DarkGray
    Write-Host
}

function Show-Menu {
    Write-Host '  1. Check and install'
    Write-Host '  2. Verify'
    Write-Host '  3. Remove'
    Write-Host '  4. Help'
    Write-Host '  5. Exit'
    Write-Host
}

function Write-Check {
    param ([bool]$Ok, [string]$Message)
    if ($Ok) {
        Write-Host '  [ OK ]    ' -ForegroundColor Green -NoNewline
    }
    else {
        Write-Host '  [MISSING] ' -ForegroundColor Red -NoNewline
    }
    Write-Host $Message
}

function Read-YesNo {
    param ([string]$Prompt, [bool]$Default = $false)
    $hint = if ($Default) { '[Y/n]' } else { '[y/N]' }
    do {
        $answer = (Read-Host "$Prompt $hint").Trim()
        if ($answer -eq '') { return $Default }
    } until ($answer -match '^[yn]$')
    return $answer -eq 'y'
}

# ------------------------------------------------------------ state helpers

function Test-AppInstalled {
    param ([string]$Id)
    winget list -e --id $Id --accept-source-agreements > $null 2>&1
    return $LASTEXITCODE -eq 0
}

function Test-ModuleInstalled {
    param ([string]$Name)
    return [bool](Get-Module -ListAvailable -Name $Name)
}

function Get-InstalledFontFamilies {
    [void][System.Reflection.Assembly]::LoadWithPartialName('System.Drawing')
    return (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
}

function Format-Path {
    param ([string]$Path)
    return [IO.Path]::GetFullPath($Path).TrimEnd('\')
}

function Get-LinkState {
    param ([string]$Path, [string]$Target)
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if (-not $item) { return 'Missing' }
    if ($item.LinkType -ne 'SymbolicLink') { return 'Exists' }
    $current = $item.Target | Select-Object -First 1
    if ($current -and (Format-Path $current) -ieq (Format-Path $Target)) { return 'Linked' }
    return 'WrongLink'
}

function Test-Internet {
    if (Test-Connection -TargetName github.com -TcpPort 443 -Count 1 -Quiet) { return $true }
    Write-Host 'Internet connection is required but not available.' -ForegroundColor Red
    return $false
}

# ------------------------------------------------------------------ install

function Install-Apps {
    Write-Host 'Apps' -ForegroundColor Yellow
    foreach ($id in $Apps) {
        if (Test-AppInstalled $id) {
            Write-Check $true "$id already installed"
            continue
        }
        Write-Host "  Installing $id..."
        winget install -e --accept-source-agreements --accept-package-agreements $id > $null
        Write-Check ($LASTEXITCODE -eq 0) $id
    }
}

function Install-OptionalApps {
    Write-Host 'Optional apps' -ForegroundColor Yellow
    winget import (Join-Path $PSScriptRoot 'optional-apps.json') `
        --accept-source-agreements --accept-package-agreements --ignore-versions
}

function Install-Fonts {
    Write-Host 'Fonts' -ForegroundColor Yellow
    $families = Get-InstalledFontFamilies
    $work = Join-Path $env:TEMP 'dotfiles-fonts'
    $shellFonts = $null

    foreach ($font in $Fonts) {
        if ($families -contains $font.Name) {
            Write-Check $true "$($font.Name) already installed"
            continue
        }

        Write-Host "  Installing $($font.Name)..."
        $zip = Join-Path $work "$($font.Folder).zip"
        $extract = Join-Path $work $font.Folder
        New-Item -ItemType Directory -Path $work -Force > $null
        Invoke-WebRequest -Uri $font.Url -OutFile $zip
        Expand-Archive -Path $zip -DestinationPath $extract -Force

        if (-not $shellFonts) {
            $shellFonts = (New-Object -ComObject Shell.Application).Namespace(0x14)
        }
        Get-ChildItem -Path (Join-Path $extract $font.TtfPath) -Recurse -Filter '*.ttf' -Exclude '*NL*.ttf' |
            Where-Object { -not (Test-Path "C:\Windows\Fonts\$($_.Name)") } |
            ForEach-Object { $shellFonts.CopyHere($_.FullName, 0x10) }

        Remove-Item $extract, $zip -Recurse -Force
        Write-Check $true $font.Name
    }
}

function Install-Link {
    param ($Link)
    $path = $Link.Path
    $target = $Link.Target

    switch (Get-LinkState $path $target) {
        'Linked' {
            Write-Check $true "$($Link.Name) already linked"
            return
        }
        'WrongLink' { (Get-Item -LiteralPath $path -Force).Delete() }
        'Exists' {
            $backup = "$path.old.$(Get-Date -Format 'yyyyMMddHHmmss')"
            Rename-Item -LiteralPath $path -NewName $backup -Force
            Write-Host "  Backup created: $backup"
        }
    }

    New-Item -ItemType Directory -Path (Split-Path $path) -Force > $null
    New-Item -ItemType SymbolicLink -Path $path -Target $target -Force > $null
    Write-Check $true "$($Link.Name) linked: $path -> $target"
}

function Install-NotepadConfig {
    Write-Host 'Notepad++ config' -ForegroundColor Yellow
    if (Test-Path $NotepadDataPath) {
        $zip = "$env:APPDATA\Notepad++ConfigBackup$(Get-Date -Format 'yyyyMMddHHmmss').zip"
        Compress-Archive -Path $NotepadDataPath -DestinationPath $zip -CompressionLevel Fastest
        Write-Host "  Backup created: $zip"
    }
    Copy-Item -Path $NotepadSource -Destination $NotepadDataPath -Recurse -Force
    Write-Check $true 'Notepad++ config copied'
}

function Install-Modules {
    Write-Host 'PowerShell modules' -ForegroundColor Yellow
    foreach ($name in $Modules) {
        if (Test-ModuleInstalled $name) {
            Write-Check $true "$name already installed"
            continue
        }
        Install-Module $name -Repository PSGallery -Force
        Write-Check (Test-ModuleInstalled $name) $name
    }
}

function Set-GitIdentity {
    Write-Host 'Git' -ForegroundColor Yellow
    $name = git config --global user.name
    $email = git config --global user.email
    if ($name -and $email) {
        Write-Host "  Current identity: $name <$email>"
    }
    if (-not (Read-YesNo '  Reconfigure git identity?' (-not ($name -and $email)))) { return }

    git config --global user.name (Read-Host '  Enter your git Name')
    git config --global user.email (Read-Host '  Enter your git Email')
    Write-Host '  Git reconfigured.'
}

function Invoke-Install {
    if (-not (Test-Internet)) { return }

    $fonts = $WithFonts -or (-not $Action -and (Read-YesNo 'Install fonts?'))
    $optional = $WithOptionalApps -or (-not $Action -and (Read-YesNo 'Install optional apps?'))
    Write-Host

    Install-Apps
    if ($optional) { Install-OptionalApps }
    if ($fonts) { Install-Fonts }

    Write-Host 'Dotfiles' -ForegroundColor Yellow
    foreach ($link in $Links) {
        try { Install-Link $link }
        catch { Write-Error "Unable to link $($link.Name). Error: $_" }
    }

    Install-NotepadConfig
    Install-Modules
    Set-GitIdentity

    Write-Host
    Write-Host 'Install complete. Restart Windows Terminal for the changes to take effect.' -ForegroundColor Green
}

# ------------------------------------------------------------------- verify

function Invoke-Verify {
    $script:missing = 0
    $check = {
        param ([bool]$Ok, [string]$Message)
        Write-Check $Ok $Message
        if (-not $Ok) { $script:missing++ }
    }

    Write-Host 'Apps' -ForegroundColor Yellow
    foreach ($id in $Apps) { & $check (Test-AppInstalled $id) $id }

    Write-Host 'Fonts' -ForegroundColor Yellow
    $families = Get-InstalledFontFamilies
    foreach ($font in $Fonts) { & $check ($families -contains $font.Name) $font.Name }

    Write-Host 'Dotfiles' -ForegroundColor Yellow
    foreach ($link in $Links) {
        $state = Get-LinkState $link.Path $link.Target
        & $check ($state -eq 'Linked') "$($link.Name) ($state)"
    }
    & $check (Test-Path $NotepadDataPath) 'Notepad++ config'

    Write-Host 'PowerShell modules' -ForegroundColor Yellow
    foreach ($name in $Modules) { & $check (Test-ModuleInstalled $name) $name }

    Write-Host 'Git' -ForegroundColor Yellow
    $gitName = git config --global user.name
    $gitEmail = git config --global user.email
    & $check ([bool]($gitName -and $gitEmail)) "identity: $gitName $gitEmail"

    Write-Host
    if ($script:missing -eq 0) {
        Write-Host 'Everything is in place.' -ForegroundColor Green
    }
    else {
        Write-Host "$($script:missing) item(s) need attention. Run 'Check and install' to fix them." -ForegroundColor Yellow
    }
}

# ------------------------------------------------------------------- remove

function Invoke-Remove {
    Write-Host 'This removes every dotfiles link so each app falls back to its default config:' -ForegroundColor Yellow
    foreach ($link in $Links) { Write-Host "  - $($link.Name)" }
    Write-Host '  - Notepad++ config (backed up to a zip first)'
    Write-Host 'Earlier .old.<timestamp> backups are left untouched. Apps, fonts and modules stay installed.'
    if (-not (Read-YesNo 'Continue?')) { return }
    Write-Host

    foreach ($link in $Links) {
        if ((Get-LinkState $link.Path $link.Target) -ne 'Linked') {
            Write-Host "  Skipped $($link.Name): not linked to this repo"
            continue
        }
        (Get-Item -LiteralPath $link.Path -Force).Delete()
        Write-Host "  Unlinked $($link.Name)"
    }

    if (Test-Path $NotepadDataPath) {
        $zip = "$env:APPDATA\Notepad++ConfigBackup$(Get-Date -Format 'yyyyMMddHHmmss').zip"
        Compress-Archive -Path $NotepadDataPath -DestinationPath $zip -CompressionLevel Fastest
        Remove-Item $NotepadDataPath -Recurse -Force
        Write-Host "  Removed Notepad++ config (backup: $zip)"
    }

    if (Read-YesNo 'Also uninstall the winget apps?') {
        foreach ($id in $Apps) { winget uninstall -e --id $id }
    }
    if (Read-YesNo 'Also uninstall the PowerShell modules?') {
        foreach ($name in $Modules) {
            Uninstall-Module $name -AllVersions -Force -ErrorAction SilentlyContinue
        }
    }

    Write-Host
    Write-Host 'Remove complete. Restart your terminal and apps to load their default configs.' -ForegroundColor Green
}

# --------------------------------------------------------------------- help

function Show-Help {
    $docs = Join-Path $PSScriptRoot 'docs\index.html'
    if (-not (Test-Path $docs)) {
        Write-Host "Docs not found: $docs" -ForegroundColor Red
        Write-Host "See $RepoUrl"
        return
    }
    Write-Host "Opening docs: $docs"
    Start-Process $docs
}

# --------------------------------------------------------------------- main

function Invoke-Action {
    param ([string]$Name)
    switch ($Name) {
        'Install' { Invoke-Install }
        'Verify' { Invoke-Verify }
        'Remove' { Invoke-Remove }
        'Help' { Show-Help }
    }
}

if ($Action) {
    Invoke-Action $Action
    return
}

$menu = @{ '1' = 'Install'; '2' = 'Verify'; '3' = 'Remove'; '4' = 'Help' }
while ($true) {
    Show-Banner
    Show-Menu
    $choice = (Read-Host 'Select an option').Trim()
    if ($choice -eq '5') { break }

    Write-Host
    if ($menu.ContainsKey($choice)) {
        Invoke-Action $menu[$choice]
    }
    else {
        Write-Host 'Invalid option. Choose 1-5.' -ForegroundColor Red
    }
    Write-Host
    Read-Host 'Press Enter to return to the menu' > $null
}
