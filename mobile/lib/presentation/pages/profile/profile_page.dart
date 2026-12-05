import 'package:flutter/material.dart';

import '../../core/design_system.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.role});
  final String role;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Set<int> _earned = {0, 1};
  final List<_OwnedPlace> _places = [
    _OwnedPlace(
      'Bếp Nhà Mình',
      'Quán ăn',
      '125 Lũy Bán Bích, Tân Phú',
      Icons.restaurant_rounded,
      0,
    ),
    _OwnedPlace(
      'Mây Coffee',
      'Đồ uống',
      '42 Tân Kỳ Tân Quý, Tân Phú',
      Icons.local_cafe_rounded,
      1,
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tokens.background,
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _cover(context)),
          SliverToBoxAdapter(
            child: widget.role == 'Customer'
                ? _customer(context)
                : _merchant(context),
          ),
        ],
      ),
    ),
  );

  Widget _cover(BuildContext context) => SizedBox(
    height: 250,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Image.network(
            'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=1200',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                ColoredBox(color: context.tokens.brandSoft),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: .12),
                  Colors.black.withValues(alpha: .62),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 16,
          child: _roundButton(
            context,
            Icons.edit_outlined,
            'Chỉnh sửa ảnh bìa',
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 0,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 43,
                    backgroundColor: context.tokens.card,
                    child: CircleAvatar(
                      radius: 39,
                      backgroundColor: context.tokens.brandSoft,
                      child: Icon(
                        widget.role == 'Customer'
                            ? Icons.person_rounded
                            : Icons.storefront_rounded,
                        size: 40,
                        color: context.tokens.brand,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _roundButton(
                      context,
                      Icons.camera_alt_outlined,
                      'Chỉnh sửa ảnh đại diện',
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.role == 'Customer'
                            ? 'Minh Anh Nguyễn'
                            : 'Bếp Nhà Mình',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        widget.role == 'Customer'
                            ? '@minhanh.foodie'
                            : 'Hộ kinh doanh • Tân Phú',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .8),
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
      ],
    ),
  );

  Widget _customer(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ăn ngon, sống vui và lưu lại mọi khoảnh khắc ✨',
          style: TextStyle(color: context.tokens.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _stat(context, '18', 'Trải nghiệm'),
            const SizedBox(width: 12),
            _stat(context, '12', 'Địa điểm đã ghé'),
          ],
        ),
        const SizedBox(height: 27),
        Row(
          children: [
            Expanded(
              child: Text(
                'Bộ sưu tập huy hiệu',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: context.tokens.brandSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_earned.length}/${_badges.length} mở khóa',
                style: TextStyle(
                  color: context.tokens.brandStrong,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Mỗi chia sẻ là một dấu chân khám phá của bạn.',
          style: TextStyle(color: context.tokens.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _badges.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 11,
            crossAxisSpacing: 11,
            childAspectRatio: 1.38,
          ),
          itemBuilder: (context, index) => _badge(context, index),
        ),
      ],
    ),
  );

  Widget _badge(BuildContext context, int index) {
    final badge = _badges[index];
    final earned = _earned.contains(index);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: earned
              ? context.tokens.brand.withValues(alpha: .5)
              : context.tokens.stroke,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: earned
                      ? badge.color.withValues(alpha: .14)
                      : context.tokens.sheet,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  badge.icon,
                  color: earned
                      ? badge.color
                      : context.tokens.textSecondary.withValues(alpha: .48),
                ),
              ),
              const Spacer(),
              if (earned)
                Icon(Icons.verified_rounded, size: 17, color: badge.color)
              else
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: context.tokens.textSecondary.withValues(alpha: .55),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            badge.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: earned
                  ? context.tokens.textPrimary
                  : context.tokens.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            earned ? badge.description : badge.condition,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.tokens.textSecondary.withValues(
                alpha: earned ? 1 : .72,
              ),
              fontSize: 10,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _merchant(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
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
        _contact(context, Icons.phone_outlined, '0903 123 456'),
        _contact(context, Icons.email_outlined, 'lienhe@bepnhaminh.vn'),
        _contact(
          context,
          Icons.location_on_outlined,
          'Tân Phú, TP. Hồ Chí Minh',
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                'Danh sách cửa hàng đang vận hành',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '${_places.length}/3',
              style: TextStyle(
                color: context.tokens.brand,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _places.length; i++) _placeCard(context, i),
      ],
    ),
  );

  Widget _placeCard(BuildContext context, int index) {
    final place = _places[index];
    final color = switch (place.status) {
      0 => context.tokens.statusOpen,
      1 => context.tokens.statusTempClosed,
      _ => context.tokens.statusHoliday,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tokens.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.tokens.stroke),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: context.tokens.brandSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(place.icon, color: context.tokens.brand, size: 27),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      place.category,
                      style: TextStyle(
                        color: context.tokens.brand,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      place.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.tokens.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: place.status,
                    isExpanded: true,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Quán đang mở')),
                      DropdownMenuItem(
                        value: 1,
                        child: Text('Đóng cửa đột xuất'),
                      ),
                      DropdownMenuItem(value: 2, child: Text('Nghỉ lễ')),
                    ],
                    onChanged: (value) =>
                        setState(() => place.status = value ?? place.status),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Đang mở đánh giá ${place.name}')),
                ),
                icon: const Icon(Icons.reviews_outlined, size: 16),
                label: const Text('Xem đánh giá'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contact(BuildContext context, IconData icon, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Row(
      children: [
        Icon(icon, size: 18, color: context.tokens.textSecondary),
        const SizedBox(width: 10),
        Text(
          value,
          style: TextStyle(color: context.tokens.textSecondary, fontSize: 13),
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
        children: [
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
  Widget _roundButton(BuildContext context, IconData icon, String tooltip) =>
      Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.black.withValues(alpha: .36),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('$tooltip (mô phỏng)'))),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Icon(icon, size: 17, color: Colors.white),
            ),
          ),
        ),
      );
}

class _BadgeInfo {
  const _BadgeInfo(
    this.title,
    this.description,
    this.condition,
    this.icon,
    this.color,
  );
  final String title, description, condition;
  final IconData icon;
  final Color color;
}

const _badges = <_BadgeInfo>[
  _BadgeInfo(
    'Người tiên phong',
    'Bạn đồng hành từ ngày đầu',
    'Đăng 1 trải nghiệm',
    Icons.rocket_launch_rounded,
    Color(0xFFFF8A3D),
  ),
  _BadgeInfo(
    'Thổ địa Quán ăn',
    'Khám phá ẩm thực địa phương',
    'Ghé 5 quán ăn',
    Icons.restaurant_rounded,
    Color(0xFFE5572F),
  ),
  _BadgeInfo(
    'Tín đồ Đồ uống',
    'Sành cà phê và trà ngon',
    'Ghé 5 quán đồ uống',
    Icons.local_cafe_rounded,
    Color(0xFF8B5E3C),
  ),
  _BadgeInfo(
    'Chuyên gia Review',
    'Những đánh giá hữu ích',
    'Đăng 20 trải nghiệm',
    Icons.rate_review_rounded,
    Color(0xFF7C5CFF),
  ),
];

class _OwnedPlace {
  _OwnedPlace(this.name, this.category, this.address, this.icon, this.status);
  final String name, category, address;
  final IconData icon;
  int status;
}
