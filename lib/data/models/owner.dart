import 'package:equatable/equatable.dart';

import '../../core/formatters.dart';

/// The authenticated device owner (the only person allowed to collect data).
class Owner extends Equatable {
  const Owner({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.isDemo = false,
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final bool isDemo;

  String get initials => Formatters.initials(name);

  String get firstName => Formatters.firstName(name);

  Map<String, Object?> toDbMap() => <String, Object?>{
    'uid': uid,
    'display_name': name,
    'email': email,
    'photo_url': photoUrl,
    'last_login_at': DateTime.now().toUtc().toIso8601String(),
  };

  @override
  List<Object?> get props => <Object?>[uid, name, email, photoUrl, isDemo];
}
