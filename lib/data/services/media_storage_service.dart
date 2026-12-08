import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_config.dart';
import '../../core/formatters.dart';
import '../models/media.dart';

class MediaStorageException implements Exception {
  MediaStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A file written to either MediaStore (Android) or the public file system.
class StoredFile {
  const StoredFile({
    required this.fileName,
    required this.uri,
    required this.relativePath,
    required this.mimeType,
  });

  final String fileName;
  final String uri;
  final String relativePath;
  final String mimeType;
}

/// Writes attachments and exports into the device's public Downloads folder.
///
/// On Android 10+ the files are inserted through the MediaStore API using a
/// small platform channel. Older Android versions and other platforms use a
/// direct file-system fallback.
class MediaStorageService {
  MediaStorageService({bool? useMediaStore})
    : _useMediaStore = useMediaStore ?? Platform.isAndroid;

  static const MethodChannel _channel = MethodChannel(
    'com.example.user_feedback/storage',
  );
  static const Uuid _uuid = Uuid();

  final bool _useMediaStore;

  Future<StoredFile> saveMedia(PendingMedia media) async {
    final String fileName = _preparedName(media.fileName);
    if (_useMediaStore) {
      try {
        return await _saveToMediaStore(
          sourcePath: media.path,
          fileName: fileName,
          mimeType: media.mimeType,
          subfolder: 'Media',
        );
      } on MissingPluginException {
        // Tests and unsupported embedders fall through to the file system.
      }
    }
    return _saveToFileSystem(
      sourcePath: media.path,
      fileName: fileName,
      mimeType: media.mimeType,
      subfolder: 'Media',
    );
  }

  Future<StoredFile> saveBytes({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String subfolder = 'Exports',
  }) async {
    final Uint8List data = Uint8List.fromList(bytes);
    if (_useMediaStore) {
      try {
        return await _saveToMediaStore(
          bytes: data,
          fileName: fileName,
          mimeType: mimeType,
          subfolder: subfolder,
        );
      } on MissingPluginException {
        // Fall through.
      }
    }
    return _saveToFileSystem(
      bytes: data,
      fileName: fileName,
      mimeType: mimeType,
      subfolder: subfolder,
    );
  }

  Future<StoredFile> _saveToMediaStore({
    String? sourcePath,
    Uint8List? bytes,
    required String fileName,
    required String mimeType,
    required String subfolder,
  }) async {
    final Map<Object?, Object?>? result = await _channel
        .invokeMethod<Map<Object?, Object?>>('saveFile', <String, Object?>{
          'sourcePath': sourcePath,
          'bytes': bytes,
          'fileName': fileName,
          'mimeType': mimeType,
          'subfolder': subfolder,
        });

    if (result == null) {
      throw MediaStorageException('The file could not be saved.');
    }

    final String? uri = result['uri'] as String?;
    final String? relativePath = result['relativePath'] as String?;
    final String? savedName = result['fileName'] as String?;

    if (uri == null || relativePath == null) {
      throw MediaStorageException(
        'The file was saved, but its location could not be resolved.',
      );
    }

    return StoredFile(
      fileName: savedName ?? fileName,
      uri: uri,
      relativePath: relativePath,
      mimeType: mimeType,
    );
  }

  Future<StoredFile> _saveToFileSystem({
    String? sourcePath,
    Uint8List? bytes,
    required String fileName,
    required String mimeType,
    required String subfolder,
  }) async {
    try {
      Directory? downloads;
      try {
        downloads = await getDownloadsDirectory();
      } catch (_) {
        // iOS has no shared Downloads directory; use app documents instead.
      }
      final Directory base =
          downloads ?? await getApplicationDocumentsDirectory();
      final Directory folder = Directory(
        p.join(base.path, AppConfig.downloadFolder, subfolder),
      );
      await folder.create(recursive: true);

      final File target = File(p.join(folder.path, fileName));
      if (sourcePath != null) {
        await File(sourcePath).copy(target.path);
      } else if (bytes != null) {
        await target.writeAsBytes(bytes, flush: true);
      } else {
        throw MediaStorageException('No file content was supplied.');
      }

      return StoredFile(
        fileName: fileName,
        uri: target.uri.toString(),
        relativePath: target.path,
        mimeType: mimeType,
      );
    } on MediaStorageException {
      rethrow;
    } catch (error) {
      throw MediaStorageException(
        'Could not write to the Downloads folder: $error',
      );
    }
  }

  String _preparedName(String original) {
    String name = p.basename(original.trim());
    if (name.isEmpty) name = 'attachment';
    name = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (name.length > 80) {
      final String extension = p.extension(name);
      name = '${name.substring(0, 60)}$extension';
    }
    final String stamp = Formatters.fileStamp(DateTime.now());
    final String nonce = _uuid.v4().substring(0, 6);
    return '${stamp}_${nonce}_$name';
  }
}
