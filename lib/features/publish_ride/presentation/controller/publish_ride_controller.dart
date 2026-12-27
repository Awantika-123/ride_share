import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/features/location_search/data/model/location_item.dart';
import 'package:rides_sharing/features/location_search/presentation/page/location_search_page.dart';
import 'package:rides_sharing/features/main/presentation/controller/main_controller.dart';
import 'package:rides_sharing/features/profile/data/repo/profile_repo.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/features/publish_ride/data/model/publish_ride_model.dart';
import 'package:rides_sharing/features/publish_ride/data/repo/publish_ride_repo.dart';
import 'package:rides_sharing/features/rides/presentation/controller/rides_controller.dart';

class PublishRideController extends BaseController {
  PublishRideController({
    required this.repo,
    required this.profileRepo,
  });

  final PublishRideRepo repo;
  final ProfileRepo profileRepo;

  static const int minPrice = 100;
  static const int maxPrice = 5000;

  final notesCtrl = AppTextFieldController();
  final customPriceCtrl = AppTextFieldController();

  final Rxn<LocationItem> originLocation = Rxn<LocationItem>();
  final Rxn<LocationItem> destinationLocation = Rxn<LocationItem>();
  final RxList<LocationItem> stopovers = <LocationItem>[].obs;

  final Rx<DateTime> departureDate = DateTime.now().obs;
  final Rx<TimeOfDay> departureTime = TimeOfDay.now().obs;

  final RxInt availableSeats = 3.obs;
  final RxInt pricePerSeat = 500.obs;
  final RxBool isPublishing = false.obs;

  final RxnInt selectedVehicleId = RxnInt();
  final RxBool isLoadingVehicles = false.obs;
  final RxString vehiclesError = ''.obs;

  int get minSeats => session.appConfig.value?.minSeats ?? 1;
  int get maxSeats => session.appConfig.value?.maxSeats ?? 6;
  String get currencySymbol =>
      session.appConfig.value?.currencySymbol ?? '₹';

  RxList<UserVehicle> get vehicles => UserProfileState.to.vehicles;

  UserVehicle? get activeVehicle {
    final list = vehicles;
    if (list.isEmpty) return null;
    final id = selectedVehicleId.value;
    if (id != null) {
      final match = list.firstWhereOrNull((v) => v.id == id);
      if (match != null) return match;
    }
    return list.first;
  }

  @override
  void onInit() {
    super.onInit();
    fetchVehicles();
  }

  Future<void> fetchVehicles() async {
    isLoadingVehicles.value = true;
    vehiclesError.value = '';
    try {
      final list = await profileRepo.getVehicles();
      UserProfileState.to.vehicles.assignAll(list);
      UserProfileState.to.vehiclesCount.value = list.length;
      if (list.isEmpty) {
        selectedVehicleId.value = null;
      } else {
        final stillExists =
            selectedVehicleId.value != null &&
            list.any((v) => v.id == selectedVehicleId.value);
        if (!stillExists) {
          final preferred =
              list.firstWhereOrNull((v) => v.isApproved) ?? list.first;
          selectVehicle(preferred);
        }
      }
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      vehiclesError.value =
          msg.isNotEmpty ? msg : 'Could not load your vehicles.';
      printMessage('⚠️ fetchVehicles error: ${vehiclesError.value}');
    } finally {
      isLoadingVehicles.value = false;
    }
  }

  void selectVehicle(UserVehicle vehicle) {
    selectedVehicleId.value = vehicle.id;
    if (vehicle.totalSeats > 0) {
      final allowedMax =
          vehicle.totalSeats < maxSeats ? vehicle.totalSeats : maxSeats;
      if (availableSeats.value > allowedMax && allowedMax >= minSeats) {
        availableSeats.value = allowedMax;
      }
    }
  }

  String get formattedDate {
    final d = departureDate.value;
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
  }

