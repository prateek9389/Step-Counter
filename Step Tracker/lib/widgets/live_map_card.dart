import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' hide ActivityType;
import 'package:latlong2/latlong.dart';
import '../core/theme/app_colors_extension.dart';
import '../models/walk_session.dart';
import '../providers/walk_provider.dart';

class LiveMapCard extends ConsumerStatefulWidget {
  final List<GeoPoint> points;
  final double height;
  final bool interactive;
  final bool showStatusPill;
  final bool embedded;
  final VoidCallback? onTap;

  const LiveMapCard({
    super.key,
    required this.points,
    this.height = 200.0,
    this.interactive = true,
    this.showStatusPill = true,
    this.embedded = false,
    this.onTap,
  });

  @override
  ConsumerState<LiveMapCard> createState() => _LiveMapCardState();
}

class _LiveMapCardState extends ConsumerState<LiveMapCard>
    with TickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _pulseController;

  LatLng _currentPosition =
      const LatLng(37.7749, -122.4194); // Default fallback
  bool _loadingLocation = true;
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _determinePosition();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LiveMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.points.isNotEmpty &&
        widget.points.length != oldWidget.points.length &&
        _isMapReady) {
      final lastPoint = widget.points.last;
      final target = LatLng(lastPoint.latitude, lastPoint.longitude);
      _animatedMapMove(target, 17.5);
    }
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    final camera = _mapController.camera;
    final latTween =
        Tween<double>(begin: camera.center.latitude, end: destLocation.latitude);
    final lngTween = Tween<double>(
        begin: camera.center.longitude, end: destLocation.longitude);
    final zoomTween = Tween<double>(begin: camera.zoom, end: destZoom);

    final controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    final Animation<double> animation = CurvedAnimation(
      parent: controller,
      curve: Curves.fastOutSlowIn,
    );

    controller.addListener(() {
      if (!mounted) return;
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  Future<void> _determinePosition() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _loadingLocation = false);
        return;
      }

      final LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _loadingLocation = false);
        return;
      }

      Position? position = await Geolocator.getLastKnownPosition();
      position ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 2),
      );

      final pos = position;
      if (mounted) {
        setState(() {
          _currentPosition = LatLng(pos.latitude, pos.longitude);
          _loadingLocation = false;
        });

        if (widget.points.isEmpty && _isMapReady) {
          _animatedMapMove(_currentPosition, 16.0);
        }
      }
    } catch (e) {
      debugPrint('Error getting location for map card: $e');
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appColors = theme.extension<AppColorsExtension>();

    final routeColor = appColors?.homeMapRouteGlow ??
        (isDark ? const Color(0xFFA3E635) : const Color(0xFF16A34A));
    final markerAccent = appColors?.periodSelectedBg ??
        (isDark ? const Color(0xFFA3E635) : const Color(0xFF0F5B2E));
    final markerCore = appColors?.periodSelectedText ??
        (isDark ? const Color(0xFF07130D) : Colors.white);
    final pillBg = appColors?.homeMapOverlayBarBg ??
        (isDark ? const Color(0xF50B2215) : const Color(0xF5FFFFFF));
    final pillBorder = appColors?.homeMapOverlayBarBorder ??
        (isDark ? const Color(0x33A3E635) : const Color(0xFFE5EDE0));
    final pillText = appColors?.textPrimary ??
        (isDark ? Colors.white : const Color(0xFF0B2A17));
    final borderColor = appColors?.cardBorder ??
        (isDark ? const Color(0x40A3E635) : const Color(0xFFE5EDE0));

    WalkSession? walkState;
    try {
      walkState = ref.watch(activeWalkStreamProvider).value;
    } catch (_) {
      // Graceful fallback for offline / test environment when Firebase is uninitialized
    }
    final isTracking = walkState?.trackingStatus == TrackingStatus.tracking ||
        walkState?.trackingStatus == TrackingStatus.paused;

    final List<LatLng> pathPoints =
        widget.points.map((p) => LatLng(p.latitude, p.longitude)).toList();

    final LatLng mapCenter =
        pathPoints.isNotEmpty ? pathPoints.last : _currentPosition;

    const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

    final List<Marker> markers = [];

    if (pathPoints.isNotEmpty) {
      markers.add(
        Marker(
          point: pathPoints.first,
          width: 32,
          height: 32,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      );

      if (isTracking) {
        markers.add(
          Marker(
            point: pathPoints.last,
            width: 40,
            height: 40,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 12 + (_pulseController.value * 28),
                      height: 12 + (_pulseController.value * 28),
                      decoration: BoxDecoration(
                        color: routeColor.withValues(
                          alpha: (1.0 - _pulseController.value) * 0.65,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: markerCore,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: markerAccent,
                          width: 3,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      } else {
        markers.add(
          Marker(
            point: pathPoints.last,
            width: 32,
            height: 32,
            child: Container(
              decoration: BoxDecoration(
                color: markerAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.flag_rounded,
                color: markerCore,
                size: 16,
              ),
            ),
          ),
        );
      }
    } else {
      markers.add(
        Marker(
          point: mapCenter,
          width: 40,
          height: 40,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 12 + (_pulseController.value * 28),
                    height: 12 + (_pulseController.value * 28),
                    decoration: BoxDecoration(
                      color: routeColor.withValues(
                        alpha: (1.0 - _pulseController.value) * 0.65,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: markerCore,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: markerAccent,
                        width: 3,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    }

    final mapContent = Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: mapCenter,
            initialZoom: 15.0,
            interactionOptions: InteractionOptions(
              flags: widget.interactive
                  ? InteractiveFlag.all
                  : InteractiveFlag.none,
            ),
            onMapReady: () {
              _isMapReady = true;
              if (widget.points.isEmpty && !_loadingLocation) {
                _animatedMapMove(_currentPosition, 15.0);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: tileUrl,
              userAgentPackageName: 'com.stride_ai.app',
            ),
            if (pathPoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: pathPoints,
                    strokeWidth: 4.5,
                    color: routeColor,
                    borderColor: markerAccent.withValues(alpha: 0.45),
                    borderStrokeWidth: 2.0,
                  ),
                ],
              ),
            MarkerLayer(markers: markers),
          ],
        ),
        if (widget.showStatusPill)
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: pillBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: routeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    pathPoints.isNotEmpty
                        ? 'GPS ACTIVE'
                        : 'REAL-TIME TRACKING',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Outfit',
                      color: pillText,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    if (widget.embedded) {
      return GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: mapContent,
        ),
      );
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: borderColor,
            width: appColors?.cardBorderWidth ?? 1.2,
          ),
          boxShadow: isDark
              ? null
              : (appColors?.cardShadow ??
                  const [
                    BoxShadow(
                      color: Color(0x140B2A17),
                      blurRadius: 15,
                      offset: Offset(0, 6),
                    ),
                  ]),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(23),
          child: mapContent,
        ),
      ),
    );
  }
}
