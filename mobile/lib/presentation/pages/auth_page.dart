import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../application/cubits/auth_cubit.dart';
import '../../infrastructure/core/injector.dart';
import 'admin_moderation_page.dart';
import 'customer_map_page.dart';
import 'merchant_kyc_page.dart';
import 'merchant_store_dashboard_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final role = ValueNotifier<String>('customer');
  final phoneStep = ValueNotifier<bool>(false);
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  @override
  void dispose() {
    role.dispose();
    phoneStep.dispose();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void routeSession(BuildContext context, AuthState state) {
    if (state is AuthSuccess) {
      if (state.session.role == 'merchant' && !state.session.kycCompleted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const MerchantKycPage()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đăng nhập thành công · ${state.session.role}'),
          ),
        );
        if (state.session.role == 'merchant') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const MerchantStoreDashboardPage(),
            ),
          );
        } else if (state.session.role == 'admin') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => const AdminModerationPage(),
            ),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const CustomerMapPage()),
          );
        }
      }
    }
  }

  Future<void> signInWithGoogle(AuthCubit cubit) async {
    final account = await GoogleSignIn.instance.authenticate();
    await cubit.socialLogin(
      'google',
      account.authentication.idToken ?? '',
      role.value,
    );
  }

  Future<void> signInWithFacebook(AuthCubit cubit) async {
    final result = await FacebookAuth.instance.login();
    final token = result.accessToken?.tokenString;
    if (token != null) {
      await cubit.socialLogin('facebook', token, role.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => getIt<AuthCubit>(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<AuthCubit>();
          return Scaffold(
            appBar: AppBar(title: const Text('BitePin'), centerTitle: true),
            body: BlocListener<AuthCubit, AuthState>(
              listener: routeSession,
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Chào mừng đến BitePin',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ValueListenableBuilder<String>(
                            valueListenable: role,
                            builder: (_, value, _) => SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(
                                  value: 'customer',
                                  label: Text('Khách hàng'),
                                  icon: Icon(Icons.person),
                                ),
                                ButtonSegment(
                                  value: 'merchant',
                                  label: Text('Thương nhân'),
                                  icon: Icon(Icons.store),
                                ),
                              ],
                              selected: {value},
                              onSelectionChanged: (selection) =>
                                  role.value = selection.first,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => signInWithGoogle(cubit),
                            icon: const Icon(Icons.g_mobiledata),
                            label: const Text('Tiếp tục với Gmail'),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () => signInWithFacebook(cubit),
                            icon: const Icon(Icons.facebook),
                            label: const Text('Tiếp tục với Facebook'),
                          ),
                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<bool>(
                            valueListenable: phoneStep,
                            builder: (_, otpStep, _) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: otpStep
                                      ? otpController
                                      : phoneController,
                                  keyboardType: otpStep
                                      ? TextInputType.number
                                      : TextInputType.phone,
                                  decoration: InputDecoration(
                                    labelText: otpStep
                                        ? 'Mã OTP'
                                        : 'Số điện thoại',
                                    prefixText: otpStep ? null : '+84 ',
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                BlocBuilder<AuthCubit, AuthState>(
                                  builder: (_, state) => FilledButton(
                                    onPressed: state is AuthLoading
                                        ? null
                                        : () {
                                            if (!otpStep) {
                                              cubit
                                                  .requestOtp(
                                                    phoneController.text,
                                                  )
                                                  .then((_) {
                                                    if (cubit.state
                                                        is OtpSent) {
                                                      phoneStep.value = true;
                                                    }
                                                  });
                                            } else {
                                              cubit.verifyOtp(
                                                phoneController.text,
                                                otpController.text,
                                                role.value,
                                              );
                                            }
                                          },
                                    child: Text(
                                      state is AuthLoading
                                          ? 'Đang xử lý...'
                                          : otpStep
                                          ? 'Xác nhận OTP'
                                          : 'Gửi mã OTP',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (_, state) => state is AuthFailureState
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Text(
                                      state.failure.message,
                                      style: const TextStyle(color: Colors.red),
                                    ),
                                  )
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
        },
      ),
    );
  }
}
