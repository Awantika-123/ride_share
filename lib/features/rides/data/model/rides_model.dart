import 'package:rides_sharing/base/base_data_model.dart';

class RideLocationModel extends BaseDataModel {
  RideLocationModel({
    this.name = '',
    this.city = '',
    this.lat,
    this.lng,
  });

  final String name;
  final String city;
  final double? lat;
  final double? lng;

  bool get hasCoordinates => lat != null && lng != null;

  factory RideLocationModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RideLocationModel(
      name: m.safeString(json['name']),
      city: m.safeString(json['city']),
      lat: m.parseNullableDouble(json['lat']),
      lng: m.parseNullableDouble(json['lng']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'city': city,
      'lat': lat,
      'lng': lng,
    };
  }
}

class RideDriverReliabilityModel extends BaseDataModel {
  RideDriverReliabilityModel({
    this.neverCancels = false,
    this.rating = 0,
    this.reviewsCount = 0,
  });

  final bool neverCancels;
  final double rating;
  final int reviewsCount;

  factory RideDriverReliabilityModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RideDriverReliabilityModel(
      neverCancels: m.safeBool(json['never_cancels']),
      rating: m.safeDouble(json['rating']),
      reviewsCount: m.safeInt(json['reviews_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'never_cancels': neverCancels,
      'rating': rating,
      'reviews_count': reviewsCount,
    };
  }
}

class RideDriverModel extends BaseDataModel {
  RideDriverModel({
    this.id = 0,
    this.name = '',
    this.firstName = '',
    this.lastName = '',
    this.profilePhotoUrl,
    this.avatarUrl,
    this.gender = '',
    this.bio = '',
    this.miniBio = '',
    this.travelPreferences = const <String>[],
    this.averageRating = 0,
    this.totalReviews = 0,
    this.isDriverVerified = false,
    this.isVerified = false,
    this.driverVerificationStatus = '',
    this.memberSince = '',
    this.reliability,
  });

  final int id;
  final String name;
  final String firstName;
  final String lastName;
  final String? profilePhotoUrl;
  final String? avatarUrl;
  final String gender;
  final String bio;
  final String miniBio;
  final List<String> travelPreferences;
  final double averageRating;
  final int totalReviews;
  final bool isDriverVerified;
  final bool isVerified;
  final String driverVerificationStatus;
  final String memberSince;
  final RideDriverReliabilityModel? reliability;

  String get displayName => name.isNotEmpty ? name : 'Verified driver';

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : 'D';
  }

  String? get resolvedAvatarUrl {
    final photo = profilePhotoUrl?.trim() ?? '';
    if (photo.isNotEmpty) return photo;
    final avatar = avatarUrl?.trim() ?? '';
    return avatar.isNotEmpty ? avatar : null;
  }

  bool get hasNetworkAvatar =>
      resolvedAvatarUrl != null && resolvedAvatarUrl!.startsWith('http');

  bool get isApprovedDriver => isVerified || isDriverVerified;

  String get ratingLabel => averageRating.toStringAsFixed(1);

  String get reviewsLabel =>
      '$totalReviews ${totalReviews == 1 ? 'review' : 'reviews'}';

  String get verificationLabel =>
      isApprovedDriver ? 'Verified driver' : 'Driver';

  String get displayBio => miniBio.isNotEmpty ? miniBio : bio;

  factory RideDriverModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    final rel = json['reliability'];
    return RideDriverModel(
      id: m.safeInt(json['id']),
      name: m.safeString(json['name']),
      firstName: m.safeString(json['first_name']),
      lastName: m.safeString(json['last_name']),
      profilePhotoUrl: json['profile_photo_url']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      gender: m.safeString(json['gender']),
      bio: m.safeString(json['bio']),
      miniBio: m.safeString(json['mini_bio']),
      travelPreferences: m.safeList<String>(
        json['travel_preferences'],
        (e) => e.toString(),
      ),
      averageRating: m.safeDouble(json['average_rating']),
      totalReviews: m.safeInt(json['total_reviews']),
      isDriverVerified: m.safeBool(json['is_driver_verified']),
      isVerified: m.safeBool(json['is_verified']),
      driverVerificationStatus: m.safeString(json['driver_verification_status']),
      memberSince: m.safeString(json['member_since']),
      reliability: rel is Map
          ? RideDriverReliabilityModel.fromJson(Map<String, dynamic>.from(rel))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'first_name': firstName,
      'last_name': lastName,
      'profile_photo_url': profilePhotoUrl,
      'avatar_url': avatarUrl,
      'gender': gender,
      'bio': bio,
      'mini_bio': miniBio,
      'travel_preferences': travelPreferences,
      'average_rating': averageRating,
      'total_reviews': totalReviews,
      'is_driver_verified': isDriverVerified,
      'is_verified': isVerified,
      'driver_verification_status': driverVerificationStatus,
      'member_since': memberSince,
      'reliability': reliability?.toJson(),
    };
  }
}

