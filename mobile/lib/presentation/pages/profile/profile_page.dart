import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../application/cubits/profile_cubit.dart';
import '../../../application/cubits/profile_state.dart';
import '../../../application/blocs/auth_bloc.dart';
import '../../../application/blocs/auth_event.dart';
import '../../../domain/entities/profile_entity.dart';
import '../../../domain/entities/badge_entity.dart' as domain;
import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.role,
    required this.themeModeNotifier,
  });
  final UserRole role;
  final ValueNotifier<ThemeMode> themeModeNotifier;

  @override
  Widget build(BuildContext context) => BlocProvider<ProfileCubit>(
    create: (_) => getIt<ProfileCubit>()..load(),
    child: Builder(
      builder: (context) => BlocListener<ProfileCubit, ProfileState>(
        listener: (context, state) {
          final message = state.failureMessage ?? state.noticeMessage;
          if (message != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          }
        },
        child: Scaffold(
          backgroundColor: context.tokens.background,
          body: SafeArea(
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                if (state.profile == null && state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.profile == null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(state.failureMessage ?? 'Không thể tải hồ sơ.'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.read<ProfileCubit>().load(),
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: context.read<ProfileCubit>().load,
                  child: CustomScrollView(
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: _ProfileCover(
                          profile: state.profile!,
                          busy: state.isSaving,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: role == UserRole.customer
                            ? _CustomerProfile(profile: state.profile!)
                            : _MerchantProfile(profile: state.profile!),
                      ),
                      SliverToBoxAdapter(
                        child: _ProfileFeatureMenu(
                          themeMode: _selectedThemeMode(context),
                          onThemeChanged: (mode) =>
                              themeModeNotifier.value = mode,
                          onEditProfile: () =>
                              _editProfileOptions(context, state.profile!),
                          onLogout: () => _confirmLogout(context),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _pickProfileImage(BuildContext context, String purpose) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (image != null && context.mounted) {
      await context.read<ProfileCubit>().updateProfileImage(
        filePath: image.path,
        purpose: purpose,
      );
    }
  }

  Future<void> _editName(BuildContext context, Profile profile) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _EditProfileNameDialog(initialName: profile.fullName),
    );
    if (value != null && value.isNotEmpty && context.mounted) {
      await context.read<ProfileCubit>().updateProfile(fullName: value);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất khỏi BitePin?'),
        content: const Text('Phiên đăng nhập trên thiết bị này sẽ được xóa.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const LogoutRequested());
    }
  }

  ThemeMode _selectedThemeMode(BuildContext context) {
    final currentMode = themeModeNotifier.value;
    if (currentMode != ThemeMode.system) return currentMode;
    return Theme.of(context).brightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  Future<void> _editProfileOptions(
    BuildContext context,
    Profile profile,
  ) async {
    final selection = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: const Text('Tên hiển thị'),
            onTap: () => Navigator.pop(sheetContext, 'name'),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('Ảnh đại diện'),
            onTap: () => Navigator.pop(sheetContext, 'avatar'),
          ),
          ListTile(
            leading: const Icon(Icons.wallpaper_outlined),
            title: const Text('Ảnh bìa'),
            onTap: () => Navigator.pop(sheetContext, 'cover'),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
    if (!context.mounted || selection == null) return;
    if (selection == 'name') {
      await _editName(context, profile);
    } else {
      await _pickProfileImage(context, selection);
    }
  }
}

class _ProfileFeatureMenu extends StatelessWidget {
  const _ProfileFeatureMenu({
    required this.themeMode,
    required this.onThemeChanged,
    required this.onEditProfile,
    required this.onLogout,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onEditProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(18, 0, 18, 32),
    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
    decoration: BoxDecoration(
      color: context.tokens.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.tokens.stroke),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'TÍNH NĂNG',
          style: TextStyle(
            color: context.tokens.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: context.tokens.card,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.manage_accounts_outlined,
              color: context.tokens.brand,
            ),
            title: const Text('Chỉnh sửa hồ sơ'),
            subtitle: Text(
              'Cập nhật tên hiển thị và hình ảnh',
              style: TextStyle(color: context.tokens.textSecondary),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onEditProfile,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Icon(
              themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
              color: context.tokens.brand,
            ),
            const SizedBox(width: 12),
            Text('Giao diện', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedPillSwitch<ThemeMode>(
          value: themeMode,
          options: const <PillOption<ThemeMode>>[
            PillOption(
              value: ThemeMode.light,
              label: 'Sáng',
              icon: Icons.light_mode_outlined,
            ),
            PillOption(
              value: ThemeMode.dark,
              label: 'Tối',
              icon: Icons.dark_mode_outlined,
            ),
          ],
          onChanged: onThemeChanged,
        ),
        const SizedBox(height: 8),
        Material(
          color: context.tokens.card,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.logout_rounded, color: context.tokens.failure),
            title: Text(
              'Đăng xuất',
              style: TextStyle(
                color: context.tokens.failure,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: onLogout,
          ),
        ),
      ],
    ),
  );
}

class _EditProfileNameDialog extends StatefulWidget {
  const _EditProfileNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditProfileNameDialog> createState() => _EditProfileNameDialogState();
}

class _EditProfileNameDialogState extends State<_EditProfileNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Chỉnh sửa tên'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 100,
      decoration: const InputDecoration(labelText: 'Tên hiển thị'),
    ),
    actions: <Widget>[
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text.trim()),
        child: const Text('Lưu'),
      ),
    ],
  );
}

class _ProfileCover extends StatelessWidget {
  const _ProfileCover({required this.profile, required this.busy});
  final Profile profile;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 255,
    child: Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: profile.coverUrl.isNotEmpty
              ? Image.network(
                  profile.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      ColoredBox(color: context.tokens.brandSoft),
                )
              : ColoredBox(color: context.tokens.brandSoft),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: .10),
                  Colors.black.withValues(alpha: .68),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              CircleAvatar(
                radius: 43,
                backgroundColor: context.tokens.card,
                child: CircleAvatar(
                  radius: 39,
                  backgroundColor: context.tokens.brandSoft,
                  backgroundImage: profile.avatarUrl.isNotEmpty
                      ? NetworkImage(profile.avatarUrl)
                      : null,
                  child: profile.avatarUrl.isEmpty
                      ? Icon(
                          profile.role == UserRole.customer
                              ? Icons.person_rounded
                              : Icons.storefront_rounded,
                          size: 40,
                          color: context.tokens.brand,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        profile.fullName.isEmpty
                            ? profile.email
                            : profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        profile.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .82),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (busy)
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    ),
  );
}

class _CustomerProfile extends StatelessWidget {
  const _CustomerProfile({required this.profile});
  final Profile profile;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Khám phá thêm nhiều địa điểm và lưu lại trải nghiệm của bạn ✨',
          style: TextStyle(color: context.tokens.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            _stat(context, '${profile.badges.length}', 'Huy hiệu đã nhận'),
            const SizedBox(width: 12),
            _stat(context, '${profile.stores.length}', 'Địa điểm'),
          ],
        ),
        const SizedBox(height: 27),
        Text(
          'Bộ sưu tập huy hiệu',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Những dấu mốc khám phá của bạn.',
          style: TextStyle(color: context.tokens.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),
        if (profile.badges.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Center(
              child: Text(
                'Huy hiệu mới sẽ xuất hiện tại đây.',
                style: TextStyle(color: context.tokens.textSecondary),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: profile.badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 11,
              crossAxisSpacing: 11,
              childAspectRatio: 1.38,
            ),
            itemBuilder: (context, index) =>
                _BadgeCard(badge: profile.badges[index]),
          ),
      ],
    ),
  );

  Widget _stat(BuildContext context, String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.tokens.stroke),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              color: context.tokens.brand,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});
  final domain.Badge badge;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.tokens.card,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: context.tokens.brand.withValues(alpha: .45)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.tokens.brandSoft,
                shape: BoxShape.circle,
              ),
              child: badge.iconUrl.isEmpty
                  ? Icon(
                      Icons.workspace_premium_rounded,
                      color: context.tokens.brand,
                    )
                  : ClipOval(
                      child: Image.network(
                        badge.iconUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.workspace_premium_rounded,
                          color: context.tokens.brand,
                        ),
                      ),
                    ),
            ),
            const Spacer(),
            Icon(Icons.verified_rounded, size: 17, color: context.tokens.brand),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          badge.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.tokens.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          badge.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.tokens.textSecondary,
            fontSize: 10,
            height: 1.2,
          ),
        ),
      ],
    ),
  );
}

