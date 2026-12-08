import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

class DemoSignInRequested extends AuthEvent {
  const DemoSignInRequested();
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}

class AuthErrorDismissed extends AuthEvent {
  const AuthErrorDismissed();
}
