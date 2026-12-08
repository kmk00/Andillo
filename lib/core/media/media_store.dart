import 'dart:async';
import 'dart:io';

import 'package:andillo/core/media/media_models.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

class MediaStore {
  MediaStore(this.rootDirectory);

  final Directory rootDirectory;

  Future<StoredMedia> storeFile(
    File source, {
    required MediaKind kind,
    String? extension,
    String? mime,
    int? width,
    int? height,
    int? durationMs,
    bool deleteSource = false,
  }) async {
    if (!source.existsSync()) {
      throw FileSystemException('Media source not found', source.path);
    }
    final digest = await sha256.bind(source.openRead()).first;
    final sha = digest.toString();
    final ext = extension ?? kind.extension;
    final relativePath = p.join('media', sha.substring(0, 2), '$sha.$ext');
    final target = File(p.join(rootDirectory.path, relativePath));
    await target.parent.create(recursive: true);

    if (!target.existsSync()) {
      final tmp = File('${target.path}.tmp');
      try {
        await source.openRead().pipe(tmp.openWrite());
        final handle = await tmp.open(mode: FileMode.append);
        try {
          await handle.flush();
        } finally {
          await handle.close();
        }
        await tmp.rename(target.path);
      } finally {
        if (tmp.existsSync()) {
          await tmp.delete();
        }
      }
    }

    final bytes = await target.length();
    if (deleteSource && source.path != target.path && source.existsSync()) {
      await source.delete();
    }
    return StoredMedia(
      sha256: sha,
      kind: kind,
      mime: mime ?? kind.mime,
      relativePath: relativePath,
      file: target,
      bytes: bytes,
      width: width,
      height: height,
      durationMs: durationMs,
    );
  }

  File fileFor(MediaAsset asset) {
    return File(p.join(rootDirectory.path, asset.relativePath));
  }

  Future<bool> deleteAssetFile(MediaAsset asset) async {
    final file = fileFor(asset);
    if (!file.existsSync()) {
      return false;
    }
    await file.delete();
    return true;
  }
}
