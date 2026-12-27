import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';

class TripsController extends BaseController {
  TripsController({required this.repo});

  final TripsRepo repo;

  final selectedFilterIndex = 0.obs;
  final allTrips = <TripsModel>[].obs;
  final recentSearches = <Map<String, dynamic>>[].obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (session.isLoggedIn) {
      fetchMyBookings();
      fetchRecentSearches();
    }
  }

  Future<void> fetchRecentSearches() async {
    try {
      final items = await repo.getRecentSearches();
      recentSearches.assignAll(items);
    } on Exception catch (e) {
      printMessage('⚠️ getRecentSearches error: $e');
    }
  }

  void selectFilter(int index) {
    selectedFilterIndex.value = index;
  }

  List<TripsModel> get filteredTrips {
    switch (selectedFilterIndex.value) {
      case 0:
        return allTrips.where((t) => t.status == TripStatus.upcoming).toList();
      case 1:
        return allTrips.where((t) => t.status == TripStatus.completed).toList();
      case 2:
        return allTrips.where((t) => t.status == TripStatus.cancelled).toList();
      default:
        return allTrips;
    }
  }

  Future<List<TripsModel>> fetchMyBookings() async {
    errorMessage.value = '';
    startLoading();
    try {
      final items = await repo.getMyBookings();
      allTrips.assignAll(items);
      return items;
    } on Exception catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ getMyBookings error: ${errorMessage.value}');
      CustomSnackBar.showError(message: errorMessage.value);
      return <TripsModel>[];
    } finally {
      stopLoading();
    }
  }

  Future<TripsModel?> createBooking({
    required dynamic rideId,
    required String pickupName,
    required double pickupLat,
    required double pickupLng,
    required String dropName,
    required double dropLat,
    required double dropLng,
    required int seatsBooked,
  }) async {
    errorMessage.value = '';
    startLoading();
    try {
      final booking = await repo.createBooking(
        rideId: rideId,
        pickupName: pickupName,
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        dropName: dropName,
        dropLat: dropLat,
        dropLng: dropLng,
        seatsBooked: seatsBooked,
      );
      allTrips.insert(0, booking);
      CustomSnackBar.showSuccess(
        message: 'Booking created successfully!',
      );
      return booking;
    } on Exception catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ createBooking error: ${errorMessage.value}');
      CustomSnackBar.showError(message: errorMessage.value);
      return null;
    } finally {
      stopLoading();
    }
  }

  Future<void> cancelTrip(TripsModel trip, {String? reason}) async {
    errorMessage.value = '';
    startLoading();
    try {
      await repo.cancelBooking(trip.id, reason: reason);
      final idx = allTrips.indexWhere((t) => t.id == trip.id);
      if (idx != -1) {
        allTrips[idx] = trip.copyWith(
          rawStatus: 'cancelled',
          status: TripStatus.cancelled,
        );
      }
      Get.back();
      CustomSnackBar.showWarning(
        message: 'Booking ${trip.codeLabel} cancelled.',
      );
    } on Exception catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(message: errorMessage.value);
    } finally {
      stopLoading();
    }
  }
}
