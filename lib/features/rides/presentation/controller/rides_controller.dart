import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/features/chats/data/repo/chats_repo.dart';
import 'package:rides_sharing/features/chats/presentation/controller/chats_controller.dart';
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
  final RxInt openingChatBookingId = 0.obs;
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

  Future<void> openChatForBooking(TripsModel trip) async {
    if (openingChatBookingId.value != 0) return;

    final rideId = trip.rideId > 0 ? trip.rideId : (trip.resolvedRide?.id ?? 0);
    final driver = trip.driver.id > 0 ? trip.driver : trip.resolvedRide?.driver;
    final recipientId = driver?.id ?? 0;

    if (rideId <= 0 || recipientId <= 0) {
      CustomSnackBar.showWarning(
        message: 'Driver details are unavailable for chat.',
      );
      return;
    }

    openingChatBookingId.value = trip.id;
    try {
      if (!Get.isRegistered<ChatsRepo>()) {
        Get.lazyPut<ChatsRepo>(() => ChatsRepoImpl(), fenix: true);
      }
      final started = await Get.find<ChatsRepo>().startChat(
        rideId: rideId,
        recipientId: recipientId,
      );

      final enriched = started.copyWith(
        rideId: started.hasRideId ? started.rideId : rideId,
        bookingId: started.bookingId ?? (trip.id > 0 ? trip.id : null),
        participantId: started.participantId ?? recipientId,
        userName: started.userName.isNotEmpty && started.userName != 'Traveller'
            ? started.userName
            : (driver?.displayName ?? started.userName),
        routeTitle: started.routeTitle.isNotEmpty
            ? started.routeTitle
            : trip.routeTitle,
        seatLabel: started.seatLabel.isNotEmpty
            ? started.seatLabel
            : trip.seatsLabel,
        avatarUrl: started.hasNetworkAvatar
            ? started.avatarUrl
            : driver?.resolvedAvatarUrl,
        roleLabel: started.roleLabel.isNotEmpty
            ? started.roleLabel
            : (driver?.verificationLabel ?? 'Driver'),
        isVerified: started.isVerified || (driver?.isApprovedDriver ?? false),
      );

      if (Get.isRegistered<ChatsController>()) {
        final chatsCtrl = Get.find<ChatsController>();
        final idx = chatsCtrl.conversations.indexWhere(
          (c) => c.id == enriched.id,
        );
        if (idx == -1) {
          chatsCtrl.conversations.insert(0, enriched);
        } else {
          chatsCtrl.conversations[idx] = enriched;
        }
      }

      await Get.toNamed(AppRoutes.chats, arguments: enriched);
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not open chat with driver.',
      );
    } finally {
      openingChatBookingId.value = 0;
    }
  }
}
