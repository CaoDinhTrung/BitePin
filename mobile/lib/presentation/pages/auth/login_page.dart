import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import 'verify_email_page.dart';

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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailError.dispose();
    _passwordError.dispose();
    super.dispose();
  }

  void _submit() {
    final String email = _emailController.text.trim();
    final String? emailError = _emailErrorFor(email);
    final String? passwordError = _passwordController.text.isEmpty
        ? 'Vui lòng nhập mật khẩu.'
        : null;

    _emailError.value = emailError;
    _passwordError.value = passwordError;

    if (emailError != null || passwordError != null) {
      AppSnackbar.showFailure(
        context,
        'Vui lòng kiểm tra lại thông tin đăng nhập.',
      );
      return;
    }

    if (widget.onAuthenticated == null) {
      AppSnackbar.showSuccess(context, 'Đăng nhập thành công (mô phỏng).');
      return;
    }
    widget.onAuthenticated!.call();
  }

  String? _emailErrorFor(String email) {
    if (email.isEmpty) {
      return 'Vui lòng nhập email.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Email không đúng định dạng.';
    }
    return null;
  }

  void _openRegister() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            RegisterPage(onAuthenticated: widget.onAuthenticated),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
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
                    _BrandMark(),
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
                          (BuildContext context, String? error, Widget? child) {
                            return AppTextFormField(
                              label: 'Email',
                              hint: 'ban@email.com',
                              controller: _emailController,
                              errorText: error,
                              keyboardType: TextInputType.emailAddress,
                              onChanged: (String _) {
                                if (_emailError.value != null) {
                                  _emailError.value = null;
                                }
                              },
                            );
                          },
                    ),
                    const SizedBox(height: 18),
                    ValueListenableBuilder<String?>(
                      valueListenable: _passwordError,
                      builder:
                          (BuildContext context, String? error, Widget? child) {
                            return AppTextFormField(
                              label: 'Mật khẩu',
                              hint: 'Nhập mật khẩu',
                              controller: _passwordController,
                              errorText: error,
                              obscureAsPassword: true,
                              onChanged: (String _) {
                                if (_passwordError.value != null) {
                                  _passwordError.value = null;
                                }
                              },
                            );
                          },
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
                    AppButton(
                      label: 'Đăng nhập',
                      onPressed: _submit,
                      leading: Icons.login_rounded,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(child: Divider(color: tokens.stroke)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

enum _RegisterRole { customer, merchant }

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final ValueNotifier<_RegisterRole> _roleNotifier =
      ValueNotifier<_RegisterRole>(_RegisterRole.customer);
  final ValueNotifier<String?> _nameError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _emailError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _passwordError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _confirmPasswordError =
      ValueNotifier<String?>(null);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _roleNotifier.dispose();
    _nameError.dispose();
    _emailError.dispose();
    _passwordError.dispose();
    _confirmPasswordError.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String confirmPassword = _confirmPasswordController.text;

    _nameError.value = name.length < 2 ? 'Vui lòng nhập họ và tên.' : null;
    _emailError.value = _emailErrorFor(email);
    _passwordError.value = password.length < 8
        ? 'Mật khẩu cần có ít nhất 8 ký tự.'
        : null;
    _confirmPasswordError.value = confirmPassword != password
        ? 'Mật khẩu xác nhận chưa khớp.'
        : null;

    if (_nameError.value != null ||
        _emailError.value != null ||
        _passwordError.value != null ||
        _confirmPasswordError.value != null) {
      AppSnackbar.showFailure(
        context,
        'Vui lòng kiểm tra lại thông tin đăng ký.',
      );
      return;
    }

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => VerifyEmailPage(
          email: email,
          onVerified: widget.onAuthenticated,
        ),
      ),
    );
  }

  String? _emailErrorFor(String email) {
    if (email.isEmpty) {
      return 'Vui lòng nhập email.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Email không đúng định dạng.';
    }
    return null;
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
        title: const Text('Tạo tài khoản'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Bắt đầu cùng BitePin',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Chọn cách bạn muốn trải nghiệm BitePin.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Bạn tham gia với vai trò',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 9),
                  ValueListenableBuilder<_RegisterRole>(
                    valueListenable: _roleNotifier,
                    builder:
                        (
                          BuildContext context,
                          _RegisterRole role,
                          Widget? child,
                        ) {
                          return Column(
                            children: <Widget>[
                              AnimatedPillSwitch<_RegisterRole>(
                                value: role,
                                onChanged: (_RegisterRole value) =>
                                    _roleNotifier.value = value,
                                options: const <PillOption<_RegisterRole>>[
                                  PillOption<_RegisterRole>(
                                    value: _RegisterRole.customer,
                                    label: 'Khách hàng',
                                    icon: Icons.explore_rounded,
                                  ),
                                  PillOption<_RegisterRole>(
                                    value: _RegisterRole.merchant,
                                    label: 'Thương nhân',
                                    icon: Icons.storefront_rounded,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                switchInCurve: Curves.easeOut,
                                switchOutCurve: Curves.easeIn,
                                child: _RoleBenefitCard(
                                  key: ValueKey<_RegisterRole>(role),
                                  role: role,
                                ),
                              ),
                            ],
                          );
                        },
                  ),
                  const SizedBox(height: 22),
                  _InputWithError(
                    controller: _nameController,
                    label: 'Họ và tên',
                    hint: 'Nguyễn Minh Anh',
                    errorNotifier: _nameError,
                    onChanged: () => _clearError(_nameError),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  _InputWithError(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'ban@email.com',
                    errorNotifier: _emailError,
                    onChanged: () => _clearError(_emailError),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _InputWithError(
                    controller: _passwordController,
                    label: 'Mật khẩu',
                    hint: 'Tối thiểu 8 ký tự',
                    errorNotifier: _passwordError,
                    onChanged: () => _clearError(_passwordError),
                    obscureAsPassword: true,
                  ),
                  const SizedBox(height: 16),
                  _InputWithError(
                    controller: _confirmPasswordController,
                    label: 'Xác nhận mật khẩu',
                    hint: 'Nhập lại mật khẩu',
                    errorNotifier: _confirmPasswordError,
                    onChanged: () => _clearError(_confirmPasswordError),
                    obscureAsPassword: true,
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Tiếp tục xác thực Email',
                    onPressed: _submit,
                    leading: Icons.mark_email_unread_rounded,
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          'Đã có tài khoản? ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: tokens.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(
                            'Đăng nhập',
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
    );
  }

  void _clearError(ValueNotifier<String?> errorNotifier) {
    if (errorNotifier.value != null) {
      errorNotifier.value = null;
    }
  }
}

class _RoleBenefitCard extends StatelessWidget {
  const _RoleBenefitCard({required this.role, super.key});

  final _RegisterRole role;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final bool isCustomer = role == _RegisterRole.customer;
    final IconData icon = isCustomer
        ? Icons.map_rounded
        : Icons.store_mall_directory_rounded;
    final String title = isCustomer
        ? 'Khám phá địa điểm quanh bạn'
        : 'Đưa cửa hàng của bạn lên bản đồ';
    final String description = isCustomer
        ? 'Tìm quán trên bản đồ, chia sẻ trải nghiệm và nhận huy hiệu.'
        : 'Đăng tải tối đa 3 cửa hàng, bật hoặc tắt trạng thái mở cửa tức thì.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: tokens.brand.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.brand.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.brand.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: tokens.brand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InputWithError extends StatelessWidget {
  const _InputWithError({
    required this.controller,
    required this.label,
    required this.hint,
    required this.errorNotifier,
    required this.onChanged,
    this.keyboardType,
    this.obscureAsPassword = false,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final ValueNotifier<String?> errorNotifier;
  final VoidCallback onChanged;
  final TextInputType? keyboardType;
  final bool obscureAsPassword;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: errorNotifier,
      builder: (BuildContext context, String? error, Widget? child) {
        return AppTextFormField(
          label: label,
          hint: hint,
          controller: controller,
          errorText: error,
          obscureAsPassword: obscureAsPassword,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          onChanged: (String _) => onChanged(),
        );
      },
    );
  }
}

class _BrandMark extends StatelessWidget {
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