class RideVehicleModel extends BaseDataModel {
  RideVehicleModel({
    this.id = 0,
    this.vehicleType = '',
    this.brand = '',
    this.model = '',
    this.color = '',
    this.registrationNumber = '',
    this.totalSeats = 0,
    this.acAvailable = false,
    this.luggageAllowed = false,
    this.smokingAllowed = false,
    this.petsAllowed = false,
    this.verificationStatus = '',
    this.rejectionReason,
    this.status = '',
  });

  final int id;
  final String vehicleType;
  final String brand;
  final String model;
  final String color;
  final String registrationNumber;
  final int totalSeats;
  final bool acAvailable;
  final bool luggageAllowed;
  final bool smokingAllowed;
  final bool petsAllowed;
  final String verificationStatus;
  final String? rejectionReason;
  final String status;

  String get displayName => '$brand $model'.trim();

  String get displayWithColor =>
      color.isNotEmpty ? '$displayName • $color' : displayName;

  String get typeLabel => vehicleType.isEmpty
      ? 'Car'
      : '${vehicleType[0].toUpperCase()}${vehicleType.substring(1).toLowerCase()}';

  String get seatsLabel => '$totalSeats ${totalSeats == 1 ? 'seat' : 'seats'}';

  bool get isApproved => verificationStatus.toLowerCase() == 'approved';

  bool matchesAmenities(Set<String> required) {
    for (final item in required) {
      switch (item) {
        case 'AC':
          if (!acAvailable) return false;
        case 'No smoking':
          if (smokingAllowed) return false;
        case 'Pets welcome':
          if (!petsAllowed) return false;
      }
    }
    return true;
  }

  factory RideVehicleModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RideVehicleModel(
      id: m.safeInt(json['id']),
      vehicleType: m.safeString(json['vehicle_type']),
      brand: m.safeString(json['brand']),
      model: m.safeString(json['model']),
      color: m.safeString(json['color']),
      registrationNumber: m.safeString(json['registration_number']),
      totalSeats: m.safeInt(json['total_seats']),
      acAvailable: m.safeBool(json['ac_available']),
      luggageAllowed: m.safeBool(json['luggage_allowed']),
      smokingAllowed: m.safeBool(json['smoking_allowed']),
      petsAllowed: m.safeBool(json['pets_allowed']),
      verificationStatus: m.safeString(json['verification_status']),
      rejectionReason: json['rejection_reason']?.toString(),
      status: m.safeString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'vehicle_type': vehicleType,
      'brand': brand,
      'model': model,
      'color': color,
      'registration_number': registrationNumber,
      'total_seats': totalSeats,
      'ac_available': acAvailable,
      'luggage_allowed': luggageAllowed,
      'smoking_allowed': smokingAllowed,
      'pets_allowed': petsAllowed,
      'verification_status': verificationStatus,
      'rejection_reason': rejectionReason,
      'status': status,
    };
  }
}

class RideStopoverModel extends BaseDataModel {
  RideStopoverModel({
    this.id = 0,
    this.stopOrder = 0,
    this.name = '',
    this.city = '',
    this.lat,
    this.lng,
    this.priceFromOrigin = 0,
    this.estimatedTimeOffsetMinutes = 0,
    this.time = '',
    this.isEndpoint = false,
  });

  final int id;
  final int stopOrder;
  final String name;
  final String city;
  final double? lat;
  final double? lng;
  final int priceFromOrigin;
  final int estimatedTimeOffsetMinutes;
  final String time;
  final bool isEndpoint;

