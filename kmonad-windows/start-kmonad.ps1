# Start (or restart) kmonad on Windows with the keymap in this folder.
# Runs hidden; used by the Startup shortcut that install-windows.ps1 creates.
$ErrorActionPreference = 'Stop'
$exe = Join-Path $HOME '.local\bin\kmonad.exe'
$cfg = Join-Path $PSScriptRoot 'haukur-keymaps.kbd'

Get-Process kmonad -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Process -FilePath $exe -ArgumentList "`"$cfg`"" -WindowStyle Hidden
