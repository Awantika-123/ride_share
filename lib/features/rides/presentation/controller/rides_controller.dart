import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/features/rides/data/model/rides_model.dart';
import 'package:rides_sharing/features/rides/data/repo/rides_repo.dart';

class RidesController extends BaseController {
  RidesController({required this.repo});

  final RidesRepo repo;

  final fromCtrl = AppTextFieldController();
  final toCtrl = AppTextFieldController();

  final RxInt passengerCount = 1.obs;
  final RxString selectedDate = 'Tomorrow, 20 Dec'.obs;
  final RxString sortBy = 'earliest'.obs;
  final RxList<RidesModel> availableRides = <RidesModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fromCtrl.setText('Lucknow');
    toCtrl.setText('Delhi');
    _loadSampleRides();
  }

  @override
  void onClose() {
    fromCtrl.dispose();
    toCtrl.dispose();
    super.onClose();
  }

  void swapLocations() {
    final temp = fromCtrl.text;
    fromCtrl.setText(toCtrl.text);
    toCtrl.setText(temp);
  }

  void updatePassengerCount(int count) {
    passengerCount.value = count.clamp(1, 6);
  }

  void updateSort(String value) {
    sortBy.value = value;
    if (value == 'price_low') {
      availableRides.sort((a, b) => a.pricePerSeat.compareTo(b.pricePerSeat));
    } else {
      _loadSampleRides();
    }
  }

  void searchRides() {
    if (fromCtrl.isEmpty || toCtrl.isEmpty) {
      CustomSnackBar.showWarning(
        message: 'Please enter both pickup and destination cities.',
      );
      return;
    }
    _loadSampleRides();
    CustomSnackBar.showSuccess(
      message: 'Showing rides from ${fromCtrl.text} to ${toCtrl.text}',
    );
  }

  void requestBooking(RidesModel ride) {
    Get.back();
    CustomSnackBar.showSuccess(
      message:
          'Booking request sent to ${ride.driverName} for ${passengerCount.value} seat(s)!',
    );
  }

  void _loadSampleRides() {
    availableRides.assignAll([
      RidesModel(
        id: 'RD-201',
        fromCity: 'Lucknow',
        toCity: 'Delhi',
        stops: ['Kanpur', 'Agra'],
        departureTime: '06:30 AM',
        arrivalTime: '01:45 PM',
        durationLabel: '7h 15m',
        pricePerSeat: 750,
        availableSeats: 3,
        driverName: 'Aarav Sharma',
        driverRating: 4.9,
        vehicleName: 'Hyundai Creta',
      ),
      RidesModel(
        id: 'RD-205',
        fromCity: 'Varanasi',
        toCity: 'Delhi',
        stops: ['Lucknow', 'Agra'],
        departureTime: '08:00 AM',
        arrivalTime: '03:30 PM',
        durationLabel: '7h 30m',
        pricePerSeat: 680,
        availableSeats: 2,
        driverName: 'Vikram Singh',
        driverRating: 4.7,
        vehicleName: 'Tata Nexon',
        isPartialMatch: true,
      ),
      RidesModel(
        id: 'RD-209',
        fromCity: 'Lucknow',
        toCity: 'Delhi',
        stops: ['Bareilly', 'Moradabad'],
        departureTime: '11:15 AM',
        arrivalTime: '06:20 PM',
        durationLabel: '7h 05m',
        pricePerSeat: 820,
        availableSeats: 4,
        driverName: 'Neha Gupta',
        driverRating: 4.8,
        vehicleName: 'Kia Seltos',
      ),
    ]);
  }
}
