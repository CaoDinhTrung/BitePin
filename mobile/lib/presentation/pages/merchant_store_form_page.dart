import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide ImageSource;

import '../../../application/cubits/merchant_store_cubit.dart';
import '../../../application/use_cases/merchant_store_use_cases.dart';
import '../../../domain/entities/merchant_store.dart';
import '../../../infrastructure/core/injector.dart';

class MerchantStoreFormPage extends StatefulWidget {
  const MerchantStoreFormPage({super.key, this.store});
  final MerchantStore? store;

  @override
  State<MerchantStoreFormPage> createState() => _MerchantStoreFormPageState();
}

class _MerchantStoreFormPageState extends State<MerchantStoreFormPage> {
  final _name = TextEditingController();
  final _before = TextEditingController();
  final _after = TextEditingController();
  final _phone = TextEditingController();
  final _category = ValueNotifier<String>('food');
  final _position = ValueNotifier<({double latitude, double longitude})>((
    latitude: 10.8231,
    longitude: 106.6297,
  ));
  final _menu = ValueNotifier<List<MerchantMenuItem>>(const []);
  final _certificates = ValueNotifier<List<MerchantCertificate>>(const []);
  final _menuImages = ValueNotifier<List<String>>(const []);
  final _videoUrl = ValueNotifier<String?>(null);
  final _isUploading = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    final store = widget.store;
    if (store != null) {
      _name.text = store.name;
      _before.text = store.addressBeforeMerger;
      _after.text = store.addressAfterMerger;
      _phone.text = store.phone ?? '';
      _category.value = store.category;
      _position.value = (latitude: store.latitude, longitude: store.longitude);
      _menu.value = store.menuItems;
      _certificates.value = store.certificates;
      _videoUrl.value = store.videoUrl;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _before.dispose();
    _after.dispose();
    _phone.dispose();
    _category.dispose();
    _position.dispose();
    _menu.dispose();
    _certificates.dispose();
    _menuImages.dispose();
    _videoUrl.dispose();
    _isUploading.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImages(ImageSource source) async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 82);
    if (files.isEmpty) return;
    _isUploading.value = true;
    final presign = getIt<PresignMerchantMediaUseCase>();
    final uploaded = <String>[..._menuImages.value];
    for (final file in files.take(12 - uploaded.length)) {
      final bytes = await file.readAsBytes();
      final mime = file.mimeType ?? 'image/jpeg';
      final result = await presign(
        kind: 'image',
        filename: file.name,
        contentType: mime,
      );
      await result.fold((_) async {}, (params) async {
        await Dio().put(
          params.uploadUrl,
          data: Uint8List.fromList(bytes),
          options: Options(headers: {'Content-Type': mime}),
        );
        uploaded.add(params.objectKey);
      });
    }
    _menuImages.value = uploaded;
    _isUploading.value = false;
  }

  Future<void> _pickAndUploadVideo() async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null) return;
    if (!mounted) return;
    if (widget.store == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lưu cơ sở trước khi tải video')),
      );
      return;
    }
    _isUploading.value = true;
    final result = await getIt<SignMerchantVideoUseCase>()(widget.store!.id);
    await result.fold((_) async {}, (params) async {
      final bytes = await file.readAsBytes();
      final form = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: file.name),
        'api_key': params.apiKey,
        'timestamp': params.timestamp,
        'signature': params.signature,
        'folder': params.folder,
        'public_id': params.publicId ?? '',
        'eager': params.eager,
      });
      final response = await Dio().post(
        'https://api.cloudinary.com/v1_1/${params.cloudName}/${params.resourceType}/upload',
        data: form,
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      _videoUrl.value = data['secure_url'] as String?;
    });
    _isUploading.value = false;
  }

  Future<void> _pickCertificate(String type) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (file == null) return;
    _isUploading.value = true;
    final bytes = await file.readAsBytes();
    final mime = file.mimeType ?? 'image/jpeg';
    final result = await getIt<PresignMerchantMediaUseCase>()(
      kind: 'certificate',
      filename: file.name,
      contentType: mime,
    );
    await result.fold((_) async {}, (params) async {
      await Dio().put(
        params.uploadUrl,
        data: Uint8List.fromList(bytes),
        options: Options(headers: {'Content-Type': mime}),
      );
      _certificates.value = [
        ..._certificates.value,
        MerchantCertificate(type: type, fileUrl: params.objectKey),
      ];
    });
    _isUploading.value = false;
  }

  void _addMenuItem() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _MenuItemEditor(
        onSave: (item) => _menu.value = [..._menu.value, item],
      ),
    ).then((_) {});
  }

  MerchantStoreInput _buildInput() => MerchantStoreInput(
    name: _name.text.trim(),
    category: _category.value,
    addressBeforeMerger: _before.text.trim(),
    addressAfterMerger: _after.text.trim(),
    latitude: _position.value.latitude,
    longitude: _position.value.longitude,
    phone: _phone.text.trim(),
    videoUrl: _videoUrl.value,
    menuItems: _menu.value,
    certificates: _certificates.value,
  );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final tablet = size.width >= 700;
    const mapToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');
    if (mapToken.isNotEmpty) MapboxOptions.setAccessToken(mapToken);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.store == null ? 'Thêm cơ sở' : 'Chỉnh sửa cơ sở'),
      ),
      body: BlocConsumer<MerchantStoreCubit, MerchantStoreState>(
        listener: (context, state) {
          if (state is MerchantStoreSaved) Navigator.of(context).pop();
          if (state is MerchantStoreFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.failure.message)));
          }
        },
        builder: (context, state) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    SizedBox(
                      width: tablet ? (size.width - 144) / 2 : size.width - 40,
                      child: _StoreDetailsForm(
                        name: _name,
                        before: _before,
                        after: _after,
                        phone: _phone,
                        category: _category,
                      ),
                    ),
                    SizedBox(
                      width: tablet ? (size.width - 144) / 2 : size.width - 40,
                      height: 380,
                      child: widget.store == null
                          ? _MapPicker(
                              position: _position,
                              onMapCreated: (_) {},
                            )
                          : _MapPicker(
                              position: _position,
                              initial: widget.store,
                              onMapCreated: (_) {},
                            ),
                    ),
                    SizedBox(
                      width: tablet ? (size.width - 144) / 2 : size.width - 40,
                      child: _MenuSection(menu: _menu, onAdd: _addMenuItem),
                    ),
                    SizedBox(
                      width: tablet ? (size.width - 144) / 2 : size.width - 40,
                      child: _MediaSection(
                        menuImages: _menuImages,
                        certificates: _certificates,
                        videoUrl: _videoUrl,
                        isUploading: _isUploading,
                        onImages: _pickAndUploadImages,
                        onVideo: _pickAndUploadVideo,
                        onCertificate: _pickCertificate,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: BlocBuilder<MerchantStoreCubit, MerchantStoreState>(
            builder: (context, state) {
              final loading = state is MerchantStoreLoading;
              return FilledButton.icon(
                onPressed: loading
                    ? null
                    : () {
                        final input = _buildInput();
                        if (input.name.isEmpty) {
                          return;
                        }
                        if (widget.store == null) {
                          context.read<MerchantStoreCubit>().create(input);
                        } else {
                          context.read<MerchantStoreCubit>().update(
                            widget.store!.id,
                            input,
                          );
                        }
                      },
                icon: loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  widget.store == null ? 'Tạo cơ sở' : 'Lưu thay đổi',
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StoreDetailsForm extends StatelessWidget {
  const _StoreDetailsForm({
    required this.name,
    required this.before,
    required this.after,
    required this.phone,
    required this.category,
  });
  final TextEditingController name, before, after, phone;
  final ValueNotifier<String> category;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Tên cơ sở',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<String>(
              valueListenable: category,
              builder: (_, value, _) => DropdownButtonFormField<String>(
                initialValue: value,
                decoration: const InputDecoration(
                  labelText: 'Ngành hàng',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'food', child: Text('Ẩm thực')),
                  DropdownMenuItem(value: 'spa', child: Text('Spa')),
                  DropdownMenuItem(value: 'barber', child: Text('Barber')),
                  DropdownMenuItem(value: 'nail', child: Text('Nail')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    category.value = v;
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: before,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ trước sáp nhập',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: after,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ sau sáp nhập',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPicker extends StatelessWidget {
  const _MapPicker({
    required this.position,
    this.initial,
    required this.onMapCreated,
  });
  final ValueNotifier<({double latitude, double longitude})> position;
  final MerchantStore? initial;
  final ValueChanged<MapboxMap> onMapCreated;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          MapWidget(
            key: ValueKey(initial?.id ?? 'new-store-map'),
            styleUri: MapboxStyles.STANDARD,
            viewport: CameraViewportState(
              center: Point(
                coordinates: Position(
                  initial?.longitude ?? position.value.longitude,
                  initial?.latitude ?? position.value.latitude,
                ),
              ),
              zoom: 14,
            ),
            onMapCreated: (map) {
              onMapCreated(map);
              map.addInteraction(
                TapInteraction.onMap((context) {
                  position.value = (
                    latitude: context.point.coordinates.lat.toDouble(),
                    longitude: context.point.coordinates.lng.toDouble(),
                  );
                }),
              );
            },
            onCameraChangeListener: (data) {
              position.value = (
                latitude: data.cameraState.center.coordinates.lat.toDouble(),
                longitude: data.cameraState.center.coordinates.lng.toDouble(),
              );
            },
          ),
          const IgnorePointer(
            child: Align(
              alignment: Alignment.center,
              child: Icon(
                Icons.location_pin,
                size: 46,
                color: Color(0xFFE22A28),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: ValueListenableBuilder<({double latitude, double longitude})>(
              valueListenable: position,
              builder: (_, value, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    '${value.latitude.toStringAsFixed(6)}, ${value.longitude.toStringAsFixed(6)}',
                    textAlign: TextAlign.center,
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

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.menu, required this.onAdd});
  final ValueNotifier<List<MerchantMenuItem>> menu;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Món / dịch vụ',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<List<MerchantMenuItem>>(
              valueListenable: menu,
              builder: (_, items, _) => items.isEmpty
                  ? const Text('Chưa có mục nào')
                  : Column(
                      children: items
                          .map(
                            (item) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.name),
                              subtitle: Text(
                                '${item.price.toStringAsFixed(0)} đ${item.durationMinutes == null ? '' : ' · ${item.durationMinutes} phút'}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => menu.value = items
                                    .where((element) => element != item)
                                    .toList(),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemEditor extends StatefulWidget {
  const _MenuItemEditor({required this.onSave});
  final ValueChanged<MerchantMenuItem> onSave;
  @override
  State<_MenuItemEditor> createState() => _MenuItemEditorState();
}

class _MenuItemEditorState extends State<_MenuItemEditor> {
  final name = TextEditingController();
  final price = TextEditingController();
  final duration = TextEditingController();
  final description = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    price.dispose();
    duration.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Tên',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: price,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Giá',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: duration,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Thời lượng (phút, tùy chọn)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: description,
          decoration: const InputDecoration(
            labelText: 'Mô tả',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () {
            final value = double.tryParse(price.text);
            if (name.text.isEmpty || value == null) return;
            widget.onSave(
              MerchantMenuItem(
                name: name.text,
                price: value,
                description: description.text,
                durationMinutes: int.tryParse(duration.text),
              ),
            );
            Navigator.pop(context);
          },
          child: const Text('Lưu mục'),
        ),
      ],
    ),
  );
}

class _MediaSection extends StatelessWidget {
  const _MediaSection({
    required this.menuImages,
    required this.certificates,
    required this.videoUrl,
    required this.isUploading,
    required this.onImages,
    required this.onVideo,
    required this.onCertificate,
  });
  final ValueNotifier<List<String>> menuImages;
  final ValueNotifier<List<MerchantCertificate>> certificates;
  final ValueNotifier<String?> videoUrl;
  final ValueNotifier<bool> isUploading;
  final ValueChanged<ImageSource> onImages;
  final VoidCallback onVideo;
  final ValueChanged<String> onCertificate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ảnh, video & chứng nhận',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => onImages(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Chọn nhiều ảnh'),
                ),
                OutlinedButton.icon(
                  onPressed: onVideo,
                  icon: const Icon(Icons.video_library_outlined),
                  label: const Text('Tối đa 1 video'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<List<String>>(
              valueListenable: menuImages,
              builder: (_, images, _) => images.isEmpty
                  ? const Text('Chưa tải ảnh')
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: images
                          .map((key) => Chip(label: Text(key.split('/').last)))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder<String?>(
              valueListenable: videoUrl,
              builder: (_, url, _) => url == null
                  ? const SizedBox.shrink()
                  : Text(
                      'Video: ${url.split('/').last}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            const Divider(height: 24),
            const Text('Giấy chứng nhận'),
            Wrap(
              spacing: 8,
              children: ['VSATTP', 'Michelin', 'Halal']
                  .map(
                    (type) => ActionChip(
                      label: Text(type),
                      onPressed: () => onCertificate(type),
                    ),
                  )
                  .toList(),
            ),
            ValueListenableBuilder<List<MerchantCertificate>>(
              valueListenable: certificates,
              builder: (_, items, _) => Wrap(
                children: items
                    .map((item) => Chip(label: Text(item.type)))
                    .toList(),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: isUploading,
              builder: (_, uploading, _) => uploading
                  ? const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
