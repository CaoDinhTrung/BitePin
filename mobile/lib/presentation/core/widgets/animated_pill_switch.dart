import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radii.dart';

class PillOption<T> {
  const PillOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class AnimatedPillSwitch<T> extends StatelessWidget {
  const AnimatedPillSwitch({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.height = 44,
  });

  final List<PillOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final int selectedIndex = options.indexWhere(
      (PillOption<T> option) => option.value == value,
    );
    final int safeIndex = selectedIndex < 0 ? 0 : selectedIndex;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double segmentWidth = (constraints.maxWidth - 8) / options.length;

        return Container(
          height: height,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: tokens.sheet,
            borderRadius: AppRadii.pillRadius,
          ),
          child: Stack(
            children: <Widget>[
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: safeIndex * segmentWidth,
                top: 0,
                width: segmentWidth,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: tokens.card,
                    borderRadius: AppRadii.pillRadius,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: options
                    .map(
                      (PillOption<T> option) => Expanded(
                        child: InkWell(
                          borderRadius: AppRadii.pillRadius,
                          onTap: () => onChanged(option.value),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                if (option.icon != null) ...<Widget>[
                                  Icon(
                                    option.icon,
                                    size: 16,
                                    color: option.value == value
                                        ? tokens.brand
                                        : tokens.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  option.label,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: option.value == value
                                            ? tokens.brandStrong
                                            : tokens.textSecondary,
                                        fontWeight: option.value == value
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
