import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/subtitles/models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/episode_script_helpers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 10);

  const line = SubtitleLine(
    index: 4,
    startMs: 61000,
    endMs: 64000,
    text: '新しい映画を見た',
    rawText: '新しい映画を見た',
  );

  const knownEntry = DictionaryEntry(
    sourceId: 'test',
    sourceName: 'Test dictionary',
    expression: '映画',
    reading: 'えいが',
    definitions: [GlossaryText('movie')],
  );

  const match = DictionaryMatch(
    surface: '映画',
    matchedForm: '映画',
    start: 3,
    end: 5,
    entries: [knownEntry],
    reasons: [],
    isKnown: false,
    reading: 'えいが',
  );

  test('formats script timestamps', () {
    expect(formatScriptTimestamp(0), '00:00');
    expect(formatScriptTimestamp(61000), '01:01');
    expect(formatScriptTimestamp(3723000), '1:02:03');
    expect(formatScriptTimestamp(-50), '00:00');
  });

  test('builds a mining draft with the whole line and source metadata', () {
    final show = Show(
      id: 'show-1',
      title: 'Frieren',
      createdAt: now,
      updatedAt: now,
    );
    final episode = Episode(
      id: 'ep-1',
      showId: show.id,
      number: 2,
      title: 'The Journey',
      videoPath: '/tmp/frieren-02.mkv',
      addedAt: now,
      updatedAt: now,
    );

    final draft = buildScriptMiningDraft(
      show: show,
      episode: episode,
      line: line,
      match: match,
    );

    expect(draft.expression, '映画');
    expect(draft.reading, 'えいが');
    expect(draft.sentence, '新しい映画を見た');
    expect(draft.sourcePath, '/tmp/frieren-02.mkv');
    expect(draft.sourceTimestampMs, 61000);
    expect(draft.sentenceEndMs, 64000);
    expect(draft.sourceTitle, 'Frieren');
    expect(draft.sourceEpisodeLabel, 'E02 · The Journey');
    expect(draft.canGenerateAudio, isTrue);
    expect(draft.definitions.single.definitions, ['movie']);
  });

  test('classifies unknown and noted lines for the compact filters', () {
    final unknown = AnnotatedLine(
      text: line.text,
      tokens: const [
        AnnotatedToken(text: '新しい', start: 0, end: 3),
        AnnotatedToken(text: '映画', start: 3, end: 5, match: match),
        AnnotatedToken(text: 'を見た', start: 5, end: 8),
      ],
    );
    final known = AnnotatedLine(
      text: line.text,
      tokens: const [
        AnnotatedToken(
          text: '映画',
          start: 0,
          end: 2,
          match: DictionaryMatch(
            surface: '映画',
            matchedForm: '映画',
            start: 0,
            end: 2,
            entries: [knownEntry],
            reasons: [],
            isKnown: true,
            reading: 'えいが',
          ),
        ),
      ],
    );
    final annotations = {4: unknown, 5: known};
    final lines = [
      line,
      const SubtitleLine(
        index: 5,
        startMs: 65000,
        endMs: 68000,
        text: '映画',
        rawText: '映画',
      ),
    ];

    expect(scriptLineHasUnknownWords(unknown), isTrue);
    expect(scriptLineHasUnknownWords(known), isFalse);
    expect(scriptLineIsNotMined(unknown, const {}), isTrue);
    expect(scriptLineIsNotMined(unknown, {'映画'}), isFalse);
    expect(scriptLineHasNote(unknown, {'映画'}), isTrue);
    expect(scriptLineHasNote(unknown, const {}), isFalse);

    expect(
      filterScriptLines(
        lines: lines,
        filter: EpisodeScriptFilter.all,
        annotations: annotations,
        notedExpressions: const {},
      ),
      hasLength(2),
    );
    expect(
      filterScriptLines(
        lines: lines,
        filter: EpisodeScriptFilter.unknown,
        annotations: annotations,
        notedExpressions: const {},
      ).single.index,
      4,
    );
    expect(
      filterScriptLines(
        lines: lines,
        filter: EpisodeScriptFilter.notMined,
        annotations: annotations,
        notedExpressions: const {},
      ).single.index,
      4,
    );
    expect(
      filterScriptLines(
        lines: lines,
        filter: EpisodeScriptFilter.notMined,
        annotations: annotations,
        notedExpressions: const {'映画'},
      ),
      isEmpty,
    );
  });

  test('labels episodes by number and title', () {
    final episode = Episode(
      id: 'ep-1',
      showId: 'show-1',
      number: 1.5,
      title: 'Special',
      videoPath: '/tmp/special.mkv',
      addedAt: now,
      updatedAt: now,
    );
    expect(scriptEpisodeLabel(episode), 'E1.5 · Special');
  });
}
