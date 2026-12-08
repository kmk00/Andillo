# Changelog

## Unreleased

### Player and library
- Home menu now uses a rotating collage of AniList banners from the library, mirrored across the background with a dark overlay and a subtle blur.
- Embedded text subtitles: detect tracks with `ffprobe`, extract them with
  `ffmpeg`, render them through the Andillo overlay and switch them from the
  player settings.
- Player keyboard shortcuts for play/pause, ±15 s and ±10 s seeking, subtitle
  line navigation, volume, mute, speed, fullscreen and help.
- `Ctrl+T` toggles the AI tutor panel; `Shift+T` opens it and explains the
  current subtitle line.
- Card generation progress is shown in the player.
- Home “Study” card now shows real due/new counts from the review queue.
- Default window size increased to 1600×900.
- Playback resume and library polish.

### AI
- Per-profile thinking effort (`default`, `off/none`, `low`, `medium`, `high`,
  `max`) sent as `reasoning_effort`.
- Interactive quiz mode with clickable multiple-choice answers, feedback,
  explanations and a “Next question” action.
- Fixed AI profile helper text overlap in the profile editor.

### Dictionary and mining
- Card definitions are formatted from structured glossary content.
- “Add to deck” in the dictionary popup is clickable again.
- Dictionary and library seed tools accept custom ZIP/folder paths.

### Review and decks
- Card preview browser with thumbnails.
- Card definitions render as Markdown in review.
- Deck menu opens deck options instead of deleting the deck.

### Documentation
- Rewritten public README with feature overview, screenshots and release notes.
- Added public architecture and testing documentation.
- Added curated screenshots using a local *K-On!* sample episode.

## 1.2.2 — 2026-12-08

- Naprawiono „Add to deck” w popupie słownika: przycisk jest znów klikalny
  (Shift+hover → popup → dodanie słowa/wyrażenia do talii).
- Stopka popupu zawija akcje zamiast przepełniać się przy wąskim panelu.

## 1.2.1 — 2026-12-08

- OpenCode Go: wysyłany jest stabilny `x-opencode-session` i własny User-Agent.
- „Wyjaśnij kwestię” nie dokleja już zaznaczonego słowa z poprzedniej akcji.
- Usunięto ryzyko pokazywania starej odpowiedzi z historii; cache nadal działa
  tylko dla identycznego kontekstu.

## 1.2.0 — 2026-12-08

- Miniatury odcinków: losowa klatka z wideo zapisywana jako WebP.
- Automatyczne generowanie miniatur dla nowych/importowanych odcinków oraz
  brakujących miniatur przy wejściu w serial.
- Miniatury w liście odcinków i akcje „Generate thumbnail” / „Generate all thumbnails”.
- Schemat DB v6: `library_episodes.thumbnail_path` z migracją.

## 1.1.0 — 2026-12-08

- Pauza w playerze: podpowiedź i tryb przeglądania napisów.
- Hover nad słowem z przytrzymanym **Shift** otwiera słownik Yomitan
  (definicje, czytanie, deinfleksja, kanji, freq/pitch).
- Podczas odtwarzania hover nie otwiera popupu; po pauzie działa stabilnie.
- Kliknięcie tokena nadal otwiera/pinuje słownik.

## 1.0.2 — 2026-12-08

- Biblioteka odświeża się po powrocie z ekranu serialu, więc usunięty show znika od razu.
- Usuwanie notatki natychmiast usuwa ją z listy (optymistycznie) i pokazuje błąd, jeśli DB odmówi.
- Talie odświeżają liczniki po powrocie z sesji powtórek.

## 1.0.1 — 2026-12-08

- Home „Study” otwiera menu talii zamiast od razu sesji powtórek.
- Dodano spójny przycisk Home w taliach, powtórkach, bibliotece, statystykach, ustawieniach, słowniku i AI.
- Po zakończeniu sesji można wrócić do menu głównego z ekranu talii.

## 1.0.0 — 2026-12-08

Pierwsze wydanie Andillo — lokalnej aplikacji do immersyjnej nauki japońskiego.

### Biblioteka i odtwarzacz
- Biblioteka seriali z okładkami, wyszukiwaniem, filtrami i sortowaniem.
- AniList GraphQL, cache okładek offline, ręczne dodawanie seriali.
- Import folderów z parserem nazw i parowaniem napisów (`.ass`/`.srt`/`.vtt`).
- Odcinki, postęp oglądania, „Continue watching”, missing video i relink.
- Player media_kit z HEVC 10-bit, wyborem audio, napisami ASS/SRT/VTT i offsetem.

### Słownik
- Import Yomitan ZIP (Jitendex/JMdict/KANJIDIC), kanji, frequency i pitch.
- Deinflekcja, skaner, furigana, hover popup, znane słowa.
- Structured-content, wiele źródeł, priorytety, zarządzanie słownikami.

### Mining i media
- Kompozytor kart z podglądu słownika, typy kart i tagi.
- Audio AAC, WebP i wideo H.264 540p przez ffmpeg.
- Magazyn SHA-256 z dedupe, `ref_count`, GC i kolejką jobów.
- Podgląd/regeneracja/usuwanie mediów, backup ZIP.

### SRS
- FSRS z kolejką dzienną, limitami, day cutover, sibling bury i undo.
- Ekran powtórki z mediami, furiganą, skrótami i podsumowaniem.
- Opcje talii, statystyki, prognoza 30 dni i heatmapa.

### AI
- Profile OpenAI-compatible: OpenCode Go, Ollama, LM Studio, custom.
- Klucze w systemowym keychain, streaming SSE, stop/regenerate/copy.
- Akcje line/word/kanji/translate/examples/quiz, cache 30 dni i historia.
- Panel AI w playerze i „Ask AI” w popupie słownika.

### Ustawienia i dane
- Język EN/PL, motyw krokodyla, fonty napisów z importem.
- Edytor skrótów, opcje playera/wideo/SRS/AI.
- Data tools: usage, GC, verify, VACUUM, reset.
- Backup/restore ze stagingiem przy starcie, diagnostyka i rotacja logów.
- Linux: portable `tar.gz` i AppImage. Windows: skrypt pakujący w `tool/`.

### Znane ograniczenia
- Mobile review, Anki `.apkg` i sync są poza v1.
- Windows nie był zweryfikowany na tej maszynie.
- AppImage wymaga testu na czystym systemie.
- P1.4–P1.14 (pełny docelowy player/UI biblioteki) są częściowo oparte na
  spike'u playera; P1.3 Library UI dostarczono w P6.
