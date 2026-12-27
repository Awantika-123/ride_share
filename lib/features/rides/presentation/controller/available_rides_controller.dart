import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/widgets/rides_filter_sheet.dart';

/// Route-scoped controller for [AvailableRidesPage].
/// Calls `GET /rides/search` using coordinates passed via `Get.arguments`.
class AvailableRidesController extends BaseController {
  AvailableRidesController({required this.repo});

  final RidesRepo repo;

  final RxString fromCity = ''.obs;
  final RxString toCity = ''.obs;
  final RxString apiDate = ''.obs;
  final RxString dateLabel = ''.obs;
  final RxInt seats = 1.obs;

  final RxnDouble originLat = RxnDouble();
  final RxnDouble originLng = RxnDouble();
  final RxnDouble destinationLat = RxnDouble();
  final RxnDouble destinationLng = RxnDouble();

  final Rx<RidesFilterState> filterState = const RidesFilterState().obs;
  final RxList<RidesModel> rides = <RidesModel>[].obs;
  final Rx<RidePaginationModel> pagination = RidePaginationModel().obs;
  final RxString errorMessage = ''.obs;

  String get sortBy => filterState.value.sortBy;
  bool get multiSeatOnly => filterState.value.minSeats >= 2;
  int get activeFilterCount => filterState.value.activeFilterCount;

  List<RidesModel> get filteredRides {
    final f = filterState.value;
    final list = rides.where((r) {
      if (r.availableSeats < f.minSeats) return false;
      if (f.maxPrice < RidesFilterState.maxPriceLimit &&
          r.displayPrice > f.maxPrice) {
        return false;
      }
      if (f.verifiedOnly && !r.isVerified) return false;
      if (f.directOnly && !r.isDirect) return false;
      if (!_matchesTimeWindow(r.departureHour24, f.departureWindow)) {
        return false;
      }
      if (f.selectedAmenities.isNotEmpty &&
          !r.vehicle.matchesAmenities(f.selectedAmenities)) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (f.sortBy) {
        case 'price_low':
          return a.displayPrice.compareTo(b.displayPrice);
        case 'rating_high':
          return b.driverRating.compareTo(a.driverRating);
        case 'seats_high':
          return b.availableSeats.compareTo(a.availableSeats);
        case 'earliest':
        default:
          final aTime = a.departureAt ?? DateTime(9999);
          final bTime = b.departureAt ?? DateTime(9999);
          return aTime.compareTo(bTime);
      }
    });
    return list;
  }

  bool _matchesTimeWindow(int hour, String window) {
    if (window == 'any' || hour < 0) return true;
    switch (window) {
      case 'before_6':
        return hour < 6;
      case 'morning':
        return hour >= 6 && hour < 12;
      case 'afternoon':
        return hour >= 12 && hour < 18;
      case 'evening':
        return hour >= 18;
      default:
        return true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _readArguments();
    fetchRides();
  }

  void _readArguments() {
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    fromCity.value = (args['from'] as String?)?.trim() ?? '';
    toCity.value = (args['to'] as String?)?.trim() ?? '';
    apiDate.value = (args['date'] as String?)?.trim() ?? '';
    dateLabel.value = (args['date_label'] as String?)?.trim() ?? apiDate.value;
    seats.value = (args['seats'] as int?) ?? 1;

    double? parseCoord(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

    originLat.value = parseCoord(args['origin_lat']);
    originLng.value = parseCoord(args['origin_lng']);
    destinationLat.value = parseCoord(args['destination_lat']);
    destinationLng.value = parseCoord(args['destination_lng']);
  }

  void setSort(String value) {
    if (filterState.value.sortBy == value) return;
    filterState.value = filterState.value.copyWith(sortBy: value);
  }

  void toggleMultiSeatOnly() {
    filterState.value = filterState.value.copyWith(
      minSeats: multiSeatOnly ? 1 : 2,
    );
  }

  void resetFilters() {
    filterState.value = const RidesFilterState();
  }

  void openFilterSheet(BuildContext context) {
    RidesFilterSheet.show(
      context,
      initial: filterState.value,
      onApply: (updated) {
        filterState.value = updated;
      },
    );
  }

  Future<void> fetchRides() async {
    if (originLat.value == null ||
        originLng.value == null ||
        destinationLat.value == null ||
        destinationLng.value == null) {
      rides.clear();
      errorMessage.value =
          'Pickup or destination coordinates are missing. Please search again.';
      return;
    }

    errorMessage.value = '';
    startLoading();

    try {
      final result = await repo.searchRides(
        originLat: originLat.value!,
        originLng: originLng.value!,
        destinationLat: destinationLat.value!,
        destinationLng: destinationLng.value!,
        passengers: seats.value,
        date: apiDate.value.isNotEmpty ? apiDate.value : null,
        sort: filterState.value.sortBy,
      );
      rides.assignAll(result.items);
      pagination.value = result.pagination;
    } on Exception catch (e) {
      rides.clear();
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ AvailableRides fetch error: ${errorMessage.value}');
    } finally {
      stopLoading();
    }
  }
}
