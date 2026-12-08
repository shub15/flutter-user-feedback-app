import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/feedback_entry.dart';
import '../../data/models/media.dart';
import '../../data/repositories/feedback_repository.dart';
import '../../data/services/device_info_service.dart';
import '../../data/services/media_storage_service.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

/// Drives the four-step feedback wizard and persists the finished report.
class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({
    required FeedbackRepository feedbackRepository,
    required MediaStorageService mediaStorage,
    required DeviceInfoService deviceInfo,
  }) : _feedbackRepository = feedbackRepository,
       _mediaStorage = mediaStorage,
       _deviceInfo = deviceInfo,
       super(const FeedbackState()) {
    on<UserDetailsSubmitted>(_onUserDetailsSubmitted);
    on<BugDetailsSubmitted>(_onBugDetailsSubmitted);
    on<MediaAdded>(_onMediaAdded);
    on<MediaRemoved>(_onMediaRemoved);
    on<FeedbackSubmitRequested>(_onSubmitRequested);
    on<FeedbackReset>(_onReset);
    on<FeedbackErrorDismissed>(_onErrorDismissed);
  }

  final FeedbackRepository _feedbackRepository;
  final MediaStorageService _mediaStorage;
  final DeviceInfoService _deviceInfo;

  void _onUserDetailsSubmitted(
    UserDetailsSubmitted event,
    Emitter<FeedbackState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          userName: event.name.trim(),
          userEmail: event.email.trim(),
          userContact: event.contact.trim(),
        ),
        clearError: true,
        status: FeedbackStatus.editing,
      ),
    );
  }

  void _onBugDetailsSubmitted(
    BugDetailsSubmitted event,
    Emitter<FeedbackState> emit,
  ) {
    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          issueTitle: event.title.trim(),
          description: event.description.trim(),
        ),
        clearError: true,
        status: FeedbackStatus.editing,
      ),
    );
  }

  void _onMediaAdded(MediaAdded event, Emitter<FeedbackState> emit) {
    final Set<String> existingPaths = state.draft.media
        .map((PendingMedia item) => item.path)
        .toSet();
    final List<PendingMedia> additions = event.media
        .where((PendingMedia item) => existingPaths.add(item.path))
        .toList(growable: false);

    final int available = state.maxMedia - state.draft.media.length;
    if (available <= 0 || additions.isEmpty) return;

    final List<PendingMedia> updated = <PendingMedia>[
      ...state.draft.media,
      ...additions.take(available),
    ];
    emit(state.copyWith(draft: state.draft.copyWith(media: updated)));
  }

  void _onMediaRemoved(MediaRemoved event, Emitter<FeedbackState> emit) {
    final List<PendingMedia> updated = state.draft.media
        .where((PendingMedia item) => item.id != event.mediaId)
        .toList(growable: false);
    emit(state.copyWith(draft: state.draft.copyWith(media: updated)));
  }

  Future<void> _onSubmitRequested(
    FeedbackSubmitRequested event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state.isSubmitting) return;

    final draft = state.draft;
    if (!draft.isComplete) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage:
              'A few details are missing. Go back and complete the form.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: FeedbackStatus.submitting, clearError: true));

    try {
      final device = await _deviceInfo.snapshot();

      final List<StoredMedia> storedMedia = <StoredMedia>[];
      for (final PendingMedia media in draft.media) {
        final StoredFile file = await _mediaStorage.saveMedia(media);
        storedMedia.add(
          StoredMedia(
            displayName: file.fileName,
            uri: file.uri,
            relativePath: file.relativePath,
            mimeType: file.mimeType,
            kind: media.kind,
          ),
        );
      }

      final FeedbackEntry entry = FeedbackEntry(
        ownerUid: event.owner.uid,
        ownerName: event.owner.name,
        ownerEmail: event.owner.email,
        userName: draft.userName,
        userEmail: draft.userEmail,
        userContact: draft.userContact,
        deviceModel: device.model,
        deviceOs: device.os,
        issueTitle: draft.issueTitle,
        description: draft.description,
        media: storedMedia,
        createdAt: DateTime.now(),
      );

      final FeedbackEntry saved = await _feedbackRepository.save(entry);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FeedbackStatus.submitted,
          submittedEntry: saved,
          clearError: true,
        ),
      );
    } on MediaStorageException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage:
              'Your attachments could not be saved to Downloads. '
              '${error.message}',
        ),
      );
    } on PlatformException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage:
              'Device storage rejected the file (${error.code}). '
              'Check available space and try again.',
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          errorMessage:
              'We could not save the feedback. Please try again in a moment.',
        ),
      );
    }
  }

  void _onReset(FeedbackReset event, Emitter<FeedbackState> emit) {
    emit(FeedbackState(maxMedia: state.maxMedia));
  }

  void _onErrorDismissed(
    FeedbackErrorDismissed event,
    Emitter<FeedbackState> emit,
  ) {
    emit(
      state.copyWith(
        clearError: true,
        status: state.status == FeedbackStatus.failure
            ? FeedbackStatus.editing
            : state.status,
      ),
    );
  }
}
