import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/blocs/auth_bloc.dart';
import '../../../application/blocs/auth_event.dart';
import '../../../application/blocs/auth_state.dart';
import '../../../domain/value_objects/email_address.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final ValueNotifier<String?> _emailError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _passwordError = ValueNotifier<String?>(null);
  late final AuthBloc _authBloc = getIt<AuthBloc>();

  @override
  void initState() {
    super.initState();
    _authBloc.add(const AuthSessionRestoreRequested());
  }

  @override
  void dispose() {
    _authBloc.close();
    _emailController.dispose();
    _passwordController.dispose();
    _emailError.dispose();
    _passwordError.dispose();
    super.dispose();
  }

  void _submit() {
    final String email = _emailController.text.trim();
    _emailError.value = email.isEmpty
        ? 'Vui lòng nhập email.'
        : EmailAddress.isValid(email)
        ? null
        : 'Email không đúng định dạng.';
    _passwordError.value = _passwordController.text.length < 8
        ? 'Mật khẩu cần có ít nhất 8 ký tự.'
        : null;

    if (_emailError.value != null || _passwordError.value != null) {
      return;
    }

    _authBloc.add(
      LoginRequested(email: email, password: _passwordController.text),
    );
  }

  void _openRegister() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const RegisterPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final ThemeData theme = Theme.of(context);

    return BlocProvider<AuthBloc>.value(
      value: _authBloc,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (BuildContext context, AuthState state) {
          if (state is AuthFailure) {
            AppSnackbar.showFailure(context, state.message);
          } else if (state is AuthLoginSuccess) {
            AppSnackbar.showSuccess(
              context,
              'Xin chào ${state.user.fullName.value}!',
            );
            widget.onAuthenticated?.call();
          }
        },
        child: Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  tokens.brand.withValues(alpha: 0.10),
                  tokens.background,
                  tokens.background,
                ],
                stops: const <double>[0, 0.34, 1],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const _BrandMark(),
                        const SizedBox(height: 36),
                        Text(
                          'Chào mừng trở lại!',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Đăng nhập để khám phá những địa điểm bạn yêu thích.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 28),
                        ValueListenableBuilder<String?>(
                          valueListenable: _emailError,
                          builder:
                              (
                                BuildContext context,
                                String? error,
                                Widget? child,
                              ) => AppTextFormField(
                                label: 'Email',
                                hint: 'ban@email.com',
                                controller: _emailController,
                                errorText: error,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: (String value) {
                                  if (_emailError.value != null) {
                                    _emailError.value =
                                        value.trim().isEmpty ||
                                            !EmailAddress.isValid(value)
                                        ? 'Email không đúng định dạng.'
                                        : null;
                                  }
                                },
                              ),
                        ),
                        const SizedBox(height: 18),
                        ValueListenableBuilder<String?>(
                          valueListenable: _passwordError,
                          builder:
                              (
                                BuildContext context,
                                String? error,
                                Widget? child,
                              ) => AppTextFormField(
                                label: 'Mật khẩu',
                                hint: 'Nhập mật khẩu',
                                controller: _passwordController,
                                errorText: error,
                                obscureAsPassword: true,
                                onChanged: (String value) {
                                  if (_passwordError.value != null &&
                                      value.length >= 8) {
                                    _passwordError.value = null;
                                  }
                                },
                              ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => AppSnackbar.showWarning(
                              context,
                              'Tính năng khôi phục mật khẩu sẽ sớm có mặt.',
                            ),
                            child: Text(
                              'Quên mật khẩu?',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.brand,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (BuildContext context, AuthState state) =>
                              AppButton(
                                label: 'Đăng nhập',
                                onPressed: state is AuthLoading
                                    ? null
                                    : _submit,
                                isLoading: state is AuthLoading,
                                leading: Icons.login_rounded,
                              ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: <Widget>[
                            Expanded(child: Divider(color: tokens.stroke)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'hoặc',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: tokens.stroke)),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text(
                                'Chưa có tài khoản? ',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: tokens.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: _openRegister,
                                child: Text(
                                  'Đăng ký',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: tokens.brand,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: tokens.brand,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.location_on_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          'BitePin',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: tokens.textPrimary,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
