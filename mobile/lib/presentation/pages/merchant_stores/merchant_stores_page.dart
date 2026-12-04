import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/cubits/stores_cubit.dart';
import '../../../domain/entities/store_entity.dart';
import '../../core/design_system.dart';
import '../map/store_map_canvas.dart';
import '../map/store_ui.dart';

class MerchantStoresPage extends StatefulWidget {
  const MerchantStoresPage({super.key});
  @override
  State<MerchantStoresPage> createState() => _MerchantStoresPageState();
}

class _MerchantStoresPageState extends State<MerchantStoresPage> {
  final _simulateLimit = ValueNotifier(false);
  @override
  void dispose() {
    _simulateLimit.dispose();
    super.dispose();
  }

  void _edit(BuildContext context, [Store? store]) {
    final cubit = context.read<StoresCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _StoreForm(store: store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<StoresCubit, List<Store>>(
    builder: (context, stores) {
      final owned = stores.where((s) => s.isOwned).toList();
      return ValueListenableBuilder<bool>(
        valueListenable: _simulateLimit,
        builder: (context, simulated, _) {
          final limited = simulated || owned.length >= 3;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GÓC THƯƠNG NHÂN',
                      style: TextStyle(
                        color: context.tokens.brand,
                        fontSize: 11,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Cửa hàng của bạn',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: limited
                                ? context.tokens.statusTempClosed.withValues(
                                    alpha: .14,
                                  )
                                : context.tokens.brandSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${simulated ? 3 : owned.length}/3 cửa hàng',
                            style: TextStyle(
                              color: limited
                                  ? context.tokens.warning
                                  : context.tokens.brandStrong,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Quản lý địa điểm và cập nhật trạng thái theo thời gian thực.',
                      style: TextStyle(
                        color: context.tokens.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.tokens.sheet,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.science_outlined,
                            color: context.tokens.brand,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              simulated
                                  ? '3/3 cửa hàng - Đã đạt giới hạn'
                                  : 'Thử trạng thái đạt giới hạn',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Switch(
                            value: simulated,
                            onChanged: (v) => _simulateLimit.value = v,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: 'Thêm cửa hàng',
                        leading: Icons.add_rounded,
                        onPressed: limited ? null : () => _edit(context),
                      ),
                    ),
                    if (limited)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Bạn đã đạt giới hạn tối đa 3 cửa hàng.',
                          style: TextStyle(
                            color: context.tokens.warning,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        Text(
                          'ĐÃ ĐĂNG TẢI',
                          style: TextStyle(
                            color: context.tokens.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${owned.length}',
                          style: TextStyle(
                            color: context.tokens.brand,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final store in owned)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _StoreCard(
                          store: store,
                          onEdit: () => _edit(context, store),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store, required this.onEdit});
  final Store store;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.tokens.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.tokens.stroke),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoreImage(store: store, size: 78),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    store.category.label,
                    style: TextStyle(
                      color: context.tokens.brand,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    store.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.tokens.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Chỉnh sửa cửa hàng',
              onPressed: onEdit,
              icon: Icon(
                Icons.edit_outlined,
                color: context.tokens.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              'Trạng thái hiện tại',
              style: TextStyle(
                fontSize: 12,
                color: context.tokens.textSecondary,
              ),
            ),
            const Spacer(),
            AvailabilityBadge(status: store.status),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedPillSwitch<StoreAvailability>(
          value: store.status,
          onChanged: (status) => context.read<StoresCubit>().update(
            store.copyWith(status: status),
          ),
          options: const [
            PillOption(value: StoreAvailability.open, label: 'Đang mở'),
            PillOption(value: StoreAvailability.temporary, label: 'Tạm đóng'),
            PillOption(value: StoreAvailability.holiday, label: 'Nghỉ lễ'),
          ],
        ),
      ],
    ),
  );
}

class _StoreForm extends StatefulWidget {
  const _StoreForm({this.store});
  final Store? store;
  @override
  State<_StoreForm> createState() => _StoreFormState();
}

class _StoreFormState extends State<_StoreForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.store?.name,
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.store?.address,
  );
  late final ValueNotifier<StoreCategory> _category = ValueNotifier(
    widget.store?.category ?? StoreCategory.food,
  );
  late final ValueNotifier<(double, double)?> _location = ValueNotifier(
    widget.store == null
        ? null
        : (widget.store!.latitude, widget.store!.longitude),
  );
  final _error = ValueNotifier<String?>(null);
  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _category.dispose();
    _location.dispose();
    _error.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty ||
        _address.text.trim().isEmpty ||
        _location.value == null) {
      _error.value = 'Vui lòng nhập tên, địa chỉ và chọn vị trí trên bản đồ.';
      return;
    }
    final point = _location.value!;
    final cubit = context.read<StoresCubit>();
    final existing = widget.store;
    if (existing != null) {
      cubit.update(
        existing.copyWith(
          name: _name.text.trim(),
          address: _address.text.trim(),
          category: _category.value,
          latitude: point.$1,
          longitude: point.$2,
        ),
      );
    } else {
      final added = cubit.add(
        Store(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: _name.text.trim(),
          category: _category.value,
          address: _address.text.trim(),
          latitude: point.$1,
          longitude: point.$2,
          status: StoreAvailability.open,
          image: '',
          isOwned: true,
        ),
      );
      if (!added) {
        _error.value = 'Bạn đã đạt giới hạn tối đa 3 cửa hàng.';
        return;
      }
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.store == null ? 'Đăng tải cửa hàng' : 'Chỉnh sửa cửa hàng',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Chia sẻ địa điểm của bạn với cộng đồng BitePin.',
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 20),
          AppTextFormField(
            label: 'Tên cửa hàng',
            hint: 'Nhập tên cửa hàng',
            controller: _name,
          ),
          const SizedBox(height: 16),
          Text(
            'Danh mục',
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<StoreCategory>(
            valueListenable: _category,
            builder: (context, value, _) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in StoreCategory.values)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: value == category,
                    onSelected: (_) => _category.value = category,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppTextFormField(
            label: 'Địa chỉ',
            hint: 'Nhập địa chỉ cửa hàng',
            controller: _address,
          ),
          const SizedBox(height: 16),
          Text(
            'Vị trí cửa hàng',
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            'Chạm vào bản đồ để thả ghim',
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<(double, double)?>(
            valueListenable: _location,
            builder: (context, point, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 180,
                    child: StoreMapCanvas(
                      stores: const [],
                      pickedLocation: point,
                      onLocationPicked: (lat, lon) =>
                          _location.value = (lat, lon),
                    ),
                  ),
                ),
                if (point != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(
                      '${point.$1.toStringAsFixed(5)}, ${point.$2.toStringAsFixed(5)}',
                      style: TextStyle(
                        color: context.tokens.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ValueListenableBuilder<String?>(
            valueListenable: _error,
            builder: (context, error, _) => error == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      error,
                      style: TextStyle(
                        color: context.tokens.failure,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: AppButton(label: 'Lưu cửa hàng', onPressed: _save),
          ),
        ],
      ),
    ),
  );
}
