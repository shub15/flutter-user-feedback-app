import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/export_result.dart';
import '../../data/repositories/feedback_repository.dart';
import '../../data/services/biometric_service.dart';
import '../../data/services/csv_export_service.dart';
import '../../data/services/media_storage_service.dart';
import 'export_event.dart';
import 'export_state.dart';

/// Runs the authenticated, owner-only CSV export pipeline.
class ExportBloc extends Bloc<ExportEvent, ExportState> {
  ExportBloc({
    required FeedbackRepository feedbackRepository,
    required BiometricService biometricService,
    required CsvExportService csvExportService,
  }) : _feedbackRepository = feedbackRepository,
       _biometricService = biometricService,
       _csvExportService = csvExportService,
       super(const ExportState()) {
    on<ExportRequested>(_onExportRequested);
    on<ExportCountRequested>(_onCountRequested);
    on<ExportReset>(_onReset);
  }

  final FeedbackRepository _feedbackRepository;
  final BiometricService _biometricService;
  final CsvExportService _csvExportService;

  Future<void> _onExportRequested(
    ExportRequested event,
    Emitter<ExportState> emit,
  ) async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: ExportStatus.authenticating,
        clearResult: true,
        clearError: true,
      ),
    );

    try {
      final int count = await _feedbackRepository.countForOwner(
        event.owner.uid,
      );
      emit(state.copyWith(count: count));

      if (count == 0) {
        emit(
          state.copyWith(
            status: ExportStatus.failure,
            errorMessage:
                'There is nothing to export yet. Collect a feedback entry '
                'first, then try again.',
          ),
        );
        return;
      }

      final BiometricResult auth = await _biometricService.authenticate();
      if (!auth.isSuccess) {
        if (isClosed) return;
        emit(
          state.copyWith(
            status: ExportStatus.failure,
            errorMessage: auth.message ?? 'Authentication failed.',
          ),
        );
        return;
      }

      emit(state.copyWith(status: ExportStatus.exporting));
      final ExportResult result = await _csvExportService.export(event.owner);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ExportStatus.success,
          result: result,
          count: result.rowCount,
          clearError: true,
        ),
      );
    } on EmptyExportException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ExportStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    } on MediaStorageException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ExportStatus.failure,
          errorMessage:
              'The CSV could not be written to Downloads. ${error.message}',
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ExportStatus.failure,
          errorMessage: 'The export failed unexpectedly. Please try again.',
        ),
      );
    }
  }

  Future<void> _onCountRequested(
    ExportCountRequested event,
    Emitter<ExportState> emit,
  ) async {
    try {
      final int count = await _feedbackRepository.countForOwner(event.ownerUid);
      if (isClosed) return;
      emit(state.copyWith(count: count));
    } catch (_) {
      // The count is a convenience; no need to surface an error.
    }
  }

  void _onReset(ExportReset event, Emitter<ExportState> emit) {
    emit(ExportState(count: state.count, status: ExportStatus.idle));
  }
}
