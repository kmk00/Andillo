# Build the Windows release and bundle ffmpeg/ffprobe.
# Uses ANDILLO_FFMPEG/ANDILLO_FFPROBE, tools from PATH, or downloads a
# static Windows build and caches it under tool/cache/ffmpeg-windows.
#
# Run from the repository root in PowerShell:
#   ./tool/package_windows.ps1
# Optional:
#   $env:ANDILLO_FFMPEG = "C:\tools\ffmpeg.exe"
#   $env:ANDILLO_FFPROBE = "C:\tools\ffprobe.exe"
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

function Get-StaticFfmpeg {
  $cache = Join-Path (Get-Location) "tool\cache\ffmpeg-windows"
  $binDir = Join-Path $cache "bin"
  $cachedFfmpeg = Join-Path $binDir "ffmpeg.exe"
  $cachedFfprobe = Join-Path $binDir "ffprobe.exe"
  if ((Test-Path $cachedFfmpeg) -and (Test-Path $cachedFfprobe)) {
    return @($cachedFfmpeg, $cachedFfprobe)
  }

  New-Item -ItemType Directory -Force -Path $cache | Out-Null
  $url = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
  $zip = Join-Path $cache "ffmpeg-release-essentials.zip"
  $extract = Join-Path $cache "extract"
  for ($attempt = 1; $attempt -le 3; $attempt++) {
    Remove-Item $zip, $extract -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "== downloading static ffmpeg (attempt $attempt/3)"
    & curl.exe -fL --retry 3 --retry-delay 2 --retry-all-errors `
      --connect-timeout 30 -o $zip $url
    if ($LASTEXITCODE -ne 0) {
      Write-Warning "curl failed with exit code $LASTEXITCODE"
      Start-Sleep -Seconds ($attempt * 2)
      continue
    }
    if (-not (Test-Path $zip)) {
      Write-Warning "ffmpeg download did not create $zip"
      continue
    }
    $length = (Get-Item $zip).Length
    if ($length -lt 1048576) {
      Write-Warning "ffmpeg download is unexpectedly small ($length bytes)"
      Start-Sleep -Seconds ($attempt * 2)
      continue
    }
    $stream = [System.IO.File]::OpenRead($zip)
    try {
      $magic = New-Object byte[] 4
      $read = $stream.Read($magic, 0, 4)
    } finally {
      $stream.Dispose()
    }
    if ($read -lt 4 -or $magic[0] -ne 0x50 -or $magic[1] -ne 0x4B) {
      Write-Warning "ffmpeg download is not a zip archive"
      Start-Sleep -Seconds ($attempt * 2)
      continue
    }
    try {
      Expand-Archive -Path $zip -DestinationPath $extract -Force
    } catch {
      Write-Warning "ffmpeg zip could not be extracted: $_"
      Start-Sleep -Seconds ($attempt * 2)
      continue
    }
    $foundFfmpeg = Get-ChildItem -Path $extract -Recurse -Filter "ffmpeg.exe" `
      -File | Where-Object { $_.Directory.Name -eq "bin" } |
      Select-Object -First 1
    $foundFfprobe = Get-ChildItem -Path $extract -Recurse -Filter "ffprobe.exe" `
      -File | Where-Object { $_.Directory.Name -eq "bin" } |
      Select-Object -First 1
    if (-not $foundFfmpeg -or -not $foundFfprobe) {
      Write-Warning "ffmpeg zip did not contain bin/ffmpeg.exe and bin/ffprobe.exe"
      Start-Sleep -Seconds ($attempt * 2)
      continue
    }
    New-Item -ItemType Directory -Force -Path $binDir | Out-Null
    Copy-Item $foundFfmpeg.FullName $cachedFfmpeg -Force
    Copy-Item $foundFfprobe.FullName $cachedFfprobe -Force
    Remove-Item $extract -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
    return @($cachedFfmpeg, $cachedFfprobe)
  }
  throw "Could not download a valid static ffmpeg zip after 3 attempts."
}

flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build failed" }

$release = "build\windows\x64\runner\Release"
$bin = Join-Path $release "bin"
New-Item -ItemType Directory -Force -Path $bin | Out-Null
$ffmpeg = $env:ANDILLO_FFMPEG
$ffprobe = $env:ANDILLO_FFPROBE
if (-not $ffmpeg) { $ffmpeg = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source }
if (-not $ffprobe) { $ffprobe = (Get-Command ffprobe -ErrorAction SilentlyContinue).Source }
if (-not $ffmpeg -or -not $ffprobe) {
  $static = @(Get-StaticFfmpeg)
  if (-not $ffmpeg) { $ffmpeg = $static[0] }
  if (-not $ffprobe) { $ffprobe = $static[1] }
}
if (-not (Test-Path $ffmpeg) -or -not (Test-Path $ffprobe)) {
  throw "ffmpeg/ffprobe not found; set ANDILLO_FFMPEG and ANDILLO_FFPROBE"
}
Copy-Item $ffmpeg (Join-Path $bin "ffmpeg.exe") -Force
Copy-Item $ffprobe (Join-Path $bin "ffprobe.exe") -Force
Write-Host "bundled: bin\ffmpeg.exe"
Write-Host "bundled: bin\ffprobe.exe"
Get-ChildItem $release -Filter "*.dll" | Where-Object { $_.Name -match "mpv" } |
  ForEach-Object { Write-Host "bundled: $($_.Name)" }

New-Item -ItemType Directory -Force -Path "dist" | Out-Null
$zip = "dist\andillo-windows-x64.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path "$release\*" -DestinationPath $zip
Write-Host "windows package: $zip"
