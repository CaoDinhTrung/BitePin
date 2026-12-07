import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../application/blocs/map_discovery_bloc.dart';
import '../../../application/blocs/map_discovery_event.dart';
import '../../../application/blocs/map_discovery_state.dart';
import '../../../application/cubits/user_location_cubit.dart';
import '../../../domain/entities/store_entity.dart';
import '../../core/design_system.dart';
import 'store_map_canvas.dart';
import 'store_ui.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, this.isCustomer = true, this.isActive = false});
  final bool isCustomer;
  final bool isActive;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final ValueNotifier<StoreCategory?> _category = ValueNotifier(null);
  final ValueNotifier<String> _query = ValueNotifier('');
  final UserLocationCubit _locationCubit = UserLocationCubit();
  final MapCanvasController _mapController = MapCanvasController();
  bool _locationPromptShown = false;

  @override
  void didUpdateWidget(covariant MapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _requestLocation());
    }
  }

  Future<void> _requestLocation() async {
    if (!mounted || _locationPromptShown) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.location_on_outlined),
        title: const Text('Cho phép dùng vị trí'),
        content: const Text(
          'Vị trí giúp BitePin hiển thị cửa hàng gần bạn, đánh dấu vị trí hiện tại và đưa bản đồ về đúng nơi bạn đang đứng. Bạn vẫn có thể khám phá bản đồ nếu chọn để sau.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tiếp tục'),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) {
      _locationPromptShown = true;
      final available = await _locationCubit.locate();
      _locationPromptShown = available;
      if (!available && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Chưa thể dùng vị trí. Hãy kiểm tra quyền vị trí và dịch vụ định vị của thiết bị.',
            ),
            action: SnackBarAction(
              label: 'Cài đặt',
              onPressed: _locationCubit.openSettings,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _category.dispose();
    _query.dispose();
    _locationCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<UserLocationCubit>.value(
    value: _locationCubit,
    child: BlocBuilder<MapDiscoveryBloc, MapDiscoveryState>(
      builder: (context, state) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_category, _query]),
        builder: (context, _) {
          final query = _query.value.trim().toLowerCase();
          final stores = state.stores
              .where(
                (store) =>
                    (_category.value == null ||
                        store.category == _category.value) &&
                    (query.isEmpty ||
                        store.name.toLowerCase().contains(query) ||
                        store.address.toLowerCase().contains(query)),
              )
              .toList();
          final selected = state.selectedStore;
          return BlocBuilder<UserLocationCubit, Position?>(
            builder: (context, position) => Stack(
              children: <Widget>[
                Positioned.fill(
                  child: StoreMapCanvas(
                    stores: stores,
                    controller: _mapController,
                    userLocation: widget.isCustomer && position != null
                        ? (position.latitude, position.longitude)
                        : null,
                    onStoreTap: (store) => context.read<MapDiscoveryBloc>().add(
                      MapStoreSelected(store),
                    ),
                    onViewportChanged: (southWest, northEast) =>
                        context.read<MapDiscoveryBloc>().add(
                          MapViewportChanged(
                            southWest: southWest,
                            northEast: northEast,
                          ),
                        ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 180,
                  child: Column(
                    children: <Widget>[
                      _MapControlButton(
                        icon: Icons.add,
                        label: 'Phóng to',
                        onPressed: () => _mapController.zoomBy(1),
                      ),
                      const SizedBox(height: 8),
                      _MapControlButton(
                        icon: Icons.remove,
                        label: 'Thu nhỏ',
                        onPressed: () => _mapController.zoomBy(-1),
                      ),
                      const SizedBox(height: 8),
                      _MapControlButton(
                        icon: Icons.my_location,
                        label: 'Vị trí của tôi',
                        onPressed: () async {
                          if (position == null) await _requestLocation();
                          final current = _locationCubit.state;
                          if (current != null)
                            await _mapController.recenter(
                              current.latitude,
                              current.longitude,
                            );
                        },
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 16,
                  right: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: context.tokens.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .1),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TextField(
                          onChanged: (value) => _query.value = value,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: context.tokens.brand,
                            ),
                            hintText: 'Tìm quán, dịch vụ, địa điểm...',
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ValueListenableBuilder<StoreCategory?>(
                        valueListenable: _category,
                        builder: (context, category, _) =>
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: <Widget>[
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: CategoryChip(
                                      label: 'Tất cả',
                                      icon: Icons.grid_view_rounded,
                                      selected: category == null,
                                      onTap: () {
                                        _category.value = null;
                                        context.read<MapDiscoveryBloc>().add(
                                          const MapStoreSelectionCleared(),
                                        );
                                        context.read<MapDiscoveryBloc>().add(
                                          const MapCategoryChanged(null),
                                        );
                                      },
                                    ),
                                  ),
                                  for (final item in StoreCategory.values)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: CategoryChip(
                                        label: item.label,
                                        icon: item.icon,
                                        selected: category == item,
                                        onTap: () {
                                          _category.value = item;
                                          context.read<MapDiscoveryBloc>().add(
                                            const MapStoreSelectionCleared(),
                                          );
                                          context.read<MapDiscoveryBloc>().add(
                                            MapCategoryChanged(item),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
                if (state.isLoading)
                  Positioned(
                    top: 125,
                    right: 18,
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.tokens.brand,
                      ),
                    ),
                  ),
                if (state.failureMessage case final message?)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: selected == null ? 22 : 300,
                    child: Material(
                      color: context.tokens.card,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          message,
                          style: TextStyle(color: context.tokens.failure),
                        ),
                      ),
                    ),
                  ),
                if (selected != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: _QuickCard(
                      store: selected,
                      onClose: () => context.read<MapDiscoveryBloc>().add(
                        const MapStoreSelectionCleared(),
                      ),
                    ),
                  )
                else
                  Positioned(
                    left: 16,
                    bottom: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.tokens.card,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .08),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Text(
                        '${stores.length} địa điểm trong khu vực',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tokens.card,
    borderRadius: BorderRadius.circular(13),
    elevation: 4,
    child: IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, color: context.tokens.textPrimary),
    ),
  );
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.store, required this.onClose});
  final Store store;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tokens.card,
    borderRadius: BorderRadius.circular(22),
    elevation: 8,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              StoreImage(store: store, size: 72),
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
                    const SizedBox(height: 6),
                    AvailabilityBadge(status: store.status),
                  ],
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          if (store.address.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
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
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (context) => Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      store.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    AvailabilityBadge(status: store.status),
                    const SizedBox(height: 10),
                    Text(store.address),
                  ],
                ),
              ),
            ),
            child: const Text('Xem chi tiết cửa hàng'),
          ),
        ],
      ),
    ),
  );
}
