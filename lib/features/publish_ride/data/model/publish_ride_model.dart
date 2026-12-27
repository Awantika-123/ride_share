import 'package:rides_sharing/base/base_data_model.dart';

class RidePointPayload {
  const RidePointPayload({
    required this.name,
    required this.city,
    required this.lat,
    required this.lng,
  });

  final String name;
  final String city;
  final double lat;
  final double lng;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'city': city,
      'lat': lat,
      'lng': lng,
    };
  }
}

class PublishRideRequest {
  const PublishRideRequest({
    required this.originName,
    required this.originCity,
    required this.originLat,
    required this.originLng,
    required this.destinationName,
    required this.destinationCity,
    required this.destinationLat,
    required this.destinationLng,
    required this.departureAt,
    required this.totalSeats,
    required this.pricePerSeat,
    this.vehicleId,
    this.instructions = '',
    this.stops = const <RidePointPayload>[],
  });

  final String originName;
  final String originCity;
  final double originLat;
  final double originLng;
  final String destinationName;
  final String destinationCity;
  final double destinationLat;
  final double destinationLng;
  final String departureAt; // ISO-8601 UTC timestamp
  final int totalSeats;
  final int pricePerSeat;
  final int? vehicleId;
  final String instructions;
  final List<RidePointPayload> stops;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'origin_name': originName,
      if (originCity.isNotEmpty) 'origin_city': originCity,
      'origin_lat': originLat,
      'origin_lng': originLng,
      'destination_name': destinationName,
      if (destinationCity.isNotEmpty) 'destination_city': destinationCity,
      'destination_lat': destinationLat,
      'destination_lng': destinationLng,
      'departure_at': departureAt,
      'total_seats': totalSeats,
      'price_per_seat': pricePerSeat,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (instructions.isNotEmpty) 'instructions': instructions,
      if (stops.isNotEmpty) 'stops': stops.map((s) => s.toJson()).toList(),
    };
  }
}

class PublishRideModel extends BaseDataModel {
  PublishRideModel({
    this.id = '',
    this.code = '',
    this.fromCity = '',
    this.toCity = '',
    this.departureAt = '',
    this.totalSeats = 0,
    this.availableSeats = 0,
    this.pricePerSeat = 0,
    this.status = 'upcoming',
  });

  final String id;
  final String code;
  final String fromCity;
  final String toCity;
  final String departureAt;
  final int totalSeats;
  final int availableSeats;
  final int pricePerSeat;
  final String status;

  factory PublishRideModel.fromJson(Map<String, dynamic> json) {
    final m = _PublishRideParser();
    final origin = json['origin'] is Map
        ? Map<String, dynamic>.from(json['origin'] as Map)
        : const <String, dynamic>{};
    final dest = json['destination'] is Map
        ? Map<String, dynamic>.from(json['destination'] as Map)
        : const <String, dynamic>{};

    return PublishRideModel(
      id: m.safeString(json['id']),
      code: m.safeString(json['code']),
      fromCity: m.safeString(
        json['origin_city'] ?? origin['city'] ?? json['from_city'],
      ),
      toCity: m.safeString(
        json['destination_city'] ?? dest['city'] ?? json['to_city'],
      ),
      departureAt: m.safeString(json['departure_at'] ?? json['departure_date']),
      totalSeats: m.safeInt(json['total_seats']),
      availableSeats: m.safeInt(json['available_seats']),
      pricePerSeat: m.safeInt(json['price_per_seat']),
      status: m.safeString(json['status'], defaultValue: 'upcoming'),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'from_city': fromCity,
      'to_city': toCity,
      'departure_at': departureAt,
      'total_seats': totalSeats,
      'available_seats': availableSeats,
      'price_per_seat': pricePerSeat,
      'status': status,
    };
  }
}

class _PublishRideParser extends BaseDataModel {}
