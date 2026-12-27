import 'package:rides_sharing/base/base_data_model.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';

enum TripStatus { upcoming, completed, cancelled }

class BookingsResponse {
  const BookingsResponse({
    required this.items,
    required this.pagination,
  });

  final List<TripsModel> items;
  final RidePaginationModel pagination;

  factory BookingsResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['bookings'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => TripsModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <TripsModel>[];
    final pagination = json['pagination'] is Map
        ? RidePaginationModel.fromJson(
            Map<String, dynamic>.from(json['pagination'] as Map),
          )
        : RidePaginationModel(total: items.length);
    return BookingsResponse(items: items, pagination: pagination);
  }
}

class TripsModel extends BaseDataModel {
  TripsModel({
    required this.id,
    this.bookingCode = '',
    this.rideId = 0,
    required this.pickup,
    required this.drop,
    this.seatsBooked = 1,
    this.pricePerSeat = 0,
    this.totalFare = 0,
    this.platformCommission = 0,
    this.driverEarning = 0,
    this.rawStatus = 'pending',
    required this.status,
    this.passengerNote,
    this.driverNote,
    this.cancellationReason,
    this.cancelledBy,
    this.respondedAt,
    this.cancelledAt,
    this.createdAt,
    required this.passenger,
    required this.driver,
    this.ride,
  });

  final int id;
  final String bookingCode;
  final int rideId;
  final RideLocationModel pickup;
  final RideLocationModel drop;
  final int seatsBooked;
  final int pricePerSeat;
  final int totalFare;
  final int platformCommission;
  final int driverEarning;
  final String rawStatus;
  final TripStatus status;
  final String? passengerNote;
  final String? driverNote;
  final String? cancellationReason;
  final String? cancelledBy;
  final DateTime? respondedAt;
  final DateTime? cancelledAt;
  final DateTime? createdAt;
  final RideDriverModel passenger;
  final RideDriverModel driver;
  final RidesModel? ride;

  // --- Formatting & UI-ready getters (kept strictly in data class) ---

  String get codeLabel => bookingCode.isNotEmpty ? '#$bookingCode' : '#$id';
  String get fromCity =>
      (ride?.origin.city.isNotEmpty ?? false) ? ride!.origin.city : pickup.name;
  String get toCity =>
      (ride?.destination.city.isNotEmpty ?? false)
          ? ride!.destination.city
          : drop.name;
  String get routeTitle => '$fromCity → $toCity';
  String get dateLabel => ride?.departureDateLabel ?? '';
  String get departureTime => ride?.departureTimeLabel ?? '';
  String get seatsLabel => '$seatsBooked ${seatsBooked == 1 ? 'seat' : 'seats'}';
  String get fareLabel => '₹$totalFare';

  String get metaLabel => [
        if (dateLabel.isNotEmpty) dateLabel,
        if (departureTime.isNotEmpty) departureTime,
        seatsLabel,
      ].join(' • ');

  String get pastMetaLabel => [
        if (dateLabel.isNotEmpty) dateLabel,
        statusLabel,
        fareLabel,
      ].join(' • ');

  String get statusLabel {
    switch (rawStatus.toLowerCase()) {
      case 'accepted':
      case 'confirmed':
        return 'Confirmed';
      case 'pending':
        return 'Pending';
      case 'completed':
        return 'Completed';
      case 'declined':
        return 'Declined';
      case 'cancelled':
      case 'canceled':
        return 'Cancelled';
      default:
        return status == TripStatus.completed
            ? 'Completed'
            : (status == TripStatus.cancelled ? 'Cancelled' : 'Upcoming');
    }
  }

  bool get isConfirmed {
    final s = rawStatus.toLowerCase();
    return s == 'accepted' || s == 'confirmed';
  }

  bool get isPending => rawStatus.toLowerCase() == 'pending';
  bool get isCompleted => status == TripStatus.completed;

  String get driverDisplayName => driver.displayName;
  String? get driverAvatarUrl => driver.resolvedAvatarUrl;
  bool get driverHasNetworkAvatar => driver.hasNetworkAvatar;
  String get driverInitials => driver.initials;

  /// Returns the nested [RidesModel] enriched with top-level [driver] when null in API.
  RidesModel? get resolvedRide {
    final r = ride;
    if (r == null) return null;
    if (r.driver.id == 0 && driver.id != 0) {
      return r.copyWith(driver: driver);
    }
    return r;
  }

