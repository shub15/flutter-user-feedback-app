import 'package:equatable/equatable.dart';

import 'media.dart';

/// A completed feedback submission, ready for local storage and CSV export.
class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    this.id,
    required this.ownerUid,
    required this.ownerName,
    required this.ownerEmail,
    required this.userName,
    required this.userEmail,
    required this.userContact,
    required this.deviceModel,
    required this.deviceOs,
    required this.issueTitle,
    required this.description,
    required this.media,
    required this.createdAt,
  });

  final int? id;
  final String ownerUid;
  final String ownerName;
  final String ownerEmail;
  final String userName;
  final String userEmail;
  final String userContact;
  final String deviceModel;
  final String deviceOs;
  final String issueTitle;
  final String description;
  final List<StoredMedia> media;
  final DateTime createdAt;

  FeedbackEntry copyWith({int? id}) {
    return FeedbackEntry(
      id: id ?? this.id,
      ownerUid: ownerUid,
      ownerName: ownerName,
      ownerEmail: ownerEmail,
      userName: userName,
      userEmail: userEmail,
      userContact: userContact,
      deviceModel: deviceModel,
      deviceOs: deviceOs,
      issueTitle: issueTitle,
      description: description,
      media: media,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toDbMap() => <String, Object?>{
    'owner_uid': ownerUid,
    'owner_name': ownerName,
    'owner_email': ownerEmail,
    'user_name': userName,
    'user_email': userEmail,
    'user_contact': userContact,
    'device_model': deviceModel,
    'device_os': deviceOs,
    'issue_title': issueTitle,
    'description': description,
    'media_json': StoredMedia.encodeList(media),
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  factory FeedbackEntry.fromDbMap(Map<String, Object?> map) {
    return FeedbackEntry(
      id: map['id'] as int?,
      ownerUid: map['owner_uid'] as String? ?? '',
      ownerName: map['owner_name'] as String? ?? '',
      ownerEmail: map['owner_email'] as String? ?? '',
      userName: map['user_name'] as String? ?? '',
      userEmail: map['user_email'] as String? ?? '',
      userContact: map['user_contact'] as String? ?? '',
      deviceModel: map['device_model'] as String? ?? 'Unknown device',
      deviceOs: map['device_os'] as String? ?? 'Unknown OS',
      issueTitle: map['issue_title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      media: StoredMedia.decodeList(map['media_json'] as String?),
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    ownerUid,
    ownerName,
    ownerEmail,
    userName,
    userEmail,
    userContact,
    deviceModel,
    deviceOs,
    issueTitle,
    description,
    media,
    createdAt,
  ];
}
