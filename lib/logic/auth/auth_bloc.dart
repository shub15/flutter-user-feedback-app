import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_config.dart';
import '../../data/models/owner.dart';
import '../../data/repositories/owner_repository.dart';
import '../../data/services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Owns the owner session and enforces that only a signed-in owner can reach
/// the feedback flow.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthService authService,
    required OwnerRepository ownerRepository,
  }) : _authService = authService,
       _ownerRepository = ownerRepository,
       super(AuthState(firebaseAvailable: authService.isFirebaseAvailable)) {
    on<AuthStarted>(_onStarted);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<DemoSignInRequested>(_onDemoSignInRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<AuthErrorDismissed>(_onErrorDismissed);
  }

  final AuthService _authService;
  final OwnerRepository _ownerRepository;
  StreamSubscription<Owner?>? _subscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(
      state.copyWith(
        status: AuthStatus.checking,
        clearError: true,
        firebaseAvailable: _authService.isFirebaseAvailable,
      ),
    );

    await _subscription?.cancel();
    _subscription = _authService.authStateChanges().listen(
      (Owner? owner) {
        if (isClosed) return;
        if (owner == null) {
          if (state.isDemo) return;
          emit(
            AuthState(
              status: AuthStatus.unauthenticated,
              firebaseAvailable: _authService.isFirebaseAvailable,
            ),
          );
          return;
        }
        _persistOwner(owner);
        emit(
          AuthState(
            status: AuthStatus.authenticated,
            owner: owner,
            firebaseAvailable: _authService.isFirebaseAvailable,
          ),
        );
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            firebaseAvailable: _authService.isFirebaseAvailable,
            errorMessage:
                'Your session could not be restored. '
                'Please sign in again.',
          ),
        );
      },
    );

    final Owner? current = _authService.currentOwner;
    if (current != null) {
      _persistOwner(current);
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          owner: current,
          firebaseAvailable: _authService.isFirebaseAvailable,
        ),
      );
    } else if (!_authService.isFirebaseAvailable) {
      emit(
        AuthState(status: AuthStatus.unauthenticated, firebaseAvailable: false),
      );
    } else if (state.status == AuthStatus.checking) {
      // authStateChanges emits immediately with the current session; this is a
      // safety net in case a platform stream is slow to produce its first event.
      emit(
        AuthState(status: AuthStatus.unauthenticated, firebaseAvailable: true),
      );
    }
  }

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        isBusy: true,
        status: AuthStatus.unauthenticated,
        clearError: true,
      ),
    );

    try {
      final Owner owner = await _authService.signInWithGoogle();
      await _ownerRepository.save(owner);
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          owner: owner,
          firebaseAvailable: _authService.isFirebaseAvailable,
        ),
      );
    } on AuthException catch (error) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          isBusy: false,
          errorMessage: error.message,
          firebaseAvailable: _authService.isFirebaseAvailable,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          isBusy: false,
          errorMessage: 'Sign-in failed. Please try again.',
          firebaseAvailable: _authService.isFirebaseAvailable,
        ),
      );
    }
  }

  Future<void> _onDemoSignInRequested(
    DemoSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isBusy) return;
    const Owner demoOwner = Owner(
      uid: AppConfig.demoOwnerUid,
      name: AppConfig.demoOwnerName,
      email: AppConfig.demoOwnerEmail,
      isDemo: true,
    );
    await _ownerRepository.save(demoOwner);
    if (isClosed) return;
    emit(
      AuthState(
        status: AuthStatus.authenticated,
        owner: demoOwner,
        firebaseAvailable: _authService.isFirebaseAvailable,
      ),
    );
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.checking, isBusy: true));
    try {
      await _authService.signOut();
    } catch (_) {
      // Local state is still cleared even if the remote sign-out fails.
    }
    if (isClosed) return;
    emit(
      AuthState(
        status: AuthStatus.unauthenticated,
        firebaseAvailable: _authService.isFirebaseAvailable,
      ),
    );
  }

  void _onErrorDismissed(AuthErrorDismissed event, Emitter<AuthState> emit) {
    emit(state.copyWith(clearError: true));
  }

  void _persistOwner(Owner owner) {
    unawaited(_ownerRepository.save(owner));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
