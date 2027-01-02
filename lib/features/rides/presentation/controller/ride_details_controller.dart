import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';
import 'package:url_launcher/url_launcher.dart';

/// Route-scoped controller for [RideDetailsPage].
/// Handles API refresh (`GET /rides/{id}`), map stop coordinates, seat picker,
/// booking creation (`POST /bookings`), sharing, and chat navigation.
class RideDetailsController extends BaseController {
  RideDetailsController({required this.repo});

  final RidesRepo repo;

  final Rxn<RidesModel> ride = Rxn<RidesModel>();
  final RxInt seatsToBook = 1.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isBooking = false.obs;
  final RxString errorMessage = ''.obs;

  int get totalFare => seatsToBook.value * (ride.value?.displayPrice ?? 0);

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is RidesModel) {
      ride.value = arg;
      if (arg.id > 0) fetchRideById(arg.id, silent: true);
    } else if (arg is Map && arg['id'] != null) {
      fetchRideById(arg['id']);
    } else if (arg is int || arg is String) {
      fetchRideById(arg);
    } else {
      errorMessage.value = 'Ride details are unavailable.';
    }
  }

  Future<void> fetchRideById(dynamic id, {bool silent = false}) async {
    if (!silent) errorMessage.value = '';
    isRefreshing.value = true;
    try {
      final fresh = await repo.getRideDetails(id);
      ride.value = fresh;
      if (seatsToBook.value > fresh.availableSeats &&
          fresh.availableSeats > 0) {
        seatsToBook.value = fresh.availableSeats;
      }
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ Could not fetch ride details: $msg');
      if (!silent) errorMessage.value = msg;
    } finally {
      isRefreshing.value = false;
    }
  }

  void incrementSeats() {
    final maxSeats = ride.value?.availableSeats ?? 1;
    if (seatsToBook.value < maxSeats) {
      seatsToBook.value++;
    }
  }

  void decrementSeats() {
    if (seatsToBook.value > 1) {
      seatsToBook.value--;
    }
  }

  Future<void> shareRide() async {
    final r = ride.value;
    if (r == null) return;
    final text =
        '${r.routeTitle} • ${r.departureTimeLabel} • ${r.priceLabel}/seat on Pushpak Cabs';
    await Clipboard.setData(ClipboardData(text: text));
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

  void openChatWithDriver() {
    if (Get.isRegistered<MainController>()) {
      Get.until(
        (route) => route.settings.name == AppRoutes.main || route.isFirst,
      );
      Get.find<MainController>().goToInbox();
    } else {
      Get.toNamed(AppRoutes.chats);
    }
  }

  Future<void> requestBooking() async {
    final r = ride.value;
    if (r == null || isBooking.value) return;

    if (!r.origin.hasCoordinates || !r.destination.hasCoordinates) {
      CustomSnackBar.showWarning(
        message: 'Pickup or drop coordinates are missing for this ride.',
      );
      return;
    }

    isBooking.value = true;
    try {
      await Get.find<TripsRepo>().createBooking(
        rideId: r.id,
        pickupName: r.origin.name,
        pickupLat: r.origin.lat!,
        pickupLng: r.origin.lng!,
        dropName: r.destination.name,
        dropLat: r.destination.lat!,
        dropLng: r.destination.lng!,
        seatsBooked: seatsToBook.value,
      );

      CustomSnackBar.showSuccess(
        message:
            'Requested ${seatsToBook.value} ${seatsToBook.value == 1 ? 'seat' : 'seats'} with ${r.driver.displayName}!',
      );

      if (Get.isRegistered<MainController>()) {
        Get.until(
          (route) => route.settings.name == AppRoutes.main || route.isFirst,
        );
        Get.find<MainController>().goToYourRides();
      }
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Booking request failed.',
      );
    } finally {
      isBooking.value = false;
    }
  }
}
