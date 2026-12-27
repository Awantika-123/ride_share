import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/publish_ride/data/model/publish_ride_model.dart';

abstract class PublishRideRepo extends BaseRepository {
  Future<PublishRideModel> publishRide(PublishRideRequest request);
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
}
