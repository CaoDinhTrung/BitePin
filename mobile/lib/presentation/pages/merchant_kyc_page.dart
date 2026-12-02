import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/cubits/merchant_kyc_cubit.dart';
import '../../infrastructure/core/injector.dart';
import 'merchant_store_dashboard_page.dart';

class MerchantKycPage extends StatefulWidget {
  const MerchantKycPage({super.key});

  @override
  State<MerchantKycPage> createState() => _MerchantKycPageState();
}

class _MerchantKycPageState extends State<MerchantKycPage> {
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final birthYear = TextEditingController();
  final address = TextEditingController();
  final gender = ValueNotifier<String>('male');

  @override
  void dispose() {
    fullName.dispose();
    phone.dispose();
    birthYear.dispose();
    address.dispose();
    gender.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MerchantKycCubit>(
      create: (_) => getIt<MerchantKycCubit>(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Xác minh thương nhân')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: BlocConsumer<MerchantKycCubit, MerchantKycState>(
                  listener: (context, state) {
                    if (state is MerchantKycSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('KYC đã hoàn tất')),
                      );
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const MerchantStoreDashboardPage(),
                        ),
                      );
                    }
                  },
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Thông tin bắt buộc',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: fullName,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ValueListenableBuilder<String>(
                        valueListenable: gender,
                        builder: (_, value, _) => SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'male', label: Text('Nam')),
                            ButtonSegment(value: 'female', label: Text('Nữ')),
                            ButtonSegment(value: 'other', label: Text('Khác')),
                          ],
                          selected: {value},
                          onSelectionChanged: (selection) =>
                              gender.value = selection.first,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: birthYear,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Năm sinh',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: address,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Địa chỉ thường trú',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (state is MerchantKycFailure)
                        Text(
                          state.failure.message,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: state is MerchantKycLoading
                            ? null
                            : () {
                                final year = int.tryParse(birthYear.text);
                                if (year == null) return;
                                context.read<MerchantKycCubit>().submit(
                                  fullName: fullName.text,
                                  gender: gender.value,
                                  phone: phone.text,
                                  birthYear: year,
                                  permanentAddress: address.text,
                                );
                              },
                        child: Text(
                          state is MerchantKycLoading
                              ? 'Đang gửi...'
                              : 'Hoàn tất KYC',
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
