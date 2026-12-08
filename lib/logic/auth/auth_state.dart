import 'package:equatable/equatable.dart';

import '../../data/models/owner.dart';

enum AuthStatus { checking, unauthenticated, authenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.checking,
    this.owner,
    this.isBusy = false,
    this.errorMessage,
    this.firebaseAvailable = false,
  });

  final AuthStatus status;
  final Owner? owner;
  final bool isBusy;
  final String? errorMessage;
  final bool firebaseAvailable;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isDemo => owner?.isDemo ?? false;

  AuthState copyWith({
    AuthStatus? status,
    Owner? owner,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
    bool? firebaseAvailable,
  }) {
    return AuthState(
      status: status ?? this.status,
      owner: owner ?? this.owner,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      firebaseAvailable: firebaseAvailable ?? this.firebaseAvailable,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    owner,
    isBusy,
    errorMessage,
    firebaseAvailable,
  ];
}
