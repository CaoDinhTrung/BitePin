import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radii.dart';

enum AppButtonVariant {
  primary,
  secondary,
  outline,
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.enabled = true,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool enabled;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;
    final bool canPress = enabled && !isLoading && onPressed != null;

    Color background;
    Color foreground;
    BorderSide? border;

    switch (variant) {
      case AppButtonVariant.primary:
        background = tokens.brand;
        foreground = Colors.white;
        break;
      case AppButtonVariant.secondary:
        background = tokens.brandSoft;
        foreground = tokens.brandStrong;
        break;
      case AppButtonVariant.outline:
        background = Colors.transparent;
        foreground = tokens.brand;
        border = BorderSide(color: tokens.brand, width: 1.3);
        break;
    }

    return SizedBox(
      height: 46,
      child: ElevatedButton(
        onPressed: canPress ? onPressed : null,
        style: ElevatedButton.styleFrom(
          foregroundColor: foreground,
          backgroundColor: background,
          disabledBackgroundColor: tokens.stroke,
          disabledForegroundColor: tokens.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.buttonRadius,
            side: border ?? BorderSide.none,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    Icon(leading, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}
