import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import '../../../domain/entities/store_entity.dart';
import '../../../domain/value_objects/store_coordinates.dart';
import '../../core/design_system.dart';
import 'store_ui.dart';

const double mapCenterLat = 10.796;
const double mapCenterLon = 106.628;

class MapCanvasController {
  MapboxMap? _map;

  Future<void> zoomBy(double amount) async {
    final map = _map;
    if (map == null) return;
    final camera = await map.getCameraState();
    await map.setCamera(CameraOptions(zoom: camera.zoom + amount));
  }

  Future<void> recenter(double latitude, double longitude) async {
    await _map?.setCamera(
      CameraOptions(
        center: Point(coordinates: Position(longitude, latitude)),
        zoom: 15,
      ),
    );
  }
}

class StoreMapCanvas extends StatefulWidget {
  const StoreMapCanvas({
    super.key,
    required this.stores,
    this.onStoreTap,
    this.onLocationPicked,
    this.pickedLocation,
    this.onViewportChanged,
    this.controller,
    this.userLocation,
  });
  final List<Store> stores;
  final ValueChanged<Store>? onStoreTap;
  final void Function(double latitude, double longitude)? onLocationPicked;
  final (double, double)? pickedLocation;
  final void Function(StoreCoordinates southWest, StoreCoordinates northEast)?
  onViewportChanged;
  final MapCanvasController? controller;
  final (double, double)? userLocation;
  @override
  State<StoreMapCanvas> createState() => _StoreMapCanvasState();
}

