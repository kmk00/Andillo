# Andillo

Lokalna aplikacja do immersyjnej nauki japońskiego: odtwarzacz anime z napisami,
słownik na hover, mining kart i powtórki SRS.

> **Status:** P2 zakończone — słownik Yomitan (import ZIP, deinfleksja, skaner,
> furigana, popup, znane słowa, kanji/frequency/pitch, ustawienia źródeł) działa
> w spike playerze i na ekranie `/dictionary`. Następny etap: **P3 — mining,
> karty i media** (P1.3 Library UI pozostaje odłożone). Pełny plan techniczny i
> implementacyjny znajduje się w lokalnym katalogu `.docs/` (celowo poza GitHubem).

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

## Słownik (P2)

Ekran ustawień i podglądu słownika:

```bash
ANDILLO_START_ROUTE=/dictionary flutter run -d linux
```

Import ZIP Yomitan (Jitendex, JMdict, KANJIDIC) odbywa się przez ekran
`/dictionary` lub w tle przez isolate z własnym połączeniem SQLite. Do testów
lokalnych można zaimportować fixture do bazy aplikacji:

```bash
dart run tool/seed_dictionary.dart
```

Aby zobaczyć popup bez ręcznego najeżdżania myszą (np. do screenshota):

```bash
ANDILLO_START_ROUTE=/dictionary ANDILLO_DICT_DEMO=1 flutter run -d linux
```

Player ładuje słownik na hoverze napisów; akcje „Mark known” przygaszają znane
słowa w napisach i podglądzie. Freq/pitch/kanji są renderowane z banków
`meta_bank`/`kanji_bank`; definicje structured-content obsługują listy, tabele,
ruby, linki i fallback na tekst.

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


## Mining, karty i media (P3)

Talie i notatki:

```bash
ANDILLO_START_ROUTE=/decks flutter run -d linux
```

Kompozytor karty (z podglądem słownika i wyborem typów kart):

```bash
ANDILLO_START_ROUTE=/mining/compose ANDILLO_COMPOSE_DEMO=1 flutter run -d linux
```

W realnym odcinku: najedź na napis, kliknij „Add to deck”, popraw pola i zapisz.
Karta powstaje natychmiast; audio, obrazek i wideo 540p są kolejkowane i
generowane w tle przez `ffmpeg`/`ffprobe` (lokalizator: `ANDILLO_FFMPEG` /
`ANDILLO_FFPROBE`, potem `PATH`, potem `/usr/bin`). Media są zapisywane jako
`<appSupport>/media/<xx>/<sha256>.<ext>`, deduplikowane po SHA-256 i podpinane
przez `ref_count`.

Podgląd mediów karty (gotowe pliki, statusy, regeneracja, usuwanie/GC):

```bash
ANDILLO_START_ROUTE=/decks ANDILLO_OPEN_FIRST_NOTE=1 flutter run -d linux
```

Testy P3 obejmują magazyn mediów, probe/generator ffmpeg na fixture, kolejkę
jobów, repozytorium talii/notatek/kart/tagów oraz widgety kompozytora i ekranu
talii.


## Powtórki FSRS (P4)

```bash
ANDILLO_START_ROUTE=/review/all flutter run -d linux
```

Ekran powtórki obsługuje cztery oceny (klawisze `1`–`4`), `Space` = pokaż
odpowiedź, `Ctrl+Z` = undo. Kolejka respektuje limity nowych/powtórek, day
cutover 04:00, kolejność nowych kart i opcjonalne bury rodzeństwa. Opcje talii
(new/review limits, kroki nauki, retention, max interval, bury, new order) są
dostępne z menu talii. Statystyki i prognoza 30 dni:

```bash
ANDILLO_START_ROUTE=/stats flutter run -d linux
```

## AI (P5)

Ustawienia profili OpenAI-compatible:

```bash
ANDILLO_START_ROUTE=/settings/ai flutter run -d linux
```

