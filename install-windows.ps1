# Windows side of the dotfiles: GlazeWM + kmonad.
# Spacemacs lives in WSL (see install.sh), not here.
#
#   powershell -ExecutionPolicy Bypass -File $HOME\.dotfiles\install-windows.ps1

$ErrorActionPreference = 'Stop'
$dot = $PSScriptRoot
$kmonadVersion = '0.4.5'

# --- GlazeWM -------------------------------------------------------------
if (-not (Test-Path 'C:\Program Files\glzr.io\GlazeWM\glazewm.exe')) {
  winget install --id glzr-io.glazewm -e --silent --accept-package-agreements --accept-source-agreements
}

# ~/.glzr/glazewm -> repo (directory junction: no admin or Developer Mode needed)
$glzr = Join-Path $HOME '.glzr'
$link = Join-Path $glzr 'glazewm'
$target = Join-Path $dot 'glazewm\.glzr\glazewm'
New-Item -ItemType Directory -Force $glzr | Out-Null
if (Test-Path $link) {
  $item = Get-Item $link -Force
  if ($item.LinkType -ne 'Junction') {
    $bak = "$link.bak-$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Host "Backing up existing $link to $bak"
    Move-Item $link $bak
  } else { Remove-Item $link -Force }
}
New-Item -ItemType Junction -Path $link -Target $target | Out-Null
Write-Host "Linked $link -> $target"

# --- kmonad --------------------------------------------------------------
$bin = Join-Path $HOME '.local\bin'
$exe = Join-Path $bin 'kmonad.exe'
New-Item -ItemType Directory -Force $bin | Out-Null
if (-not (Test-Path $exe)) {
  $url = "https://github.com/kmonad/kmonad/releases/download/$kmonadVersion/kmonad.exe"
  Write-Host "Downloading kmonad $kmonadVersion"
  Invoke-WebRequest $url -OutFile $exe -UseBasicParsing
}

# --- Start at logon --------------------------------------------------------
$startup = [Environment]::GetFolderPath('Startup')
$shell = New-Object -ComObject WScript.Shell

$s = $shell.CreateShortcut((Join-Path $startup 'kmonad.lnk'))
$s.TargetPath = 'powershell.exe'
$s.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$dot\kmonad-windows\start-kmonad.ps1`""
$s.WindowStyle = 7
$s.Save()

$s = $shell.CreateShortcut((Join-Path $startup 'GlazeWM.lnk'))
$s.TargetPath = 'C:\Program Files\glzr.io\GlazeWM\glazewm.exe'
$s.Save()

Write-Host 'Startup shortcuts created for kmonad and GlazeWM.'
