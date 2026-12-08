import 'package:equatable/equatable.dart';

import '../../data/models/export_result.dart';

enum ExportStatus { idle, authenticating, exporting, success, failure }

class ExportState extends Equatable {
  const ExportState({
    this.status = ExportStatus.idle,
    this.count = 0,
    this.result,
    this.errorMessage,
  });

  final ExportStatus status;
  final int count;
  final ExportResult? result;
  final String? errorMessage;

  bool get isBusy =>
      status == ExportStatus.authenticating || status == ExportStatus.exporting;

  ExportState copyWith({
    ExportStatus? status,
    int? count,
    ExportResult? result,
    String? errorMessage,
    bool clearResult = false,
    bool clearError = false,
  }) {
    return ExportState(
      status: status ?? this.status,
      count: count ?? this.count,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, count, result, errorMessage];
}
