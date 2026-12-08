import 'dart:io';

enum MediaKind {
  audio('audio', 'm4a', 'audio/mp4'),
  video('video', 'mp4', 'video/mp4'),
  image('image', 'webp', 'image/webp');

  MediaKind(this.value, this.extension, this.mime);

  final String value;
  final String extension;
  final String mime;

  static MediaKind fromValue(String value) {
    return MediaKind.values.firstWhere(
      (kind) => kind.value == value,
      orElse: () => MediaKind.audio,
    );
  }
}

class MediaAsset {
  const MediaAsset({
    required this.id,
    required this.sha256,
    required this.kind,
    required this.mime,
    required this.relativePath,
    required this.bytes,
    required this.refCount,
    required this.createdAt,
    this.width,
    this.height,
    this.durationMs,
  });

  final String id;
  final String sha256;
  final MediaKind kind;
  final String mime;
  final String relativePath;
  final int bytes;
  final int? width;
  final int? height;
  final int? durationMs;
  final int refCount;
  final DateTime createdAt;
}

class StoredMedia {
  const StoredMedia({
    required this.sha256,
    required this.kind,
    required this.mime,
    required this.relativePath,
    required this.file,
    required this.bytes,
    this.width,
    this.height,
    this.durationMs,
  });

  final String sha256;
  final MediaKind kind;
  final String mime;
  final String relativePath;
  final File file;
  final int bytes;
  final int? width;
  final int? height;
  final int? durationMs;
}

enum MediaJobStatus {
  pending,
  running,
  done,
  error,
  cancelled;

  static MediaJobStatus fromValue(String value) {
    return MediaJobStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => MediaJobStatus.pending,
    );
  }
}

class MediaJob {
  const MediaJob({
    required this.id,
    required this.kind,
    required this.status,
    required this.progress,
    required this.attempts,
    required this.payload,
    required this.createdAt,
    this.noteId,
    this.error,
    this.startedAt,
    this.finishedAt,
  });

  final String id;
  final String? noteId;
  final MediaKind kind;
  final MediaJobStatus status;
  final double progress;
  final int attempts;
  final String? error;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
}

class MediaJobPayload {
  const MediaJobPayload({
    required this.sourcePath,
    required this.startMs,
    required this.endMs,
    required this.role,
    this.audioTrack = 0,
    this.paddingMs = 150,
    this.videoHeight = 540,
    this.crf = 28,
    this.fade = true,
  });

  factory MediaJobPayload.fromJson(Map<String, dynamic> json) {
    return MediaJobPayload(
      sourcePath: json['sourcePath'] as String? ?? '',
      startMs: json['startMs'] as int? ?? 0,
      endMs: json['endMs'] as int? ?? 0,
      role: json['role'] as String? ?? 'sentence_audio',
      audioTrack: json['audioTrack'] as int? ?? 0,
      paddingMs: json['paddingMs'] as int? ?? 150,
      videoHeight: json['videoHeight'] as int? ?? 540,
      crf: json['crf'] as int? ?? 28,
      fade: json['fade'] as bool? ?? true,
    );
  }

  final String sourcePath;
  final int startMs;
  final int endMs;
  final String role;
  final int audioTrack;
  final int paddingMs;
  final int videoHeight;
  final int crf;
  final bool fade;

  Map<String, dynamic> toJson() => {
    'sourcePath': sourcePath,
    'startMs': startMs,
    'endMs': endMs,
    'role': role,
    'audioTrack': audioTrack,
    'paddingMs': paddingMs,
    'videoHeight': videoHeight,
    'crf': crf,
    'fade': fade,
  };
}
