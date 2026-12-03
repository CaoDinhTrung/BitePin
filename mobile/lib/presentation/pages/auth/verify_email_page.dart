import 'dart:async';

import 'package:flutter/material.dart';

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
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _secondsRemaining.dispose();
    for (final TextEditingController controller in _otpControllers) {
      controller.dispose();
    }
    for (final FocusNode focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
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
    if (digits != value) {
      _otpControllers[index].value = TextEditingValue(
        text: digits.isEmpty ? '' : digits.substring(0, 1),
        selection: const TextSelection.collapsed(offset: 1),
      );
    }

    if (digits.isNotEmpty) {
      if (index < _otpFocusNodes.length - 1) {
        _otpFocusNodes[index + 1].requestFocus();
      } else {
        _otpFocusNodes[index].unfocus();
      }
    } else if (index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }
  }

  void _resendCode() {
    for (final TextEditingController controller in _otpControllers) {
      controller.clear();
    }
    _otpFocusNodes.first.requestFocus();
    _startCountdown();
    AppSnackbar.showSuccess(context, 'Đã gửi lại mã OTP (mô phỏng).');
  }

  void _verify() {
    final bool isComplete = _otpControllers.every(
      (TextEditingController controller) => controller.text.length == 1,
    );
    if (!isComplete) {
      AppSnackbar.showFailure(context, 'Vui lòng nhập đủ 6 chữ số OTP.');
      return;
    }

    AppSnackbar.showSuccess(context, 'Xác thực email thành công!');
    widget.onVerified?.call();
  }

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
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
                  Row(
                    children: List<Widget>.generate(6, (int index) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: index == 5 ? 0 : 8),
                          child: _OtpDigitField(
                            controller: _otpControllers[index],
                            focusNode: _otpFocusNodes[index],
                            autofocus: index == 0,
                            onChanged: (String value) =>
                                _onOtpChanged(index, value),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: ValueListenableBuilder<int>(
                      valueListenable: _secondsRemaining,
                      builder: (BuildContext context, int seconds, Widget? child) {
                        if (seconds == 0) {
                          return TextButton.icon(
                            onPressed: _resendCode,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Gửi lại mã OTP'),
                          );
                        }

                        return Text(
                          'Gửi lại mã sau 00:${seconds.toString().padLeft(2, '0')}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Xác thực thành công',
                    onPressed: _verify,
                    leading: Icons.verified_rounded,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Bản xem trước: nhập bất kỳ 6 chữ số để mô phỏng xác thực.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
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
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool autofocus;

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
            borderSide: BorderSide(color: tokens.brand, width: 1.5),
          ),
        ),
      ),
    );
  }
}
