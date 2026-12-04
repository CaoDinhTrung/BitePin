import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../application/cubits/stores_cubit.dart';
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
  final _category = ValueNotifier<StoreCategory?>(null);
  final _query = ValueNotifier('');
  final _selected = ValueNotifier<String?>(null);
  @override
  void dispose() {
    _category.dispose();
    _query.dispose();
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<StoresCubit, List<Store>>(
    builder: (context, stores) => ListenableBuilder(
      listenable: Listenable.merge([_category, _query, _selected]),
      builder: (context, _) {
        final filtered = stores
            .where(
              (s) =>
                  (_category.value == null || s.category == _category.value) &&
                  (s.name.toLowerCase().contains(
                        _query.value.toLowerCase().trim(),
                      ) ||
                      s.address.toLowerCase().contains(
                        _query.value.toLowerCase().trim(),
                      )),
            )
            .toList();
        final selected = filtered
            .where((s) => s.id == _selected.value)
            .firstOrNull;
        return Stack(
          children: [
            Positioned.fill(
              child: StoreMapCanvas(
                stores: filtered,
                onStoreTap: (s) => _selected.value = s.id,
              ),
            ),
            Positioned(
              top: 14,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: context.tokens.card,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .1),
                          blurRadius: 16,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (v) => _query.value = v,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: context.tokens.brand,
                        ),
                        hintText: 'Tìm quán, dịch vụ, địa điểm...',
                        hintStyle: TextStyle(
                          color: context.tokens.textSecondary,
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        suffixIcon: Icon(
                          Icons.tune_rounded,
                          color: context.tokens.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'Tất cả',
                          icon: Icons.grid_view_rounded,
                          selected: _category.value == null,
                          onTap: () {
                            _category.value = null;
                            _selected.value = null;
                          },
                        ),
                        for (final category in StoreCategory.values)
                          _FilterChip(
                            label: category.label,
                            icon: category.icon,
                            selected: _category.value == category,
                            onTap: () {
                              _category.value = category;
                              _selected.value = null;
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (selected == null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 20,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: context.tokens.card,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .08),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.near_me_rounded,
                          size: 16,
                          color: context.tokens.brand,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          '${filtered.length} địa điểm tại Tân Phú',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              left: 12,
              right: 12,
              bottom: selected == null ? -330 : 12,
              child: selected == null
                  ? const SizedBox(height: 250)
                  : _QuickCard(
                      store: selected,
                      onClose: () => _selected.value = null,
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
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
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : context.tokens.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : context.tokens.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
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
  Widget build(BuildContext context) {
    final km = const Distance().as(
      LengthUnit.Kilometer,
      const LatLng(mapCenterLat, mapCenterLon),
      LatLng(store.latitude, store.longitude),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .16),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: context.tokens.stroke,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 14),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      store.category.label.toUpperCase(),
                      style: TextStyle(
                        color: context.tokens.brand,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .7,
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
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 17,
                color: context.tokens.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  store.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.tokens.textSecondary,
                  ),
                ),
              ),
              Text(
                '${km.toStringAsFixed(1)} km',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: 'Xem đánh giá & chi tiết',
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (context) => Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      AvailabilityBadge(status: store.status),
                      const SizedBox(height: 12),
                      Text(store.address),
                      const SizedBox(height: 20),
                      Text(
                        'Chưa có đánh giá nào.',
                        style: TextStyle(color: context.tokens.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
