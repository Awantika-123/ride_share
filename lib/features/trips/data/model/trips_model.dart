import 'package:rides_sharing/base/base_data_model.dart';

enum TripStatus { upcoming, completed, cancelled }

class TripsModel extends BaseDataModel {
  TripsModel({
    required this.id,
    required this.fromCity,
    required this.toCity,
    required this.pickupPoint,
    required this.dropPoint,
    required this.dateLabel,
    required this.departureTime,
    required this.arrivalTime,
    required this.driverName,
    required this.driverRating,
    required this.vehicleName,
    required this.seatsBooked,
    required this.totalFare,
    required this.status,
    this.isPartialMatch = false,
  });

  final String id;
  final String fromCity;
  final String toCity;
  final String pickupPoint;
  final String dropPoint;
  final String dateLabel;
  final String departureTime;
  final String arrivalTime;
  final String driverName;
  final double driverRating;
  final String vehicleName;
  final int seatsBooked;
  final int totalFare;
  final TripStatus status;
  final bool isPartialMatch;

  factory TripsModel.fromJson(Map<String, dynamic> json) {
    final model = _Helper();
    return TripsModel(
      id: model.safeString(json['id']),
      fromCity: model.safeString(json['from_city']),
      toCity: model.safeString(json['to_city']),
      pickupPoint: model.safeString(json['pickup_point']),
      dropPoint: model.safeString(json['drop_point']),
      dateLabel: model.safeString(json['date_label']),
      departureTime: model.safeString(json['departure_time']),
      arrivalTime: model.safeString(json['arrival_time']),
      driverName: model.safeString(json['driver_name']),
      driverRating: model.safeDouble(json['driver_rating'], defaultValue: 4.5),
      vehicleName: model.safeString(json['vehicle_name']),
      seatsBooked: model.safeInt(json['seats_booked'], defaultValue: 1),
      totalFare: model.safeInt(json['total_fare']),
      status: TripStatus.upcoming,
      isPartialMatch: model.safeBool(json['is_partial_match']),
    );
  }
}

class _Helper extends BaseDataModel {}
