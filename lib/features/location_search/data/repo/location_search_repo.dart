import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/location_search/data/model/location_item.dart';

abstract class LocationSearchRepo extends BaseRepository {
  /// Fetches autocomplete locations for [query].
  /// Throws an [Exception] if the request fails or returns an invalid payload.
  Future<List<LocationItem>> autocompleteLocations(
    String query, {
    int limit = 10,
  });
}

class LocationSearchRepoImpl implements LocationSearchRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<List<LocationItem>> autocompleteLocations(
    String query, {
    int limit = 10,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return <LocationItem>[];

    final response = await api.get(
      ApiConstants.locationAutocomplete,
      queryParameters: <String, dynamic>{
        'query': trimmed,
        'limit': limit,
      },
      isUserRequired: false,
    );

    if (response.status == false) {
      throw Exception(response.message);
    }

    final rawItems = _extractItems(response.data);
    if (rawItems is! List) {
      throw Exception('Invalid location response format.');
    }

    return rawItems
        .whereType<Map>()
        .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e)))
        .where((item) => item.city.isNotEmpty || item.name.isNotEmpty)
        .toList();
  }

  dynamic _extractItems(dynamic data) {
    if (data is Map && data.containsKey('items')) return data['items'];
    if (data is List) return data;
    return null;
  }
}
