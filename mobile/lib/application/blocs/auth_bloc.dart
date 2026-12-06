import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/abs_repositories/i_auth_repository.dart';
import '../../domain/core/either.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/registration_result_entity.dart';
import '../../domain/value_objects/email_address.dart';
import '../../domain/value_objects/full_name.dart';
import '../../domain/value_objects/password.dart';
import 'auth_event.dart';
import 'auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthSessionRestoreRequested>(_onSessionRestoreRequested);
    on<LoginRequested>(_onLoginRequested);
    on<RegistrationRequested>(_onRegistrationRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  final IAuthRepository _repository;

  Future<void> _onSessionRestoreRequested(
    AuthSessionRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final Either<Failure, User?> result = await _repository.restoreSession();
    result.fold(
      (Failure failure) => emit(AuthFailure(failure.message)),
      (User? user) =>
          emit(user == null ? const AuthInitial() : AuthLoginSuccess(user)),
    );
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final Either<Failure, User> result = await _repository.login(
        email: EmailAddress(event.email),
        password: Password(event.password),
      );
      result.fold(
        (Failure failure) => emit(AuthFailure(failure.message)),
        (User user) => emit(AuthLoginSuccess(user)),
      );
    } on FormatException catch (exception) {
      emit(AuthFailure(exception.message));
    }
  }

  Future<void> _onRegistrationRequested(
    RegistrationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final Either<Failure, RegistrationResult> result = await _repository
          .register(
            email: EmailAddress(event.email),
            password: Password(event.password),
            fullName: FullName(event.fullName),
            role: event.role,
          );
      result.fold(
        (Failure failure) => emit(AuthFailure(failure.message)),
        (RegistrationResult registration) =>
            emit(AuthRegistrationSuccess(registration)),
      );
    } on FormatException catch (exception) {
      emit(AuthFailure(exception.message));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    final Either<Failure, bool> result = await _repository.logout();
    result.fold(
      (Failure failure) => emit(AuthFailure(failure.message)),
      (bool _) => emit(const AuthLogoutSuccess()),
    );
  }
}
