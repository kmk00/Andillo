# Build the Windows release and bundle ffmpeg/ffprobe when available.
#
# Run from the repository root in PowerShell:
#   ./tool/package_windows.ps1
# Optional:
#   $env:ANDILLO_FFMPEG = "C:\tools\ffmpeg.exe"
#   $env:ANDILLO_FFPROBE = "C:\tools\ffprobe.exe"
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build failed" }

$release = "build\windows\x64\runner\Release"
$bin = Join-Path $release "bin"
New-Item -ItemType Directory -Force -Path $bin | Out-Null
$ffmpeg = $env:ANDILLO_FFMPEG
$ffprobe = $env:ANDILLO_FFPROBE
if (-not $ffmpeg) { $ffmpeg = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source }
if (-not $ffprobe) { $ffprobe = (Get-Command ffprobe -ErrorAction SilentlyContinue).Source }
if ($ffmpeg -and $ffprobe) {
  Copy-Item $ffmpeg (Join-Path $bin "ffmpeg.exe") -Force
  Copy-Item $ffprobe (Join-Path $bin "ffprobe.exe") -Force
} else {
  Write-Warning "ffmpeg/ffprobe not found; Windows build will require them on PATH."
}
Get-ChildItem $release -Filter "*.dll" | Where-Object { $_.Name -match "mpv" } |
  ForEach-Object { Write-Host "bundled: $($_.Name)" }

New-Item -ItemType Directory -Force -Path "dist" | Out-Null
$zip = "dist\andillo-windows-x64.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path "$release\*" -DestinationPath $zip
Write-Host "windows package: $zip"
