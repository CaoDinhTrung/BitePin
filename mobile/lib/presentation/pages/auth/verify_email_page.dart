import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../application/cubits/verify_email_cubit.dart';
import '../../../application/cubits/verify_email_state.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) => BlocProvider<VerifyEmailCubit>(
    create: (_) => getIt<VerifyEmailCubit>(),
    child: _VerifyEmailView(email: email),
  );
}

class _VerifyEmailView extends StatefulWidget {
  const _VerifyEmailView({required this.email});

  final String email;

  @override
  State<_VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<_VerifyEmailView> {
  late final StreamSubscription<supabase.AuthState> _authStateSubscription;

  @override
  void initState() {
    super.initState();
    _authStateSubscription = getIt<supabase.SupabaseClient>()
        .auth
        .onAuthStateChange
        .listen((supabase.AuthState state) {
          if (state.event == supabase.AuthChangeEvent.signedIn &&
              state.session != null) {
            unawaited(
              context.read<VerifyEmailCubit>().confirmationLinkOpened(),
            );
          }
        }, onError: (Object error, StackTrace stackTrace) {});
  }

  @override
  void dispose() {
    unawaited(_authStateSubscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String email = widget.email;
    final BitePinThemeTokens tokens = context.tokens;
    final ThemeData theme = Theme.of(context);

    return BlocListener<VerifyEmailCubit, VerifyEmailState>(
      listener: (BuildContext context, VerifyEmailState state) {
        if (state.status == VerifyEmailStatus.verified) {
          Navigator.of(context).pushNamedAndRemoveUntil<void>(
            '/app',
            (Route<dynamic> route) => false,
          );
        } else if (state.status == VerifyEmailStatus.linkResent) {
          AppSnackbar.showSuccess(
            context,
            'Đã yêu cầu Supabase gửi lại link. Hãy kiểm tra cả Spam/Quảng cáo.',
          );
        } else if (state.status == VerifyEmailStatus.failure &&
            state.message != null) {
          AppSnackbar.showFailure(context, state.message!);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Quay lại',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: tokens.brand.withValues(alpha: 0.11),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.mark_email_read_rounded,
                          size: 34,
                          color: tokens.brand,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Kiểm tra email của bạn',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Mở email từ Supabase và bấm link xác nhận. BitePin sẽ đăng nhập sau khi bạn trở lại ứng dụng.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nếu chưa thấy thư, hãy kiểm tra Spam/Quảng cáo. Nếu vẫn chưa nhận được, quản trị viên cần kiểm tra cấu hình gửi email và Auth Logs của Supabase.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 28),
                    BlocBuilder<VerifyEmailCubit, VerifyEmailState>(
                      builder: (BuildContext context, VerifyEmailState state) =>
                          AppButton(
                            label: 'Gửi lại link xác nhận',
                            leading: Icons.mark_email_unread_rounded,
                            isLoading:
                                state.status == VerifyEmailStatus.resending,
                            onPressed:
                                state.status == VerifyEmailStatus.resending
                                ? null
                                : () => context
                                      .read<VerifyEmailCubit>()
                                      .resendConfirmationLink(email: email),
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((Route<dynamic> route) => route.isFirst),
                      child: const Text('Quay lại đăng nhập'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
