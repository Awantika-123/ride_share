import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';

abstract class TripsRepo extends BaseRepository {
  Future<TripsModel> createBooking({
    required dynamic rideId,
    required String pickupName,
    required double pickupLat,
    required double pickupLng,
    required String dropName,
    required double dropLat,
    required double dropLng,
    required int seatsBooked,
  });

  Future<List<TripsModel>> getMyBookings();

  Future<void> cancelBooking(dynamic bookingId, {String? reason});

  Future<void> rateBooking(
    dynamic bookingId, {
    required int rating,
    String? comment,
  });

  Future<List<Map<String, dynamic>>> getRecentSearches();
}

class TripsRepoImpl implements TripsRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<TripsModel> createBooking({
    required dynamic rideId,
    required String pickupName,
    required double pickupLat,
    required double pickupLng,
    required String dropName,
    required double dropLat,
    required double dropLng,
    required int seatsBooked,
  }) async {
    final response = await api.post(
      ApiConstants.bookings,
      req: <String, dynamic>{
        'ride_id': rideId,
        'pickup_name': pickupName,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'drop_name': dropName,
        'drop_lat': dropLat,
        'drop_lng': dropLng,
        'seats_booked': seatsBooked,
      },
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to create booking.',
      );
    }

    if (response.data is! Map) {
      throw Exception('Invalid booking response format.');
    }

    final map = Map<String, dynamic>.from(response.data as Map);
    final bookingMap = map['booking'] is Map
        ? Map<String, dynamic>.from(map['booking'] as Map)
        : map;
    return TripsModel.fromJson(bookingMap);
  }

  @override
  Future<List<TripsModel>> getMyBookings() async {
    final response = await api.get(
      ApiConstants.myBookings,
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch bookings.',
      );
    }

    final raw = response.data;
    if (raw is Map) {
      return BookingsResponse.fromJson(Map<String, dynamic>.from(raw)).items;
    }
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => TripsModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    throw Exception('Invalid bookings response format.');
  }

  @override
  Future<void> cancelBooking(dynamic bookingId, {String? reason}) async {
    final response = await api.post(
      ApiConstants.bookingCancel(bookingId),
      req: reason != null && reason.trim().isNotEmpty
          ? <String, dynamic>{'reason': reason.trim()}
          : <String, dynamic>{},
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to cancel booking.',
      );
    }
  }

  @override
  Future<void> rateBooking(
    dynamic bookingId, {
    required int rating,
    String? comment,
  }) async {
    final response = await api.post(
      ApiConstants.bookingRate(bookingId),
      req: <String, dynamic>{
        'rating': rating,
        if (comment != null && comment.trim().isNotEmpty)
          'comment': comment.trim(),
      },
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to submit rating.',
      );
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentSearches() async {
    final response = await api.get(
      ApiConstants.recentSearches,
      isUserRequired: true,
    );
    if (!response.status) return <Map<String, dynamic>>[];
    final raw = response.data;
    final dynamic items = raw is Map ? (raw['items'] ?? raw['searches']) : raw;
    if (items is! List) return <Map<String, dynamic>>[];
    return items
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
