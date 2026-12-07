import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

import '../../../application/blocs/discovery_bloc.dart';
import '../../../application/blocs/discovery_event.dart';
import '../../../application/blocs/discovery_state.dart';
import '../../../domain/entities/discovery_post_entity.dart';
import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/media_attachment.dart';
import '../../../domain/value_objects/store_coordinates.dart';
import '../../../domain/value_objects/user_role.dart';
import '../../../domain/abs_repositories/i_store_repository.dart';
import '../../../infrastructure/core/di/injection.dart';
import '../../core/design_system.dart';

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({super.key, required this.role, required this.onShowMap});
  final UserRole role;
  final VoidCallback onShowMap;

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> {
  final ValueNotifier<StoreCategory?> _category = ValueNotifier<StoreCategory?>(
    null,
  );
  final ValueNotifier<String?> _storeId = ValueNotifier<String?>(null);
  late final Future<List<Store>> _storeOptions = _loadStoreOptions();

  Future<List<Store>> _loadStoreOptions() async {
    final result = await getIt<IStoreRepository>().searchByMapBounds(
      southWest: StoreCoordinates(latitude: -89, longitude: -179),
      northEast: StoreCoordinates(latitude: 89, longitude: 179),
    );
    return result.fold(
      (failure) => throw StateError(failure.message),
      (stores) => stores,
    );
  }

  @override
  void dispose() {
    _category.dispose();
    _storeId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<DiscoveryBloc>(
    create: (_) => getIt<DiscoveryBloc>()..add(const DiscoveryFeedRequested()),
    child: Builder(builder: (context) => _buildFeed(context)),
  );

  Widget _buildFeed(BuildContext context) =>
      BlocListener<DiscoveryBloc, DiscoveryState>(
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
          floatingActionButton: widget.role == UserRole.customer
              ? FloatingActionButton.extended(
                  onPressed: () => _compose(context),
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
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 240) {
                  context.read<DiscoveryBloc>().add(
                    const DiscoveryNextPageRequested(),
                  );
                }
                return false;
              },
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(child: _header(context)),
                  BlocBuilder<DiscoveryBloc, DiscoveryState>(
                    builder: (context, state) {
                      if (state.isLoading && state.posts.isEmpty) {
                        return const SliverFillRemaining(
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (state.posts.isEmpty) {
                        return SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Text(
                              'Chưa có trải nghiệm phù hợp.',
                              style: TextStyle(
                                color: context.tokens.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }
                      return SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _FeedCard(
                            post: state.posts[index],
                            onStoreTap: widget.onShowMap,
                          ),
                          childCount: state.posts.length,
                        ),
                      );
                    },
                  ),
                  SliverToBoxAdapter(
                    child: BlocBuilder<DiscoveryBloc, DiscoveryState>(
                      builder: (context, state) => state.isLoadingMore
                          ? const Padding(
                              padding: EdgeInsets.all(18),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : const SizedBox(height: 90),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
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
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Mở bản đồ',
              onPressed: widget.onShowMap,
              icon: Icon(Icons.map_outlined, color: context.tokens.brand),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 42,
          child: ValueListenableBuilder<StoreCategory?>(
            valueListenable: _category,
            builder: (context, selected, _) => ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                _categoryChip(context, 'Tất cả', null, selected),
                for (final category in StoreCategory.values)
                  _categoryChip(context, category.label, category, selected),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Store>>(
          future: _storeOptions,
          builder: (context, snapshot) {
            final stores = snapshot.data ?? const <Store>[];
            return ValueListenableBuilder<String?>(
              valueListenable: _storeId,
              builder: (context, selected, _) {
                final validValue = stores.any((store) => store.id == selected)
                    ? selected
                    : null;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: context.tokens.card,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: context.tokens.stroke),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      isExpanded: true,
                      value: validValue,
                      hint: const Text('Tất cả cửa hàng'),
                      icon: Icon(
                        Icons.tune_rounded,
                        color: context.tokens.brand,
                      ),
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Tất cả cửa hàng'),
                        ),
                        for (final store in stores)
                          DropdownMenuItem<String?>(
                            value: store.id,
                            child: Text(store.name),
                          ),
                      ],
                      onChanged: (value) {
                        _storeId.value = value;
                        context.read<DiscoveryBloc>().add(
                          DiscoveryFiltersChanged(
                            storeId: value,
                            clearStore: value == null,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    ),
  );

  Widget _categoryChip(
    BuildContext context,
    String label,
    StoreCategory? value,
    StoreCategory? selected,
  ) {
    final active = value == selected;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: CategoryChip(
        label: label,
        icon: switch (value) {
          null => Icons.grid_view_rounded,
          StoreCategory.food => Icons.restaurant_rounded,
          StoreCategory.drink => Icons.local_cafe_rounded,
          StoreCategory.spa => Icons.spa_rounded,
          StoreCategory.barber => Icons.content_cut_rounded,
          StoreCategory.nail => Icons.brush_rounded,
        },
        selected: active,
        onTap: () {
          _category.value = value;
          context.read<DiscoveryBloc>().add(
            DiscoveryFiltersChanged(
              category: value,
              clearCategory: value == null,
            ),
          );
        },
      ),
    );
  }

  void _compose(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.tokens.sheet,
    builder: (_) => _ComposeSheet(
      onSubmit: (storeId, content, rating, files) {
        context.read<DiscoveryBloc>().add(
          DiscoveryPostRequested(
            storeId: storeId,
            content: content,
            rating: rating,
            mediaFiles: files,
          ),
        );
        Navigator.of(context).pop();
      },
    ),
  );
}

class _ComposeSheet extends StatefulWidget {
  const _ComposeSheet({required this.onSubmit});
  final void Function(
    String storeId,
    String content,
    int rating,
    List<PendingDiscoveryMedia> files,
  )
  onSubmit;
  @override
  State<_ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<_ComposeSheet> {
  final TextEditingController _content = TextEditingController();
  final ValueNotifier<int> _rating = ValueNotifier<int>(5);
  final ValueNotifier<String?> _storeId = ValueNotifier<String?>(null);
  final ValueNotifier<List<XFile>> _media = ValueNotifier<List<XFile>>(
    <XFile>[],
  );
  final ValueNotifier<int> _previewIndex = ValueNotifier<int>(0);
  late final Future<List<Store>> _stores = _loadStores().then((stores) {
    if (stores.isNotEmpty) _storeId.value = stores.first.id;
    return stores;
  });
  final ImagePicker _picker = ImagePicker();

  Future<List<Store>> _loadStores() async {
    final result = await getIt<IStoreRepository>().searchByMapBounds(
      southWest: StoreCoordinates(latitude: -89, longitude: -179),
      northEast: StoreCoordinates(latitude: 89, longitude: 179),
    );
    return result.fold(
      (failure) => throw StateError(failure.message),
      (stores) => stores,
    );
  }

  @override
  void dispose() {
    _content.dispose();
    _rating.dispose();
    _storeId.dispose();
    _media.dispose();
    _previewIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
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
        children: <Widget>[
          Text(
            'Chia sẻ trải nghiệm',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Text(
            'Cửa hàng đã ghé',
            style: TextStyle(color: context.tokens.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Store>>(
            future: _stores,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              final stores = snapshot.data ?? const <Store>[];
              if (stores.isEmpty) {
                return const Text('Không tìm thấy cửa hàng để chọn.');
              }
              final current = stores.any((store) => store.id == _storeId.value)
                  ? _storeId.value
                  : stores.first.id;
              return ValueListenableBuilder<String?>(
                valueListenable: _storeId,
                builder: (context, value, _) => DropdownButtonFormField<String>(
                  initialValue: stores.any((store) => store.id == value)
                      ? value
                      : current,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: stores
                      .map(
                        (store) => DropdownMenuItem<String>(
                          value: store.id,
                          child: Text(store.name),
                        ),
                      )
                      .toList(),
                  onChanged: (next) => _storeId.value = next,
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Text(
                'Đánh giá',
                style: TextStyle(color: context.tokens.textSecondary),
              ),
              const Spacer(),
              ValueListenableBuilder<int>(
                valueListenable: _rating,
                builder: (context, rating, _) => Row(
                  children: List<Widget>.generate(
                    5,
                    (index) => IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _rating.value = index + 1,
                      icon: Icon(
                        index < rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: context.tokens.warning,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          TextField(
            controller: _content,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Kể lại trải nghiệm của bạn...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Thêm ảnh'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.video_library_outlined),
                  label: const Text('Thêm video'),
                ),
              ),
            ],
          ),
          ValueListenableBuilder<List<XFile>>(
            valueListenable: _media,
            builder: (context, files, _) => files.isEmpty
                ? const SizedBox.shrink()
                : _MediaPreview(files: files, selectedIndex: _previewIndex),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: 'Đăng trải nghiệm',
              leading: Icons.send_rounded,
              onPressed: () {
                final storeId = _storeId.value;
                if (storeId == null) {
                  _message(context, 'Hãy chọn cửa hàng.');
                  return;
                }
                if (_content.text.trim().isEmpty) {
                  _message(
                    context,
                    'Hãy viết vài dòng cảm nhận trước khi đăng.',
                  );
                  return;
                }
                if (_media.value.isEmpty) {
                  _message(context, 'Hãy thêm ít nhất một ảnh hoặc video.');
                  return;
                }
                final files = _media.value
                    .map(
                      (file) => PendingDiscoveryMedia(
                        filePath: file.path,
                        kind: _mediaKind(file),
                      ),
                    )
                    .toList();
                widget.onSubmit(
                  storeId,
                  _content.text.trim(),
                  _rating.value,
                  files,
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage();
    if (picked.isNotEmpty) {
      _media.value = picked;
      _previewIndex.value = 0;
    }
  }

  Future<void> _pickVideo() async {
    final picked = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 60),
    );
    if (picked != null) {
      _media.value = <XFile>[picked];
      _previewIndex.value = 0;
    }
  }

  MediaKind _mediaKind(XFile file) {
    final type = file.mimeType?.toLowerCase() ?? '';
    return type.startsWith('video/') ||
            file.path.toLowerCase().endsWith('.mp4') ||
            file.path.toLowerCase().endsWith('.mov')
        ? MediaKind.video
        : MediaKind.image;
  }

  void _message(BuildContext context, String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}

class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.files, required this.selectedIndex});
  final List<XFile> files;
  final ValueNotifier<int> selectedIndex;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: selectedIndex,
    builder: (context, index, _) {
      final safeIndex = index.clamp(0, files.length - 1);
      final selected = files[safeIndex];
      final isVideo =
          selected.mimeType?.startsWith('video/') == true ||
          selected.path.toLowerCase().endsWith('.mp4') ||
          selected.path.toLowerCase().endsWith('.mov');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 185,
              width: double.infinity,
              child: isVideo
                  ? _InlineVideoPlayer(
                      key: ValueKey<String>(selected.path),
                      file: File(selected.path),
                    )
                  : Image.file(
                      File(selected.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Colors.black12,
                        child: Center(child: Icon(Icons.image_outlined)),
                      ),
                    ),
            ),
          ),
          if (files.length > 1)
            SizedBox(
              height: 68,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: List<Widget>.generate(
                  files.length,
                  (i) => GestureDetector(
                    onTap: () => selectedIndex.value = i,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(files[i].path),
                          width: 58,
                          height: 58,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 58,
                            height: 58,
                            color: Colors.black12,
                            child: const Icon(Icons.image),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({required this.post, required this.onStoreTap});
  final DiscoveryPost post;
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
      children: <Widget>[
        Row(
          children: <Widget>[
            CircleAvatar(
              radius: 21,
              backgroundColor: context.tokens.brandSoft,
              child: Icon(Icons.person, color: context.tokens.brand),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    post.authorName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    _relativeTime(post.createdAt),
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
              children: <Widget>[
                Icon(
                  Icons.location_on_rounded,
                  size: 17,
                  color: context.tokens.brand,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    post.storeName,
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
          children: <Widget>[
            ...List<Widget>.generate(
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
          post.content,
          style: TextStyle(color: context.tokens.textPrimary, height: 1.4),
        ),
        if (post.media.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          _PostMedia(media: post.media),
        ],
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Icon(Icons.favorite_border, color: context.tokens.textSecondary),
            const SizedBox(width: 5),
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

  String _relativeTime(DateTime? date) {
    if (date == null) return 'Mới đăng';
    final difference = DateTime.now().difference(date);
    if (difference.inDays > 0) return '${difference.inDays} ngày trước';
    if (difference.inHours > 0) return '${difference.inHours} giờ trước';
    if (difference.inMinutes > 0) return '${difference.inMinutes} phút trước';
    return 'Vừa xong';
  }
}

class _PostMedia extends StatelessWidget {
  const _PostMedia({required this.media});
  final List<MediaAttachment> media;
  @override
  Widget build(BuildContext context) {
    final videos = media.where((item) => item.kind == MediaKind.video).toList();
    if (videos.isNotEmpty)
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _InlineVideoPlayer(url: videos.first.url),
      );
    final shown = media.take(3).toList();
    return SizedBox(
      height: shown.length == 1 ? 220 : 150,
      child: Row(
        children: <Widget>[
          for (var i = 0; i < shown.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == shown.length - 1 ? 0 : 5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.network(
                    shown[i].url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Colors.black12,
                      child: Icon(Icons.broken_image_outlined),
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

class _InlineVideoPlayer extends StatefulWidget {
  const _InlineVideoPlayer({super.key, this.file, this.url});

  final File? file;
  final String? url;

  @override
  State<_InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<_InlineVideoPlayer> {
  late final VideoPlayerController _controller;
  late final Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _controller = widget.file != null
        ? VideoPlayerController.file(widget.file!)
        : VideoPlayerController.networkUrl(Uri.parse(widget.url!));
    _initialization = _initialize();
  }

  Future<void> _initialize() async {
    await _controller.initialize();
    await _controller.setLooping(true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _initialization,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const ColoredBox(
          color: Colors.black87,
          child: Center(
            child: Icon(
              Icons.video_file_outlined,
              color: Colors.white70,
              size: 42,
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const ColoredBox(
          color: Colors.black87,
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        );
      }
      final aspectRatio = _controller.value.aspectRatio;
      return AspectRatio(
        aspectRatio: aspectRatio > 0 ? aspectRatio : 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            VideoPlayer(_controller),
            Align(
              alignment: Alignment.bottomRight,
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: _controller,
                builder: (context, value, _) => IconButton.filledTonal(
                  tooltip: value.isPlaying ? 'Tạm dừng video' : 'Phát video',
                  onPressed: () {
                    if (value.isPlaying) {
                      _controller.pause();
                    } else {
                      _controller.play();
                    }
                  },
                  icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
