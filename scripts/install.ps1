# Shuddhi one-line installer for Windows (no admin rights needed).
#   irm https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$repo = 'Nikhiluuuuuuuuu/shuddhi-blood'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\Shuddhi'
$exe = Join-Path $dir 'Shuddhi.exe'
Write-Host 'Installing Shuddhi for the current user...' -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$url = "https://github.com/$repo/releases/latest/download/shuddhi-windows-x64.exe"
Invoke-WebRequest -Uri $url -OutFile $exe -UseBasicParsing

# Start Menu + Desktop shortcuts (the app is a GUI; no console window).
try {
    $shell = New-Object -ComObject WScript.Shell
    $lnk = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'Shuddhi.lnk'))
    $lnk.TargetPath = $exe
    $lnk.WorkingDirectory = $dir
    $lnk.IconLocation = "$exe,0"
    $lnk.Description = 'Shuddhi - private link purifier'
    $lnk.Save()
    $dlnk = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Shuddhi.lnk'))
    $dlnk.TargetPath = $exe
    $dlnk.WorkingDirectory = $dir
    $dlnk.IconLocation = "$exe,0"
    $dlnk.Description = 'Shuddhi - private link purifier'
    $dlnk.Save()
} catch { }

Write-Host "Installed: $exe" -ForegroundColor Green
Write-Host 'Launch Shuddhi from the Start Menu or Desktop shortcut.'
