import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radii.dart';

enum StoreStatus {
  open,
  tempClosed,
  holiday,
}

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.sheet,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: tokens.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: tokens.brandStrong),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
  });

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
