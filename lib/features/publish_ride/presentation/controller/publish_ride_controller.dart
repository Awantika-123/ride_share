import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/features/publish_ride/data/repo/publish_ride_repo.dart';

class PublishRideController extends BaseController {
  PublishRideController({required this.repo});

  final PublishRideRepo repo;

  final fromCtrl = AppTextFieldController();
  final toCtrl = AppTextFieldController();
  final stopCtrl = AppTextFieldController();
  final priceCtrl = AppTextFieldController();
  final notesCtrl = AppTextFieldController();

  final RxList<String> intermediateStops = <String>[].obs;
  final RxInt availableSeats = 3.obs;
  final RxString selectedVehicle = 'Hyundai Creta • White'.obs;
  final RxString departureDate = 'Tomorrow, 20 Dec'.obs;
  final RxString departureTime = '06:30 AM'.obs;

  final List<String> vehicleOptions = const [
    'Hyundai Creta • White',
    'Maruti Ertiga • Silver',
    'Honda City • Grey',
  ];

  @override
  void onInit() {
    super.onInit();
    priceCtrl.setText('750');
  }

  @override
  void onClose() {
    fromCtrl.dispose();
    toCtrl.dispose();
    stopCtrl.dispose();
    priceCtrl.dispose();
    notesCtrl.dispose();
    super.onClose();
  }

  void addStop() {
    final text = stopCtrl.text.trim();
    if (text.isEmpty) return;
    intermediateStops.add(text);
    stopCtrl.clear();
  }

  void removeStop(int index) {
    intermediateStops.removeAt(index);
  }

  void selectSeats(int seats) {
    availableSeats.value = seats;
  }

  void publishRide() {
    if (fromCtrl.isEmpty || toCtrl.isEmpty || priceCtrl.isEmpty) {
      CustomSnackBar.showWarning(
        message: 'Please fill origin, destination, and price per seat.',
      );
      return;
    }
    Get.back();
    CustomSnackBar.showSuccess(
      message:
          'Ride published: ${fromCtrl.text} → ${toCtrl.text} (${availableSeats.value} seats)',
    );
  }
}
