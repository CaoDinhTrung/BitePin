import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/blocs/map_discovery_bloc.dart';
import '../../../application/blocs/map_discovery_event.dart';
import '../../../application/blocs/map_discovery_state.dart';
import '../../../domain/entities/store_entity.dart';
import '../../core/design_system.dart';
import 'store_map_canvas.dart';
import 'store_ui.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final ValueNotifier<StoreCategory?> _category = ValueNotifier(null);
  final ValueNotifier<String> _query = ValueNotifier('');

  @override
  void dispose() {
    _category.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<MapDiscoveryBloc, MapDiscoveryState>(
    builder: (context, state) => ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[_category, _query]),
      builder: (context, _) {
        final query = _query.value.trim().toLowerCase();
        final stores = state.stores.where((store) =>
          (_category.value == null || store.category == _category.value) &&
          (query.isEmpty || store.name.toLowerCase().contains(query) ||
              store.address.toLowerCase().contains(query))
        ).toList();
        final selected = state.selectedStore;
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: StoreMapCanvas(
                stores: stores,
                onStoreTap: (store) => context.read<MapDiscoveryBloc>().add(MapStoreSelected(store)),
                onViewportChanged: (southWest, northEast) => context
                    .read<MapDiscoveryBloc>()
                    .add(MapViewportChanged(southWest: southWest, northEast: northEast)),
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
                        BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 16, offset: const Offset(0, 5)),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) => _query.value = value,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search_rounded, color: context.tokens.brand),
                        hintText: 'Tìm quán, dịch vụ, địa điểm...',
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<StoreCategory?>(
                    valueListenable: _category,
                    builder: (context, category, _) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          _FilterChip(
                            label: 'Tất cả', icon: Icons.grid_view_rounded,
                            selected: category == null,
                            onTap: () {
                              _category.value = null;
                              context.read<MapDiscoveryBloc>().add(const MapStoreSelectionCleared());
                              context.read<MapDiscoveryBloc>().add(const MapCategoryChanged(null));
                            },
                          ),
                          for (final item in StoreCategory.values)
                            _FilterChip(
                              label: item.label, icon: item.icon,
                              selected: category == item,
                              onTap: () {
                                _category.value = item;
                                context.read<MapDiscoveryBloc>().add(const MapStoreSelectionCleared());
                                context.read<MapDiscoveryBloc>().add(MapCategoryChanged(item));
                              },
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
                  child: CircularProgressIndicator(strokeWidth: 2, color: context.tokens.brand),
                ),
              ),
            if (state.failureMessage case final message?)
              Positioned(
                left: 16, right: 16, bottom: selected == null ? 22 : 300,
                child: Material(
                  color: context.tokens.card,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(message, style: TextStyle(color: context.tokens.failure)),
                  ),
                ),
              ),
            if (selected != null)
              Positioned(
                left: 12, right: 12, bottom: 12,
                child: _QuickCard(store: selected, onClose: () => context.read<MapDiscoveryBloc>().add(const MapStoreSelectionCleared())),
              )
            else
              Positioned(
                left: 16, bottom: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: context.tokens.card,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: <BoxShadow>[BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 12)],
                  ),
                  child: Text('${stores.length} địa điểm trong khu vực', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: Material(
      color: selected ? context.tokens.brand : context.tokens.card,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Row(children: <Widget>[
            Icon(icon, size: 16, color: selected ? Colors.white : context.tokens.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: selected ? Colors.white : context.tokens.textPrimary, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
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
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Row(children: <Widget>[
          StoreImage(store: store, size: 72),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(store.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(store.category.label, style: TextStyle(color: context.tokens.brand, fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            AvailabilityBadge(status: store.status),
          ])),
          IconButton(onPressed: onClose, icon: const Icon(Icons.close_rounded)),
        ]),
        if (store.address.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Text(store.address, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.tokens.textSecondary, fontSize: 12)),
        ],
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (context) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(store.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                AvailabilityBadge(status: store.status),
                const SizedBox(height: 10),
                Text(store.address),
              ]),
            ),
          ),
          child: const Text('Xem chi tiết cửa hàng'),
        ),
      ]),
    ),
  );
}
