import 'package:equatable/equatable.dart';

/// Details about a CSV that was written to scoped storage.
class ExportResult extends Equatable {
  const ExportResult({
    required this.fileName,
    required this.uri,
    required this.relativePath,
    required this.rowCount,
    required this.exportedAt,
  });

  final String fileName;
  final String uri;
  final String relativePath;
  final int rowCount;
  final DateTime exportedAt;

  @override
  List<Object?> get props => <Object?>[
    fileName,
    uri,
    relativePath,
    rowCount,
    exportedAt,
  ];
}