Presety: OpenCode Go, Ollama (`http://localhost:11434/v1`), LM Studio i custom.
Klucz API jest zapisywany wyłącznie w systemowym keychain (`flutter_secure_storage`),
nigdy w SQLite ani logach. „Fetch models” pobiera `GET /models`; panel AI
streamuje `POST /chat/completions` (SSE), obsługuje stop/regenerate/copy, cache
30 dni i historię per kwestia/akcja. Akcje: explain line/word/kanji, translate,
examples, quiz oraz własne pytanie. Panel otwiera się z playera lub przez
„Ask AI” w popupie słownika. Do lokalnego demo można użyć
`ANDILLO_AI_DEMO=1` (wymaga aktywnego profilu AI).


## Biblioteka (P6)

```bash
ANDILLO_START_ROUTE=/library flutter run -d linux
```

Biblioteka obsługuje siatkę okładek, wyszukiwanie, filtry/sortowanie, AniList
GraphQL (z cache okładek w `<appSupport>/covers/`), ręczne dodawanie seriali,
import folderu z parserem nazw (30+ przypadków), parowanie napisów (preferencja
`.ass` i `ja`), dodawanie/relink odcinków oraz zapis postępu oglądania.
„Continue watching” pojawia się na Home i otwiera odcinek w playerze.

## Ustawienia (P7)

```bash
ANDILLO_START_ROUTE=/settings flutter run -d linux
```

Sekcje: Appearance, Player, Subtitles, Playback, SRS, Dictionary, AI, Library,
Data, Shortcuts, About. Działają m.in.:
- język EN/PL, rozmiar/font napisów, import własnego fontu (ładowany przez
  `FontLoader` i zachowywany po restarcie), furigana, autoplay, opcje wideo,
- edytor skrótów powtórek z wykrywaniem konfliktów (Space, 1–4, Ctrl+Z),
- dzień SRS, linki do talii/statystyk/słownika/AI,
- narzędzia danych: usage, GC, verify, VACUUM, reset danych użytkownika,
- backup ZIP (DB + media + covers + manifest) i restore przez staging przy
  następnym starcie,
- diagnostyka (wersja, schema, rozmiar DB, ffmpeg, media) i kopiowanie do schowka.

Backup nie zawiera logów, kluczy API ani użytkowych fontów; klucze AI są zawsze
poza DB. Przywrócenie backupu wymaga restartu aplikacji.


## Wydanie 1.0 (P8)

Linux — release, portable tar.gz i AppImage:

```bash
tool/package_linux.sh
# dist/andillo-linux-x86_64.tar.gz
# dist/Andillo-x86_64.AppImage
```

Skrypt pobiera statyczny `ffmpeg`/`ffprobe` (albo używa `ANDILLO_FFMPEG` /
`ANDILLO_FFPROBE`), bundluje `libmpv` z forka media_kit, ikonę i `.desktop`,
a następnie buduje AppImage przez `linuxdeploy`/`appimagetool`. Artefakty są
ignorowane przez git (`dist/`, `tool/cache/`).

Windows (na maszynie z Flutterem i Visual Studio):

```powershell
./tool/package_windows.ps1
# dist/andillo-windows-x64.zip
```

Skrypt kopiuje `ffmpeg.exe`/`ffprobe.exe` do `Release/bin`; `libmpv` jest
dostarczany przez build hooki forka media_kit. Sprawdź ikonę, keychain
(Windows Credential Manager) i ścieżki z polskimi znakami na czystej VM.

Pełna bramka v1:

```bash
tool/verify_v1.sh
```

### Ograniczenia v1

- Mobile review (P8.3), Anki `.apkg` (P8.4) i sync (P8.5) są poza v1.
- Windows nie był budowany w tym środowisku; skrypt i kod są przygotowane, ale
  wymagają smoke testu na Windows.
- AppImage buduje się i uruchamia na tej maszynie; test na czystym systemie bez
  GTK/keyringu pozostaje do wykonania.
- Pełny manualny smoke 100 seriali / 30-minutowego odcinka nie został wykonany;
  testy automatyczne, fixture'y i screenshoty pokrywają ścieżki krytyczne.
