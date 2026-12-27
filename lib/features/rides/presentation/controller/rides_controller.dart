import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';

class RidesController extends BaseController {
  RidesController({
    required this.repo,
    this.tripsRepo,
  });

  final RidesRepo repo;
  final TripsRepo? tripsRepo;

  final fromCtrl = AppTextFieldController();
  final toCtrl = AppTextFieldController();

  final RxInt selectedTab = 0.obs; // 0: Booked, 1: Published
  final RxInt passengerCount = 1.obs;
  final RxString selectedDate = 'Today'.obs;
  final RxString sortBy = 'earliest'.obs;

  final RxList<RidesModel> availableRides = <RidesModel>[].obs;
  final RxList<RidesModel> myPublishedRides = <RidesModel>[].obs;
  final RxList<TripsModel> bookedRides = <TripsModel>[].obs;
  final Rxn<RidesModel> selectedRideDetails = Rxn<RidesModel>();

  final RxBool isLoadingBooked = false.obs;
  final RxBool isLoadingPublished = false.obs;
  final RxString bookedError = ''.obs;
  final RxString publishedError = ''.obs;
  final RxString processingRequestId = ''.obs;
  final RxString errorMessage = ''.obs;

  List<TripsModel> get upcomingBookedRides =>
      bookedRides.where((b) => b.status == TripStatus.upcoming).toList();

  List<TripsModel> get pastBookedRides =>
      bookedRides.where((b) => b.status != TripStatus.upcoming).toList();

  int get upcomingCount => upcomingBookedRides.length;

  @override
  void onInit() {
    super.onInit();
    // Defer initial API fetches until after IndexedStack finishes building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (session.isLoggedIn) {
        loadYourRides();
      }
    });
  }

  @override
  void onClose() {
    fromCtrl.dispose();
    toCtrl.dispose();
    super.onClose();
  }

  void selectTab(int index) {
    selectedTab.value = index;
  }

  Future<void> loadYourRides() async {
    await Future.wait([
      fetchMyBookings(),
      fetchMyPublishedRides(),
    ]);
  }

  Future<List<TripsModel>> fetchMyBookings() async {
    final repoRef = tripsRepo ??
        (Get.isRegistered<TripsRepo>() ? Get.find<TripsRepo>() : null);
    if (repoRef == null) return <TripsModel>[];

    bookedError.value = '';
    isLoadingBooked.value = true;
    try {
      final items = await repoRef.getMyBookings();
      bookedRides.assignAll(items);
      return items;
    } on Exception catch (e) {
      bookedError.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ getMyBookings error: ${bookedError.value}');
      return <TripsModel>[];
    } finally {
      isLoadingBooked.value = false;
    }
  }

  Future<List<RidesModel>> fetchMyPublishedRides() async {
    publishedError.value = '';
    isLoadingPublished.value = true;
    try {
      final items = await repo.getMyPublishedRides();
      myPublishedRides.assignAll(items);
      return items;
    } on Exception catch (e) {
      publishedError.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ getMyPublishedRides error: ${publishedError.value}');
      return <RidesModel>[];
    } finally {
      isLoadingPublished.value = false;
    }
  }

  Future<void> acceptRequest(
    RidesModel ride,
    RideBookingRequestModel request,
  ) async {
    if (processingRequestId.value.isNotEmpty) return;
    processingRequestId.value = request.id;
    try {
      await repo.acceptBookingRequest(request.id);
      _updateRequestStatus(ride.id, request.id, 'accepted');
      CustomSnackBar.showSuccess(
        message: 'Accepted ${request.passengerName}\'s request.',
      );
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not accept request.',
      );
    } finally {
      processingRequestId.value = '';
    }
  }

  Future<void> declineRequest(
    RidesModel ride,
    RideBookingRequestModel request,
  ) async {
    if (processingRequestId.value.isNotEmpty) return;
    processingRequestId.value = request.id;
    try {
      await repo.declineBookingRequest(request.id);
      _updateRequestStatus(ride.id, request.id, 'declined');
      CustomSnackBar.showWarning(
        message: 'Declined ${request.passengerName}\'s request.',
      );
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not decline request.',
      );
    } finally {
      processingRequestId.value = '';
    }
  }

  void _updateRequestStatus(
    int rideId,
    String requestId,
    String newStatus,
  ) {
    final rideIdx = myPublishedRides.indexWhere((r) => r.id == rideId);
    if (rideIdx == -1) return;
    final ride = myPublishedRides[rideIdx];
    final updatedRequests = ride.bookingRequests
        .map((req) => req.id == requestId ? req.copyWith(status: newStatus) : req)
        .toList();
    myPublishedRides[rideIdx] = ride.copyWith(bookingRequests: updatedRequests);
  }

  Future<RidesModel?> fetchRideDetails(dynamic id) async {
    errorMessage.value = '';
    startLoading();
    try {
      final details = await repo.getRideDetails(id);
      selectedRideDetails.value = details;
      return details;
    } on Exception catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ getRideDetails($id) error: ${errorMessage.value}');
      CustomSnackBar.showError(message: errorMessage.value);
      return null;
    } finally {
      stopLoading();
    }
  }
}
