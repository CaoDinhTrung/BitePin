import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radii.dart';

enum StoreStatus { open, tempClosed, holiday }

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;

    return Material(
      color: selected ? tokens.brand : tokens.sheet,
      borderRadius: AppRadii.pillRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.pillRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadii.pillRadius,
            border: Border.all(color: selected ? tokens.brand : tokens.stroke),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : tokens.brandStrong,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: selected ? Colors.white : tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StoreStatus status;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;

    late final String label;
    late final Color color;

    switch (status) {
      case StoreStatus.open:
        label = 'OPEN';
        color = tokens.statusOpen;
        break;
      case StoreStatus.tempClosed:
        label = 'TEMP_CLOSED';
        color = tokens.statusTempClosed;
        break;
      case StoreStatus.holiday:
        label = 'HOLIDAY';
        color = tokens.statusHoliday;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadii.pillRadius,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
