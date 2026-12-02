import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/core/failures.dart';
import '../../domain/entities/auth_session.dart';
import '../use_cases/auth_use_cases.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class OtpSent extends AuthState {
  const OtpSent();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.session);
  final AuthSession session;
}

class AuthFailureState extends AuthState {
  const AuthFailureState(this.failure);
  final Failure failure;
}

@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._social, this._requestOtp, this._verifyOtp, this._logout)
    : super(const AuthInitial());
  final SocialLoginUseCase _social;
  final RequestPhoneOtpUseCase _requestOtp;
  final VerifyPhoneOtpUseCase _verifyOtp;
  final LogoutUseCase _logout;

  Future<void> socialLogin(String provider, String token, String role) async {
    emit(const AuthLoading());
    final result = await _social(
      provider: provider,
      accessToken: token,
      role: role,
    );
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (session) => emit(AuthSuccess(session)),
    );
  }

  Future<void> requestOtp(String phone) async {
    emit(const AuthLoading());
    final result = await _requestOtp(phone);
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (_) => emit(const OtpSent()),
    );
  }

  Future<void> verifyOtp(String phone, String code, String role) async {
    emit(const AuthLoading());
    final result = await _verifyOtp(phone: phone, code: code, role: role);
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (session) => emit(AuthSuccess(session)),
    );
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    final result = await _logout();
    result.fold(
      (failure) => emit(AuthFailureState(failure)),
      (_) => emit(const AuthInitial()),
    );
  }
}
