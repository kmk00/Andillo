# Releasing Andillo

## Automatic release workflow

`.github/workflows/release.yml` runs on tags matching `v*` and produces:

- `andillo-linux-x86_64.tar.gz` (portable bundle with bundled static ffmpeg),
- `Andillo-x86_64.AppImage`,
- `andillo-windows-x64.zip`,
- `SHA256SUMS-linux.txt` and `SHA256SUMS-windows.txt`,
- a GitHub release with generated release notes and all artifacts.

The workflow first runs formatting, `flutter analyze` and tests. Windows runs a
portable test subset because media/ffmpeg fixtures and libmpv need a full desktop
environment; the complete Windows suite is a manual gate.

Create a release:

```bash
# update version in pubspec.yaml and CHANGELOG.md
git tag v1.2.3
git push origin v1.2.3
```

`.github/workflows/ci.yml` runs on every push to `main` and pull requests:
Linux format/analyze/test/debug build and a Windows analyze/test subset/release
build + ZIP artifact.

## Local packaging

Linux:

```bash
tool/package_linux.sh
sha256sum dist/andillo-linux-x86_64.tar.gz dist/Andillo-x86_64.AppImage
```

Windows (PowerShell with Flutter + Visual Studio C++ workload):

```powershell
./tool/package_windows.ps1
Get-FileHash dist\andillo-windows-x64.zip -Algorithm SHA256
```

The packaging scripts do not publish anything; only the tagged GitHub Actions
workflow uploads artifacts.

## Checksums

Every release publishes SHA-256 checksums. Verify a download with:

```bash
sha256sum -c SHA256SUMS-linux.txt
# PowerShell
Get-FileHash .\andillo-windows-x64.zip -Algorithm SHA256
```

## Package-manager routes

Scaffolding lives in `packaging/`:

- `packaging/flatpak/io.andillo.Andillo.yml` builds a Flatpak from the extracted
  portable bundle. It has **not** been submitted to Flathub or verified on a
  clean machine.
- `packaging/aur/PKGBUILD` installs the release tarball under `/opt/andillo`.
  `sha256sums` is intentionally `SKIP` in the scaffolding and must be filled
  before publishing to the AUR.

These routes are documented experiments, not claims of a tested package-manager
release. Use the AppImage or portable tarball as the supported fallback.

## In-app update check

Settings → About has **Check for updates**. It calls the public GitHub releases
API (`/repos/kmk00/Andillo/releases/latest`), compares semantic versions and
links to the release page. It sends no telemetry, requires explicit user action,
does not download or install anything, and fails visibly with an error message.

## Versioning

- `pubspec.yaml` `version:` is the source of truth (`1.5.0+18`).
- Tags use `v<version>`.
- Release notes currently use GitHub's generated notes; keep `CHANGELOG.md`
  updated for users who read the repository.

## Manual gates that automation cannot cover

See [MANUAL_GATES.md](MANUAL_GATES.md): clean VM AppImage, real player/media,
translation subtitles, real AI providers, word notes/backgrounds, real phone
access with the UFW helper and PWA, real Whisper quality, Windows on real
hardware and Flatpak/AUR installation.