  TripsModel copyWith({String? rawStatus, TripStatus? status}) {
    return TripsModel(
      id: id,
      bookingCode: bookingCode,
      rideId: rideId,
      pickup: pickup,
      drop: drop,
      seatsBooked: seatsBooked,
      pricePerSeat: pricePerSeat,
      totalFare: totalFare,
      platformCommission: platformCommission,
      driverEarning: driverEarning,
      rawStatus: rawStatus ?? this.rawStatus,
      status: status ?? this.status,
      passengerNote: passengerNote,
      driverNote: driverNote,
      cancellationReason: cancellationReason,
      cancelledBy: cancelledBy,
      respondedAt: respondedAt,
      cancelledAt: cancelledAt,
      createdAt: createdAt,
      passenger: passenger,
      driver: driver,
      ride: ride,
    );
  }

  static TripStatus _parseStatus(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'completed':
        return TripStatus.completed;
      case 'cancelled':
      case 'canceled':
      case 'declined':
        return TripStatus.cancelled;
      default:
        return TripStatus.upcoming;
    }
  }

  factory TripsModel.fromJson(Map<String, dynamic> json) {
    final m = _TripsParser();
    final rawStatus = m.safeString(json['status'], defaultValue: 'pending');
    final pickupJson = json['pickup'] is Map
        ? Map<String, dynamic>.from(json['pickup'] as Map)
        : const <String, dynamic>{};
    final dropJson = json['drop'] is Map
        ? Map<String, dynamic>.from(json['drop'] as Map)
        : const <String, dynamic>{};
    final passengerJson = json['passenger'] is Map
        ? Map<String, dynamic>.from(json['passenger'] as Map)
        : const <String, dynamic>{};
    final driverJson = json['driver'] is Map
        ? Map<String, dynamic>.from(json['driver'] as Map)
        : const <String, dynamic>{};
    final rideJson = json['ride'];

    final driver = RideDriverModel.fromJson(driverJson);
    final parsedRide = rideJson is Map
        ? RidesModel.fromJson(Map<String, dynamic>.from(rideJson))
        : null;

    return TripsModel(
      id: m.safeInt(json['id']),
      bookingCode: m.safeString(json['booking_code']),
      rideId: m.safeInt(json['ride_id']),
      pickup: RideLocationModel.fromJson(pickupJson),
      drop: RideLocationModel.fromJson(dropJson),
      seatsBooked: m.safeInt(json['seats_booked'], defaultValue: 1),
      pricePerSeat: m.safeInt(json['price_per_seat']),
      totalFare: m.safeInt(json['total_fare']),
      platformCommission: m.safeInt(json['platform_commission']),
      driverEarning: m.safeInt(json['driver_earning']),
      rawStatus: rawStatus,
      status: _parseStatus(rawStatus),
      passengerNote: json['passenger_note']?.toString(),
      driverNote: json['driver_note']?.toString(),
      cancellationReason: json['cancellation_reason']?.toString(),
      cancelledBy: json['cancelled_by']?.toString(),
      respondedAt: m.parseNullableDateTime(json['responded_at']),
      cancelledAt: m.parseNullableDateTime(json['cancelled_at']),
      createdAt: m.parseNullableDateTime(json['created_at']),
      passenger: RideDriverModel.fromJson(passengerJson),
      driver: driver,
      ride: parsedRide != null && parsedRide.driver.id == 0 && driver.id != 0
          ? parsedRide.copyWith(driver: driver)
          : parsedRide,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_code': bookingCode,
      'ride_id': rideId,
      'pickup': pickup.toJson(),
      'drop': drop.toJson(),
      'seats_booked': seatsBooked,
      'price_per_seat': pricePerSeat,
      'total_fare': totalFare,
      'platform_commission': platformCommission,
      'driver_earning': driverEarning,
      'status': rawStatus,
      'passenger_note': passengerNote,
      'driver_note': driverNote,
      'cancellation_reason': cancellationReason,
      'cancelled_by': cancelledBy,
      'responded_at': respondedAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'passenger': passenger.toJson(),
      'driver': driver.toJson(),
      'ride': ride?.toJson(),
    };
  }
}

class _TripsParser extends BaseDataModel {
  DateTime? parseNullableDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}
