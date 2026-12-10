import 'dart:io';

import 'package:andillo/features/library/domain/youtube_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late String fixture;

  setUpAll(() {
    fixture = File('test/fixtures/youtube/search.json').readAsStringSync();
  });

  test('parses yt-dlp flat playlist JSON', () {
    final videos = YoutubeJsonParser.parseSearch(fixture);

    expect(videos, hasLength(4));
    final first = videos.first;
    expect(first.id, 'abc123DEF45');
    expect(first.title, contains('日本語'));
    expect(first.channel, '日本語ニュースチャンネル');
    expect(first.channelId, 'UCja-channel');
    expect(first.url, 'https://www.youtube.com/watch?v=abc123DEF45');
    expect(first.duration, const Duration(milliseconds: 754500));
    expect(first.uploadDate, '2024-03-15');
    expect(
      first.thumbnailUrl,
      'https://i.ytimg.com/vi/abc123DEF45/hqdefault.jpg',
    );
    expect(first.isJapanese, isTrue);

    expect(videos[1].isJapanese, isFalse);
    expect(videos[2].channel, 'NHK World');
    expect(videos[2].isJapanese, isTrue);
    expect(videos[3].language, 'ja');
    expect(videos[3].isJapanese, isTrue);
  });

  test('parses a single video document', () {
    final video = YoutubeJsonParser.parseVideo('''
{
  "id": "single12345",
  "title": "英語のタイトル",
  "description": "日本語の説明です。",
  "channel": "Learning Channel",
  "duration_string": "1:02:03",
  "subtitles": {"ja": [{"ext": "srt"}]},
  "upload_date": "20251231"
}
''');

    expect(video.id, 'single12345');
    expect(video.url, 'https://www.youtube.com/watch?v=single12345');
    expect(video.duration, const Duration(hours: 1, minutes: 2, seconds: 3));
    expect(video.language, 'ja');
    expect(video.uploadDate, '2025-12-31');
    expect(video.isJapanese, isTrue);
  });

  test('detects Japanese metadata and scripts', () {
    expect(JapaneseDetector.detect(title: 'ひらがなの練習').isJapanese, isTrue);
    expect(JapaneseDetector.detect(title: '漢字の練習').isJapanese, isTrue);
    expect(
      JapaneseDetector.detect(
        title: 'Morning news',
        channel: 'NHK World',
      ).isJapanese,
      isTrue,
    );
    expect(
      JapaneseDetector.detect(
        title: 'Quiet morning',
        language: 'ja-JP',
      ).isJapanese,
      isTrue,
    );
    expect(
      JapaneseDetector.detect(title: 'Japanese listening practice').isJapanese,
      isTrue,
    );
    expect(
      JapaneseDetector.detect(
        title: 'Perfect pasta',
        channel: 'Food Network',
      ).isJapanese,
      isFalse,
    );
  });

  test('throws a typed error for malformed output', () {
    expect(
      () => YoutubeJsonParser.parseSearch('not json'),
      throwsA(isA<YoutubeSearchParseException>()),
    );
    expect(
      () => YoutubeJsonParser.parseSearch(''),
      throwsA(isA<YoutubeSearchParseException>()),
    );
  });
}
