import 'package:flutter/material.dart';

import '../design_system.dart';

class BitePinAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BitePinAppBar({super.key, this.actions = const <Widget>[]});

  final List<Widget> actions;

  static const double _height = 68;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Container(
      height: _height,
      color: context.tokens.card,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Image.asset(
            'assets/logos/logo_bitepin_horizontal.png',
            width: 225,
            height: 57,
            fit: BoxFit.contain,
          ),
          if (actions.isNotEmpty)
            Positioned(
              right: 8,
              child: Row(mainAxisSize: MainAxisSize.min, children: actions),
            ),
        ],
      ),
    ),
  );
}
