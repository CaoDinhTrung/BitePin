import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../application/cubits/customer_map_cubit.dart';
import '../../domain/entities/customer_map_store.dart';
import '../../domain/value_objects/map_search_radius.dart';
import '../../infrastructure/core/injector.dart';

class CustomerMapPage extends StatelessWidget {
  const CustomerMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CustomerMapCubit>(
      create: (_) => getIt<CustomerMapCubit>(),
      child: const _CustomerMapView(),
    );
  }
}

class _CustomerMapView extends StatefulWidget {
  const _CustomerMapView();

  @override
  State<_CustomerMapView> createState() => _CustomerMapViewState();
}

class _CustomerMapViewState extends State<_CustomerMapView> {
  static const _scanCircleSourceId = 'customer-map-scan-circle-source';
  static const _scanCircleFillLayerId = 'customer-map-scan-circle-fill';
  static const _scanCircleLineLayerId = 'customer-map-scan-circle-line';

  final _selectedRadius = ValueNotifier<MapSearchRadius>(
    MapSearchRadius.lessThanOneKm,
  );
  final _onlyVsattp = ValueNotifier<bool>(false);
  final _onlyMichelin = ValueNotifier<bool>(false);
  final _selectedMarkerStoreId = ValueNotifier<String?>(null);
  final _location = ValueNotifier<Position>(Position(106.6297, 10.8231));

  final _sheetController = DraggableScrollableController();

  final Map<String, Uint8List> _markerIconCache = <String, Uint8List>{};
  final Map<String, _MarkerTapPayload> _annotationTapPayload =
      <String, _MarkerTapPayload>{};

  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointAnnotationManager;