  String get departureAtIso {
    final d = departureDate.value;
    final t = departureTime.value;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute)
        .toUtc()
        .toIso8601String();
  }

  String get formattedTime {
    final t = departureTime.value;
    final hour12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour12.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  void onClose() {
    notesCtrl.dispose();
    customPriceCtrl.dispose();
    super.onClose();
  }

  Future<void> pickLocation({required bool isOrigin}) async {
    final current =
        isOrigin ? originLocation.value : destinationLocation.value;
    final opposite =
        isOrigin ? destinationLocation.value : originLocation.value;

    final selected = await LocationSearchPage.open(
      title: isOrigin ? 'Starting location' : 'Destination',
      hint: isOrigin
          ? 'Search starting city or landmark'
          : 'Search destination city or landmark',
      initialQuery: current?.fullLabel ?? '',
      isOrigin: isOrigin,
      showCurrentLocation: isOrigin,
      oppositeLocation: opposite?.fullLabel,
    );
    if (selected == null) return;
    if (isOrigin) {
      originLocation.value = selected;
    } else {
      destinationLocation.value = selected;
    }
    _fetchSuggestedPrice();
  }

  Future<void> _fetchSuggestedPrice() async {
    final origin = originLocation.value;
    final dest = destinationLocation.value;
    if (origin == null ||
        dest == null ||
        !origin.hasCoordinates ||
        !dest.hasCoordinates) {
      return;
    }
    try {
      final suggested = await repo.getPriceSuggestion(
        originLat: origin.lat!,
        originLng: origin.lng!,
        destinationLat: dest.lat!,
        destinationLng: dest.lng!,
      );
      if (suggested != null && suggested >= minPrice && suggested <= maxPrice) {
        pricePerSeat.value = suggested;
      }
    } on Exception catch (e) {
      printMessage('⚠️ getPriceSuggestion error: $e');
    }
  }

  Future<void> addStopover() async {
    final selected = await LocationSearchPage.open(
      title: 'Add stopover',
      hint: 'Search stopover city or landmark',
      isOrigin: false,
      showCurrentLocation: false,
    );
    if (selected == null) return;
    final exists = stopovers.any(
      (s) => s.city.toLowerCase() == selected.city.toLowerCase(),
    );
    if (!exists) {
      stopovers.add(selected);
    }
  }

  void removeStopover(int index) {
    if (index >= 0 && index < stopovers.length) {
      stopovers.removeAt(index);
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate:
          departureDate.value.isBefore(firstDate) ? firstDate : departureDate.value,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 180)),
      helpText: 'Select departure date',
    );
    if (picked != null) {
      departureDate.value = picked;
    }
  }

  Future<void> pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: departureTime.value,
    );
    if (picked != null) {
      departureTime.value = picked;
    }
  }

  void incrementSeats() {
    if (availableSeats.value < maxSeats) availableSeats.value++;
  }

  void decrementSeats() {
    if (availableSeats.value > minSeats) availableSeats.value--;
  }

  void incrementPrice() {
    if (pricePerSeat.value < maxPrice) pricePerSeat.value += 50;
  }

  void decrementPrice() {
    if (pricePerSeat.value > minPrice) pricePerSeat.value -= 50;
  }

  void prepareCustomPriceInput() {
    final text = '${pricePerSeat.value}';
    customPriceCtrl.setText(text);
    customPriceCtrl.ctrl.selection = TextSelection(
      baseOffset: 0,
      extentOffset: text.length,
    );
  }

  bool applyCustomPrice() {
    final raw = customPriceCtrl.text.trim();
    final parsed = int.tryParse(raw);
    if (parsed == null) {
      customPriceCtrl.setError('Enter a valid amount.');
      return false;
    }
    if (parsed < minPrice || parsed > maxPrice) {
      customPriceCtrl.setError(
        'Enter price between $currencySymbol$minPrice and $currencySymbol$maxPrice.',
      );
      return false;
    }
    customPriceCtrl.clearError();
    pricePerSeat.value = parsed;
    return true;
  }

  Future<void> publishRide() async {
    if (isPublishing.value) return;

    final origin = originLocation.value;
    final dest = destinationLocation.value;

    if (origin == null || dest == null) {
      CustomSnackBar.showWarning(
        message: 'Please select both starting location and destination.',
      );
      return;
    }

    if (!origin.hasCoordinates || !dest.hasCoordinates) {
      CustomSnackBar.showWarning(
        message: 'Please pick valid locations from the search results.',
      );
      return;
    }

    final invalidStop = stopovers.any((s) => !s.hasCoordinates);
    if (invalidStop) {
      CustomSnackBar.showWarning(
        message: 'Please pick stopovers with valid coordinates from search.',
      );
      return;
    }

    final request = PublishRideRequest(
      originName: origin.fullLabel,
      originCity: origin.city,
      originLat: origin.lat!,
      originLng: origin.lng!,
      destinationName: dest.fullLabel,
      destinationCity: dest.city,
      destinationLat: dest.lat!,
      destinationLng: dest.lng!,
      departureAt: departureAtIso,
      totalSeats: availableSeats.value,
      pricePerSeat: pricePerSeat.value,
      vehicleId:
          activeVehicle != null && activeVehicle!.id > 0
              ? activeVehicle!.id
              : null,
      instructions: notesCtrl.text.trim(),
      stops: stopovers
          .map(
            (s) => RidePointPayload(
              name: s.fullLabel,
              city: s.city,
              lat: s.lat!,
              lng: s.lng!,
            ),
          )
          .toList(),
    );

    isPublishing.value = true;
    startLoading();

    try {
      await repo.publishRide(request);
      CustomSnackBar.showSuccess(
        message:
            'Ride published: ${origin.city} → ${dest.city} (${availableSeats.value} seats)',
      );
      originLocation.value = null;
      destinationLocation.value = null;
      stopovers.clear();
      notesCtrl.clear();

      if (Get.isRegistered<RidesController>()) {
        final ridesCtrl = Get.find<RidesController>();
        ridesCtrl.selectTab(1);
        ridesCtrl.fetchMyPublishedRides();
      }
      if (Get.isRegistered<MainController>()) {
        Get.find<MainController>().goToYourRides();
      }
    } on Exception catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      printMessage('⚠️ publishRide error: $msg');
      CustomSnackBar.showError(
        message: msg.isNotEmpty ? msg : 'Unable to publish ride.',
      );
    } finally {
      isPublishing.value = false;
      stopLoading();
    }
  }
}
