import 'package:flutter/material.dart';
import '../../../domain/entities/store_entity.dart';
import '../../core/design_system.dart';

extension StoreCategoryIcon on StoreCategory {
  IconData get icon => switch (this) {
    StoreCategory.food => Icons.restaurant_rounded,
    StoreCategory.drink => Icons.local_cafe_rounded,
    StoreCategory.spa => Icons.spa_rounded,
    StoreCategory.barber => Icons.content_cut_rounded,
    StoreCategory.nail => Icons.brush_rounded,
  };
}

Color availabilityColor(BuildContext context, StoreAvailability status) =>
    switch (status) {
      StoreAvailability.open => context.tokens.statusOpen,
      StoreAvailability.temporary => context.tokens.statusTempClosed,
      StoreAvailability.holiday => context.tokens.statusHoliday,
    };

class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({super.key, required this.status});
  final StoreAvailability status;
  @override
  Widget build(BuildContext context) {
    final color = availabilityColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              status.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StoreImage extends StatelessWidget {
  const StoreImage({super.key, required this.store, this.size = 76});
  final Store store;
  final double size;
  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
      width: size,
      height: size,
      color: context.tokens.brandSoft,
      child: Icon(store.category.icon, color: context.tokens.brand),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: store.thumbnailUrl.isEmpty
          ? placeholder()
          : Image.network(
              store.thumbnailUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder(),
            ),
    );
  }
}
