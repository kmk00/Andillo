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
