import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../application/cubits/admin_moderation_cubit.dart';
import '../../domain/entities/certificate_moderation.dart';
import '../../infrastructure/core/injector.dart';
import '../core/failure_message.dart';

class AdminModerationPage extends StatelessWidget {
  const AdminModerationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminModerationCubit>(
      create: (_) => getIt<AdminModerationCubit>()..loadPending(),
      child: const _AdminModerationView(),
    );
  }
}

class _AdminModerationView extends StatelessWidget {
  const _AdminModerationView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kiểm duyệt chứng nhận'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () => context.read<AdminModerationCubit>().loadPending(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocConsumer<AdminModerationCubit, AdminModerationState>(
        listener: (context, state) {
          if (state is AdminModerationFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failureMessage(state.failure))),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<AdminModerationCubit>();
          final items = switch (state) {
            AdminModerationLoaded(:final items) => items,
            AdminModerationActionLoading(:final items) => items,
            AdminModerationFailure(:final items) => items,
            _ => cubit.items,
          };
          final loading = state is AdminModerationLoading;
          final actionState = state is AdminModerationActionLoading
              ? state
              : null;

          if (loading && items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => cubit.loadPending(),
              child: ListView(
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('Không có chứng nhận chờ duyệt')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => cubit.loadPending(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (_, index) {
                final cert = items[index];
                final acting = actionState?.id == cert.id;
                return _ModerationCard(
                  cert: cert,
                  busy: acting,
                  onApprove: () => cubit.approve(cert.id),
                  onReject: () => _showRejectSheet(context, cert.id),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemCount: items.length,
            ),
          );
        },
      ),
    );
  }

  Future<void> _showRejectSheet(BuildContext context, String certId) async {
    final note = TextEditingController();
    final submitting = ValueNotifier<bool>(false);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
        ),
        child: ValueListenableBuilder<bool>(
          valueListenable: submitting,
          builder: (_, busy, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Từ chối chứng nhận',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Lý do từ chối',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        final text = note.text.trim();
                        if (text.isEmpty) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            const SnackBar(
                              content: Text('Vui lòng nhập lý do từ chối'),
                            ),
                          );
                          return;
                        }
                        submitting.value = true;
                        await context.read<AdminModerationCubit>().reject(
                          certificateId: certId,
                          reviewNote: text,
                        );
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                icon: busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.block_outlined),
                label: const Text('Xác nhận từ chối'),
              ),
            ],
          ),
        ),
      ),
    );

    note.dispose();
    submitting.dispose();
  }
}

class _ModerationCard extends StatelessWidget {
  const _ModerationCard({
    required this.cert,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final CertificateModeration cert;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  String get _statusLabel => switch (cert.status) {
    'approved' => 'Đã duyệt',
    'rejected' => 'Từ chối',
    _ => 'Chờ duyệt',
  };

  Color _statusColor(ColorScheme scheme) => switch (cert.status) {
    'approved' => Colors.green,
    'rejected' => scheme.error,
    _ => Colors.orange,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    cert.type.toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Chip(
                  label: Text(_statusLabel),
                  side: BorderSide(color: _statusColor(scheme)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Store: ${cert.storeId}'),
            if ((cert.reviewNote ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Ghi chú: ${cert.reviewNote}'),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onReject,
                    icon: const Icon(Icons.block_outlined),
                    label: const Text('Từ chối'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy ? null : onApprove,
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: const Text('Duyệt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