  String get landmark => name;
  String get timeLabel => time.isNotEmpty ? time : '--:--';

  RideStopoverModel copyWith({String? time, bool? isEndpoint}) {
    return RideStopoverModel(
      id: id,
      stopOrder: stopOrder,
      name: name,
      city: city,
      lat: lat,
      lng: lng,
      priceFromOrigin: priceFromOrigin,
      estimatedTimeOffsetMinutes: estimatedTimeOffsetMinutes,
      time: time ?? this.time,
      isEndpoint: isEndpoint ?? this.isEndpoint,
    );
  }

  factory RideStopoverModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RideStopoverModel(
      id: m.safeInt(json['id']),
      stopOrder: m.safeInt(json['stop_order']),
      name: m.safeString(json['name']),
      city: m.safeString(json['city']),
      lat: m.parseNullableDouble(json['lat']),
      lng: m.parseNullableDouble(json['lng']),
      priceFromOrigin: m.safeInt(json['price_from_origin']),
      estimatedTimeOffsetMinutes: m.safeInt(json['estimated_time_offset_minutes']),
      time: m.safeString(json['time']),
      isEndpoint: m.safeBool(json['is_endpoint']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'stop_order': stopOrder,
      'name': name,
      'city': city,
      'lat': lat,
      'lng': lng,
      'price_from_origin': priceFromOrigin,
      'estimated_time_offset_minutes': estimatedTimeOffsetMinutes,
      'time': time,
      'is_endpoint': isEndpoint,
    };
  }
}

class RideMatchModel extends BaseDataModel {
  RideMatchModel({
    this.matchType = 'exact',
    this.pickupDeviationKm = 0,
    this.dropDeviationKm = 0,
    this.totalDetourKm = 0,
    this.segmentDistanceKm = 0,
    this.estimatedPricePerSeat = 0,
    this.pickupPointIndex = 0,
    this.dropPointIndex = 0,
    this.relevanceScore = 0,
  });

  final String matchType;
  final double pickupDeviationKm;
  final double dropDeviationKm;
  final double totalDetourKm;
  final double segmentDistanceKm;
  final int estimatedPricePerSeat;
  final int pickupPointIndex;
  final int dropPointIndex;
  final int relevanceScore;

  bool get isPartial => matchType.toLowerCase() != 'exact';

  factory RideMatchModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RideMatchModel(
      matchType: m.safeString(json['match_type'], defaultValue: 'exact'),
      pickupDeviationKm: m.safeDouble(json['pickup_deviation_km']),
      dropDeviationKm: m.safeDouble(json['drop_deviation_km']),
      totalDetourKm: m.safeDouble(json['total_detour_km']),
      segmentDistanceKm: m.safeDouble(json['segment_distance_km']),
      estimatedPricePerSeat: m.safeInt(json['estimated_price_per_seat']),
      pickupPointIndex: m.safeInt(json['pickup_point_index']),
      dropPointIndex: m.safeInt(json['drop_point_index']),
      relevanceScore: m.safeInt(json['relevance_score']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'match_type': matchType,
      'pickup_deviation_km': pickupDeviationKm,
      'drop_deviation_km': dropDeviationKm,
      'total_detour_km': totalDetourKm,
      'segment_distance_km': segmentDistanceKm,
      'estimated_price_per_seat': estimatedPricePerSeat,
      'pickup_point_index': pickupPointIndex,
      'drop_point_index': dropPointIndex,
      'relevance_score': relevanceScore,
    };
  }
}

class RidePaginationModel extends BaseDataModel {
  RidePaginationModel({
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage = 15,
    this.total = 0,
    this.hasMore = false,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  factory RidePaginationModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RidePaginationModel(
      currentPage: m.safeInt(json['current_page'], defaultValue: 1),
      lastPage: m.safeInt(json['last_page'], defaultValue: 1),
      perPage: m.safeInt(json['per_page'], defaultValue: 15),
      total: m.safeInt(json['total']),
      hasMore: m.safeBool(json['has_more']),
    );
  }
}

class RideBookingRequestModel extends BaseDataModel {
  RideBookingRequestModel({
    required this.id,
    required this.passengerName,
    required this.seatsBooked,
    this.pickupName = '',
    this.dropName = '',
    this.status = 'pending',
  });

