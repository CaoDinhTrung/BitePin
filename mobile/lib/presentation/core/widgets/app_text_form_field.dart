import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radii.dart';

class AppTextFormField extends StatefulWidget {
  const AppTextFormField({
    super.key,
    required this.label,
    required this.hint,
    this.errorText,
    this.obscureAsPassword = false,
    this.keyboardType,
    this.controller,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final String hint;
  final String? errorText;
  final bool obscureAsPassword;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;

  @override
  State<AppTextFormField> createState() => _AppTextFormFieldState();
}

class _AppTextFormFieldState extends State<AppTextFormField> {
  late final FocusNode _focusNode;
  late final ValueNotifier<bool> _obscureNotifier;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _obscureNotifier = ValueNotifier<bool>(widget.obscureAsPassword);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _obscureNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BitePinThemeTokens tokens = context.tokens;

    return ListenableBuilder(
      listenable: _focusNode,
      builder: (BuildContext context, Widget? child) {
        final bool isFocused = _focusNode.hasFocus;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<bool>(
              valueListenable: _obscureNotifier,
              builder: (BuildContext context, bool obscureText, Widget? child) {
                return TextFormField(
                  focusNode: _focusNode,
                  controller: widget.controller,
                  keyboardType: widget.keyboardType,
                  textCapitalization: widget.textCapitalization,
                  obscureText: obscureText,
                  onChanged: widget.onChanged,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    errorText: widget.errorText,
                    fillColor: tokens.card,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: BorderSide(color: tokens.stroke),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: BorderSide(color: tokens.brand, width: 1.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: BorderSide(color: tokens.failure, width: 1.5),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: AppRadii.inputRadius,
                      borderSide: BorderSide(color: tokens.failure, width: 1.5),
                    ),
                    suffixIcon: widget.obscureAsPassword
                        ? IconButton(
                            onPressed: () =>
                                _obscureNotifier.value = !obscureText,
                            icon: Icon(
                              obscureText
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              color: isFocused
                                  ? tokens.brand
                                  : tokens.textSecondary,
                            ),
                          )
                        : null,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
