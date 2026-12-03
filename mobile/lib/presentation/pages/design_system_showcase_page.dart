import 'package:flutter/material.dart';

import '../core/design_system.dart';

class DesignSystemShowcasePage extends StatefulWidget {
  const DesignSystemShowcasePage({super.key, required this.themeModeNotifier});

  final ValueNotifier<ThemeMode> themeModeNotifier;

  @override
  State<DesignSystemShowcasePage> createState() =>
      _DesignSystemShowcasePageState();
}

class _DesignSystemShowcasePageState extends State<DesignSystemShowcasePage> {
  late final ValueNotifier<String> _roleNotifier;
  late final ValueNotifier<StoreStatus> _statusNotifier;

  @override
  void initState() {
    super.initState();
    _roleNotifier = ValueNotifier<String>('Customer');
    _statusNotifier = ValueNotifier<StoreStatus>(StoreStatus.open);
  }

  @override
  void dispose() {
    _roleNotifier.dispose();
    _statusNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BitePinThemeTokens tokens = context.tokens;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              tokens.brand.withValues(alpha: 0.18),
              tokens.background,
              tokens.sheet.withValues(alpha: 0.9),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Container(
              width: 390,
              height: 844,
              decoration: BoxDecoration(
                color: tokens.background,
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: tokens.stroke),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'BitePin Design System',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          _ThemeToggle(notifier: widget.themeModeNotifier),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _SectionTitle(title: '1) Color Tokens'),
                            const SizedBox(height: 10),
                            _PaletteBlock(
                              title: 'Primary Coral Scale',
                              colors: const <Color>[
                                AppColors.coral100,
                                AppColors.coral300,
                                AppColors.coral500,
                                AppColors.coral700,
                              ],
                              labels: const <String>[
                                '100',
                                '300',
                                '500',
                                '700',
                              ],
                            ),
                            const SizedBox(height: 12),
                            _PaletteBlock(
                              title: 'Surface Layers',
                              colors: <Color>[
                                tokens.background,
                                tokens.card,
                                tokens.sheet,
                              ],
                              labels: const <String>[
                                'Background',
                                'Card',
                                'Bottom Sheet',
                              ],
                            ),
                            const SizedBox(height: 12),
                            _PaletteBlock(
                              title: 'Store Status',
                              colors: <Color>[
                                tokens.statusOpen,
                                tokens.statusTempClosed,
                                tokens.statusHoliday,
                              ],
                              labels: const <String>[
                                'OPEN',
                                'TEMP_CLOSED',
                                'HOLIDAY',
                              ],
                            ),
                            const SizedBox(height: 20),
                            _SectionTitle(title: '2) Typography & Radius'),
                            const SizedBox(height: 10),
                            _TypographyPreview(),
                            const SizedBox(height: 12),
                            _RadiusPreview(),
                            const SizedBox(height: 20),
                            _SectionTitle(title: '3) Core Reusable Widgets'),
                            const SizedBox(height: 10),
                            const AppTextFormField(
                              label: 'Default input',
                              hint: 'Nhập tên cửa hàng',
                            ),
                            const SizedBox(height: 10),
                            const AppTextFormField(
                              label: 'Validation error',
                              hint: 'Nhập số điện thoại',
                              errorText: 'Số điện thoại không hợp lệ',
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 10),
                            const AppTextFormField(
                              label: 'Password',
                              hint: 'Nhập mật khẩu',
                              obscureAsPassword: true,
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: <Widget>[
                                AppButton(
                                  label: 'Primary',
                                  onPressed: () {},
                                  leading: Icons.navigation_rounded,
                                ),
                                AppButton(
                                  label: 'Secondary',
                                  variant: AppButtonVariant.secondary,
                                  onPressed: () {},
                                ),
                                AppButton(
                                  label: 'Outline',
                                  variant: AppButtonVariant.outline,
                                  onPressed: () {},
                                ),
                                const AppButton(
                                  label: 'Loading',
                                  isLoading: true,
                                  onPressed: null,
                                ),
                                const AppButton(
                                  label: 'Disabled',
                                  onPressed: null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'AnimatedPillSwitch - Vai tro',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            ValueListenableBuilder<String>(
                              valueListenable: _roleNotifier,
                              builder:
                                  (
                                    BuildContext context,
                                    String role,
                                    Widget? child,
                                  ) {
                                    return AnimatedPillSwitch<String>(
                                      value: role,
                                      onChanged: (String next) =>
                                          _roleNotifier.value = next,
                                      options: const <PillOption<String>>[
                                        PillOption<String>(
                                          value: 'Customer',
                                          label: 'Customer',
                                          icon: Icons.explore_rounded,
                                        ),
                                        PillOption<String>(
                                          value: 'Merchant',
                                          label: 'Merchant',
                                          icon: Icons.storefront_rounded,
                                        ),
                                      ],
                                    );
                                  },
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'AnimatedPillSwitch - Trang thai quan',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            ValueListenableBuilder<StoreStatus>(
                              valueListenable: _statusNotifier,
                              builder:
                                  (
                                    BuildContext context,
                                    StoreStatus status,
                                    Widget? child,
                                  ) {
                                    return AnimatedPillSwitch<StoreStatus>(
                                      value: status,
                                      onChanged: (StoreStatus next) =>
                                          _statusNotifier.value = next,
                                      options: const <PillOption<StoreStatus>>[
                                        PillOption<StoreStatus>(
                                          value: StoreStatus.open,
                                          label: 'Open',
                                        ),
                                        PillOption<StoreStatus>(
                                          value: StoreStatus.tempClosed,
                                          label: 'Temp Closed',
                                        ),
                                        PillOption<StoreStatus>(
                                          value: StoreStatus.holiday,
                                          label: 'Holiday',
                                        ),
                                      ],
                                    );
                                  },
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: <Widget>[
                                AppButton(
                                  label: 'Success Snackbar',
                                  variant: AppButtonVariant.secondary,
                                  onPressed: () => AppSnackbar.showSuccess(
                                    context,
                                    'Cap nhat cua hang thanh cong',
                                  ),
                                ),
                                AppButton(
                                  label: 'Failure Snackbar',
                                  variant: AppButtonVariant.outline,
                                  onPressed: () => AppSnackbar.showFailure(
                                    context,
                                    'Tai du lieu that bai, vui long thu lai',
                                  ),
                                ),
                                AppButton(
                                  label: 'Warning Snackbar',
                                  onPressed: () => AppSnackbar.showWarning(
                                    context,
                                    'Quan tam dong dong cua den 16:00',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Category Chips',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                CategoryChip(
                                  label: 'Quan an',
                                  icon: Icons.ramen_dining_rounded,
                                ),
                                CategoryChip(
                                  label: 'Do uong',
                                  icon: Icons.local_cafe_rounded,
                                ),
                                CategoryChip(
                                  label: 'Spa',
                                  icon: Icons.spa_rounded,
                                ),
                                CategoryChip(
                                  label: 'Barber',
                                  icon: Icons.content_cut_rounded,
                                ),
                                CategoryChip(
                                  label: 'Nail',
                                  icon: Icons.back_hand_rounded,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Status Chips',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                StatusChip(status: StoreStatus.open),
                                StatusChip(status: StoreStatus.tempClosed),
                                StatusChip(status: StoreStatus.holiday),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.notifier});

  final ValueNotifier<ThemeMode> notifier;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: notifier,
      builder: (BuildContext context, ThemeMode mode, Widget? child) {
        final bool isDark = mode == ThemeMode.dark;

        return InkWell(
          borderRadius: AppRadii.pillRadius,
          onTap: () =>
              notifier.value = isDark ? ThemeMode.light : ThemeMode.dark,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: context.tokens.sheet,
              borderRadius: AppRadii.pillRadius,
              border: Border.all(color: context.tokens.stroke),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  isDark ? 'Dark' : 'Light',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _PaletteBlock extends StatelessWidget {
  const _PaletteBlock({
    required this.title,
    required this.colors,
    required this.labels,
  });

  final String title;
  final List<Color> colors;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: context.tokens.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List<Widget>.generate(colors.length, (int index) {
              final Color color = colors[index];
              final String label = labels[index];

              return Container(
                width: 74,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.tokens.stroke),
                ),
                child: Column(
                  children: <Widget>[
                    Container(
                      height: 30,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TypographyPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: context.tokens.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Display - BitePin',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Heading - Kham pha theo ban do',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Title - Merchant profile',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Body - Noi dung mo ta ngan gon cho card va bottom sheet.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Caption - Micro radius filter: <1km, 2km, 4km, 6km, 8km, 10km',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _RadiusPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final List<_RadiusItem> items = const <_RadiusItem>[
      _RadiusItem(name: 'Input', value: AppRadii.input),
      _RadiusItem(name: 'Button', value: AppRadii.button),
      _RadiusItem(name: 'Card', value: AppRadii.card),
      _RadiusItem(name: 'Bottom Sheet', value: AppRadii.bottomSheet),
      _RadiusItem(name: 'Pill Badge', value: AppRadii.pill),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: context.tokens.stroke),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: items
            .map(
              (_RadiusItem item) => Container(
                width: 104,
                height: 58,
                decoration: BoxDecoration(
                  color: context.tokens.sheet,
                  borderRadius: BorderRadius.circular(item.value),
                  border: Border.all(color: context.tokens.stroke),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${item.name}\n${item.value.toInt()}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _RadiusItem {
  const _RadiusItem({required this.name, required this.value});

  final String name;
  final double value;
}
