import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/blocs/map_discovery_bloc.dart';
import '../../../application/cubits/merchant_store_cubit.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../../domain/abs_repositories/i_store_repository.dart';
import '../../core/design_system.dart';
import '../design_system_showcase_page.dart';
import '../merchant_stores/merchant_stores_page.dart';
import 'map_page.dart';

class DiscoveryShell extends StatefulWidget {
  const DiscoveryShell({super.key, required this.themeModeNotifier});
  final ValueNotifier<ThemeMode> themeModeNotifier;
  @override
  State<DiscoveryShell> createState() => _DiscoveryShellState();
}

class _DiscoveryShellState extends State<DiscoveryShell> {
  final _role = ValueNotifier('Customer');
  @override
  void dispose() {
    _role.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<MapDiscoveryBloc>(
        create: (_) => MapDiscoveryBloc(getIt<IStoreRepository>()),
      ),
      BlocProvider<MerchantStoreCubit>(
        create: (_) => MerchantStoreCubit(getIt<IStoreRepository>()),
      ),
    ],
    child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: context.tokens.card,
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: context.tokens.brand,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'BitePin',
                        style: TextStyle(
                          color: context.tokens.brand,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.7,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Design System',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => DesignSystemShowcasePage(
                              themeModeNotifier: widget.themeModeNotifier,
                            ),
                          ),
                        ),
                        icon: Icon(
                          Icons.palette_outlined,
                          color: context.tokens.textSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Đổi giao diện sáng tối',
                        onPressed: () => widget.themeModeNotifier.value =
                            Theme.of(context).brightness == Brightness.dark
                            ? ThemeMode.light
                            : ThemeMode.dark,
                        icon: Icon(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          color: context.tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<String>(
                    valueListenable: _role,
                    builder: (context, role, _) => AnimatedPillSwitch<String>(
                      value: role,
                      onChanged: (v) => _role.value = v,
                      options: const [
                        PillOption(
                          value: 'Customer',
                          label: 'Customer',
                          icon: Icons.explore_outlined,
                        ),
                        PillOption(
                          value: 'Merchant',
                          label: 'Merchant',
                          icon: Icons.storefront_outlined,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<String>(
                valueListenable: _role,
                builder: (context, role, _) => IndexedStack(
                  index: role == 'Customer' ? 0 : 1,
                  children: const [MapPage(), MerchantStoresPage()],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
