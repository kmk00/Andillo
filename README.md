# Andillo

Lokalna aplikacja do immersyjnej nauki japońskiego: odtwarzacz anime z napisami,
słownik na hover, mining kart i powtórki SRS.

> **Status:** P0 zakończone — scaffold, motyw krokodyla, EN/PL, routing,
> SQLite/settings, spike playera (HEVC 10-bit), napisów, hovera, fixture’y i
> harness. Następny etap: P1. Pełny plan techniczny i implementacyjny znajduje
> się w lokalnym katalogu `.docs/` (celowo poza GitHubem).

## Wymagania

- **Flutter 3.50.2 / Dart 3.14.2** — zainstalowany lokalnie w
  `/home/lukasz/development/flutter` (wrapper w `~/.local/bin/flutter`).
- **Linux:** clang, cmake, ninja, pkg-config, GTK 3, libmpv, libepoxy, libsecret,
  ffmpeg.
- **Windows (później):** Visual Studio Build Tools; bundle `libmpv` + `ffmpeg`.

> **P0.5:** używamy forka `Predidit/media-kit`, który **bundluje libmpv/FFmpeg**
> przez build hooki. Systemowy libmpv nie jest wymagany w runtime, ale przydaje
> się do diagnostyki (`mpv --version`).

Na CachyOS/Arch:

```bash
sudo pacman -S --needed base-devel clang cmake ninja pkgconf gtk3 \
  libmpv libsecret libepoxy ffmpeg
```

`cmake` i `ninja` są dodatkowo zainstalowane przez `uv tool` w `~/.local/bin`.

## Uruchomienie

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter run -d linux
```

Testy i analiza:

```bash
tool/make_fixtures.sh
dart format .
flutter analyze
flutter test
```

Pełna bramka P0:

```bash
tool/verify_p0.sh
```

Spike playera (P0.5):

```bash
tool/make_spike_sample.sh
ANDILLO_SPIKE_VIDEO="$PWD/test/fixtures/generated/sample_hevc_10bit.mkv" \
ANDILLO_SPIKE_SUBTITLE="$PWD/test/fixtures/subtitles/spike.ass" \
  flutter run -d linux
```

Spike hovera (P0.7):

```bash
ANDILLO_START_ROUTE=/hover-spike ANDILLO_HOVER_DEMO=1 \
  flutter run -d linux
```

`media_kit` jest z forka `Predidit/media-kit` (bundlowany libmpv). Napisy parsuje
własny `AssParser`/`SrtParser`; overlay i offset są w spike playerze. Hover ma
dwa warianty (`WidgetSpan` wybrany). Szczegóły i znane ograniczenia:
`.docs/12-implementation-plan.md` (P0.5–P0.7).

## Struktura

```
lib/
├── app/                 # MaterialApp, motyw, routing (P0.3)
├── core/                # DB, napisy, słownik, SRS, media, AI, settings
├── features/            # home, library, player, dictionary, mining, decks, review, ...
└── shared/              # wspólne widgety
assets/fonts/            # Komika Display, TikTok Sans, Noto Sans JP
assets/images/           # ramka, maskotka, sticker, ikona (motyw krokodyla)
test/                    # unit, widget, fixtures
integration_test/        # testy integracyjne
tool/                    # skrypty pomocnicze (np. generator fixture'ów)
```

## Dokumentacja

`.docs/` zawiera plan produktu, architekturę, schemat bazy, plan implementacji
(P0–P8) i dziennik decyzji. Katalog jest wpisany do `.gitignore`.
