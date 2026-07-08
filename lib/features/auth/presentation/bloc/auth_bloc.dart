import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe/core/network/session_expired_notifier.dart';
import 'package:recipe/features/auth/domain/entities/user.dart';
import 'package:recipe/features/auth/domain/repositories/auth_repository.dart';
import 'package:recipe/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:recipe/features/auth/domain/usecases/login_usecase.dart';
import 'package:recipe/features/auth/domain/usecases/logout_usecase.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final LogoutUseCase logoutUseCase;
  final AuthRepository authRepository;
  final SessionExpiredNotifier sessionExpiredNotifier;

  StreamSubscription? _sessionExpiredSubscription;

  AuthBloc({
    required this.loginUseCase,
    required this.getCurrentUserUseCase,
    required this.logoutUseCase,
    required this.authRepository,
    required this.sessionExpiredNotifier,
  }) : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);

    _sessionExpiredSubscription = sessionExpiredNotifier.stream.listen((_) {
      add(const AuthSessionExpired());
    });
  }

  Future<void> _onCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    final hasSession = await authRepository.hasActiveSession();
    if (!hasSession) {
      emit(const AuthUnauthenticated());
      return;
    }

    // Instant auto-login from cached user, refreshed silently in background.
    final cachedUser = await authRepository.getCachedUser();
    if (cachedUser != null) {
      emit(AuthAuthenticated(cachedUser));
    }

    final result = await getCurrentUserUseCase();
    result.fold(
      (failure) {
        if (cachedUser == null) emit(const AuthUnauthenticated());
      },
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await loginUseCase(username: event.username, password: event.password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await logoutUseCase();
    emit(const AuthUnauthenticated());
  }

  Future<void> _onSessionExpired(AuthSessionExpired event, Emitter<AuthState> emit) async {
    await logoutUseCase();
    emit(const AuthError('Your session has expired. Please login again.'));
    emit(const AuthUnauthenticated());
  }

  @override
  Future<void> close() {
    _sessionExpiredSubscription?.cancel();
    return super.close();
  }
}
