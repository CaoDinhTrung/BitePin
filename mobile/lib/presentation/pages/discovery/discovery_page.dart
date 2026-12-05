import 'package:flutter/material.dart';

import '../../../domain/entities/store_entity.dart';
import '../../core/design_system.dart';
import '../../core/widgets/app_button.dart';

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({super.key, required this.role, required this.onShowMap});
  final String role;
  final VoidCallback onShowMap;

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  StoreCategory? _category;
  String _store = 'Tất cả cửa hàng';
  final List<_Experience> _posts = List<_Experience>.of(_samplePosts);

  @override
  Widget build(BuildContext context) {
    final shops = <String>[
      'Tất cả cửa hàng',
      ..._samplePosts.map((post) => post.store).toSet(),
    ];
    final filtered = _posts
        .where(
          (post) =>
              (_category == null || post.category == _category) &&
              (_store == 'Tất cả cửa hàng' || post.store == _store),
        )
        .toList();
    return Scaffold(
      backgroundColor: context.tokens.background,
      floatingActionButton: widget.role == 'Customer'
          ? FloatingActionButton.extended(
              onPressed: _compose,
              backgroundColor: context.tokens.brand,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Đăng trải nghiệm',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KHÁM PHÁ',
                                style: TextStyle(
                                  color: context.tokens.brand,
                                  fontSize: 11,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Trải nghiệm quanh bạn',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Mở bản đồ',
                          onPressed: widget.onShowMap,
                          icon: Icon(
                            Icons.map_outlined,
                            color: context.tokens.brand,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _categoryChip('Tất cả', null),
                          for (final category in StoreCategory.values)
                            _categoryChip(category.label, category),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: context.tokens.card,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: context.tokens.stroke),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _store,
                          icon: Icon(
                            Icons.tune_rounded,
                            color: context.tokens.brand,
                          ),
                          items: shops
                              .map(
                                (s) =>
                                    DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _store = value ?? shops.first),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'Chưa có trải nghiệm phù hợp.',
                      style: TextStyle(color: context.tokens.textSecondary),
                    ),
                  ),
                ),
              ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _FeedCard(
                  post: filtered[index],
                  onStoreTap: widget.onShowMap,
                ),
                childCount: filtered.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 90)),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(String label, StoreCategory? category) {
    final active = _category == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _category = category),
        selectedColor: context.tokens.brand,
        backgroundColor: context.tokens.card,
        labelStyle: TextStyle(
          color: active ? Colors.white : context.tokens.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(
          color: active ? context.tokens.brand : context.tokens.stroke,
        ),
      ),
    );
  }

  void _message(String value) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(value)));

  void _compose() {
    final note = TextEditingController();
    String place = 'Bếp Nhà Mình';
    int rating = 5;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.tokens.sheet,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Chia sẻ trải nghiệm',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                Text(
                  'Cửa hàng đã ghé',
                  style: TextStyle(
                    color: context.tokens.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: place,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: ['Bếp Nhà Mình', 'Mây Coffee', 'An Nhiên Spa']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setSheet(() => place = v ?? place),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Đánh giá',
                      style: TextStyle(color: context.tokens.textSecondary),
                    ),
                    const Spacer(),
                    ...List.generate(
                      5,
                      (i) => IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => setSheet(() => rating = i + 1),
                        icon: Icon(
                          i < rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: context.tokens.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                TextField(
                  controller: note,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Kể lại trải nghiệm của bạn...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _message('Chọn hình ảnh'),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Thêm hình ảnh'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _message('Chọn video ngắn'),
                        icon: const Icon(Icons.video_library_outlined),
                        label: const Text('Thêm video ngắn'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: 'Đăng trải nghiệm',
                    leading: Icons.send_rounded,
                    onPressed: () {
                      if (note.text.trim().isEmpty) {
                        _message('Hãy viết vài dòng cảm nhận trước khi đăng.');
                        return;
                      }
                      setState(
                        () => _posts.insert(
                          0,
                          _Experience(
                            name: 'Bạn',
                            time: 'Vừa xong',
                            store: place,
                            category: StoreCategory.food,
                            rating: rating,
                            text: note.text.trim(),
                            photos: const [],
                            isVideo: false,
                            duration: '',
                          ),
                        ),
                      );
                      Navigator.pop(sheetContext);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(note.dispose);
  }
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({required this.post, required this.onStoreTap});
  final _Experience post;
  final VoidCallback onStoreTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: context.tokens.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.tokens.stroke),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: context.tokens.brandSoft,
              child: Icon(Icons.person, color: context.tokens.brand),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    post.time,
                    style: TextStyle(
                      color: context.tokens.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.more_horiz, color: context.tokens.textSecondary),
          ],
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onStoreTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: context.tokens.brandSoft.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 17,
                  color: context.tokens.brand,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    post.store,
                    style: TextStyle(
                      color: context.tokens.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  post.category.label,
                  style: TextStyle(
                    color: context.tokens.brandStrong,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 17,
                  color: context.tokens.brand,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ...List.generate(
              5,
              (i) => Icon(
                i < post.rating
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                size: 17,
                color: context.tokens.warning,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '${post.rating}.0',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          post.text,
          style: TextStyle(color: context.tokens.textPrimary, height: 1.4),
        ),
        if (post.isVideo) ...[
          const SizedBox(height: 12),
          _VideoPreview(duration: post.duration),
        ] else if (post.photos.isNotEmpty) ...[
          const SizedBox(height: 12),
          _PhotoGrid(urls: post.photos),
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            IconButton(
              onPressed: () {},
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.favorite_border),
            ),
            Text(
              'Thích',
              style: TextStyle(
                color: context.tokens.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              Icons.chat_bubble_outline,
              size: 18,
              color: context.tokens.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              'Bình luận',
              style: TextStyle(
                color: context.tokens.textSecondary,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            Icon(Icons.bookmark_border, color: context.tokens.textSecondary),
          ],
        ),
      ],
    ),
  );
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.urls});
  final List<String> urls;
  @override
  Widget build(BuildContext context) {
    final count = urls.length > 3 ? 3 : urls.length;
    return SizedBox(
      height: count == 1 ? 220 : 150,
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == count - 1 ? 0 : 5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    urls[i],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: context.tokens.sheet,
                      child: Icon(
                        Icons.image_outlined,
                        color: context.tokens.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  const _VideoPreview({required this.duration});
  final String duration;

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 9 / 16,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                ColoredBox(color: context.tokens.sheet),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
              ),
            ),
          ),
          Center(
            child: Material(
              color: Colors.white.withValues(alpha: .9),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => setState(() => _playing = !_playing),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: context.tokens.brand,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: _playing ? .62 : .38,
                  color: context.tokens.brand,
                  backgroundColor: Colors.white38,
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      _playing ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 16,
                    ),
                    const Spacer(),
                    Text(
                      widget.duration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Experience {
  const _Experience({
    required this.name,
    required this.time,
    required this.store,
    required this.category,
    required this.rating,
    required this.text,
    required this.photos,
    required this.isVideo,
    required this.duration,
  });
  final String name, time, store, text, duration;
  final StoreCategory category;
  final int rating;
  final List<String> photos;
  final bool isVideo;
}

const _samplePosts = <_Experience>[
  _Experience(
    name: 'Minh Anh',
    time: '12 phút trước',
    store: 'Bếp Nhà Mình',
    category: StoreCategory.food,
    rating: 5,
    text:
        'Món ăn đậm vị nhà làm, không gian ấm cúng. Mình sẽ quay lại cùng gia đình!',
    photos: [
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=700',
      'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=700',
      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=700',
    ],
    isVideo: false,
    duration: '',
  ),
  _Experience(
    name: 'Quốc Bảo',
    time: '1 giờ trước',
    store: 'Mây Coffee',
    category: StoreCategory.drink,
    rating: 4,
    text: 'Góc quán nhiều nắng, cà phê thơm và nhân viên rất dễ thương.',
    photos: [],
    isVideo: true,
    duration: '00:24',
  ),
  _Experience(
    name: 'Thu Hà',
    time: 'Hôm qua',
    store: 'An Nhiên Spa',
    category: StoreCategory.spa,
    rating: 5,
    text: 'Liệu trình thư giãn tuyệt vời, không gian sạch và yên tĩnh.',
    photos: [
      'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=700',
      'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=700',
    ],
    isVideo: false,
    duration: '',
  ),
];
