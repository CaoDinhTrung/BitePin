import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/cubits/merchant_store_cubit.dart';
import '../../../domain/entities/merchant_store.dart';
import '../core/failure_message.dart';
import '../../infrastructure/core/injector.dart';
import 'admin_moderation_page.dart';
import 'merchant_store_form_page.dart';

class MerchantStoreDashboardPage extends StatelessWidget {
  const MerchantStoreDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MerchantStoreCubit>(
      create: (_) => getIt<MerchantStoreCubit>()..load(),
      child: const _MerchantStoreDashboardView(),
    );
  }
}

class _MerchantStoreDashboardView extends StatelessWidget {
  const _MerchantStoreDashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cơ sở thương nhân'),
        actions: [
          IconButton(
            tooltip: 'Màn hình kiểm duyệt',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AdminModerationPage(),
              ),
            ),
            icon: const Icon(Icons.fact_check_outlined),
          ),
        ],
      ),
      body: BlocConsumer<MerchantStoreCubit, MerchantStoreState>(
        listener: (context, state) {
          if (state is MerchantStoreSaved) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Đã lưu cơ sở')));
            context.read<MerchantStoreCubit>().load();
          }
          if (state is MerchantStoreDeleted) {
            context.read<MerchantStoreCubit>().load();
          }
          if (state is MerchantStoreCertificatesLoaded) {
            showModalBottomSheet<void>(
              context: context,
              builder: (_) => _CertificateStatusSheet(
                storeId: state.storeId,
                certificates: state.certificates,
              ),
            );
          }
          if (state is MerchantStoreFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failureMessage(state.failure))),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<MerchantStoreCubit>();
          final stores = state is MerchantStoreListLoaded
              ? state.stores
              : cubit.stores;
          final isLoading = state is MerchantStoreLoading;
          return SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tablet = constraints.maxWidth >= 700;
                return RefreshIndicator(
                  onRefresh: () => context.read<MerchantStoreCubit>().load(),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.all(20),
                        sliver: SliverToBoxAdapter(
                          child: _Header(
                            count: stores.length,
                            atLimit: stores.length >= 3,
                          ),
                        ),
                      ),
                      if (isLoading && stores.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (stores.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: Text('Chưa có cơ sở nào')),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          sliver: SliverGrid(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: tablet ? 2 : 1,
                                  mainAxisExtent: 176,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) =>
                                  _StoreCard(store: stores[index]),
                              childCount: stores.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: BlocBuilder<MerchantStoreCubit, MerchantStoreState>(
        builder: (context, state) {
          final stores = state is MerchantStoreListLoaded
              ? state.stores
              : const <MerchantStore>[];
          if (stores.length >= 3) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: context.read<MerchantStoreCubit>(),
                    child: const MerchantStoreFormPage(),
                  ),
                ),
              );
              if (context.mounted) context.read<MerchantStoreCubit>().load();
            },
            icon: const Icon(Icons.add),
            label: const Text('Thêm cơ sở'),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count, required this.atLimit});
  final int count;
  final bool atLimit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$count/3 cơ sở',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        if (atLimit)
          const Chip(
            label: Text('Đã đạt giới hạn'),
            avatar: Icon(Icons.lock_outline, size: 18),
          ),
      ],
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store});
  final MerchantStore store;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Switch(
                  value: store.isOpen,
                  onChanged: (value) => context
                      .read<MerchantStoreCubit>()
                      .setOpen(store.id, value),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              store.category,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              store.addressAfterMerger.isNotEmpty
                  ? store.addressAfterMerger
                  : store.addressBeforeMerger,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Chip(label: Text(store.isOpen ? 'Đang mở cửa' : 'Đã đóng cửa')),
                const SizedBox(width: 6),
                _CertificateQuickBadge(certificates: store.certificates),
                const Spacer(),
                IconButton(
                  tooltip: 'Trạng thái chứng nhận',
                  icon: const Icon(Icons.verified_outlined),
                  onPressed: () => context
                      .read<MerchantStoreCubit>()
                      .loadCertificates(store.id),
                ),
                IconButton(
                  tooltip: 'Chỉnh sửa',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: context.read<MerchantStoreCubit>(),
                          child: MerchantStoreFormPage(store: store),
                        ),
                      ),
                    );
                    if (context.mounted) {
                      context.read<MerchantStoreCubit>().load();
                    }
                  },
                ),
                IconButton(
                  tooltip: 'Xóa',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      context.read<MerchantStoreCubit>().delete(store.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CertificateStatusSheet extends StatelessWidget {
  const _CertificateStatusSheet({
    required this.storeId,
    required this.certificates,
  });

  final String storeId;
  final List<MerchantCertificate> certificates;

  @override
  Widget build(BuildContext context) {
    final sorted = [...certificates]..sort((a, b) => a.type.compareTo(b.type));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chứng nhận cơ sở',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('Store ID: $storeId'),
            const SizedBox(height: 12),
            if (sorted.isEmpty)
              const Text('Chưa có chứng nhận nào.')
            else
              ...sorted.map(
                (cert) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.assignment_turned_in_outlined,
                    color: _statusColor(context, cert.status),
                  ),
                  title: Text(cert.type.toUpperCase()),
                  subtitle: Text(
                    cert.reviewNote?.isNotEmpty == true
                        ? cert.reviewNote!
                        : 'Chưa có ghi chú kiểm duyệt',
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _statusChip(context, cert.status),
                      const SizedBox(height: 4),
                      Text(
                        cert.reviewedAt == null
                            ? '--/--/----'
                            : '${cert.reviewedAt!.day.toString().padLeft(2, '0')}/${cert.reviewedAt!.month.toString().padLeft(2, '0')}/${cert.reviewedAt!.year}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(BuildContext context, String status) {
    final (label, color) = _statusLabelAndColor(context, status);
    return Chip(
      label: Text(label),
      side: BorderSide(color: color),
      visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
    );
  }

  Color _statusColor(BuildContext context, String status) {
    return _statusLabelAndColor(context, status).$2;
  }

  (String, Color) _statusLabelAndColor(BuildContext context, String status) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      'approved' => ('Đã duyệt', Colors.green),
      'rejected' => ('Từ chối', scheme.error),
      _ => ('Chờ duyệt', Colors.orange),
    };
  }
}

class _CertificateQuickBadge extends StatelessWidget {
  const _CertificateQuickBadge({required this.certificates});

  final List<MerchantCertificate> certificates;

  @override
  Widget build(BuildContext context) {
    final total = certificates.length;
    if (total == 0) {
      return const Chip(label: Text('Chưa có cert'));
    }
    final approved = certificates
        .where((item) => item.status == 'approved')
        .length;
    final rejected = certificates
        .where((item) => item.status == 'rejected')
        .length;
    final pending = certificates
        .where((item) => item.status == 'pending')
        .length;
    return Chip(
      avatar: const Icon(Icons.verified_outlined, size: 16),
      label: Text('$approved D · $pending C · $rejected T'),
    );
  }
}
