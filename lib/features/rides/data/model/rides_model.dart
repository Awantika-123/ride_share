import 'package:rides_sharing/base/base_data_model.dart';

class RidesModel extends BaseDataModel {
  RidesModel({
    required this.id,
    required this.fromCity,
    required this.toCity,
    required this.stops,
    required this.departureTime,
    required this.arrivalTime,
    required this.durationLabel,
    required this.pricePerSeat,
    required this.availableSeats,
    required this.driverName,
    required this.driverRating,
    required this.vehicleName,
    this.isVerified = true,
    this.isPartialMatch = false,
  });

  final String id;
  final String fromCity;
  final String toCity;
  final List<String> stops;
  final String departureTime;
  final String arrivalTime;
  final String durationLabel;
  final int pricePerSeat;
  final int availableSeats;
  final String driverName;
  final double driverRating;
  final String vehicleName;
  final bool isVerified;
  final bool isPartialMatch;

  factory RidesModel.fromJson(Map<String, dynamic> json) {
    final m = _Helper();
    return RidesModel(
      id: m.safeString(json['id']),
      fromCity: m.safeString(json['from_city']),
      toCity: m.safeString(json['to_city']),
      stops: m.safeList(json['stops'], (e) => e.toString()),
      departureTime: m.safeString(json['departure_time']),
      arrivalTime: m.safeString(json['arrival_time']),
      durationLabel: m.safeString(json['duration_label']),
      pricePerSeat: m.safeInt(json['price_per_seat']),
      availableSeats: m.safeInt(json['available_seats'], defaultValue: 1),
      driverName: m.safeString(json['driver_name']),
      driverRating: m.safeDouble(json['driver_rating'], defaultValue: 4.5),
      vehicleName: m.safeString(json['vehicle_name']),
      isVerified: m.safeBool(json['is_verified'], defaultValue: true),
      isPartialMatch: m.safeBool(json['is_partial_match']),
    );
  }
}

class _Helper extends BaseDataModel {}
