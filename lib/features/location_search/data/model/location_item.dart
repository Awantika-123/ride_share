import 'package:rides_sharing/base/base_data_model.dart';

/// Represents a selectable city, locality, or pickup/drop landmark.
class LocationItem {
  const LocationItem({
    required this.city,
    this.landmark = '',
    required this.state,
    this.name = '',
    this.lat,
    this.lng,
    this.isPopular = false,
  });

  final String name;
  final String city;
  final String landmark;
  final String state;
  final double? lat;
  final double? lng;
  final bool isPopular;

  bool get hasCoordinates => lat != null && lng != null;

  /// Full display string placed into the From / To fields.
  String get fullLabel {
    if (landmark.isNotEmpty) return '$city, $landmark';
    if (name.isNotEmpty) return name;
    return city;
  }

  /// Secondary descriptor shown below the city title in search results.
  String get subtitle {
    if (landmark.isNotEmpty && state.isNotEmpty) return '$landmark • $state';
    if (landmark.isNotEmpty) return landmark;
    if (state.isNotEmpty) return state;
    return name;
  }

  /// Matches a user query case-insensitively across name, city, landmark, and state.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        city.toLowerCase().contains(q) ||
        landmark.toLowerCase().contains(q) ||
        state.toLowerCase().contains(q) ||
        fullLabel.toLowerCase().contains(q);
  }

  /// Safely parses an autocomplete API item (`{ name, city, state, lat, lng }`).
  factory LocationItem.fromJson(Map<String, dynamic> json) {
    final m = _LocationParser();
    final city = m.safeString(json['city']).trim();
    final state = m.safeString(json['state']).trim();
    final name = m.safeString(json['name']).trim();
    final landmark = m.safeString(json['landmark']).trim();

    double? parseCoord(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    final resolvedCity = city.isNotEmpty
        ? city
        : (name.contains(',') ? name.split(',').first.trim() : name);

    return LocationItem(
      name: name.isNotEmpty
          ? name
          : (state.isNotEmpty ? '$resolvedCity, $state' : resolvedCity),
      city: resolvedCity,
      landmark: landmark,
      state: state,
      lat: parseCoord(json['lat']),
      lng: parseCoord(json['lng']),
      isPopular: m.safeBool(json['is_popular']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'city': city,
      'landmark': landmark,
      'state': state,
      'lat': lat,
      'lng': lng,
      'is_popular': isPopular,
    };
  }

  /// Creates a custom location item when the user types a place not in results.
  factory LocationItem.custom(String rawText) {
    final trimmed = rawText.trim();
    final parts = trimmed.split(',');
    final city = parts.first.trim();
    final landmark = parts.length > 1 ? parts.sublist(1).join(',').trim() : '';
    return LocationItem(
      name: trimmed,
      city: city.isEmpty ? trimmed : city,
      landmark: landmark,
      state: 'Custom location',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationItem &&
        other.fullLabel.toLowerCase() == fullLabel.toLowerCase() &&
        other.state.toLowerCase() == state.toLowerCase();
  }

  @override
  int get hashCode =>
      Object.hash(fullLabel.toLowerCase(), state.toLowerCase());
}

class _LocationParser extends BaseDataModel {}

/// Typed route arguments passed to `AppRoutes.locationSearch`.
class LocationSearchArgs {
  const LocationSearchArgs({
    this.title = 'Select location',
    this.hint = 'Search city, locality, or landmark',
    this.initialQuery = '',
    this.isOrigin = true,
    this.showCurrentLocation = true,
    this.oppositeLocation,
  });

  final String title;
  final String hint;
  final String initialQuery;
  final bool isOrigin;
  final bool showCurrentLocation;
  final String? oppositeLocation;

  factory LocationSearchArgs.fromDynamic(dynamic rawArgs) {
    if (rawArgs is LocationSearchArgs) return rawArgs;
    if (rawArgs is Map) {
      return LocationSearchArgs(
        title: (rawArgs['title'] as String?) ?? 'Select location',
        hint: (rawArgs['hint'] as String?) ??
            'Search city, locality, or landmark',
        initialQuery: (rawArgs['initialQuery'] as String?) ?? '',
        isOrigin: (rawArgs['isOrigin'] as bool?) ?? true,
        showCurrentLocation: (rawArgs['showCurrentLocation'] as bool?) ?? true,
        oppositeLocation: rawArgs['oppositeLocation'] as String?,
      );
    }
    return const LocationSearchArgs();
  }
}

/// Persisted recent location history helper (zero hardcoded mock places).
class LocationSearchData {
  LocationSearchData._();

  static const int maxRecents = 6;
  static final List<LocationItem> _recentLocations = <LocationItem>[];

  static List<LocationItem> get recentLocations =>
      List.unmodifiable(_recentLocations);

  static void setRecents(Iterable<LocationItem> items) {
    _recentLocations
      ..clear()
      ..addAll(items.take(maxRecents));
  }

  static void addRecent(LocationItem item) {
    _recentLocations.removeWhere((existing) => existing == item);
    _recentLocations.insert(0, item);
    if (_recentLocations.length > maxRecents) {
      _recentLocations.removeLast();
    }
  }

  static void clearRecents() {
    _recentLocations.clear();
  }
}
