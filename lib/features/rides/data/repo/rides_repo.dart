import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';

abstract class RidesRepo extends BaseRepository {
  Future<RidesSearchResponse> searchRides({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
    int passengers = 1,
    String? date,
    String? sort,
    int page = 1,
  });

  Future<RidesModel> getRideDetails(dynamic id);

  Future<List<RidesModel>> getMyPublishedRides();

  Future<void> acceptBookingRequest(dynamic bookingId);

  Future<void> declineBookingRequest(dynamic bookingId, {String? reason});
}

class RidesRepoImpl implements RidesRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<RidesSearchResponse> searchRides({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
    int passengers = 1,
    String? date,
    String? sort,
    int page = 1,
  }) async {
    final response = await api.get(
      ApiConstants.searchRides,
      queryParameters: <String, dynamic>{
        'origin_lat': originLat,
        'origin_lng': originLng,
        'destination_lat': destinationLat,
        'destination_lng': destinationLng,
        'passengers': passengers,
        'page': page,
        if (date != null && date.isNotEmpty) 'date': date,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
      },
      isUserRequired: false,
    );

    if (!response.status) {
      throw Exception(response.message);
    }

    if (response.data is! Map) {
      throw Exception('Invalid rides response format.');
    }

    return RidesSearchResponse.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<RidesModel> getRideDetails(dynamic id) async {
    final response = await api.get(
      ApiConstants.rideDetails(id),
      isUserRequired: false,
    );

    if (!response.status) {
      throw Exception(response.message);
    }

    if (response.data is! Map) {
      throw Exception('Invalid ride details response format.');
    }

    final map = Map<String, dynamic>.from(response.data as Map);
    final rideMap = map['ride'] is Map
        ? Map<String, dynamic>.from(map['ride'] as Map)
        : map;
    return RidesModel.fromJson(rideMap);
  }

  @override
  Future<List<RidesModel>> getMyPublishedRides() async {
    final response = await api.get(ApiConstants.myRides, isUserRequired: true);

    if (!response.status) {
      throw Exception(response.message);
    }

    if (response.data is Map) {
      return RidesSearchResponse.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      ).items;
    }

    if (response.data is List) {
      return (response.data as List)
          .whereType<Map>()
          .map((e) => RidesModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    throw Exception('Invalid published rides response format.');
  }

  @override
  Future<void> acceptBookingRequest(dynamic bookingId) async {
    final response = await api.post(
      ApiConstants.bookingAccept(bookingId),
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(response.message);
    }
  }

  @override
  Future<void> declineBookingRequest(
    dynamic bookingId, {
    String? reason,
  }) async {
    final response = await api.post(
      ApiConstants.bookingDecline(bookingId),
      req: reason != null && reason.isNotEmpty
          ? <String, dynamic>{'reason': reason}
          : <String, dynamic>{},
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to decline booking request.',
      );
    }
  }
}
