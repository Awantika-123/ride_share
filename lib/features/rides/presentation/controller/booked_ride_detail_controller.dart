import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/chats/data/repo/chats_repo.dart';
import 'package:rides_sharing/features/chats/presentation/controller/chats_controller.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';
import 'package:url_launcher/url_launcher.dart';

/// Route-scoped controller for [BookedRideDetailPage].
/// Displays booking summary (when navigated from `TripsModel`) and refreshes
/// full ride details including `route_points`, `stops`, `driver`, `vehicle`,
/// and `driver_reviews` via `GET /rides/{id}`.
class BookedRideDetailController extends BaseController {
  BookedRideDetailController({
    required this.repo,
    required this.chatsRepo,
    required this.tripsRepo,
  });

  final RidesRepo repo;
  final ChatsRepo chatsRepo;
  final TripsRepo tripsRepo;

  final Rxn<TripsModel> booking = Rxn<TripsModel>();
  final Rxn<RidesModel> ride = Rxn<RidesModel>();
  final RxBool isRefreshing = false.obs;
  final RxBool isOpeningChat = false.obs;
  final RxBool isCancelling = false.obs;
  final RxBool isRating = false.obs;
  final RxString errorMessage = ''.obs;

  dynamic _rideId;

  bool get hasBooking => booking.value != null;

  @override
  void onInit() {
    super.onInit();
    _readArgumentsAndFetch();
  }

  void _readArgumentsAndFetch() {
    final arg = Get.arguments;

    if (arg is TripsModel) {
      booking.value = arg;
      final resolved = arg.resolvedRide;
      if (resolved != null) {
        ride.value = resolved;
      }
      _rideId = arg.rideId > 0 ? arg.rideId : resolved?.id;
      if (_rideId != null && _rideId.toString() != '0') {
        fetchRideById(_rideId, silent: resolved != null);
      } else if (resolved == null) {
        errorMessage.value = 'Ride ID is missing for this booking.';
      }
      return;
    }

    if (arg is RidesModel) {
      ride.value = arg;
      _rideId = arg.id;
      if (arg.id > 0) {
        fetchRideById(arg.id, silent: true);
      }
      return;
    }

    if (arg is Map) {
      final rawBooking = arg['booking'];
      final rawRide = arg['ride'];
      if (rawBooking is TripsModel) {
        booking.value = rawBooking;
      }
      if (rawRide is RidesModel) {
        ride.value = rawRide;
      } else if (booking.value?.resolvedRide != null) {
        ride.value = booking.value!.resolvedRide;
      }
      _rideId =
          arg['rideId'] ??
          arg['id'] ??
          booking.value?.rideId ??
          ride.value?.id;
      if (_rideId != null && _rideId.toString() != '0') {
        fetchRideById(_rideId, silent: ride.value != null);
      } else if (ride.value == null) {
        errorMessage.value = 'Ride details are unavailable.';
      }
      return;
    }

    if (arg is int || arg is String) {
      _rideId = arg;
      fetchRideById(arg);
      return;
    }

    errorMessage.value = 'Ride details are unavailable.';
  }

  Future<void> refreshDetails() async {
    final targetId = _rideId ?? booking.value?.rideId ?? ride.value?.id;
    if (targetId == null || targetId.toString() == '0') return;
    await fetchRideById(targetId, silent: ride.value != null);
  }

  Future<void> fetchRideById(dynamic id, {bool silent = false}) async {
    if (!silent) errorMessage.value = '';
    isRefreshing.value = true;
    try {
      final fresh = await repo.getRideDetails(id);
      final bDriver = booking.value?.driver;
      ride.value = fresh.driver.id == 0 && bDriver != null && bDriver.id != 0
          ? fresh.copyWith(driver: bDriver)
          : fresh;
      errorMessage.value = '';
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ Could not fetch booked ride details: $msg');
      if (!silent || ride.value == null) {
        errorMessage.value = msg;
      } else {
        CustomSnackBar.showWarning(message: msg);
      }
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> copyBookingCode() async {
    final code = booking.value?.bookingCode ?? '';
    if (code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    CustomSnackBar.showSuccess(message: 'Booking code copied.');
  }

  Future<void> shareRide() async {
    final r = ride.value;
    if (r == null) return;
    final b = booking.value;
    final parts = <String>[
      r.routeTitle,
      if (r.headerSubtitle.isNotEmpty) r.headerSubtitle,
      if (r.departureTimeLabel.isNotEmpty) r.departureTimeLabel,
      if (b != null && b.bookingCode.isNotEmpty) 'Booking #${b.bookingCode}',
    ];
    await Clipboard.setData(ClipboardData(text: parts.join(' • ')));
    CustomSnackBar.showSuccess(message: 'Ride details copied to clipboard.');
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

  Future<void> openChatWithDriver() async {
    if (isOpeningChat.value) return;

    final r = ride.value;
    final b = booking.value;
    final rideId = (r != null && r.id > 0) ? r.id : (b?.rideId ?? 0);
    final driver = (r != null && r.driver.id > 0) ? r.driver : b?.driver;
    final recipientId = driver?.id ?? 0;

    if (rideId <= 0 || recipientId <= 0) {
      CustomSnackBar.showWarning(
        message: 'Driver details are unavailable for chat.',
      );
      return;
    }

    isOpeningChat.value = true;
    try {
      final started = await chatsRepo.startChat(
        rideId: rideId,
        recipientId: recipientId,
      );

      final enriched = started.copyWith(
        rideId: started.hasRideId ? started.rideId : rideId,
        participantId: started.participantId ?? recipientId,
        userName: started.userName.isNotEmpty && started.userName != 'Traveller'
            ? started.userName
            : (driver?.displayName ?? started.userName),
        routeTitle: started.routeTitle.isNotEmpty
            ? started.routeTitle
            : (r?.routeTitle ?? b?.routeTitle ?? ''),
        seatLabel: started.seatLabel.isNotEmpty
            ? started.seatLabel
            : (b?.seatsLabel ?? ''),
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
      isOpeningChat.value = false;
    }
  }

  Future<bool> cancelBooking({String? reason}) async {
    final b = booking.value;
    if (b == null || isCancelling.value) return false;
    isCancelling.value = true;
    try {
      await tripsRepo.cancelBooking(b.id, reason: reason);
      final updated = b.copyWith(
        rawStatus: 'cancelled',
        status: TripStatus.cancelled,
      );
      booking.value = updated;
      if (Get.isRegistered<RidesController>()) {
        final ridesCtrl = Get.find<RidesController>();
        final idx = ridesCtrl.bookedRides.indexWhere((t) => t.id == b.id);
        if (idx != -1) ridesCtrl.bookedRides[idx] = updated;
      }
      CustomSnackBar.showWarning(
        message: 'Booking ${b.codeLabel} cancelled.',
      );
      return true;
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not cancel booking.',
      );
      return false;
    } finally {
      isCancelling.value = false;
    }
  }

  Future<bool> rateBooking({required int rating, String? comment}) async {
    final b = booking.value;
    if (b == null || isRating.value) return false;
    isRating.value = true;
    try {
      await tripsRepo.rateBooking(b.id, rating: rating, comment: comment);
      CustomSnackBar.showSuccess(message: 'Thanks for rating your ride!');
      return true;
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Could not submit rating.',
      );
      return false;
    } finally {
      isRating.value = false;
    }
  }
}
