import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/components/custom_shimmer.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Lightweight interactive route map powered by Leaflet.js + OpenStreetMap +
/// OSRM driving directions inside `webview_flutter`.
///
/// Requires **no API key** and adapts tiles automatically for light/dark theme.
class RouteMapWebView extends StatefulWidget {
  const RouteMapWebView({
    super.key,
    required this.stops,
    this.routePoints = const <RideRoutePointModel>[],
    this.height = 200,
    this.onOpenExternalMap,
    this.routeLabel,
  });

  final List<RideStopoverModel> stops;
  final List<RideRoutePointModel> routePoints;
  final double height;
  final VoidCallback? onOpenExternalMap;
  final String? routeLabel;

  @override
  State<RouteMapWebView> createState() => _RouteMapWebViewState();
}

class _RouteMapWebViewState extends State<RouteMapWebView> {
  late final WebViewController _webController;
  bool _isReady = false;
  String _lastKey = '';

  @override
  void initState() {
    super.initState();
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _isReady = true);
            }
          },
        ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIfNeeded();
  }

  @override
  void didUpdateWidget(covariant RouteMapWebView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadIfNeeded();
  }

  void _loadIfNeeded() {
    final isDark = context.theme.brightness == Brightness.dark;
    final key =
        '${isDark}_${widget.stops.map((s) => '${s.lat},${s.lng},${s.city}').join('|')}_${widget.routePoints.length}';
    if (key == _lastKey) return;
    _lastKey = key;

    final html = _buildMapHtml(
      stops: widget.stops,
      routePoints: widget.routePoints,
      isDark: isDark,
    );
    _webController.loadHtmlString(html);
  }

  String _buildMapHtml({
    required List<RideStopoverModel> stops,
    required List<RideRoutePointModel> routePoints,
    required bool isDark,
  }) {
    final validStops = stops
        .where((s) => s.lat != null && s.lng != null)
        .map(
          (s) => <String, dynamic>{
            'lat': s.lat,
            'lng': s.lng,
            'city': s.city,
            'landmark': s.landmark,
            'time': s.time,
            'isEndpoint': s.isEndpoint,
          },
        )
        .toList();

    final validRoutePoints = routePoints
        .where((p) => p.hasCoordinates)
        .map((p) => <double>[p.lat!, p.lng!])
        .toList();

    final stopsJson = jsonEncode(validStops);
    final routePointsJson = jsonEncode(validRoutePoints);
    final tileUrl = isDark
        ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
        : 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png';
    final bgColor = isDark ? '#16191F' : '#F3F4F6';
    final routeColor = isDark ? '#FFC517' : '#D99E00';
    final casingColor = isDark ? '#090A0D' : '#111827';
    final endpointDot = isDark ? '#FFC517' : '#F5B700';

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
  <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
  <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
  <style>
    html, body, #map {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      background: $bgColor;
      font-family: -apple-system, BlinkMacSystemFont, sans-serif;
    }
    .leaflet-control-attribution {
      font-size: 9px !important;
      background: rgba(0, 0, 0, 0.35) !important;
      color: #fff !important;
    }
    .leaflet-control-attribution a { color: #fde68a !important; }
    .marker-origin {
      width: 14px; height: 14px; border-radius: 50%;
      background: #FFFFFF; border: 4px solid $endpointDot;
      box-shadow: 0 2px 6px rgba(0,0,0,0.35);
    }
    .marker-dest {
      width: 14px; height: 14px; border-radius: 50%;
      background: $endpointDot; border: 3px solid #111827;
      box-shadow: 0 2px 6px rgba(0,0,0,0.35);
    }
    .marker-stop {
      width: 10px; height: 10px; border-radius: 50%;
      background: #111827; border: 2px solid #FFFFFF;
      box-shadow: 0 1px 4px rgba(0,0,0,0.3);
    }
  </style>
</head>
<body>
  <div id="map"></div>
  <script>
    const stops = $stopsJson;
    const apiRoutePoints = $routePointsJson;
    const map = L.map('map', { zoomControl: false });

    L.tileLayer('$tileUrl', {
      maxZoom: 18,
      subdomains: 'abcd',
      attribution: '&copy; OSM &copy; CARTO'
    }).addTo(map);

    if (stops.length > 0) {
      const bounds = [];
      stops.forEach((s, idx) => {
        const pt = [s.lat, s.lng];
        bounds.push(pt);
        const isFirst = idx === 0;
        const isLast = idx === stops.length - 1;
        const cls = isFirst ? 'marker-origin' : (isLast ? 'marker-dest' : 'marker-stop');
        const icon = L.divIcon({
          className: '',
          html: '<div class="' + cls + '"></div>',
          iconSize: isFirst || isLast ? [22, 22] : [14, 14],
          iconAnchor: isFirst || isLast ? [11, 11] : [7, 7]
        });
        const label = '<b>' + s.city + '</b>' + (s.landmark ? '<br>' + s.landmark : '') + (s.time ? '<br>' + s.time : '');
        L.marker(pt, { icon }).addTo(map).bindPopup(label);
      });

      const drawFallbackLine = () => {
        L.polyline(bounds, { color: '$casingColor', weight: 6, opacity: 0.45 }).addTo(map);
        L.polyline(bounds, { color: '$routeColor', weight: 4, opacity: 0.95, dashArray: '6 6' }).addTo(map);
      };

      if (apiRoutePoints.length >= 2) {
        L.polyline(apiRoutePoints, { color: '$casingColor', weight: 7, opacity: 0.5 }).addTo(map);
        L.polyline(apiRoutePoints, { color: '$routeColor', weight: 4.5, opacity: 1 }).addTo(map);
        map.fitBounds(L.latLngBounds(apiRoutePoints), { padding: [26, 26] });
      } else if (stops.length >= 2) {
        const coordsParam = stops.map(s => s.lng + ',' + s.lat).join(';');
        const osrmUrl = 'https://router.project-osrm.org/route/v1/driving/' + coordsParam + '?overview=full&geometries=geojson';
        fetch(osrmUrl)
          .then(r => r.json())
          .then(data => {
            if (data && data.routes && data.routes.length > 0) {
              const latLngs = data.routes[0].geometry.coordinates.map(c => [c[1], c[0]]);
              L.polyline(latLngs, { color: '$casingColor', weight: 7, opacity: 0.5 }).addTo(map);
              L.polyline(latLngs, { color: '$routeColor', weight: 4.5, opacity: 1 }).addTo(map);
              map.fitBounds(L.latLngBounds(latLngs), { padding: [26, 26] });
            } else {
              drawFallbackLine();
              map.fitBounds(L.latLngBounds(bounds), { padding: [28, 28] });
            }
          })
          .catch(() => {
            drawFallbackLine();
            map.fitBounds(L.latLngBounds(bounds), { padding: [28, 28] });
          });
        map.fitBounds(L.latLngBounds(bounds), { padding: [28, 28] });
      } else {
        map.setView(bounds[0], 11);
      }
    } else {
      map.setView([26.8467, 80.9462], 6);
    }
  </script>
</body>
</html>
''';
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;
    final textTheme = context.theme.textTheme;
    final hasValidCoords =
        widget.stops.any((s) => s.lat != null && s.lng != null);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Stack(
          children: [
            if (hasValidCoords)
              WebViewWidget(
                controller: _webController,
                gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                  Factory<OneSequenceGestureRecognizer>(
                    () => EagerGestureRecognizer(),
                  ),
                },
              )
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.map_1_copy,
                      size: 36,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Route map unavailable',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

            if (hasValidCoords && !_isReady)
              Positioned.fill(
                child: CustomShimmer(
                  child: ShimmerBox(
                    height: widget.height,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

            if (widget.routeLabel != null && widget.routeLabel!.isNotEmpty)
              Positioned(
                left: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Iconsax.routing_copy,
                        size: 13,
                        color: cs.onSurface,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        widget.routeLabel!,
                        style: textTheme.labelSmall?.copyWith(
                          color: cs.onSurface,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (widget.onOpenExternalMap != null)
              Positioned(
                right: 10,
                top: 10,
                child: Material(
                  color: cs.surfaceContainerLowest.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: widget.onOpenExternalMap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.export_3_copy,
                            size: 13,
                            color: cs.onSurface,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Google Maps',
                            style: textTheme.labelSmall?.copyWith(
                              color: cs.onSurface,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