  final String id;
  final String passengerName;
  final int seatsBooked;
  final String pickupName;
  final String dropName;
  final String status;

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isAccepted {
    final s = status.toLowerCase();
    return s == 'accepted' || s == 'confirmed';
  }

  String get seatsLabel => '$seatsBooked ${seatsBooked == 1 ? 'seat' : 'seats'}';

  String get requestSummary {
    if (pickupName.isNotEmpty && dropName.isNotEmpty) {
      return '$seatsLabel ($pickupName → $dropName)';
    }
    return seatsLabel;
  }

  RideBookingRequestModel copyWith({String? status}) {
    return RideBookingRequestModel(
      id: id,
      passengerName: passengerName,
      seatsBooked: seatsBooked,
      pickupName: pickupName,
      dropName: dropName,
      status: status ?? this.status,
    );
  }

  factory RideBookingRequestModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    final passenger = json['passenger'] is Map
        ? Map<String, dynamic>.from(json['passenger'] as Map)
        : (json['user'] is Map
              ? Map<String, dynamic>.from(json['user'] as Map)
              : const <String, dynamic>{});
    final pickupMap = json['pickup'] is Map
        ? Map<String, dynamic>.from(json['pickup'] as Map)
        : const <String, dynamic>{};
    final dropMap = json['drop'] is Map
        ? Map<String, dynamic>.from(json['drop'] as Map)
        : const <String, dynamic>{};

    return RideBookingRequestModel(
      id: m.safeString(json['id']),
      passengerName: m.safeString(
        json['passenger_name'] ?? passenger['name'],
        defaultValue: 'Passenger',
      ),
      seatsBooked: m.safeInt(json['seats_booked'], defaultValue: 1),
      pickupName: m.safeString(json['pickup_name'] ?? pickupMap['name']),
      dropName: m.safeString(json['drop_name'] ?? dropMap['name']),
      status: m.safeString(json['status'], defaultValue: 'pending'),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'passenger_name': passengerName,
      'seats_booked': seatsBooked,
      'pickup_name': pickupName,
      'drop_name': dropName,
      'status': status,
    };
  }
}

class RidesSearchResponse {
  const RidesSearchResponse({
    required this.items,
    required this.pagination,
  });

  final List<RidesModel> items;
  final RidePaginationModel pagination;

  factory RidesSearchResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => RidesModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <RidesModel>[];
    final pagination = json['pagination'] is Map
        ? RidePaginationModel.fromJson(
            Map<String, dynamic>.from(json['pagination'] as Map),
          )
        : RidePaginationModel(total: items.length);

    return RidesSearchResponse(items: items, pagination: pagination);
  }
}

class RideRoutePointModel extends BaseDataModel {
  RideRoutePointModel({this.lat, this.lng});

  final double? lat;
  final double? lng;

  bool get hasCoordinates => lat != null && lng != null;

