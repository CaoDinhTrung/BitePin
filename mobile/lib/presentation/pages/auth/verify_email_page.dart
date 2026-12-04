import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/cubits/verify_email_cubit.dart';
import '../../../application/cubits/verify_email_state.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, required this.email, this.onVerified});

  final String email;
  final VoidCallback? onVerified;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  static const int _initialCountdown = 59;

  final List<TextEditingController> _otpControllers =
      List<TextEditingController>.generate(
        6,
        (int _) => TextEditingController(),
      );
  final List<FocusNode> _otpFocusNodes = List<FocusNode>.generate(
    6,
    (int _) => FocusNode(),
  );
  final ValueNotifier<int> _secondsRemaining = ValueNotifier<int>(
    _initialCountdown,
  );
  final ValueNotifier<int?> _focusedIndex = ValueNotifier<int?>(0);
  late final VerifyEmailCubit _cubit = getIt<VerifyEmailCubit>();
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    for (final FocusNode node in _otpFocusNodes) {
      node.addListener(_updateFocusedIndex);
    }
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    unawaited(_cubit.close());
    _secondsRemaining.dispose();
    _focusedIndex.dispose();
    for (final TextEditingController controller in _otpControllers) {
      controller.dispose();
    }
    for (final FocusNode focusNode in _otpFocusNodes) {
      focusNode.removeListener(_updateFocusedIndex);
      focusNode.dispose();
    }
    super.dispose();
  }

  void _updateFocusedIndex() {
    final int index = _otpFocusNodes.indexWhere(
      (FocusNode node) => node.hasFocus,
    );
    _focusedIndex.value = index < 0 ? null : index;
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _secondsRemaining.value = _initialCountdown;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_secondsRemaining.value <= 1) {
        _secondsRemaining.value = 0;
        timer.cancel();
        return;
      }
      _secondsRemaining.value -= 1;
    });
  }

  void _onOtpChanged(int index, String value) {
    final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    final String digit = digits.isEmpty ? '' : digits.substring(0, 1);
    if (digit != value) {
      _otpControllers[index].value = TextEditingValue(
        text: digit,
        selection: TextSelection.collapsed(offset: digit.length),
      );
    }

    if (digit.isNotEmpty) {
      if (index < _otpFocusNodes.length - 1) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }

    if (_otpControllers.every(
      (TextEditingController controller) => controller.text.length == 1,
    )) {
      _cubit.verify(email: widget.email, code: _otpValue);
    }
  }

  String get _otpValue => _otpControllers
      .map((TextEditingController controller) => controller.text)
      .join();

  void _verify() {
    if (!RegExp(r'^\d{6}$').hasMatch(_otpValue)) {
      AppSnackbar.showFailure(context, 'Vui lòng nhập đủ 6 chữ số OTP.');
      return;
    }
    _cubit.verify(email: widget.email, code: _otpValue);
  }

  void _resendCode() {
    _cubit.resend(email: widget.email);
  }

  void _handleState(BuildContext context, VerifyEmailState state) {
    if (state.status == VerifyEmailStatus.verified) {
      AppSnackbar.showSuccess(context, 'Xác thực email thành công.');
      if (widget.onVerified != null) {
        widget.onVerified!.call();
      } else {
        Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
      }
    } else if (state.status == VerifyEmailStatus.otpResent) {
      for (final TextEditingController controller in _otpControllers) {
        controller.clear();
      }
      _otpFocusNodes.first.requestFocus();
      _startCountdown();
      AppSnackbar.showSuccess(context, 'Đã gửi lại mã OTP.');
    } else if (state.status == VerifyEmailStatus.failure &&
        state.message != null) {
      AppSnackbar.showFailure(context, state.message!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final ThemeData theme = Theme.of(context);

    return BlocProvider<VerifyEmailCubit>.value(
      value: _cubit,
      child: BlocListener<VerifyEmailCubit, VerifyEmailState>(
        listener: _handleState,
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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                  child: Column(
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
                        'Xác thực email',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'Nhập mã gồm 6 chữ số đã gửi đến',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.email,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 32),
                      ValueListenableBuilder<int?>(
                        valueListenable: _focusedIndex,
                        builder:
                            (
                              BuildContext context,
                              int? focusedIndex,
                              Widget? child,
                            ) => Row(
                              children: List<Widget>.generate(6, (int index) {
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: index == 5 ? 0 : 8,
                                    ),
                                    child: _OtpDigitField(
                                      controller: _otpControllers[index],
                                      focusNode: _otpFocusNodes[index],
                                      autofocus: index == 0,
                                      isFocused: focusedIndex == index,
                                      onChanged: (String value) =>
                                          _onOtpChanged(index, value),
                                    ),
                                  ),
                                );
                              }),
                            ),
                      ),
                      const SizedBox(height: 22),
                      Center(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _secondsRemaining,
                          builder:
                              (
                                BuildContext context,
                                int seconds,
                                Widget? child,
                              ) => BlocBuilder<VerifyEmailCubit, VerifyEmailState>(
                                builder:
                                    (
                                      BuildContext context,
                                      VerifyEmailState state,
                                    ) {
                                      if (seconds == 0) {
                                        return TextButton.icon(
                                          onPressed:
                                              state.status ==
                                                  VerifyEmailStatus.resending
                                              ? null
                                              : _resendCode,
                                          icon: const Icon(
                                            Icons.refresh_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Gửi lại mã OTP'),
                                        );
                                      }
                                      return Text(
                                        'Gửi lại mã sau 00:${seconds.toString().padLeft(2, '0')}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: tokens.textSecondary,
                                            ),
                                      );
                                    },
                              ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      BlocBuilder<VerifyEmailCubit, VerifyEmailState>(
                        builder:
                            (
                              BuildContext context,
                              VerifyEmailState state,
                            ) => AppButton(
                              label: 'Xác thực email',
                              onPressed:
                                  state.status == VerifyEmailStatus.verifying
                                  ? null
                                  : _verify,
                              isLoading:
                                  state.status == VerifyEmailStatus.verifying,
                              leading: Icons.verified_rounded,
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
    );
  }
}

class _OtpDigitField extends StatelessWidget {
  const _OtpDigitField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.autofocus,
    required this.isFocused,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool autofocus;
  final bool isFocused;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final ThemeData theme = Theme.of(context);

    return SizedBox(
      height: 62,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.next,
        maxLength: 1,
        onChanged: onChanged,
        style: theme.textTheme.headlineSmall?.copyWith(
          color: tokens.brand,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: tokens.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: tokens.stroke),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: isFocused ? tokens.brand : tokens.stroke,
              width: isFocused ? 1.5 : 1,
            ),
          ),
        ),
      ),
    );
  }
}
