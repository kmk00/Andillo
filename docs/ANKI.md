# Anki interoperability

Andillo can import and export Anki packages (`.apkg`) from the Decks screen.
The implementation uses the SQLite-based Anki package format and the existing
`sqlite3`/`archive` dependencies, so no Anki installation is required.

## Import

1. Open **Decks** and choose **Import .apkg**.
2. Select a package. Andillo shows a dry-run preview before writing anything:
   note/card counts, new vs. duplicate notes, decks, tags, media references,
   unsupported models and warnings.
3. Choose what to do with duplicate notes:
   - **Skip** keeps the existing Andillo note untouched.
   - **Update content** refreshes fields, definitions and tags and keeps the
     existing scheduling. Missing card types are added; existing reviews are not
     deleted.
4. Import. Notes, cards, tags and referenced media are written in one pass.

### What is mapped

| Anki | Andillo |
| --- | --- |
| `decks` JSON names (`Parent::Child`) | Deck path (`Parent::Child`) |
| `notes.flds` | Expression, reading, sentence, translation, definitions, notes |
| `notes.tags` | Tags (`source::anime`, `jlpt::n2`, …) |
| Card templates | `sentence_recognition`, `listening`, `word_recognition`, `cloze` |
| `cards` scheduling | Card state, due date, reps, lapses (best effort) |
| `media` index + numbered files | Media store (`image`, `sentence_audio`, `video`) |

Field names are matched case-insensitively. Common aliases are supported:
`Expression`/`Word`/`Vocab`/`Japanese`/`Front`, `Reading`/`Furigana`/`Kana`,
`Sentence`/`Context`/`Example`, `Translation`/`Meaning`/`English`,
`Definition`/`Gloss`/`Glossary` and `Notes`/`Extra`.

Template names are used for card-type detection: names containing
`listening`/`audio` become listening cards, `word`/`vocab` become word cards,
cloze note types become cloze cards, and the fallback is sentence recognition.

### Scheduling policy

- New cards stay `new`.
- Review cards use Anki's `col.crt` plus `due` days to compute a due date.
- Learning cards use their epoch-seconds due time when available.
- FSRS stability/difficulty are not stored in Anki, so they are left empty and
  rebuilt by Andillo as the user reviews.
- Suspended cards (`queue == -1`) are imported as suspended.
- Importing scheduling can be disabled in the preview dialog.
- Updating an existing note never overwrites its review history.

### Media

`[sound:file]` and `<img src="file">` references are copied into the Andillo
media store with content-addressed SHA-256 names. Audio becomes
`sentence_audio`, images become `image`, and videos become `video`. Anki media
names are not preserved inside notes; the files are linked through `note_media`.
Import is skipped for a media file that is missing from the package, with a
warning in the preview/result.

### Known limitations

- Modern Anki versions can write `collection.anki21b` compressed with zstd.
  Andillo automatically uses the `zstd` executable when it is installed. If
  `zstd` is unavailable, export from Anki using the legacy `.apkg` format.
- Only one file per media role is linked per note (the first audio/image/video),
  matching Andillo's `note_media` schema.
- HTML is stripped for text fields; audio/image URLs are extracted separately.
  Rich CSS/card templates are not imported.
- Anki bitmap fields, special study screens and deck options are not imported.
- Re-importing an exported Andillo package creates one note per exported card,
  because Andillo stores multiple card types on one note while Anki models are
  one note type per note.

## Export

1. Select a deck (or a parent deck to export its subtree) in **Decks**.
2. Choose **Export .apkg** and pick a destination.
3. Andillo writes a valid `collection.anki2` with a model per card type, media
   files and a `media` index. Scheduling and review history are included by
   default.

Each Andillo card becomes one Anki note. This keeps card type and scheduling
round-trippable at the cost of duplicating shared note text in Anki. The models
are named `Andillo Sentence`, `Andillo Listening`, `Andillo Word` and
`Andillo Cloze`; fields include Expression, Reading, Sentence, Translation,
Definitions, Media and Notes.

## Tests

`test/unit/anki_import_export_test.dart` builds a real SQLite `.apkg` fixture,
imports it, checks media/scheduling/duplicates, exports a package, opens the
exported SQLite collection directly and re-imports it.
