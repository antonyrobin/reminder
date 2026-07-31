import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firebase_sync_service.dart';
import '../../../core/services/local_storage_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LocalStorageService _storage;
  final FirebaseSyncService _syncService;

  AuthBloc(this._storage, this._syncService) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignInWithGoogle>(_onSignInWithGoogle);
    on<AuthSignInWithEmail>(_onSignInWithEmail);
    on<AuthSignInWithApple>(_onSignInWithApple);
    on<AuthSignInAsGuest>(_onSignInAsGuest);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onAuthCheckRequested(
      AuthCheckRequested event, Emitter<AuthState> emit) async {
    final user = _storage.getUser();
    if (user != null) {
      emit(Authenticated(user));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onSignInWithGoogle(
      AuthSignInWithGoogle event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _syncService.signInWithGoogle();
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthFailure('Failed to sign in with Google: $e'));
    }
  }

  Future<void> _onSignInWithEmail(
      AuthSignInWithEmail event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _syncService.signInWithEmail(event.email, event.password);
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthFailure('Failed to sign in: $e'));
    }
  }

  Future<void> _onSignInWithApple(
      AuthSignInWithApple event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _syncService.signInWithApple();
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthFailure('Failed to sign in with Apple: $e'));
    }
  }

  Future<void> _onSignInAsGuest(
      AuthSignInAsGuest event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final guest = await _syncService.signInAsGuest();
      emit(Authenticated(guest));
    } catch (e) {
      emit(AuthFailure('Failed to start Guest Mode: $e'));
    }
  }

  Future<void> _onSignOutRequested(
      AuthSignOutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await _syncService.signOut();
    emit(Unauthenticated());
  }
}
