import 'package:equatable/equatable.dart';

import '../../data/models/feedback_draft.dart';
import '../../data/models/feedback_entry.dart';

enum FeedbackStatus { editing, submitting, submitted, failure }

class FeedbackState extends Equatable {
  const FeedbackState({
    this.draft = const FeedbackDraft(),
    this.status = FeedbackStatus.editing,
    this.submittedEntry,
    this.errorMessage,
    this.maxMedia = 6,
  });

  final FeedbackDraft draft;
  final FeedbackStatus status;
  final FeedbackEntry? submittedEntry;
  final String? errorMessage;
  final int maxMedia;

  bool get isSubmitting => status == FeedbackStatus.submitting;
  bool get isSubmitted => status == FeedbackStatus.submitted;
  bool get canAddMedia => draft.media.length < maxMedia;

  FeedbackState copyWith({
    FeedbackDraft? draft,
    FeedbackStatus? status,
    FeedbackEntry? submittedEntry,
    String? errorMessage,
    bool clearError = false,
    int? maxMedia,
  }) {
    return FeedbackState(
      draft: draft ?? this.draft,
      status: status ?? this.status,
      submittedEntry: submittedEntry ?? this.submittedEntry,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      maxMedia: maxMedia ?? this.maxMedia,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    draft,
    status,
    submittedEntry,
    errorMessage,
    maxMedia,
  ];
}
