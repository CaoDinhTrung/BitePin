import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/blocs/map_discovery_bloc.dart';
import '../../../application/cubits/merchant_store_cubit.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../../domain/abs_repositories/i_store_repository.dart';
import '../../core/design_system.dart';
import '../design_system_showcase_page.dart';
import '../merchant_stores/merchant_stores_page.dart';
import '../discovery/discovery_page.dart';
import '../profile/profile_page.dart';
import 'map_page.dart';

class DiscoveryShell extends StatefulWidget {
  const DiscoveryShell({
    super.key,
    required this.user,
    required this.themeModeNotifier,
  });
  final User user;
  final ValueNotifier<ThemeMode> themeModeNotifier;
  @override
  State<DiscoveryShell> createState() => _DiscoveryShellState();
}

class _DiscoveryShellState extends State<DiscoveryShell> {
  late final ValueNotifier<int> _tab = ValueNotifier<int>(0);
  bool get _isMerchant => widget.user.role == UserRole.merchant;

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }
 
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<MapDiscoveryBloc>(
        create: (_) => MapDiscoveryBloc(getIt<IStoreRepository>()),
      ),
      if (_isMerchant)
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
                      Image.asset(
                        'assets/logos/logo_bitepin_horizontal.png',
                        height: 38,
                        width: 150,
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.contain,
                      ),
                      const Spacer(),
                      if (_isMerchant)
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
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: _tab,
                builder: (context, tab, _) {
                  final pages = <Widget>[
                    DiscoveryPage(
                      role: _isMerchant ? UserRole.merchant.apiValue : UserRole.customer.apiValue,
                      onShowMap: () => _tab.value = 2,
                    ),
                    ProfilePage(role: widget.user.role),
                    const MapPage(),
                    if (_isMerchant) const MerchantStoresPage(),
                  ];
                  return IndexedStack(index: tab, children: pages);
                },
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: _tab,
              builder: (context, tab, _) {
                final destinations = <NavigationDestination>[
                  const NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore),
                    label: 'Khám phá',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Hồ sơ',
                  ),
                  const NavigationDestination(
                    icon: Icon(Icons.map_outlined),
                    selectedIcon: Icon(Icons.map),
                    label: 'Bản đồ',
                  ),
                  if (_isMerchant)
                    const NavigationDestination(
                      icon: Icon(Icons.storefront_outlined),
                      selectedIcon: Icon(Icons.storefront),
                      label: 'Cửa hàng',
                    ),
                ];
                return NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: (index) => _tab.value = index,
                  destinations: destinations,
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