  int _lastClusterLevel = -1;
  bool _styleReady = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _selectedRadius.addListener(_onFilterChanged);
    _onlyVsattp.addListener(_onFilterChanged);
    _onlyMichelin.addListener(_onFilterChanged);
  }

  Future<void> _bootstrap() async {
    final current = await _resolveCurrentPosition();
    if (!mounted) return;
    if (current != null) {
      _location.value = Position(current.longitude, current.latitude);
    }
    await _loadNearby();
  }

  Future<geo.Position?> _resolveCurrentPosition() async {
    try {
      final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      var permission = await geo.Geolocator.checkPermission();
      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
      }
      if (permission == geo.LocationPermission.denied ||
          permission == geo.LocationPermission.deniedForever) {
        return null;
      }
      final current = await geo.Geolocator.getCurrentPosition(
        locationSettings: const geo.LocationSettings(
          accuracy: geo.LocationAccuracy.high,
        ),
      );
      return current;
    } catch (_) {
      return null;
    }
  }

  Future<void> _onFilterChanged() async {
    await _loadNearby();
  }

  Future<void> _loadNearby() async {
    final cubit = context.read<CustomerMapCubit>();
    final radius = _selectedRadius.value;
    final filter = CustomerMapFilter(
      latitude: _location.value.lat.toDouble(),
      longitude: _location.value.lng.toDouble(),
      radiusKm: radius.kilometers,
      hasVsattp: _onlyVsattp.value ? true : null,
      hasMichelin: _onlyMichelin.value ? true : null,
    );

    await cubit.loadNearby(filter);

    if (_mapboxMap != null) {
      await _upsertScanCircle();
      await _flyToCurrentLocation();
    }
  }

  @override
  void dispose() {
    _selectedRadius.removeListener(_onFilterChanged);
    _onlyVsattp.removeListener(_onFilterChanged);
    _onlyMichelin.removeListener(_onFilterChanged);
    _selectedRadius.dispose();
    _onlyVsattp.dispose();
    _onlyMichelin.dispose();
    _selectedMarkerStoreId.dispose();
    _location.dispose();
    _sheetController.dispose();
    _pointAnnotationManager?.deleteAll();
    _mapboxMap?.dispose();
    super.dispose();
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
    _pointAnnotationManager = await mapboxMap.annotations
        .createPointAnnotationManager();

    _pointAnnotationManager?.tapEvents(onTap: _onMarkerTapped);

    await mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        showAccuracyRing: true,
        pulsingEnabled: true,
      ),
    );

    await _flyToCurrentLocation();
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData _) async {
    _styleReady = true;
    await _upsertScanCircle();
    await _syncAnnotations();
  }

  Future<void> _flyToCurrentLocation() async {
    final map = _mapboxMap;
    if (map == null) return;
    await map.flyTo(
      CameraOptions(center: Point(coordinates: _location.value), zoom: 13),
      MapAnimationOptions(duration: 1000),
    );
  }

  Future<void> _upsertScanCircle() async {
    final map = _mapboxMap;
    if (!_styleReady || map == null) return;

    final radiusMeters = _selectedRadius.value.meters;
    final geoJsonData = _buildScanCircleGeoJson(
      _location.value,
      radiusMeters,
      72,
    );

    final sourceExists = await map.styleSourceExists(_scanCircleSourceId);
    if (!sourceExists) {
      await map.addSource(
        GeoJsonSource(id: _scanCircleSourceId, data: geoJsonData),
      );
    } else {
      await map.setStyleSourceProperty(
        _scanCircleSourceId,
        'data',
        geoJsonData,
      );
    }

    final fillExists = await map.styleLayerExists(_scanCircleFillLayerId);
    if (!fillExists) {
      await map.addLayer(
        FillLayer(
          id: _scanCircleFillLayerId,
          sourceId: _scanCircleSourceId,
          slot: 'middle',
          fillColor: const Color(0x33E22A28).toARGB32(),
          fillOutlineColor: const Color(0xFFE22A28).toARGB32(),
        ),
      );
    }

    final lineExists = await map.styleLayerExists(_scanCircleLineLayerId);
    if (!lineExists) {
      await map.addLayer(
        LineLayer(
          id: _scanCircleLineLayerId,
          sourceId: _scanCircleSourceId,
          slot: 'middle',
          lineColor: const Color(0xFFE22A28).toARGB32(),
          lineWidth: 2,
        ),
      );
    }
  }

  String _buildScanCircleGeoJson(
    Position center,
    double radiusMeters,
    int steps,
  ) {
    const earthRadiusMeters = 6371000.0;
    final lat = center.lat.toDouble() * math.pi / 180;
    final lng = center.lng.toDouble() * math.pi / 180;
    final angularDistance = radiusMeters / earthRadiusMeters;

    final ring = <List<double>>[];
    for (var i = 0; i <= steps; i++) {
      final bearing = (2 * math.pi * i) / steps;
      final nextLat = math.asin(
        math.sin(lat) * math.cos(angularDistance) +
            math.cos(lat) * math.sin(angularDistance) * math.cos(bearing),
      );
      final nextLng =
          lng +
          math.atan2(
            math.sin(bearing) * math.sin(angularDistance) * math.cos(lat),
            math.cos(angularDistance) - math.sin(lat) * math.sin(nextLat),
          );
      ring.add([(nextLng * 180 / math.pi), (nextLat * 180 / math.pi)]);
    }

    return jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {'radius': radiusMeters},
          'geometry': {
            'type': 'Polygon',
            'coordinates': [ring],
          },
        },
      ],
    });
  }

  Future<void> _syncAnnotations() async {
    final manager = _pointAnnotationManager;
    final map = _mapboxMap;
    if (manager == null || map == null) return;

    final state = context.read<CustomerMapCubit>().state;
    final cameraState = await map.getCameraState();
    final stores = state.stores;

    if (stores.isEmpty) {
      _annotationTapPayload.clear();
      await manager.deleteAll();
      return;
    }

    final clustered = _clusterStores(stores, cameraState.zoom);
    final options = <PointAnnotationOptions>[];

    for (final item in clustered) {
      final icon = await _markerIconFor(item);
      options.add(
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(item.longitude, item.latitude)),
          image: icon,
          iconAnchor: IconAnchor.BOTTOM,
          iconSize: 1,
          textField: item.label,
          textOffset: const [0, -0.5],
          textColor: const Color(0xFF181A20).toARGB32(),
          textHaloColor: Colors.white.toARGB32(),
          textHaloWidth: 1,
          textSize: 11,
        ),
      );
    }

    _annotationTapPayload.clear();
    await manager.deleteAll();

    final created = await manager.createMulti(options);
    for (var index = 0; index < created.length; index++) {
      final annotation = created[index];
      if (annotation == null) continue;
      _annotationTapPayload[annotation.id] = _MarkerTapPayload(
        cluster: clustered[index].clusteredStores,
        center: Position(clustered[index].longitude, clustered[index].latitude),
      );
    }
  }

  int _clusterLevelForZoom(double zoom) {
    if (zoom < 10) return 0;
    if (zoom < 12) return 1;
    if (zoom < 14) return 2;
    return 3;
  }

  List<_ClusteredMarker> _clusterStores(
    List<CustomerMapStoreSummary> stores,
    double zoom,
  ) {
    final level = _clusterLevelForZoom(zoom);
    final gridByLevel = [0.08, 0.035, 0.015, 0.0];
    final gridSize = gridByLevel[level];

    if (gridSize <= 0) {
      return stores
          .map(
            (store) => _ClusteredMarker(
              latitude: store.latitude,
              longitude: store.longitude,
              clusteredStores: [store],
            ),
          )
          .toList();
    }

    final buckets = <String, List<CustomerMapStoreSummary>>{};
    for (final store in stores) {
      final key =
          '${(store.latitude / gridSize).floor()}:${(store.longitude / gridSize).floor()}';
      buckets.putIfAbsent(key, () => <CustomerMapStoreSummary>[]).add(store);
    }

    return buckets.values.map((bucket) {
      final latitude =
          bucket.map((store) => store.latitude).reduce((a, b) => a + b) /
          bucket.length;
      final longitude =
          bucket.map((store) => store.longitude).reduce((a, b) => a + b) /
          bucket.length;
      return _ClusteredMarker(
        latitude: latitude,
        longitude: longitude,
        clusteredStores: bucket,
      );
    }).toList();
  }

  Future<Uint8List> _markerIconFor(_ClusteredMarker marker) async {
    final key = marker.cacheKey;
    final cached = _markerIconCache[key];
    if (cached != null) return cached;

    final bytes = await _drawMarker(marker);
    _markerIconCache[key] = bytes;
    return bytes;
  }

  Future<Uint8List> _drawMarker(_ClusteredMarker marker) async {
    const width = 128.0;
    const height = 152.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final isCluster = marker.clusteredStores.length > 1;
    final primary = marker.clusteredStores.first;
    final markerColor = isCluster
        ? const Color(0xFF181A20)
        : _categoryColor(primary.category);

    final paint = Paint()..color = markerColor;
    final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.18);

    final center = const Offset(width / 2, 52);
    final radius = isCluster ? 30.0 : 24.0;

    canvas.drawCircle(center.translate(0, 4), radius, shadowPaint);
    canvas.drawCircle(center, radius, paint);

    final pointerPath = Path()
      ..moveTo(center.dx - 11, 72)
      ..lineTo(center.dx + 11, 72)
      ..lineTo(center.dx, 106)
      ..close();
    canvas.drawPath(pointerPath, paint);

    final glyph = isCluster
        ? '${marker.clusteredStores.length}'
        : _categoryGlyph(primary.category);
    final glyphPainter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontSize: isCluster ? 22 : 20,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    glyphPainter.paint(
      canvas,
      Offset(
        center.dx - glyphPainter.width / 2,
        center.dy - glyphPainter.height / 2,
      ),
    );

    if (!isCluster) {
      if (primary.hasVsattp) {
        _drawBadge(canvas, const Offset(26, 22), const Color(0xFF16A34A), 'V');
      }
      if (primary.hasMichelin) {
        _drawBadge(canvas, const Offset(102, 22), const Color(0xFFD97706), 'M');
      }
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  void _drawBadge(Canvas canvas, Offset center, Color color, String text) {
    final badgePaint = Paint()..color = color;
    canvas.drawCircle(center, 12, badgePaint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'spa':
        return const Color(0xFF0EA5E9);
      case 'barber':
        return const Color(0xFF7C3AED);
      case 'nail':
        return const Color(0xFFEC4899);
      case 'food':
      default:
        return const Color(0xFFE22A28);
    }
  }

  String _categoryGlyph(String category) {
    switch (category.toLowerCase()) {
      case 'spa':
        return 'S';
      case 'barber':
        return 'B';
      case 'nail':
        return 'N';
      case 'food':
      default:
        return 'F';
    }
  }

  Future<void> _onMarkerTapped(PointAnnotation annotation) async {
    final payload = _annotationTapPayload[annotation.id];
    if (payload == null || payload.cluster.isEmpty) return;

    if (payload.cluster.length > 1) {
      final map = _mapboxMap;
      if (map == null) return;
      final camera = await map.getCameraState();
      await map.flyTo(
        CameraOptions(
          center: Point(coordinates: payload.center),
          zoom: camera.zoom + 1.8,
        ),
        MapAnimationOptions(duration: 700),
      );
      return;
    }

    final selected = payload.cluster.first;
    _selectedMarkerStoreId.value = selected.id;

    final map = _mapboxMap;
    if (map != null) {
      await map.flyTo(
        CameraOptions(
          center: Point(
            coordinates: Position(selected.longitude, selected.latitude),
          ),
          zoom: 15.5,
        ),
        MapAnimationOptions(duration: 850),
      );
    }

    if (!mounted) return;
    await context.read<CustomerMapCubit>().loadDetail(selected.id);

    if (_sheetController.isAttached) {
      await _sheetController.animateTo(
        0.54,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openCall(String phone) async {
    if (phone.trim().isEmpty) return;
    final uri = Uri.parse('tel:${phone.trim()}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openDirections(CustomerMapStoreDetail detail) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${detail.latitude},${detail.longitude}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    const mapToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');
    if (mapToken.isNotEmpty) {
      MapboxOptions.setAccessToken(mapToken);
    }

    return Scaffold(
      body: BlocListener<CustomerMapCubit, CustomerMapState>(
        listener: (context, state) async {
          final failure = state.failure;
          if (failure != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(failure.message)));
          }

          await _syncAnnotations();
        },
        child: Stack(
          children: [
            MapWidget(
              key: const ValueKey('customer-map-widget'),
              styleUri: MapboxStyles.STANDARD,
              viewport: CameraViewportState(
                center: Point(coordinates: _location.value),
                zoom: 12,
              ),
              onMapCreated: _onMapCreated,
              onStyleLoadedListener: _onStyleLoaded,
              onCameraChangeListener: (eventData) async {
                final level = _clusterLevelForZoom(eventData.cameraState.zoom);
                if (level != _lastClusterLevel) {
                  _lastClusterLevel = level;
                  await _syncAnnotations();
                }
              },
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: _TopFilterPanel(
                  selectedRadius: _selectedRadius,
                  onlyVsattp: _onlyVsattp,
                  onlyMichelin: _onlyMichelin,
                ),
              ),
            ),
            _BottomStoreSheet(
              controller: _sheetController,
              selectedStoreId: _selectedMarkerStoreId,
              onCall: _openCall,
              onDirections: _openDirections,
            ),
            BlocBuilder<CustomerMapCubit, CustomerMapState>(
              buildWhen: (previous, next) =>
                  previous.isLoadingNearby != next.isLoadingNearby,
              builder: (context, state) {
                if (!state.isLoadingNearby) return const SizedBox.shrink();
                return const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(child: LinearProgressIndicator(minHeight: 2)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopFilterPanel extends StatelessWidget {
  const _TopFilterPanel({
    required this.selectedRadius,
    required this.onlyVsattp,
    required this.onlyMichelin,
  });

  final ValueNotifier<MapSearchRadius> selectedRadius;
  final ValueNotifier<bool> onlyVsattp;
  final ValueNotifier<bool> onlyMichelin;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bán kính quét',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<MapSearchRadius>(
              valueListenable: selectedRadius,
              builder: (_, selected, _) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final radius in MapSearchRadius.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(radius.displayLabel),
                            selected: selected == radius,
                            onSelected: (_) => selectedRadius.value = radius,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: onlyVsattp,
                    builder: (_, selected, _) => FilterChip(
                      label: const Text('Chỉ hiện VSATTP'),
                      selected: selected,
                      onSelected: (value) => onlyVsattp.value = value,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: onlyMichelin,
                    builder: (_, selected, _) => FilterChip(
                      label: const Text('Chỉ hiện Michelin'),
                      selected: selected,
                      onSelected: (value) => onlyMichelin.value = value,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomStoreSheet extends StatelessWidget {
  const _BottomStoreSheet({
    required this.controller,
    required this.selectedStoreId,
    required this.onCall,
    required this.onDirections,
  });

  final DraggableScrollableController controller;
  final ValueNotifier<String?> selectedStoreId;
  final Future<void> Function(String phone) onCall;
  final Future<void> Function(CustomerMapStoreDetail detail) onDirections;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: controller,
      initialChildSize: 0.12,
      minChildSize: 0.1,
      maxChildSize: 0.82,
      snap: true,
      snapSizes: const [0.12, 0.54, 0.82],
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 16,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: BlocBuilder<CustomerMapCubit, CustomerMapState>(
            builder: (context, state) {
              final detail = state.selectedStoreDetail;
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                children: [
                  const Center(
                    child: SizedBox(
                      width: 42,
                      child: Divider(thickness: 4, height: 8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (state.isLoadingDetail)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (detail == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'Chạm vào marker để xem chi tiết quán',
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    _StoreDetailContent(
                      detail: detail,
                      selectedStoreId: selectedStoreId,
                      onCall: onCall,
                      onDirections: onDirections,
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _StoreDetailContent extends StatelessWidget {
  const _StoreDetailContent({
    required this.detail,
    required this.selectedStoreId,
    required this.onCall,
    required this.onDirections,
  });

  final CustomerMapStoreDetail detail;
  final ValueNotifier<String?> selectedStoreId;
  final Future<void> Function(String phone) onCall;
  final Future<void> Function(CustomerMapStoreDetail detail) onDirections;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text(detail.category.toUpperCase())),
                      Chip(
                        label: Text(
                          detail.isOpen ? 'Đang mở cửa' : 'Đã đóng cửa',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ValueListenableBuilder<String?>(
              valueListenable: selectedStoreId,
              builder: (_, id, _) {
                final selected = id == detail.id;
                return Icon(
                  selected ? Icons.my_location : Icons.location_on_outlined,
                  color: selected
                      ? const Color(0xFFE22A28)
                      : Theme.of(context).colorScheme.outline,
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        _MediaStrip(detail: detail),
        const SizedBox(height: 10),
        _InfoTile(
          icon: Icons.pin_drop_outlined,
          title: 'Địa chỉ trước sáp nhập',
          content: detail.addressBeforeMerger,
        ),
        _InfoTile(
          icon: Icons.map_outlined,
          title: 'Địa chỉ sau sáp nhập',
          content: detail.addressAfterMerger,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: detail.certificates
              .map(
                (certificate) => Chip(
                  avatar: Icon(
                    _certificateIcon(certificate.type),
                    size: 16,
                    color: _certificateColor(certificate.type),
                  ),
                  label: Text(certificate.type),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 10),
        Text(
          'Món / Dịch vụ',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        ...detail.menuItems
            .take(6)
            .map(
              (item) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restaurant_menu),
                title: Text(item.name),
                subtitle:
                    item.description == null || item.description!.trim().isEmpty
                    ? null
                    : Text(item.description!),
                trailing: Text('${item.price.toStringAsFixed(0)} đ'),
              ),
            ),
        const SizedBox(height: 8),
        Text(
          'Hồ sơ thương nhân',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(child: Icon(Icons.storefront_outlined)),
          title: Text(detail.merchant.fullName),
          subtitle: Text(
            '${detail.merchant.gender} · ${detail.merchant.birthYear}',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: detail.phone.trim().isEmpty
                    ? null
                    : () => onCall(detail.phone),
                icon: const Icon(Icons.phone_outlined),
                label: const Text('Gọi điện'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => onDirections(detail),
                icon: const Icon(Icons.route_outlined),
                label: const Text('Chỉ đường'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  IconData _certificateIcon(String type) {
    switch (type.toLowerCase()) {
      case 'vsattp':
        return Icons.verified;
      case 'michelin':
        return Icons.workspace_premium;
      case 'halal':
        return Icons.mosque_outlined;
      default:
        return Icons.badge_outlined;
    }
  }

  Color _certificateColor(String type) {
    switch (type.toLowerCase()) {
      case 'vsattp':
        return const Color(0xFF16A34A);
      case 'michelin':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF181A20);
    }
  }
}

class _MediaStrip extends StatelessWidget {
  const _MediaStrip({required this.detail});

  final CustomerMapStoreDetail detail;

  @override
  Widget build(BuildContext context) {
    final mediaChips = <Widget>[];

    if (detail.videoUrl.trim().isNotEmpty) {
      mediaChips.add(
        const Chip(
          avatar: Icon(Icons.videocam_outlined),
          label: Text('1 video'),
        ),
      );
    }

    if (detail.photos.isNotEmpty) {
      mediaChips.add(
        Chip(
          avatar: const Icon(Icons.photo_library_outlined),
          label: Text('${detail.photos.length} ảnh'),
        ),
      );
    }

    if (mediaChips.isEmpty) {
      mediaChips.add(const Chip(label: Text('Chưa có media')));
    }

    return Wrap(spacing: 8, runSpacing: 8, children: mediaChips);
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.content,
  });

  final IconData icon;
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(content.trim().isEmpty ? '-' : content),
    );
  }
}

class _ClusteredMarker {
  _ClusteredMarker({
    required this.latitude,
    required this.longitude,
    required this.clusteredStores,
  });

  final double latitude;
  final double longitude;
  final List<CustomerMapStoreSummary> clusteredStores;

  bool get isCluster => clusteredStores.length > 1;

  String get label {
    if (isCluster) return '${clusteredStores.length} quán';
    final name = clusteredStores.first.name.trim();
    return name.length > 26 ? '${name.substring(0, 26)}...' : name;
  }

  String get cacheKey {
    if (isCluster) {
      return 'cluster:${clusteredStores.length}';
    }
    final store = clusteredStores.first;
    return 'store:${store.category}:${store.hasVsattp}:${store.hasMichelin}';
  }
}

class _MarkerTapPayload {
  _MarkerTapPayload({required this.cluster, required this.center});

  final List<CustomerMapStoreSummary> cluster;
  final Position center;
}
