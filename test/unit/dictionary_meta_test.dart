import 'package:andillo/core/dictionary/dictionary_meta.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('frequency parsing', () {
    test('reads displayValue and rank', () {
      final frequency = parseFrequencyJson(
        '{"frequency":1234,"displayValue":"1234"}',
      );
      expect(frequency, isNotNull);
      expect(frequency!.label, '1234');
      expect(frequency.rank, 1234);
    });

    test('reads plain values and lists', () {
      expect(parseFrequencyJson('42')!.label, '42');
      expect(parseFrequencyJson('"A"')!.label, 'A');
      expect(parseFrequencyJson('[{"value":7}]')!.label, '7');
      expect(parseFrequencyJson('not-json'), isNull);
    });
  });

  group('pitch parsing', () {
    test('reads reading and pitch patterns', () {
      final pitch = parsePitchJson(
        '{"reading":"えいが","pitches":[{"position":0,"tags":["LHH"]}]}',
      );
      expect(pitch, isNotNull);
      expect(pitch!.reading, 'えいが');
      expect(pitch.patterns.single.pattern, 'LHH');
      expect(pitch.patterns.single.position, 0);
    });

    test('ignores data without pitches', () {
      expect(parsePitchJson('{"reading":"えいが"}'), isNull);
      expect(parsePitchJson('[]'), isNull);
    });
  });
}