class _StoreMapCanvasState extends State<StoreMapCanvas> {
  final ValueNotifier<Map<String, Offset>> _positions = ValueNotifier({});
  MapboxMap? _map;
  int _revision = 0;
  final ValueNotifier<bool> _layoutReady = ValueNotifier<bool>(false);
  bool get _useMapbox {
    final token = dotenv.maybeGet('MAPBOX_PUBLIC_TOKEN') ?? '';
    return token.startsWith('pk.') &&
        !token.contains('example') &&
        (kIsWeb ||
            defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _layoutReady.value = true;
    });
  }

  @override
  void didUpdateWidget(covariant StoreMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_map != null) unawaited(_project());
  }

  Future<void> _project() async {
    final map = _map;
    if (map == null) return;
    final revision = ++_revision;
    try {
      final points = [
        for (final store in widget.stores)
          Point(coordinates: Position(store.longitude, store.latitude)),
        if (widget.pickedLocation case final location?)
          Point(coordinates: Position(location.$2, location.$1)),
        if (widget.userLocation case final location?)
          Point(coordinates: Position(location.$2, location.$1)),
      ];
      final pixels = await map.pixelsForCoordinates(points);
      if (!mounted || revision != _revision) return;
      _positions.value = {
        for (var i = 0; i < widget.stores.length; i++)
          widget.stores[i].id: Offset(pixels[i].x, pixels[i].y),
        if (widget.pickedLocation != null)
          '_picked': Offset(
            pixels[widget.stores.length].x,
            pixels[widget.stores.length].y,
          ),
        if (widget.userLocation != null)
          '_user': Offset(
            pixels[widget.stores.length +
                    (widget.pickedLocation == null ? 0 : 1)]
                .x,
            pixels[widget.stores.length +
                    (widget.pickedLocation == null ? 0 : 1)]
                .y,
          ),
      };
    } catch (_) {
      // The map may not be ready yet; the next camera event will retry.
    }
  }

  Future<void> _reportViewport(Size size) async {
    final map = _map;
    final callback = widget.onViewportChanged;
    if (map == null || callback == null) return;
    try {
      final corners = await Future.wait(<Future<Point>>[
        map.coordinateForPixel(ScreenCoordinate(x: 0, y: 0)),
        map.coordinateForPixel(ScreenCoordinate(x: size.width, y: size.height)),
      ]);
      final first = corners[0].coordinates;
      final second = corners[1].coordinates;
      callback(
        StoreCoordinates(
          latitude: first.lat.toDouble() < second.lat.toDouble()
              ? first.lat.toDouble()
              : second.lat.toDouble(),
          longitude: first.lng.toDouble() < second.lng.toDouble()
              ? first.lng.toDouble()
              : second.lng.toDouble(),
        ),
        StoreCoordinates(
          latitude: first.lat.toDouble() > second.lat.toDouble()
              ? first.lat.toDouble()
              : second.lat.toDouble(),
          longitude: first.lng.toDouble() > second.lng.toDouble()
              ? first.lng.toDouble()
              : second.lng.toDouble(),
        ),
      );
    } catch (_) {
      // A later map idle event will retry if the camera is not ready yet.
    }
  }

  @override
  void dispose() {
    _revision++;
    _layoutReady.dispose();
    if (identical(widget.controller?._map, _map)) {
      widget.controller?._map = null;
    }
    _positions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ValueListenableBuilder<bool>(
      valueListenable: _layoutReady,
      builder: (context, layoutReady, _) => LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final hasUsableSize =
              constraints.hasBoundedWidth &&
              constraints.hasBoundedHeight &&
              size.width >= 1 &&
              size.height >= 1;
          final mapboxReady = _useMapbox && layoutReady && hasUsableSize;
          Offset fallbackPoint(double lat, double lon) => Offset(
            size.width / 2 + (lon - mapCenterLon) * size.width / .025,
            size.height / 2 - (lat - mapCenterLat) * size.height / .025,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              if (mapboxReady)
                MapWidget(
                  key: ValueKey(dark),
                  styleUri: dark
                      ? MapboxStyles.DARK
                      : MapboxStyles.MAPBOX_STREETS,
                  viewport: CameraViewportState(
                    center: Point(
                      coordinates: Position(mapCenterLon, mapCenterLat),
                    ),
                    zoom: 14,
                  ),
                  onMapCreated: (map) {
                    _map = map;
                    widget.controller?._map = map;
                    unawaited(_project());
                    unawaited(_reportViewport(size));
                  },
                  onCameraChangeListener: (_) => unawaited(_project()),
                  onMapIdleListener: (_) {
                    unawaited(_project());
                    unawaited(_reportViewport(size));
                  },
                )
              else
                CustomPaint(painter: _MapPainter(dark)),
              if (widget.onLocationPicked != null)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapUp: (details) async {
                      final offset = details.localPosition;
                      if (mapboxReady && _map != null) {
                        final point = await _map!.coordinateForPixel(
                          ScreenCoordinate(x: offset.dx, y: offset.dy),
                        );
                        widget.onLocationPicked?.call(
                          point.coordinates.lat.toDouble(),
                          point.coordinates.lng.toDouble(),
                        );
                      } else {
                        widget.onLocationPicked?.call(
                          mapCenterLat -
                              (offset.dy - size.height / 2) *
                                  .025 /
                                  size.height,
                          mapCenterLon +
                              (offset.dx - size.width / 2) * .025 / size.width,
                        );
                      }
                    },
                  ),
                ),
              ValueListenableBuilder<Map<String, Offset>>(
                valueListenable: _positions,
                builder: (context, positions, _) {
                  return Stack(
                    children: [
                      for (final store in widget.stores)
                        if ((mapboxReady
                                ? positions[store.id]
                                : fallbackPoint(
                                    store.latitude,
                                    store.longitude,
                                  ))
                            case final offset?)
                          Positioned(
                            left: offset.dx - 22,
                            top: offset.dy - 42,
                            child: _MapPin(
                              store: store,
                              onTap: () => widget.onStoreTap?.call(store),
                            ),
                          ),
                      if (widget.pickedLocation case final point?)
                        if ((mapboxReady
                                ? positions['_picked']
                                : fallbackPoint(point.$1, point.$2))
                            case final offset?)
                          Positioned(
                            left: offset.dx - 18,
                            top: offset.dy - 36,
                            child: Icon(
                              Icons.location_on_rounded,
                              size: 38,
                              color: context.tokens.brand,
                            ),
                          ),
                      if (widget.userLocation case final location?)
                        if ((mapboxReady
                                ? positions['_user']
                                : fallbackPoint(location.$1, location.$2))
                            case final offset?)
                          Positioned(
                            left: offset.dx - 14,
                            top: offset.dy - 14,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blue,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.blue.withValues(alpha: .35),
                                    blurRadius: 12,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
              if (!_useMapbox)
                Positioned(
                  left: 12,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.tokens.card.withValues(alpha: .85),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Bản đồ mô phỏng · Tân Phú',
                      style: TextStyle(
                        fontSize: 10,
                        color: context.tokens.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.store, required this.onTap});
  final Store store;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${store.name}, ${store.status.label}',
    child: GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.tokens.card,
              shape: BoxShape.circle,
              border: Border.all(
                color: availabilityColor(context, store.status),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .2),
                  blurRadius: 9,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              store.category.icon,
              size: 21,
              color: context.tokens.brand,
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -3),
            child: Icon(
              Icons.arrow_drop_down,
              size: 20,
              color: availabilityColor(context, store.status),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..color = dark ? const Color(0xff202c30) : const Color(0xffe9ede6);
    canvas.drawRect(Offset.zero & size, background);
    final park = Paint()
      ..color = dark ? const Color(0xff314c3b) : const Color(0xffc7dfc2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .62,
          size.height * .28,
          size.width * .28,
          size.height * .15,
        ),
        const Radius.circular(24),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * .08,
          size.height * .67,
          size.width * .22,
          size.height * .12,
        ),
        const Radius.circular(16),
      ),
      park,
    );
    final edge = Paint()
      ..color = dark ? const Color(0xff344343) : const Color(0xffd5dbd1)
      ..strokeWidth = 12;
    final road = Paint()
      ..color = dark ? const Color(0xff465452) : const Color(0xfffafaf5)
      ..strokeWidth = 9;
    for (final p in [edge, road]) {
      for (var i = -3; i < 9; i++) {
        final x = size.width * i / 5;
        canvas.drawLine(
          Offset(x, 0),
          Offset(x + size.width * .25, size.height),
          p,
        );
        final y = size.height * i / 7;
        canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y - size.height * .15),
          p,
        );
      }
    }
    final mainEdge = Paint()
      ..color = dark ? const Color(0xff72674d) : const Color(0xffe5c998)
      ..strokeWidth = 18;
    final mainRoad = Paint()
      ..color = dark ? const Color(0xffa08d65) : const Color(0xffffe8b6)
      ..strokeWidth = 13;
    for (final p in [mainEdge, mainRoad]) {
      canvas.drawLine(
        Offset(size.width * .13, 0),
        Offset(size.width * .7, size.height),
        p,
      );
      canvas.drawLine(
        Offset(0, size.height * .54),
        Offset(size.width, size.height * .32),
        p,
      );
    }
    void label(String text, double x, double y, {double fontSize = 10}) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: dark ? const Color(0xffb7c5bd) : const Color(0xff718078),
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(size.width * x, size.height * y));
    }

    label('TÂN PHÚ', .39, .48, fontSize: 13);
    label('Tân Sơn Nhì', .13, .22);
    label('Lũy Bán Bích', .6, .54);
    label('Công viên', .68, .34);
    label('Âu Cơ', .37, .1);
    label('Nguyễn Sơn', .24, .78);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.dark != dark;
}
