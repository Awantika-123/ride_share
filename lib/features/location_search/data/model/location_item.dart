/// Represents a selectable city, locality, or pickup/drop landmark.
class LocationItem {
  const LocationItem({
    required this.city,
    required this.landmark,
    required this.state,
    this.isPopular = false,
  });

  final String city;
  final String landmark;
  final String state;
  final bool isPopular;

  /// Full display string placed into the From / To fields (e.g. `Lucknow, Charbagh`).
  String get fullLabel => landmark.isNotEmpty ? '$city, $landmark' : city;

  /// Secondary descriptor shown below the title in search results.
  String get subtitle => landmark.isNotEmpty ? '$landmark • $state' : state;

  /// Matches a user query case-insensitively across city, landmark, and state.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return city.toLowerCase().contains(q) ||
        landmark.toLowerCase().contains(q) ||
        state.toLowerCase().contains(q) ||
        fullLabel.toLowerCase().contains(q);
  }

  /// Creates a custom location item when the user types a place not in presets.
  factory LocationItem.custom(String rawText) {
    final trimmed = rawText.trim();
    final parts = trimmed.split(',');
    final city = parts.first.trim();
    final landmark =
        parts.length > 1 ? parts.sublist(1).join(',').trim() : '';
    return LocationItem(
      city: city.isEmpty ? trimmed : city,
      landmark: landmark,
      state: 'Custom location',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationItem &&
        other.city.toLowerCase() == city.toLowerCase() &&
        other.landmark.toLowerCase() == landmark.toLowerCase();
  }

  @override
  int get hashCode =>
      Object.hash(city.toLowerCase(), landmark.toLowerCase());
}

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
}

/// Local preset locations and in-memory recent history for SafarShare.
class LocationSearchData {
  LocationSearchData._();

  static const LocationItem currentLocation = LocationItem(
    city: 'Lucknow',
    landmark: 'Gomti Nagar',
    state: 'Uttar Pradesh',
  );

  static const List<LocationItem> allLocations = [
    LocationItem(
      city: 'Lucknow',
      landmark: 'Charbagh Bus Stand',
      state: 'Uttar Pradesh',
      isPopular: true,
    ),
    LocationItem(
      city: 'Lucknow',
      landmark: 'Gomti Nagar',
      state: 'Uttar Pradesh',
      isPopular: true,
    ),
    LocationItem(
      city: 'Lucknow',
      landmark: 'Alambagh Nahariya',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'New Delhi',
      landmark: 'Anand Vihar ISBT',
      state: 'Delhi NCR',
      isPopular: true,
    ),
    LocationItem(
      city: 'New Delhi',
      landmark: 'Kashmere Gate Metro',
      state: 'Delhi NCR',
      isPopular: true,
    ),
    LocationItem(
      city: 'New Delhi',
      landmark: 'Akshardham Metro',
      state: 'Delhi NCR',
    ),
    LocationItem(
      city: 'Kanpur',
      landmark: 'Rama Devi Chauraha',
      state: 'Uttar Pradesh',
      isPopular: true,
    ),
    LocationItem(
      city: 'Kanpur',
      landmark: 'Rawatpur Crossing',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'Agra',
      landmark: 'ISBT Transport Nagar',
      state: 'Uttar Pradesh',
      isPopular: true,
    ),
    LocationItem(
      city: 'Agra',
      landmark: 'Yamuna Expy Toll Plaza',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'Jaipur',
      landmark: 'Sindhi Camp',
      state: 'Rajasthan',
      isPopular: true,
    ),
    LocationItem(
      city: 'Gurugram',
      landmark: 'IFFCO Chowk',
      state: 'Haryana',
      isPopular: true,
    ),
    LocationItem(
      city: 'Noida',
      landmark: 'Sector 62 Electronic City',
      state: 'Uttar Pradesh',
      isPopular: true,
    ),
    LocationItem(
      city: 'Varanasi',
      landmark: 'Cantt Railway Station',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'Prayagraj',
      landmark: 'Civil Lines',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'Bareilly',
      landmark: 'Satellite Bus Stand',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'Moradabad',
      landmark: 'Pakbara Bypass',
      state: 'Uttar Pradesh',
    ),
    LocationItem(
      city: 'Mumbai',
      landmark: 'Dadar TT Circle',
      state: 'Maharashtra',
    ),
    LocationItem(
      city: 'Pune',
      landmark: 'Hinjewadi Phase 2',
      state: 'Maharashtra',
    ),
    LocationItem(
      city: 'Bengaluru',
      landmark: 'Silk Board Junction',
      state: 'Karnataka',
    ),
  ];

  static const List<String> quickCities = [
    'Lucknow',
    'New Delhi',
    'Kanpur',
    'Agra',
    'Jaipur',
    'Noida',
    'Gurugram',
  ];

  static final List<LocationItem> _recentLocations = [
    const LocationItem(
      city: 'Lucknow',
      landmark: 'Charbagh Bus Stand',
      state: 'Uttar Pradesh',
    ),
    const LocationItem(
      city: 'New Delhi',
      landmark: 'Anand Vihar ISBT',
      state: 'Delhi NCR',
    ),
    const LocationItem(
      city: 'Kanpur',
      landmark: 'Rama Devi Chauraha',
      state: 'Uttar Pradesh',
    ),
  ];

  static List<LocationItem> get recentLocations =>
      List.unmodifiable(_recentLocations);

  static void addRecent(LocationItem item) {
    _recentLocations.removeWhere((existing) => existing == item);
    _recentLocations.insert(0, item);
    if (_recentLocations.length > 6) {
      _recentLocations.removeLast();
    }
  }

  static void clearRecents() {
    _recentLocations.clear();
  }
}
