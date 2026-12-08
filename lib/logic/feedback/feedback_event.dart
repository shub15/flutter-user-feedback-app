import 'package:equatable/equatable.dart';

import '../../data/models/media.dart';
import '../../data/models/owner.dart';

sealed class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

class UserDetailsSubmitted extends FeedbackEvent {
  const UserDetailsSubmitted({
    required this.name,
    required this.email,
    required this.contact,
  });

  final String name;
  final String email;
  final String contact;

  @override
  List<Object?> get props => <Object?>[name, email, contact];
}

class BugDetailsSubmitted extends FeedbackEvent {
  const BugDetailsSubmitted({required this.title, required this.description});

  final String title;
  final String description;

  @override
  List<Object?> get props => <Object?>[title, description];
}

class MediaAdded extends FeedbackEvent {
  const MediaAdded(this.media);

  final List<PendingMedia> media;

  @override
  List<Object?> get props => <Object?>[media];
}

class MediaRemoved extends FeedbackEvent {
  const MediaRemoved(this.mediaId);

  final String mediaId;

  @override
  List<Object?> get props => <Object?>[mediaId];
}

class FeedbackSubmitRequested extends FeedbackEvent {
  const FeedbackSubmitRequested({required this.owner});

  final Owner owner;

  @override
  List<Object?> get props => <Object?>[owner];
}

class FeedbackReset extends FeedbackEvent {
  const FeedbackReset();
}

class FeedbackErrorDismissed extends FeedbackEvent {
  const FeedbackErrorDismissed();
}
