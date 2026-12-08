import 'dart:io';

import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/media/media_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('media store hashes, dedupes and copies atomically', () async {
    final root = await Directory.systemTemp.createTemp('andillo-store-');
    final sourceDirectory = await Directory.systemTemp.createTemp(
      'andillo-source-',
    );
    addTearDown(() async {
      for (final directory in [root, sourceDirectory]) {
        if (directory.existsSync()) {
          await directory.delete(recursive: true);
        }
      }
    });

    final store = MediaStore(root);
    final first = File(p.join(sourceDirectory.path, 'first.m4a'))
      ..writeAsBytesSync([1, 2, 3, 4, 5]);
    final second = File(p.join(sourceDirectory.path, 'second.m4a'))
      ..writeAsBytesSync([1, 2, 3, 4, 5]);

    final storedFirst = await store.storeFile(first, kind: MediaKind.audio);
    final storedSecond = await store.storeFile(second, kind: MediaKind.audio);

    expect(storedFirst.sha256, storedSecond.sha256);
    expect(storedFirst.relativePath, storedSecond.relativePath);
    expect(storedFirst.bytes, 5);
    expect(
      File(p.join(root.path, storedFirst.relativePath)).existsSync(),
      isTrue,
    );
    expect(
      Directory(p.join(root.path, 'media'))
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => p.extension(file.path) == '.m4a'),
      hasLength(1),
    );
  });

  test('media store can delete the source after storing', () async {
    final root = await Directory.systemTemp.createTemp('andillo-store-');
    final source = File(p.join(root.path, 'tmp.webp'))
      ..writeAsBytesSync([9, 8, 7]);
    addTearDown(() async {
      if (root.existsSync()) {
        await root.delete(recursive: true);
      }
    });

    final stored = await MediaStore(root)
        .storeFile(source, kind: MediaKind.image, deleteSource: true);

    expect(source.existsSync(), isFalse);
    expect(File(p.join(root.path, stored.relativePath)).existsSync(), isTrue);
  });
}
