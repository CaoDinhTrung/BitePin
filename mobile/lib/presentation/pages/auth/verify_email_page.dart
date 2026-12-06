import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/cubits/verify_email_cubit.dart';
import '../../../application/cubits/verify_email_state.dart';
import '../../../domain/value_objects/email_address.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';

class VerifyEmailPage extends StatelessWidget {
  const VerifyEmailPage({super.key, this.email, this.tokenHash});

  final String? email;
  final String? tokenHash;

  @override
  Widget build(BuildContext context) => BlocProvider<VerifyEmailCubit>(
    create: (_) {
      final VerifyEmailCubit cubit = getIt<VerifyEmailCubit>();
      final String? hash = tokenHash;
      if (hash != null && hash.isNotEmpty) {
        cubit.confirmationLinkOpened(tokenHash: hash);
      }
      return cubit;
    },
    child: _VerifyEmailView(email: email),
  );
}

class _VerifyEmailView extends StatefulWidget {
  const _VerifyEmailView({required this.email});

  final String? email;

  @override
  State<_VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<_VerifyEmailView> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.email ?? '',
  );

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            'Nếu tài khoản cần xác minh, email hướng dẫn sẽ được gửi. Hãy kiểm tra hộp thư.',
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
                      'Mở email xác minh của BitePin và bấm vào liên kết. Ứng dụng sẽ xác nhận địa chỉ email và đăng nhập cho bạn.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.textSecondary,
                      ),
                    ),
                    if (widget.email != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        widget.email!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (widget.email == null) ...<Widget>[
                      AppTextFormField(
                        label: 'Email',
                        hint: 'ban@email.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                    ],
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _emailController,
                      builder:
                          (
                            BuildContext context,
                            TextEditingValue value,
                            Widget? child,
                          ) {
                            final String email = value.text.trim();
                            final bool validEmail = EmailAddress.isValid(email);
                            return BlocBuilder<
                              VerifyEmailCubit,
                              VerifyEmailState
                            >(
                              builder:
                                  (
                                    BuildContext context,
                                    VerifyEmailState state,
                                  ) => AppButton(
                                    label: 'Gửi lại link xác nhận',
                                    leading: Icons.mark_email_unread_rounded,
                                    isLoading:
                                        state.status ==
                                        VerifyEmailStatus.resending,
                                    onPressed:
                                        !validEmail ||
                                            state.status ==
                                                VerifyEmailStatus.resending
                                        ? null
                                        : () => context
                                              .read<VerifyEmailCubit>()
                                              .resendConfirmationLink(
                                                email: email,
                                              ),
                                  ),
                            );
                          },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).popUntil((Route<dynamic> route) => route.isFirst),
                      child: const Text('Quay lại đăng nhập'),
                    ),
                    BlocBuilder<VerifyEmailCubit, VerifyEmailState>(
                      builder: (BuildContext context, VerifyEmailState state) =>
                          state.status == VerifyEmailStatus.verifying
                          ? const Center(child: CircularProgressIndicator())
                          : const SizedBox.shrink(),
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