  factory RideRoutePointModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    return RideRoutePointModel(
      lat: m.parseNullableDouble(json['lat']),
      lng: m.parseNullableDouble(json['lng']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{'lat': lat, 'lng': lng};
}

class RideReviewModel extends BaseDataModel {
  RideReviewModel({
    this.id = 0,
    this.reviewerName = '',
    this.reviewerAvatarUrl,
    this.rating = 0,
    this.comment = '',
    this.createdAt,
  });

  final int id;
  final String reviewerName;
  final String? reviewerAvatarUrl;
  final double rating;
  final String comment;
  final DateTime? createdAt;

  String get displayName =>
      reviewerName.isNotEmpty ? reviewerName : 'Traveller';

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : 'T';
  }

  String get ratingLabel => rating.toStringAsFixed(1);

  String get dateLabel {
    final dt = createdAt?.toLocal();
    if (dt == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  factory RideReviewModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    final reviewer = json['reviewer'] is Map
        ? Map<String, dynamic>.from(json['reviewer'] as Map)
        : (json['user'] is Map
              ? Map<String, dynamic>.from(json['user'] as Map)
              : const <String, dynamic>{});
    final rawAvatar =
        reviewer['profile_photo_url'] ??
        reviewer['avatar_url'] ??
        json['reviewer_avatar_url'];
    return RideReviewModel(
      id: m.safeInt(json['id']),
      reviewerName: m.safeString(json['reviewer_name'] ?? reviewer['name']),
      reviewerAvatarUrl: rawAvatar?.toString(),
      rating: m.safeDouble(json['rating']),
      comment: m.safeString(json['comment'] ?? json['review']),
      createdAt: m.parseNullableDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'reviewer_name': reviewerName,
      'reviewer_avatar_url': reviewerAvatarUrl,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class RidesModel extends BaseDataModel {
  RidesModel({
    required this.id,
    required this.origin,
    required this.destination,
    this.departureAt,
    this.estimatedArrivalAt,
    this.estimatedDurationMinutes = 0,
    this.distanceKm = 0,
    this.totalSeats = 0,
    this.availableSeats = 0,
    this.pricePerSeat = 0,
    this.instantBooking = false,
    this.instructions = '',
    this.status = '',
    this.cancellationReason,
    required this.driver,
    required this.vehicle,
    this.stops = const <RideStopoverModel>[],
    this.routePolyline,
    this.routePoints = const <RideRoutePointModel>[],
    this.driverReviews = const <RideReviewModel>[],
    this.match,
    this.bookingRequests = const <RideBookingRequestModel>[],
    this.pendingRequestsCount = 0,
    this.confirmedBookingsCount = 0,
  });

  final int id;
  final RideLocationModel origin;
  final RideLocationModel destination;
  final DateTime? departureAt;
  final DateTime? estimatedArrivalAt;
  final int estimatedDurationMinutes;
  final double distanceKm;
  final int totalSeats;
  final int availableSeats;
  final int pricePerSeat;
  final bool instantBooking;
  final String instructions;
  final String status;
  final String? cancellationReason;
  final RideDriverModel driver;
  final RideVehicleModel vehicle;
  final List<RideStopoverModel> stops;
  final String? routePolyline;
  final List<RideRoutePointModel> routePoints;
  final List<RideReviewModel> driverReviews;
  final RideMatchModel? match;
  final List<RideBookingRequestModel> bookingRequests;
  final int pendingRequestsCount;
  final int confirmedBookingsCount;

  // --- Formatting & UI-ready getters (kept strictly in data class) ---

  String get idString => id.toString();
  String get routeTitle => '${origin.city} → ${destination.city}';
  bool get isDirect => stops.isEmpty;
  bool get isPartialMatch => match?.isPartial ?? false;
  bool get isVerified => driver.isApprovedDriver;
  bool get hasRoutePoints =>
      routePoints.where((p) => p.hasCoordinates).length >= 2;
  bool get hasCancellationReason =>
      cancellationReason != null && cancellationReason!.trim().isNotEmpty;
  bool get hasPendingRequests => pendingRequestsCount > 0;
  int get bookedSeatsCount => (totalSeats - availableSeats).clamp(0, totalSeats);
  String get occupancyLabel => '$bookedSeatsCount/$totalSeats seats booked';
  String get pendingRequestsLabel => '$pendingRequestsCount pending';
  String get confirmedBookingsLabel => '$confirmedBookingsCount confirmed';
  String get instantBookingLabel =>
      instantBooking ? 'Instant booking' : 'Approval required';
  String get estimatedEarningsLabel => '₹${bookedSeatsCount * displayPrice}';
  double get driverRating => driver.averageRating;
  int get displayPrice =>
      (match != null && match!.estimatedPricePerSeat > 0)
          ? match!.estimatedPricePerSeat
          : pricePerSeat;

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return 'Upcoming';
      case 'ongoing':
      case 'in_progress':
        return 'In progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
      case 'canceled':
        return 'Cancelled';
      default:
        return status.isEmpty
            ? ''
            : '${status[0].toUpperCase()}${status.substring(1)}';
    }
  }

  String get priceLabel => '₹$displayPrice';
  String get seatsLabel =>
      '$availableSeats ${availableSeats == 1 ? 'seat' : 'seats'} left';
  String get seatsShortLabel =>
      '$availableSeats ${availableSeats == 1 ? 'seat' : 'seats'} available • $priceLabel / seat';
  String get distanceLabel =>
      distanceKm > 0 ? '${distanceKm.toStringAsFixed(0)} km' : '';

  String get durationLabel {
    if (estimatedDurationMinutes <= 0) return '';
    final h = estimatedDurationMinutes ~/ 60;
    final m = estimatedDurationMinutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }

  String get departureTimeLabel => _formatClock(departureAt);
  String get arrivalTimeLabel => _formatClock(estimatedArrivalAt);
  int get departureHour24 => departureAt?.toLocal().hour ?? -1;

  String get departureDateLabel {
    final dt = departureAt?.toLocal();
    if (dt == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  String get headerSubtitle => [
        if (departureDateLabel.isNotEmpty) departureDateLabel,
        if (distanceLabel.isNotEmpty) distanceLabel,
        if (durationLabel.isNotEmpty) durationLabel,
      ].join(' • ');

  String get viaLabel {
    if (stops.isEmpty) return 'Direct route';
    final cities = stops.map((s) => s.city).where((c) => c.isNotEmpty).join(', ');
    return isPartialMatch ? 'Partial • Via $cities' : 'Via $cities';
  }

  String get badgeLabel {
    if (isPartialMatch) return 'Partial';
    if (instantBooking) return 'Instant';
    return 'Direct';
  }

  String get publishedMeta => [
        if (departureDateLabel.isNotEmpty) departureDateLabel,
        if (departureTimeLabel.isNotEmpty) departureTimeLabel,
        seatsLabel,
      ].join(' • ');

  List<RideStopoverModel> get timelineStops {
    final sorted = List<RideStopoverModel>.from(stops)
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    final result = <RideStopoverModel>[
      RideStopoverModel(
        name: origin.name,
        city: origin.city,
        lat: origin.lat,
        lng: origin.lng,
        time: departureTimeLabel,
        isEndpoint: true,
      ),
    ];

    final baseDeparture = departureAt?.toLocal();
    for (final stop in sorted) {
      final computedTime = baseDeparture != null &&
              stop.estimatedTimeOffsetMinutes > 0
          ? _formatClock(
              baseDeparture.add(
                Duration(minutes: stop.estimatedTimeOffsetMinutes),
              ),
            )
          : stop.time;
      result.add(stop.copyWith(time: computedTime, isEndpoint: false));
    }

    result.add(
      RideStopoverModel(
        name: destination.name,
        city: destination.city,
        lat: destination.lat,
        lng: destination.lng,
        time: arrivalTimeLabel,
        isEndpoint: true,
      ),
    );
    return result;
  }

  String _formatClock(DateTime? raw) {
    if (raw == null) return '';
    final dt = raw.toLocal();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mins = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:$mins $period';
  }

  RidesModel copyWith({
    RideDriverModel? driver,
    List<RideBookingRequestModel>? bookingRequests,
    int? pendingRequestsCount,
    int? confirmedBookingsCount,
  }) {
    return RidesModel(
      id: id,
      origin: origin,
      destination: destination,
      departureAt: departureAt,
      estimatedArrivalAt: estimatedArrivalAt,
      estimatedDurationMinutes: estimatedDurationMinutes,
      distanceKm: distanceKm,
      totalSeats: totalSeats,
      availableSeats: availableSeats,
      pricePerSeat: pricePerSeat,
      instantBooking: instantBooking,
      instructions: instructions,
      status: status,
      cancellationReason: cancellationReason,
      driver: driver ?? this.driver,
      vehicle: vehicle,
      stops: stops,
      routePolyline: routePolyline,
      routePoints: routePoints,
      driverReviews: driverReviews,
      match: match,
      bookingRequests: bookingRequests ?? this.bookingRequests,
      pendingRequestsCount: pendingRequestsCount ?? this.pendingRequestsCount,
      confirmedBookingsCount:
          confirmedBookingsCount ?? this.confirmedBookingsCount,
    );
  }

  factory RidesModel.fromJson(Map<String, dynamic> json) {
    final m = _RidesParser();
    final originJson = json['origin'] is Map
        ? Map<String, dynamic>.from(json['origin'] as Map)
        : const <String, dynamic>{};
    final destJson = json['destination'] is Map
        ? Map<String, dynamic>.from(json['destination'] as Map)
        : const <String, dynamic>{};
    final driverJson = json['driver'] is Map
        ? Map<String, dynamic>.from(json['driver'] as Map)
        : const <String, dynamic>{};
    final vehicleJson = json['vehicle'] is Map
        ? Map<String, dynamic>.from(json['vehicle'] as Map)
        : const <String, dynamic>{};
    final matchJson = json['match'];

    final stops = m.safeList<RideStopoverModel>(
      json['stops'],
      (e) => RideStopoverModel.fromJson(
        e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
      ),
    );

    final routePoints = m.safeList<RideRoutePointModel>(
      json['route_points'],
      (e) => RideRoutePointModel.fromJson(
        e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
      ),
    );

    final driverReviews = m.safeList<RideReviewModel>(
      json['driver_reviews'],
      (e) => RideReviewModel.fromJson(
        e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
      ),
    );

    final pendingReqs = m.safeList<RideBookingRequestModel>(
      json['pending_requests'],
      (e) => RideBookingRequestModel.fromJson(
        e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
      ),
    );
    final allBookings = m.safeList<RideBookingRequestModel>(
      json['bookings'] ?? json['booking_requests'] ?? json['requests'],
      (e) => RideBookingRequestModel.fromJson(
        e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
      ),
    );
    final seenIds = <String>{};
    final bookingRequests = <RideBookingRequestModel>[];
    for (final req in <RideBookingRequestModel>[...pendingReqs, ...allBookings]) {
      if (req.id.isEmpty || seenIds.add(req.id)) {
        bookingRequests.add(req);
      }
    }

    return RidesModel(
      id: m.safeInt(json['id']),
      origin: RideLocationModel.fromJson(originJson),
      destination: RideLocationModel.fromJson(destJson),
      departureAt: m.parseNullableDateTime(json['departure_at']),
      estimatedArrivalAt: m.parseNullableDateTime(json['estimated_arrival_at']),
      estimatedDurationMinutes: m.safeInt(json['estimated_duration_minutes']),
      distanceKm: m.safeDouble(json['distance_km']),
      totalSeats: m.safeInt(json['total_seats']),
      availableSeats: m.safeInt(json['available_seats']),
      pricePerSeat: m.safeInt(json['price_per_seat']),
      instantBooking: m.safeBool(json['instant_booking']),
      instructions: m.safeString(json['instructions']),
      status: m.safeString(json['status']),
      cancellationReason: json['cancellation_reason']?.toString(),
      driver: RideDriverModel.fromJson(driverJson),
      vehicle: RideVehicleModel.fromJson(vehicleJson),
      stops: stops,
      routePolyline: json['route_polyline']?.toString(),
      routePoints: routePoints,
      driverReviews: driverReviews,
      match: matchJson is Map
          ? RideMatchModel.fromJson(Map<String, dynamic>.from(matchJson))
          : null,
      bookingRequests: bookingRequests,
      pendingRequestsCount: m.safeInt(json['pending_requests_count']),
      confirmedBookingsCount: m.safeInt(json['confirmed_bookings_count']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'origin': origin.toJson(),
      'destination': destination.toJson(),
      'departure_at': departureAt?.toIso8601String(),
      'estimated_arrival_at': estimatedArrivalAt?.toIso8601String(),
      'estimated_duration_minutes': estimatedDurationMinutes,
      'distance_km': distanceKm,
      'total_seats': totalSeats,
      'available_seats': availableSeats,
      'price_per_seat': pricePerSeat,
      'instant_booking': instantBooking,
      'instructions': instructions,
      'status': status,
      'cancellation_reason': cancellationReason,
      'driver': driver.toJson(),
      'vehicle': vehicle.toJson(),
      'stops': stops.map((s) => s.toJson()).toList(),
      'route_polyline': routePolyline,
      'route_points': routePoints.map((p) => p.toJson()).toList(),
      'driver_reviews': driverReviews.map((r) => r.toJson()).toList(),
      'match': match?.toJson(),
      'booking_requests': bookingRequests.map((b) => b.toJson()).toList(),
      'pending_requests_count': pendingRequestsCount,
      'confirmed_bookings_count': confirmedBookingsCount,
    };
  }
}

class _RidesParser extends BaseDataModel {
  double? parseNullableDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  DateTime? parseNullableDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}
