// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_colors.dart';

/// Turns OpenStreetMap tile downloads on or off. Tests turn them off because
/// widget tests have no network.
class MapTiles extends InheritedWidget {
  const MapTiles({super.key, required this.enabled, required super.child});

  final bool enabled;

  static bool enabledOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MapTiles>()?.enabled ?? true;

  @override
  bool updateShouldNotify(MapTiles oldWidget) => oldWidget.enabled != enabled;
}

/// An OpenStreetMap view framed on [bounds], with the given overlay layers.
///
/// Uses the public tile server at tile.openstreetmap.org, which is fine for
/// development and light use. Heavy or commercial traffic needs a paid tile
/// provider or your own tile server (see the OSM tile usage policy).
///
/// The map lives inside scrolling pages, so the mouse wheel scrolls the page
/// rather than zooming. Zoom with the buttons, pinch, or double-click.
class OsmMap extends StatefulWidget {
  const OsmMap({
    super.key,
    required this.bounds,
    required this.layers,
    this.onTap,
    this.overlays = const [],
    this.fitPadding = const EdgeInsets.fromLTRB(20, 20, 64, 20),
  });

  final LatLngBounds bounds;
  final List<Widget> layers;

  /// Called with the map coordinate when empty map space is tapped.
  final void Function(LatLng point)? onTap;

  /// Controls drawn on top of the map (e.g. a floor switch).
  final List<Widget> overlays;

  /// Space kept clear around [bounds] when framing, so overlays and the
  /// zoom buttons (on the right) don't cover the venue.
  final EdgeInsets fitPadding;

  static const tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const userAgentPackageName = 'com.partyfindme.party_find_me';
  static const minZoom = 14.0;
  static const maxZoom = 20.0;

  @override
  State<OsmMap> createState() => _OsmMapState();
}

class _OsmMapState extends State<OsmMap> {
  final _controller = MapController();

  CameraFit get _fit => CameraFit.bounds(
        bounds: widget.bounds,
        padding: widget.fitPadding,
      );

  void _zoomBy(double delta) {
    final camera = _controller.camera;
    final zoom = (camera.zoom + delta).clamp(OsmMap.minZoom, OsmMap.maxZoom);
    _controller.move(camera.center, zoom.toDouble());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    // Keeps map repaints (tiles, pins) separate from the rest of the page.
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCameraFit: _fit,
            minZoom: OsmMap.minZoom,
            maxZoom: OsmMap.maxZoom,
            backgroundColor: AppColors.background,
            onTap: onTap == null ? null : (_, point) => onTap(point),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all &
                  ~InteractiveFlag.rotate &
                  ~InteractiveFlag.scrollWheelZoom,
            ),
          ),
          children: [
            if (MapTiles.enabledOf(context))
              TileLayer(
                urlTemplate: OsmMap.tileUrl,
                userAgentPackageName: OsmMap.userAgentPackageName,
                maxNativeZoom: 19,
              ),
            ...widget.layers,
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MapButton(
                      key: const Key('mapZoomIn'),
                      icon: Icons.add,
                      tooltip: 'Zoom in',
                      onPressed: () => _zoomBy(1),
                    ),
                    const SizedBox(height: 6),
                    _MapButton(
                      key: const Key('mapZoomOut'),
                      icon: Icons.remove,
                      tooltip: 'Zoom out',
                      onPressed: () => _zoomBy(-1),
                    ),
                    const SizedBox(height: 6),
                    _MapButton(
                      key: const Key('mapRecenter'),
                      icon: Icons.center_focus_strong_outlined,
                      tooltip: 'Show whole venue',
                      onPressed: () => _controller.fitCamera(_fit),
                    ),
                  ],
                ),
              ),
            ),
            const Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: _Attribution(),
              ),
            ),
            ...widget.overlays,
          ],
        ),
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.outline, width: 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 20, color: AppColors.outline),
          ),
        ),
      ),
    );
  }
}

/// Required OpenStreetMap credit. Shrinks rather than overflowing on narrow
/// maps.
class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('osmAttribution'),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 10, color: AppColors.outline),
        ),
      ),
    );
  }
}

/// A round map pin. [initial] is drawn inside the dot; [label] (a full name)
/// is drawn underneath, so only show it for the pins that matter.
class MapDot extends StatelessWidget {
  const MapDot({
    super.key,
    required this.color,
    this.label,
    this.initial,
    this.size = 16,
    this.selected = false,
    this.labelColor = AppColors.outline,
    this.initialColor = AppColors.outline,
  });

  final Color color;
  final String? label;
  final String? initial;
  final double size;
  final bool selected;
  final Color labelColor;
  final Color initialColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (selected)
          Container(
            width: size + 10,
            height: size + 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outline, width: 2),
            ),
          ),
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outline, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: initial == null
              ? null
              : Text(
                  initial!,
                  style: TextStyle(
                    fontSize: size * 0.55,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: initialColor,
                  ),
                ),
        ),
        if (label != null)
          Positioned(
            top: size / 2 + 16,
            left: -50,
            right: -50,
            child: Center(child: MapCaption(label!, color: labelColor)),
          ),
      ],
    );
  }
}

/// Small text with a pale backing so it reads over map tiles.
class MapCaption extends StatelessWidget {
  const MapCaption(this.text, {super.key, this.color = AppColors.outline});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
