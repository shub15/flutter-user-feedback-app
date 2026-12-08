import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../../core/formatters.dart';

enum MediaKind {
  image,
  video;

  bool get isVideo => this == MediaKind.video;

  static MediaKind parse(String? value) {
    return value == MediaKind.video.name ? MediaKind.video : MediaKind.image;
  }
}

/// A file chosen by the user, before it has been copied into scoped storage.
class PendingMedia extends Equatable {
  const PendingMedia({
    required this.id,
    required this.path,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.kind,
  });

  final String id;
  final String path;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final MediaKind kind;

  String get formattedSize => Formatters.bytes(sizeBytes);

  @override
  List<Object?> get props => <Object?>[
    id,
    path,
    fileName,
    mimeType,
    sizeBytes,
    kind,
  ];
}

/// A media file that has been written into the public Downloads folder.
class StoredMedia extends Equatable {
  const StoredMedia({
    required this.displayName,
    required this.uri,
    required this.relativePath,
    required this.mimeType,
    required this.kind,
  });

  final String displayName;
  final String uri;
  final String relativePath;
  final String mimeType;
  final MediaKind kind;

  Map<String, Object?> toJson() => <String, Object?>{
    'displayName': displayName,
    'uri': uri,
    'relativePath': relativePath,
    'mimeType': mimeType,
    'kind': kind.name,
  };

  factory StoredMedia.fromJson(Map<String, Object?> json) {
    return StoredMedia(
      displayName: json['displayName'] as String? ?? 'attachment',
      uri: json['uri'] as String? ?? '',
      relativePath: json['relativePath'] as String? ?? '',
      mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
      kind: MediaKind.parse(json['kind'] as String?),
    );
  }

  static String encodeList(List<StoredMedia> media) {
    return jsonEncode(media.map((StoredMedia item) => item.toJson()).toList());
  }

  static List<StoredMedia> decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const <StoredMedia>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <StoredMedia>[];
      return decoded
          .whereType<Map<String, Object?>>()
          .map(StoredMedia.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const <StoredMedia>[];
    }
  }

  @override
  List<Object?> get props => <Object?>[
    displayName,
    uri,
    relativePath,
    mimeType,
    kind,
  ];
}
