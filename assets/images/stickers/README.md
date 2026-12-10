# AI Tutor reaction stickers

44 transparent PNG stickers of the Andillo crocodile tutor, grouped by facial
expression. Original numbers are preserved; `manifest.json` maps every file back
to its source and contains the Polish description.

| Folder | Group | Files | Used for tutor state |
|---|---|---:|---|
| `01_neutral` | neutral / calm | 5 | idle, answer |
| `02_happy` | happy / excited | 7 | answer, quizCorrect |
| `03_love` | warm / grateful | 4 | quizCorrect |
| `04_approval` | approval / cool | 3 | answer, quizCorrect |
| `05_thinking` | thinking / puzzled | 4 | thinking |
| `06_shy` | shy / embarrassed | 7 | error |
| `07_sad` | sad / empathetic | 3 | quizIncorrect, error |
| `08_annoyed` | annoyed / angry | 5 | quizIncorrect |
| `09_shocked` | shocked / surprised | 3 | error |
| `10_sleepy` | sleepy / bored | 3 | idle |

`lib/features/ai/presentation/ai_mascot.dart` defines the exact state → files
mapping and rotates through the variants with `AiMascot.variant`.

## Animated reactions

`anim/` holds 16 animated WebP reactions (341×341, 5 fps, 8-bit alpha, infinite
loop) used by the AI tutor instead of the static PNGs. The PNGs above stay in the
bundle as the reduced-motion fallback. `manifest.json` groups every clip under
the same expression group as the stills and records its source, frame count and
duration.

| Group | Animated clips |
|---|---|
| `02_happy` | `answer_idea` |
| `03_love` | `love_touched` |
| `04_approval` | `approval_sunglasses`, `approval_phone`, `approval_hood` |
| `05_thinking` | `thinking_curious`, `thinking_ponder` |
| `06_shy` | `shy_peek`, `shy_facepalm`, `shy_nervous`, `shy_overwhelmed` |
| `07_sad` | `sad_pout` |
| `08_annoyed` | `annoyed_hmph`, `annoyed_angry` |
| `10_sleepy` | `sleepy_yawn`, `sleepy_bored` |

`01_neutral` and `09_shocked` have no animated clips yet; those states keep
using their static PNGs even when motion is enabled.

The animated clips are only shown when motion is allowed. When the OS or the
app-level reduced-motion preference is active, the tutor falls back to the PNG
variants automatically.
