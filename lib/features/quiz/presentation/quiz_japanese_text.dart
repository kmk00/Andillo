import 'package:andillo/features/dictionary/presentation/dictionary_hover_text.dart';
import 'package:material_ui/material_ui.dart';

final _japanesePattern = RegExp(r'[\u3040-\u30ff\u3400-\u9fff]');

/// Whether [text] contains hiragana, katakana or kanji.
bool containsQuizJapanese(String text) => _japanesePattern.hasMatch(text);

/// Quiz text that gains dictionary hover lookups whenever it contains Japanese.
///
/// Non-Japanese strings stay a plain [Text] so definitions, translations and
/// English/Polish answers render exactly as before. Furigana is disabled so
/// reading questions and lookup tokens do not reveal the answer.
class QuizJapaneseText extends StatelessWidget {
  const QuizJapaneseText(
    this.text, {
    this.style,
    this.textAlign,
    this.tapEnabled = true,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// Set to false inside answer buttons so taps still select the choice.
  final bool tapEnabled;

  @override
  Widget build(BuildContext context) {
    if (!containsQuizJapanese(text)) {
      return Text(text, style: style, textAlign: textAlign);
    }
    return DictionaryHoverText(
      text: text,
      style: style,
      textAlign: textAlign ?? TextAlign.start,
      showFurigana: false,
      requireShift: true,
      showLookupStyle: false,
      tapEnabled: tapEnabled,
    );
  }
}
