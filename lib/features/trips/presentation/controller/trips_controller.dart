import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/trips/data/model/trips_model.dart';
import 'package:rides_sharing/features/trips/data/repo/trips_repo.dart';

class TripsController extends BaseController {
  TripsController({required this.repo});

  final TripsRepo repo;

  final RxInt selectedFilterIndex = 0.obs;
  final RxList<TripsModel> allTrips = <TripsModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSampleTrips();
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

  void cancelTrip(TripsModel trip) {
    final idx = allTrips.indexWhere((t) => t.id == trip.id);
    if (idx == -1) return;
    allTrips[idx] = TripsModel(
      id: trip.id,
      fromCity: trip.fromCity,
      toCity: trip.toCity,
      pickupPoint: trip.pickupPoint,
      dropPoint: trip.dropPoint,
      dateLabel: trip.dateLabel,
      departureTime: trip.departureTime,
      arrivalTime: trip.arrivalTime,
      driverName: trip.driverName,
      driverRating: trip.driverRating,
      vehicleName: trip.vehicleName,
      seatsBooked: trip.seatsBooked,
      totalFare: trip.totalFare,
      status: TripStatus.cancelled,
      isPartialMatch: trip.isPartialMatch,
    );
    Get.back();
    CustomSnackBar.showWarning(message: 'Booking ${trip.id} cancelled.');
  }

  void _loadSampleTrips() {
    allTrips.assignAll([
      TripsModel(
        id: 'TRP-1042',
        fromCity: 'Lucknow',
        toCity: 'Delhi',
        pickupPoint: 'Gomti Nagar Bus Stand',
        dropPoint: 'Anand Vihar ISBT',
        dateLabel: 'Tomorrow, 20 Dec',
        departureTime: '06:30 AM',
        arrivalTime: '01:45 PM',
        driverName: 'Aarav Sharma',
        driverRating: 4.9,
        vehicleName: 'Hyundai Creta • White',
        seatsBooked: 2,
        totalFare: 1500,
        status: TripStatus.upcoming,
      ),
      TripsModel(
        id: 'TRP-1039',
        fromCity: 'Kanpur',
        toCity: 'Agra',
        pickupPoint: 'Rawatpur Crossing',
        dropPoint: 'Taj East Gate',
        dateLabel: 'Sun, 22 Dec',
        departureTime: '09:00 AM',
        arrivalTime: '01:15 PM',
        driverName: 'Priya Verma',
        driverRating: 4.8,
        vehicleName: 'Maruti Ertiga • Silver',
        seatsBooked: 1,
        totalFare: 550,
        status: TripStatus.upcoming,
        isPartialMatch: true,
      ),
      TripsModel(
        id: 'TRP-0988',
        fromCity: 'Mumbai',
        toCity: 'Pune',
        pickupPoint: 'Dadar TT Circle',
        dropPoint: 'Hinjewadi Phase 2',
        dateLabel: '12 Dec 2026',
        departureTime: '07:15 AM',
        arrivalTime: '10:30 AM',
        driverName: 'Rohan Kulkarni',
        driverRating: 4.7,
        vehicleName: 'Honda City • Grey',
        seatsBooked: 1,
        totalFare: 480,
        status: TripStatus.completed,
      ),
    ]);
  }
}
