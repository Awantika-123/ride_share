import 'package:rides_sharing/core/utils/app_assets.dart';

class SafarStopover {
  const SafarStopover({
    required this.time,
    required this.city,
    required this.landmark,
    this.isEndpoint = false,
  });

  final String time;
  final String city;
  final String landmark;
  final bool isEndpoint;
}

class SafarRide {
  const SafarRide({
    required this.id,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.distanceKm,
    required this.fromCity,
    required this.fromLandmark,
    required this.toCity,
    required this.toLandmark,
    required this.viaLabel,
    required this.isDirect,
    required this.priceInr,
    required this.seatsLeft,
    required this.driverName,
    required this.driverRating,
    required this.driverReviews,
    required this.driverAvatar,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.badgeLabel,
    required this.badgeIcon,
    required this.stopovers,
  });

  final String id;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int distanceKm;
  final String fromCity;
  final String fromLandmark;
  final String toCity;
  final String toLandmark;
  final String viaLabel;
  final bool isDirect;
  final int priceInr;
  final int seatsLeft;
  final String driverName;
  final double driverRating;
  final int driverReviews;
  final String driverAvatar;
  final String vehicleModel;
  final String vehicleColor;
  final String vehiclePlate;
  final String badgeLabel;
  final String badgeIcon; // 'bolt', 'ac', 'back'
  final List<SafarStopover> stopovers;

  int get departureSortKey {
    final clean = departureTime.replaceAll(':', '');
    return int.tryParse(clean) ?? 0;
  }
}

class SafarRecentSearch {
  const SafarRecentSearch({
    required this.fromFull,
    required this.toFull,
    required this.title,
    required this.subtitle,
    this.isStopover = false,
  });

  final String fromFull;
  final String toFull;
  final String title;
  final String subtitle;
  final bool isStopover;
}

class SafarShareData {
  SafarShareData._();

  static const List<SafarRecentSearch> recentSearches = [
    SafarRecentSearch(
      fromFull: 'Lucknow, Charbagh',
      toFull: 'New Delhi, Anand Vihar',
      title: 'Lucknow → New Delhi',
      subtitle: 'Today • 14 rides from ₹850',
    ),
    SafarRecentSearch(
      fromFull: 'Kanpur, Rama Devi',
      toFull: 'Agra, ISBT',
      title: 'Kanpur → Agra',
      subtitle: 'Stopover match • From ₹420',
      isStopover: true,
    ),
    SafarRecentSearch(
      fromFull: 'Jaipur, Sindhi Camp',
      toFull: 'Gurugram, IFFCO Chowk',
      title: 'Jaipur → Gurugram',
      subtitle: 'Sat, 20 Dec • 2 seats from ₹550',
    ),
  ];

  static const List<SafarRide> availableRides = [
    SafarRide(
      id: 'SS-4829',
      departureTime: '06:30',
      arrivalTime: '13:45',
      duration: '7h 15m',
      distanceKm: 530,
      fromCity: 'Lucknow',
      fromLandmark: 'Charbagh Bus Stand',
      toCity: 'New Delhi',
      toLandmark: 'Anand Vihar ISBT',
      viaLabel: 'Via Kanpur, Agra',
      isDirect: false,
      priceInr: 850,
      seatsLeft: 2,
      driverName: 'Rohit Verma',
      driverRating: 4.9,
      driverReviews: 42,
      driverAvatar: AppAssets.driverRohit,
      vehicleModel: 'Hyundai Creta',
      vehicleColor: 'White',
      vehiclePlate: 'UP 32 JB 8842',
      badgeLabel: 'Instant',
      badgeIcon: 'bolt',
      stopovers: [
        SafarStopover(
          time: '06:30',
          city: 'Lucknow',
          landmark: 'Charbagh Bus Stand (Pickup)',
          isEndpoint: true,
        ),
        SafarStopover(
          time: '08:10',
          city: 'Kanpur',
          landmark: 'Rama Devi Chauraha',
        ),
        SafarStopover(
          time: '11:05',
          city: 'Agra',
          landmark: 'ISBT Transport Nagar',
        ),
        SafarStopover(
          time: '13:45',
          city: 'New Delhi',
          landmark: 'Anand Vihar ISBT (Drop)',
          isEndpoint: true,
        ),
      ],
    ),
    SafarRide(
      id: 'SS-4835',
      departureTime: '07:15',
      arrivalTime: '14:00',
      duration: '6h 45m',
      distanceKm: 515,
      fromCity: 'Lucknow',
      fromLandmark: 'Gomti Nagar, Wave Mall',
      toCity: 'New Delhi',
      toLandmark: 'Kashmere Gate Metro',
      viaLabel: 'Direct via Expressway',
      isDirect: true,
      priceInr: 780,
      seatsLeft: 3,
      driverName: 'Priya Nair',
      driverRating: 4.8,
      driverReviews: 31,
      driverAvatar: AppAssets.driverPriya,
      vehicleModel: 'Maruti Baleno',
      vehicleColor: 'Silver',
      vehiclePlate: 'UP 32 KN 2190',
      badgeLabel: 'AC',
      badgeIcon: 'ac',
      stopovers: [
        SafarStopover(
          time: '07:15',
          city: 'Lucknow',
          landmark: 'Gomti Nagar, Wave Mall (Pickup)',
          isEndpoint: true,
        ),
        SafarStopover(
          time: '10:30',
          city: 'Agra',
          landmark: 'Yamuna Expy Toll Plaza',
        ),
        SafarStopover(
          time: '14:00',
          city: 'New Delhi',
          landmark: 'Kashmere Gate Metro (Drop)',
          isEndpoint: true,
        ),
      ],
    ),
    SafarRide(
      id: 'SS-4841',
      departureTime: '09:00',
      arrivalTime: '16:30',
      duration: '7h 30m',
      distanceKm: 538,
      fromCity: 'Lucknow',
      fromLandmark: 'Alambagh Nahariya',
      toCity: 'New Delhi',
      toLandmark: 'Akshardham Metro',
      viaLabel: 'Via Kanpur, Noida',
      isDirect: false,
      priceInr: 920,
      seatsLeft: 1,
      driverName: 'Vikram Singh',
      driverRating: 4.7,
      driverReviews: 19,
      driverAvatar: AppAssets.driverVikram,
      vehicleModel: 'Toyota Innova',
      vehicleColor: 'Grey',
      vehiclePlate: 'DL 8C AX 7741',
      badgeLabel: 'Max 2 back',
      badgeIcon: 'back',
      stopovers: [
        SafarStopover(
          time: '09:00',
          city: 'Lucknow',
          landmark: 'Alambagh Nahariya (Pickup)',
          isEndpoint: true,
        ),
        SafarStopover(
          time: '10:45',
          city: 'Kanpur',
          landmark: 'Rawatpur Crossing',
        ),
        SafarStopover(
          time: '15:50',
          city: 'Noida',
          landmark: 'Sector 62 Electronic City',
        ),
        SafarStopover(
          time: '16:30',
          city: 'New Delhi',
          landmark: 'Akshardham Metro (Drop)',
          isEndpoint: true,
        ),
      ],
    ),
  ];
}
