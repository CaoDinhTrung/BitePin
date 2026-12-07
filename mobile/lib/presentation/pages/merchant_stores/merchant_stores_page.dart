import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/cubits/merchant_store_cubit.dart';
import '../../../application/cubits/merchant_store_state.dart';
import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/store_coordinates.dart';
import '../../core/design_system.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_form_field.dart';
import '../map/store_map_canvas.dart';
import '../map/store_ui.dart';

class MerchantStoresPage extends StatefulWidget {
  const MerchantStoresPage({super.key});

  @override
  State<MerchantStoresPage> createState() => _MerchantStoresPageState();
}

class _MerchantStoresPageState extends State<MerchantStoresPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MerchantStoreCubit>().loadStores();
    });
  }

  void _createStore(BuildContext context) {
    final cubit = context.read<MerchantStoreCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const _StoreForm()),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<MerchantStoreCubit, MerchantStoreState>(
    builder: (context, state) {
      final limited = !state.canAddStore;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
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
                  children: <Widget>[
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
                        '${state.storeCount}/3 cửa hàng',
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
                if (state.failureMessage case final message?) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: TextStyle(
                      color: context.tokens.failure,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: limited
                        ? 'Đã đạt giới hạn 3 cửa hàng'
                        : 'Thêm cửa hàng',
                    leading: Icons.add_rounded,
                    onPressed: limited || state.isLoading
                        ? null
                        : () => _createStore(context),
                  ),
                ),
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...<Widget>[
                  const SizedBox(height: 25),
                  Text(
                    'ĐÃ ĐĂNG TẢI (${state.storeCount})',
                    style: TextStyle(
                      color: context.tokens.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (state.stores.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: context.tokens.card,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Chưa có cửa hàng. Thêm cửa hàng đầu tiên của bạn.',
                        style: TextStyle(color: context.tokens.textSecondary),
                      ),
                    ),
                  for (final store in state.stores)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _StoreCard(store: store),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store});
  final Store store;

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
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            StoreImage(store: store, size: 76),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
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
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Text(
              'Trạng thái cửa hàng',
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
        SegmentedButton<StoreAvailability>(
          segments: const <ButtonSegment<StoreAvailability>>[
            ButtonSegment(
              value: StoreAvailability.open,
              icon: Icon(Icons.check_circle_outline),
              label: Text('Đang mở'),
            ),
            ButtonSegment(
              value: StoreAvailability.temporary,
              icon: Icon(Icons.pause_circle_outline),
              label: Text('Đóng'),
            ),
            ButtonSegment(
              value: StoreAvailability.holiday,
              icon: Icon(Icons.event_busy_outlined),
              label: Text('Nghỉ lễ'),
            ),
          ],
          selected: <StoreAvailability>{store.status},
          showSelectedIcon: false,
          onSelectionChanged: (selection) => context
              .read<MerchantStoreCubit>()
              .updateStatus(store.id, selection.single),
        ),
      ],
    ),
  );
}

class _StoreForm extends StatefulWidget {
  const _StoreForm();

  @override
  State<_StoreForm> createState() => _StoreFormState();
}

class _StoreFormState extends State<_StoreForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final ValueNotifier<StoreCategory> _category = ValueNotifier(
    StoreCategory.food,
  );
  final ValueNotifier<StoreCoordinates?> _coordinates = ValueNotifier(null);
  final ValueNotifier<String?> _error = ValueNotifier(null);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _category.dispose();
    _coordinates.dispose();
    _error.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final coordinates = _coordinates.value;
    if (_name.text.trim().isEmpty ||
        _address.text.trim().isEmpty ||
        coordinates == null) {
      _error.value = 'Nhập tên, địa chỉ và chọn vị trí trên bản đồ.';
      return;
    }
    final saved = await context.read<MerchantStoreCubit>().createStore(
      name: _name.text,
      category: _category.value,
      coordinates: coordinates,
      address: _address.text,
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Thêm cửa hàng',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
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
            builder: (context, selected, _) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final category in StoreCategory.values)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: selected == category,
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
          const SizedBox(height: 8),
          ValueListenableBuilder<StoreCoordinates?>(
            valueListenable: _coordinates,
            builder: (context, point, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 180,
                    child: StoreMapCanvas(
                      stores: const <Store>[],
                      pickedLocation: point == null
                          ? null
                          : (point.latitude, point.longitude),
                      onLocationPicked: (latitude, longitude) =>
                          _coordinates.value = StoreCoordinates(
                            latitude: latitude,
                            longitude: longitude,
                          ),
                    ),
                  ),
                ),
                if (point != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text(
                      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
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
            builder: (context, message, _) => message == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      message,
                      style: TextStyle(
                        color: context.tokens.failure,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 18),
          BlocBuilder<MerchantStoreCubit, MerchantStoreState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (state.failureMessage case final message?) ...<Widget>[
                  Text(
                    message,
                    style: TextStyle(
                      color: context.tokens.failure,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: 'Lưu cửa hàng',
                    isLoading: state.isSaving,
                    onPressed: state.isSaving ? null : _save,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