class _MerchantProfile extends StatelessWidget {
  const _MerchantProfile({required this.profile});
  final Profile profile;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              Icons.verified_user_outlined,
              color: context.tokens.brand,
              size: 19,
            ),
            const SizedBox(width: 8),
            Text(
              'Thông tin thương nhân',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _contact(context, Icons.email_outlined, profile.email),
        const SizedBox(height: 22),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Cửa hàng của bạn',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '${profile.stores.length}',
              style: TextStyle(
                color: context.tokens.brand,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (profile.stores.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Chưa có cửa hàng nào được đăng.',
                style: TextStyle(color: context.tokens.textSecondary),
              ),
            ),
          )
        else
          for (final store in profile.stores) _StoreCard(store: store),
      ],
    ),
  );

  Widget _contact(BuildContext context, IconData icon, String value) => Row(
    children: <Widget>[
      Icon(icon, size: 18, color: context.tokens.textSecondary),
      const SizedBox(width: 10),
      Text(
        value,
        style: TextStyle(color: context.tokens.textSecondary, fontSize: 13),
      ),
    ],
  );
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.store});
  final Store store;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.tokens.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: context.tokens.stroke),
    ),
    child: Row(
      children: <Widget>[
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: context.tokens.brandSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: store.thumbnailUrl.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    store.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.storefront_rounded,
                      color: context.tokens.brand,
                    ),
                  ),
                )
              : Icon(
                  Icons.storefront_rounded,
                  color: context.tokens.brand,
                  size: 27,
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                store.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(
                store.category.label,
                style: TextStyle(
                  color: context.tokens.brand,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                store.address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.tokens.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                store.status.label,
                style: TextStyle(
                  color: context.tokens.statusOpen,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
