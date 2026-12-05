import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/blocs/auth_bloc.dart';
import '../../../application/blocs/auth_event.dart';
import '../../../application/blocs/auth_state.dart';
import '../../../domain/value_objects/email_address.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';
import 'verify_email_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final ValueNotifier<UserRole> _roleNotifier = ValueNotifier<UserRole>(
    UserRole.customer,
  );
  final ValueNotifier<String?> _nameError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _emailError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _passwordError = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _confirmPasswordError = ValueNotifier<String?>(
    null,
  );
  late final AuthBloc _authBloc = getIt<AuthBloc>();

  @override
  void dispose() {
    _authBloc.close();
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

    _nameError.value = name.isEmpty || name.length > 120
        ? 'Vui lòng nhập họ tên (tối đa 120 ký tự).'
        : null;
    _emailError.value = email.isEmpty
        ? 'Vui lòng nhập email.'
        : EmailAddress.isValid(email)
        ? null
        : 'Email không đúng định dạng.';
    _passwordError.value = password.length < 8 || password.length > 128
        ? 'Mật khẩu cần có từ 8 đến 128 ký tự.'
        : null;
    _confirmPasswordError.value = _confirmPasswordController.text != password
        ? 'Mật khẩu xác nhận chưa khớp.'
        : null;

    if (_nameError.value != null ||
        _emailError.value != null ||
        _passwordError.value != null ||
        _confirmPasswordError.value != null) {
      return;
    }

    _authBloc.add(
      RegistrationRequested(
        email: email,
        password: password,
        fullName: name,
        role: _roleNotifier.value,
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
            AppSnackbar.showFailure(
              context,
              _registrationErrorMessage(state.message),
            );
          } else if (state is AuthRegistrationSuccess) {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    VerifyEmailPage(email: state.user.email.value),
              ),
            );
          }
        },
        child: Scaffold(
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
                      Center(
                        child: Image.asset(
                          'assets/logos/logo_bitepin_vertical.png',
                          height: 75.6,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 20),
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
                        'Bạn đăng ký với vai trò',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 9),
                      ValueListenableBuilder<UserRole>(
                        valueListenable: _roleNotifier,
                        builder:
                            (
                              BuildContext context,
                              UserRole role,
                              Widget? child,
                            ) => Column(
                              children: <Widget>[
                                AnimatedPillSwitch<UserRole>(
                                  value: role,
                                  onChanged: (UserRole value) =>
                                      _roleNotifier.value = value,
                                  options: const <PillOption<UserRole>>[
                                    PillOption<UserRole>(
                                      value: UserRole.customer,
                                      label: 'Khách hàng',
                                      icon: Icons.explore_rounded,
                                    ),
                                    PillOption<UserRole>(
                                      value: UserRole.merchant,
                                      label: 'Thương nhân',
                                      icon: Icons.storefront_rounded,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: _RoleBenefitCard(
                                    key: ValueKey<UserRole>(role),
                                    role: role,
                                  ),
                                ),
                              ],
                            ),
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
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (BuildContext context, AuthState state) =>
                            AppButton(
                              label: 'Tiếp tục xác thực Email',
                              onPressed: state is AuthLoading ? null : _submit,
                              isLoading: state is AuthLoading,
                              leading: Icons.mark_email_unread_rounded,
                            ),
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
        ),
      ),
    );
  }

  void _clearError(ValueNotifier<String?> errorNotifier) {
    if (errorNotifier.value != null) {
      errorNotifier.value = null;
    }
  }

  String _registrationErrorMessage(String rawMessage) {
    final String message = rawMessage.toLowerCase();
    if (message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('already been registered') ||
        message.contains('already associated') ||
        message.contains('user_already_exists') ||
        message.contains('email_exists') ||
        message.contains('email_already_exists')) {
      return 'Email này đã được đăng ký. Hãy đăng nhập hoặc dùng email khác.';
    }
    if (message.contains('rate limit') ||
        message.contains('too many requests') ||
        message.contains('email_rate_limit')) {
      return 'Bạn thao tác quá nhanh. Vui lòng chờ rồi thử lại.';
    }
    if (message.contains('password') &&
        (message.contains('weak') ||
            message.contains('short') ||
            message.contains('minimum'))) {
      return 'Mật khẩu chưa đáp ứng yêu cầu. Hãy dùng mật khẩu dài và an toàn hơn.';
    }
    if (message.contains('invalid email') ||
        message.contains('email address is invalid')) {
      return 'Email không đúng định dạng.';
    }
    if (message.contains('invalid supabase account details')) {
      return 'Thông tin tài khoản chưa hợp lệ. Hãy kiểm tra email và thử lại.';
    }
    if (message.contains('email_address_not_authorized') ||
        message.contains('email sender') ||
        message.contains('smtp')) {
      return 'Hiện chưa thể gửi email xác nhận. Vui lòng thử lại sau.';
    }
    return 'Chưa thể tạo tài khoản. Vui lòng kiểm tra thông tin và thử lại.';
  }
}

class _RoleBenefitCard extends StatelessWidget {
  const _RoleBenefitCard({required this.role, super.key});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final bool isCustomer = role == UserRole.customer;
    final IconData icon = isCustomer
        ? Icons.map_rounded
        : Icons.store_mall_directory_rounded;
    final String title = isCustomer ? 'Customer' : 'Merchant';
    final String description = isCustomer
        ? 'Khám phá địa điểm và chia sẻ trải nghiệm của bạn.'
        : 'Tạo cửa hàng và quản lý hoạt động kinh doanh.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: tokens.brandSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.brand, width: 1.5),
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
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: tokens.brandStrong,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(Icons.check_circle_rounded, color: tokens.brand),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: tokens.textSecondary),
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
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: errorNotifier,
    builder: (BuildContext context, String? error, Widget? child) =>
        AppTextFormField(
          label: label,
          hint: hint,
          controller: controller,
          errorText: error,
          obscureAsPassword: obscureAsPassword,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          onChanged: (String _) => onChanged(),
        ),
  );
}
