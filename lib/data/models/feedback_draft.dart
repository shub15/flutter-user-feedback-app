import 'package:equatable/equatable.dart';

import 'media.dart';

/// In-progress feedback as the respondent moves through the flow.
class FeedbackDraft extends Equatable {
  const FeedbackDraft({
    this.userName = '',
    this.userEmail = '',
    this.userContact = '',
    this.issueTitle = '',
    this.description = '',
    this.media = const <PendingMedia>[],
  });

  final String userName;
  final String userEmail;
  final String userContact;
  final String issueTitle;
  final String description;
  final List<PendingMedia> media;

  bool get hasUserDetails =>
      userName.trim().isNotEmpty &&
      userEmail.trim().isNotEmpty &&
      userContact.trim().isNotEmpty;

  bool get hasIssue => issueTitle.trim().isNotEmpty;

  bool get isComplete =>
      hasUserDetails && hasIssue && description.trim().isNotEmpty;

  bool get isEmpty =>
      userName.isEmpty &&
      userEmail.isEmpty &&
      userContact.isEmpty &&
      issueTitle.isEmpty &&
      description.isEmpty &&
      media.isEmpty;

  FeedbackDraft copyWith({
    String? userName,
    String? userEmail,
    String? userContact,
    String? issueTitle,
    String? description,
    List<PendingMedia>? media,
  }) {
    return FeedbackDraft(
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userContact: userContact ?? this.userContact,
      issueTitle: issueTitle ?? this.issueTitle,
      description: description ?? this.description,
      media: media ?? this.media,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    userName,
    userEmail,
    userContact,
    issueTitle,
    description,
    media,
  ];
}
