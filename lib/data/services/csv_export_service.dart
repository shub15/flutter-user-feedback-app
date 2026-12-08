import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../core/formatters.dart';
import '../models/export_result.dart';
import '../models/feedback_entry.dart';
import '../models/owner.dart';
import '../repositories/feedback_repository.dart';
import 'media_storage_service.dart';

class EmptyExportException implements Exception {
  const EmptyExportException();

  @override
  String toString() => 'There is no feedback to export yet.';
}

/// Builds the owner-scoped CSV and writes it to the public Downloads folder.
class CsvExportService {
  CsvExportService({
    required FeedbackRepository feedbackRepository,
    required MediaStorageService mediaStorage,
  }) : _feedbackRepository = feedbackRepository,
       _mediaStorage = mediaStorage;

  static const List<String> header = <String>[
    'Device Owner',
    'User Details',
    'User Device',
    'Bug/Issue',
    'Description and Media Links',
  ];

  final FeedbackRepository _feedbackRepository;
  final MediaStorageService _mediaStorage;
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

  Future<ExportResult> export(Owner owner) async {
    final List<FeedbackEntry> entries = await _feedbackRepository.allForOwner(
      owner.uid,
    );
    if (entries.isEmpty) {
      throw const EmptyExportException();
    }

    final String fileName =
        'echo_feedback_${Formatters.fileStamp(DateTime.now())}.csv';
    final StoredFile stored = await _mediaStorage.saveBytes(
      fileName: fileName,
      bytes: utf8.encode(buildCsv(entries)),
      mimeType: 'text/csv',
      subfolder: 'Exports',
    );

    return ExportResult(
      fileName: stored.fileName,
      uri: stored.uri,
      relativePath: stored.relativePath,
      rowCount: entries.length,
      exportedAt: DateTime.now(),
    );
  }

  /// Encodes a UTF-8 BOM so Excel opens the file with the right encoding.
  @visibleForTesting
  String buildCsv(List<FeedbackEntry> entries) {
    final List<List<String>> rows = <List<String>>[
      header,
      ...entries.map(_rowForEntry),
    ];
    return Csv(addBom: true).encode(rows);
  }

  List<String> _rowForEntry(FeedbackEntry entry) {
    final String mediaLines = entry.media.isEmpty
        ? 'No media attached'
        : entry.media
              .map((media) => '${media.relativePath} (${media.uri})')
              .join('\n');

    return <String>[
      '${entry.ownerName}\n${entry.ownerEmail}',
      '${entry.userName}\n${entry.userEmail}\n${entry.userContact}',
      '${entry.deviceModel}\n${entry.deviceOs}',
      entry.issueTitle,
      '${entry.description.trim()}\n\n'
          'Reported: ${_dateFormat.format(entry.createdAt.toLocal())}\n'
          'Media files:\n$mediaLines',
    ];
  }
}
