# Shuddhi one-line installer for Windows (no admin rights needed).
#   irm https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$repo = 'Nikhiluuuuuuuuu/shuddhi-blood'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\Shuddhi'
$exe = Join-Path $dir 'shuddhi.exe'
Write-Host 'Installing Shuddhi for the current user...' -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$url = "https://github.com/$repo/releases/latest/download/shuddhi-windows-x64.exe"
Invoke-WebRequest -Uri $url -OutFile $exe -UseBasicParsing

# Add to the user PATH (no duplicate entries)
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ([string]::IsNullOrEmpty($userPath)) { $userPath = '' }
$parts = $userPath -split ';' | Where-Object { $_ -ne '' }
if ($parts -notcontains $dir) {
    $newPath = (($parts + $dir) -join ';')
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    Write-Host "Added $dir to your user PATH." -ForegroundColor Green
}

# Start Menu shortcut
try {
    $shell = New-Object -ComObject WScript.Shell
    $lnkPath = Join-Path ([Environment]::GetFolderPath('Programs')) 'Shuddhi.lnk'
    $lnk = $shell.CreateShortcut($lnkPath)
    $lnk.TargetPath = $exe
    $lnk.WorkingDirectory = $dir
    $lnk.IconLocation = "$exe,0"
    $lnk.Description = 'Shuddhi - private link purifier'
    $lnk.Save()
} catch { }

Write-Host "Installed: $exe" -ForegroundColor Green
Write-Host 'Open a NEW terminal and run:  shuddhi help' -ForegroundColor Yellow
Write-Host 'Or double-click the Shuddhi shortcut in the Start Menu to open the interactive prompt.'
