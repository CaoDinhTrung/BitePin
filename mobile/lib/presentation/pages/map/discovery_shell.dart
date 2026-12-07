import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../application/blocs/map_discovery_bloc.dart';
import '../../../application/blocs/auth_bloc.dart';
import '../../../application/blocs/auth_state.dart';
import '../../../application/cubits/merchant_store_cubit.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../../domain/abs_repositories/i_store_repository.dart';
import '../../core/design_system.dart';
import '../../core/widgets/bitepin_app_bar.dart';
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
    required this.onLogout,
  });
  final User user;
  final ValueNotifier<ThemeMode> themeModeNotifier;
  final VoidCallback onLogout;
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
      BlocProvider<AuthBloc>(create: (_) => getIt<AuthBloc>()),
      BlocProvider<MapDiscoveryBloc>(
        create: (_) => MapDiscoveryBloc(getIt<IStoreRepository>()),
      ),
      if (_isMerchant)
        BlocProvider<MerchantStoreCubit>(
          create: (_) => MerchantStoreCubit(getIt<IStoreRepository>()),
        ),
    ],
    child: BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLogoutSuccess) widget.onLogout();
        if (state is AuthFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: BitePinAppBar(
          actions: <Widget>[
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
          ],
        ),
        body: ValueListenableBuilder<int>(
          valueListenable: _tab,
          builder: (context, tab, _) {
            final pages = <Widget>[
              DiscoveryPage(
                role: widget.user.role,
                onShowMap: () => _tab.value = 2,
              ),
              ProfilePage(
                role: widget.user.role,
                themeModeNotifier: widget.themeModeNotifier,
              ),
              MapPage(isCustomer: !_isMerchant, isActive: tab == 2),
              if (_isMerchant) const MerchantStoresPage(),
            ];
            return IndexedStack(index: tab, children: pages);
          },
        ),
        bottomNavigationBar: ValueListenableBuilder<int>(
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
            final selectedColor = context.tokens.brand;
            const unselectedColor = Color(0xFF858B93);
            final barColor = Theme.of(context).brightness == Brightness.dark
                ? context.tokens.background
                : Colors.white;
            return Container(
              decoration: BoxDecoration(
                color: barColor,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .16),
                    blurRadius: 14,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: NavigationBarTheme(
                data: NavigationBarThemeData(
                  labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
                    (states) => TextStyle(
                      color: states.contains(WidgetState.selected)
                          ? selectedColor
                          : unselectedColor,
                      fontWeight: states.contains(WidgetState.selected)
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
                    (states) => IconThemeData(
                      color: states.contains(WidgetState.selected)
                          ? selectedColor
                          : unselectedColor,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: tab,
                  onDestinationSelected: (index) => _tab.value = index,
                  destinations: destinations,
                  backgroundColor: barColor,
                  elevation: 0,
                  indicatorColor: Colors.transparent,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
