# Andillo

Lokalna aplikacja do immersyjnej nauki japońskiego: odtwarzacz anime z napisami,
słownik na hover, mining kart i powtórki SRS.

> **Status:** P0.3b — scaffold, motyw krokodyla, fonty, EN/PL i routing.
> Pełny plan techniczny i implementacyjny znajduje się w lokalnym katalogu
> `.docs/` (celowo poza GitHubem).

## Wymagania

- **Flutter 3.50.2 / Dart 3.14.2** — zainstalowany lokalnie w
  `/home/lukasz/development/flutter` (wrapper w `~/.local/bin/flutter`).
- **Linux:** clang, cmake, ninja, pkg-config, GTK 3, libmpv, libepoxy, libsecret,
  ffmpeg.
- **Windows (później):** Visual Studio Build Tools; bundle `libmpv` + `ffmpeg`.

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
dart format .
flutter analyze
flutter test
```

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
