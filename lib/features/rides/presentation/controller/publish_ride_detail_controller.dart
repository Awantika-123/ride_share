import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';
import 'package:url_launcher/url_launcher.dart';

/// Route-scoped controller for [PublishRideDetailPage].
/// Shows published ride stats (`pending_requests_count`, `confirmed_bookings_count`),
/// refreshes full route/vehicle details via `GET /rides/{id}`, and lets the
/// driver accept or decline booking requests.
class PublishRideDetailController extends BaseController {
  PublishRideDetailController({required this.repo});

  final RidesRepo repo;

  final Rxn<RidesModel> ride = Rxn<RidesModel>();
  final RxBool isRefreshing = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isCancelling = false.obs;
  final RxString processingRequestId = ''.obs;
  final RxString errorMessage = ''.obs;

  dynamic _rideId;

  @override
  void onInit() {
    super.onInit();
    _readArgumentsAndFetch();
  }

  void _readArgumentsAndFetch() {
    final arg = Get.arguments;
    if (arg is RidesModel) {
      ride.value = arg;
      _rideId = arg.id;
      if (arg.id > 0) {
        fetchRideById(arg.id, silent: true);
      }
      return;
    }

    if (arg is Map) {
      final rawRide = arg['ride'];
      if (rawRide is RidesModel) {
        ride.value = rawRide;
      }
      _rideId = arg['rideId'] ?? arg['id'] ?? ride.value?.id;
      if (_rideId != null && _rideId.toString() != '0') {
        fetchRideById(_rideId, silent: ride.value != null);
      } else if (ride.value == null) {
        errorMessage.value = 'Published ride details are unavailable.';
      }
      return;
    }

    if (arg is int || arg is String) {
      _rideId = arg;
      fetchRideById(arg);
      return;
    }

    errorMessage.value = 'Published ride details are unavailable.';
  }

  Future<void> refreshDetails() async {
    final targetId = _rideId ?? ride.value?.id;
    if (targetId == null || targetId.toString() == '0') return;
    await fetchRideById(targetId, silent: ride.value != null);
  }

  Future<void> fetchRideById(dynamic id, {bool silent = false}) async {
    if (!silent) errorMessage.value = '';
    isRefreshing.value = true;
    try {
      final previous = ride.value;
      final fresh = await repo.getRideDetails(id);

      // Preserve list-endpoint counters/requests when detail API omits them.
      final merged = fresh.copyWith(
        bookingRequests:
            fresh.bookingRequests.isNotEmpty
                ? fresh.bookingRequests
                : previous?.bookingRequests,
        pendingRequestsCount:
            fresh.pendingRequestsCount > 0 || previous == null
                ? fresh.pendingRequestsCount
                : previous.pendingRequestsCount,
        confirmedBookingsCount:
            fresh.confirmedBookingsCount > 0 || previous == null
                ? fresh.confirmedBookingsCount
                : previous.confirmedBookingsCount,
      );
      ride.value = merged;
      errorMessage.value = '';
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ Could not fetch published ride details: $msg');
      if (!silent || ride.value == null) {
        errorMessage.value = msg;
      } else {
        CustomSnackBar.showWarning(message: msg);
      }
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> acceptRequest(RideBookingRequestModel request) async {
    final current = ride.value;
    if (current == null || processingRequestId.value.isNotEmpty) return;

    processingRequestId.value = request.id;
    try {
      await repo.acceptBookingRequest(request.id);
      _applyRequestStatus(request.id, 'accepted');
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

  Future<void> declineRequest(RideBookingRequestModel request) async {
    final current = ride.value;
    if (current == null || processingRequestId.value.isNotEmpty) return;

    processingRequestId.value = request.id;
    try {
      await repo.declineBookingRequest(request.id);
      _applyRequestStatus(request.id, 'declined');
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

  void _applyRequestStatus(String requestId, String newStatus) {
    final current = ride.value;
    if (current == null) return;

    final updatedRequests = current.bookingRequests
        .map(
          (req) => req.id == requestId ? req.copyWith(status: newStatus) : req,
        )
        .toList();
    final pendingDelta = current.pendingRequestsCount > 0 ? -1 : 0;
    final confirmedDelta = newStatus == 'accepted' ? 1 : 0;

    final updated = current.copyWith(
      bookingRequests: updatedRequests,
      pendingRequestsCount: current.pendingRequestsCount + pendingDelta,
      confirmedBookingsCount: current.confirmedBookingsCount + confirmedDelta,
    );
    ride.value = updated;

    if (Get.isRegistered<RidesController>()) {
      final ridesCtrl = Get.find<RidesController>();
      final idx = ridesCtrl.myPublishedRides.indexWhere(
        (r) => r.id == current.id,
      );
      if (idx != -1) {
        ridesCtrl.myPublishedRides[idx] = updated;
      }
    }
  }

  Future<void> shareRide() async {
    final r = ride.value;
    if (r == null) return;
    final parts = <String>[
      r.routeTitle,
      if (r.headerSubtitle.isNotEmpty) r.headerSubtitle,
      if (r.departureTimeLabel.isNotEmpty) r.departureTimeLabel,
      '${r.priceLabel}/seat',
      r.seatsLabel,
    ];
    await Clipboard.setData(ClipboardData(text: parts.join(' • ')));
    CustomSnackBar.showSuccess(message: 'Published ride details copied.');
  }

  Future<void> openInGoogleMaps() async {
    final r = ride.value;
    if (r == null) return;

    final originParam = r.origin.hasCoordinates
        ? '${r.origin.lat},${r.origin.lng}'
        : r.origin.city;
    final destParam = r.destination.hasCoordinates
        ? '${r.destination.lat},${r.destination.lng}'
        : r.destination.city;

    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=${Uri.encodeComponent(originParam)}&destination=${Uri.encodeComponent(destParam)}&travelmode=driving',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      CustomSnackBar.showWarning(message: 'Could not open Google Maps.');
    }
  }

  Future<bool> updateRideDetails(Map<String, dynamic> payload) async {
    final current = ride.value;
    if (current == null || isUpdating.value) return false;
    isUpdating.value = true;
    try {
      final updated = await repo.updateRide(current.id, payload);
      ride.value = updated.copyWith(
        bookingRequests: current.bookingRequests,
        pendingRequestsCount: current.pendingRequestsCount,
        confirmedBookingsCount: current.confirmedBookingsCount,
      );
      if (Get.isRegistered<RidesController>()) {
        final ridesCtrl = Get.find<RidesController>();
        final idx = ridesCtrl.myPublishedRides.indexWhere(
          (r) => r.id == current.id,
        );
        if (idx != -1) ridesCtrl.myPublishedRides[idx] = ride.value!;
      }
      CustomSnackBar.showSuccess(message: 'Ride updated successfully.');
      return true;
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not update ride.',
      );
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  Future<bool> cancelPublishedRide({String? reason}) async {
    final current = ride.value;
    if (current == null || isCancelling.value) return false;
    isCancelling.value = true;
    try {
      await repo.deleteRide(current.id, reason: reason);
      if (Get.isRegistered<RidesController>()) {
        Get.find<RidesController>().myPublishedRides.removeWhere(
          (r) => r.id == current.id,
        );
      }
      CustomSnackBar.showWarning(message: 'Published ride cancelled.');
      Get.back();
      return true;
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not cancel ride.',
      );
      return false;
    } finally {
      isCancelling.value = false;
    }
  }
}
