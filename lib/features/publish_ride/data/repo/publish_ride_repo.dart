import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/publish_ride/data/model/publish_ride_model.dart';

abstract class PublishRideRepo extends BaseRepository {
  Future<PublishRideModel> publishRide(PublishRideRequest request);

  Future<int?> getPriceSuggestion({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  });
}

class PublishRideRepoImpl implements PublishRideRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<PublishRideModel> publishRide(PublishRideRequest request) async {
    final response = await api.post(
      ApiConstants.rides,
      req: request.toJson(),
      isUserRequired: true,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to publish ride.',
      );
    }

    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      final rideMap = map['ride'] is Map
          ? Map<String, dynamic>.from(map['ride'] as Map)
          : map;
      return PublishRideModel.fromJson(rideMap);
    }

    return PublishRideModel(
      fromCity: request.originCity,
      toCity: request.destinationCity,
      departureAt: request.departureAt,
      totalSeats: request.totalSeats,
      availableSeats: request.totalSeats,
      pricePerSeat: request.pricePerSeat,
    );
  }

  @override
  Future<int?> getPriceSuggestion({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    final response = await api.get(
      ApiConstants.ridePriceSuggestion,
      queryParameters: <String, dynamic>{
        'origin_lat': originLat,
        'origin_lng': originLng,
        'destination_lat': destinationLat,
        'destination_lng': destinationLng,
      },
      isUserRequired: true,
    );
    if (!response.status || response.data is! Map) return null;
    final map = Map<String, dynamic>.from(response.data as Map);
    final raw =
        map['suggested_price'] ?? map['price_per_seat'] ?? map['price'];
    return int.tryParse(raw?.toString() ?? '');
  }
}
