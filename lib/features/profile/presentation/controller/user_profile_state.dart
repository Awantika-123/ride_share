import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/features/profile/data/model/profile_model.dart';

class UserVehicle {
  const UserVehicle({
    this.id = 0,
    required this.name,
    required this.model,
    required this.color,
    this.plateNumber = '',
    this.vehicleType = 'car',
    this.totalSeats = 4,
    this.acAvailable = true,
    this.luggageAllowed = true,
    this.smokingAllowed = false,
    this.petsAllowed = false,
    this.verificationStatus = '',
    this.rejectionReason,
    this.status = 'active',
    this.documents = const <dynamic>[],
  });

  final int id;
  final String name;
  final String model;
  final String color;
  final String plateNumber;
  final String vehicleType;
  final int totalSeats;
  final bool acAvailable;
  final bool luggageAllowed;
  final bool smokingAllowed;
  final bool petsAllowed;
  final String verificationStatus;
  final String? rejectionReason;
  final String status;
  final List<dynamic> documents;

  String get displayTitle => '$name $model'.trim().toUpperCase();
  bool get isApproved => verificationStatus.toLowerCase() == 'approved';
  String get seatsLabel => '$totalSeats ${totalSeats == 1 ? 'seat' : 'seats'}';
  String get typeLabel => vehicleType.isEmpty
      ? 'Car'
      : '${vehicleType[0].toUpperCase()}${vehicleType.substring(1)}';
  String get metaLabel => [
        if (color.isNotEmpty) color,
        if (plateNumber.isNotEmpty) plateNumber,
        seatsLabel,
      ].join(' • ');

  factory UserVehicle.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id =
        rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;
    final rawSeats = json['total_seats'];
    final totalSeats = rawSeats is int
        ? rawSeats
        : int.tryParse(rawSeats?.toString() ?? '') ?? 4;
    bool parseBool(dynamic v, bool fallback) {
      if (v == null) return fallback;
      if (v is bool) return v;
      if (v is int) return v == 1;
      return v.toString().toLowerCase() == 'true';
    }

    return UserVehicle(
      id: id,
      name: (json['brand'] ?? json['name'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      color: (json['color'] ?? '').toString(),
      plateNumber: (json['registration_number'] ?? json['plate_number'] ?? '')
          .toString(),
      vehicleType: (json['vehicle_type'] ?? 'car').toString(),
      totalSeats: totalSeats,
      acAvailable: parseBool(json['ac_available'], true),
      luggageAllowed: parseBool(json['luggage_allowed'], true),
      smokingAllowed: parseBool(json['smoking_allowed'], false),
      petsAllowed: parseBool(json['pets_allowed'], false),
      verificationStatus: (json['verification_status'] ?? '').toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      status: (json['status'] ?? 'active').toString(),
      documents: json['documents'] is List
          ? List<dynamic>.from(json['documents'] as List)
          : const <dynamic>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'vehicle_type': vehicleType,
      'brand': name,
      'model': model,
      'color': color,
      'registration_number': plateNumber,
      'total_seats': totalSeats,
      'ac_available': acAvailable,
      'luggage_allowed': luggageAllowed,
      'smoking_allowed': smokingAllowed,
      'pets_allowed': petsAllowed,
    };
  }
}

/// Shared reactive profile state used by both CompleteProfilePage (after Google Login)
/// and the Profile tab so changes stay immediately in sync.
class UserProfileState extends GetxController {
  static UserProfileState get to {
    if (!Get.isRegistered<UserProfileState>()) {
      return Get.put<UserProfileState>(UserProfileState(), permanent: true);
    }
    return Get.find<UserProfileState>();
  }

  // From Auth / Google Sign-In
  final RxString firstName = ''.obs;
  final RxString lastName = ''.obs;
  final RxString email = ''.obs;
  final RxBool isEmailVerified = false.obs;

  // Profile picture (local file path OR remote API URL)
  final RxString profilePhotoPath = ''.obs;
  final RxString avatarUrl = ''.obs;
  bool get hasProfilePhoto =>
      profilePhotoPath.value.isNotEmpty || avatarUrl.value.isNotEmpty;

  // Personal details
  final Rxn<DateTime> dateOfBirth = Rxn<DateTime>();

  // Phone verification with OTP
  final RxString phoneNumber = ''.obs;
  final RxBool isPhoneVerified = false.obs;

  // Govt ID verification
  final RxString govtIdType = 'Aadhaar'.obs;
  final RxString govtIdNumber = ''.obs;
  final RxString govtIdPhotoPath = ''.obs;
  final RxString govtIdPhotoUrl = ''.obs;
  final RxString govtIdStatus = ''.obs;
  final RxBool isGovtIdVerified = false.obs;
  bool get hasGovtIdPhoto =>
      govtIdPhotoPath.value.isNotEmpty || govtIdPhotoUrl.value.isNotEmpty;

  // Reliability & meta
  final RxBool neverCancels = true.obs;
  final RxDouble averageRating = 0.0.obs;
  final RxInt totalReviews = 0.obs;
  final RxString memberSince = ''.obs;
  final RxInt unreadNotifications = 0.obs;
  final RxInt vehiclesCount = 0.obs;

  // About you
  final RxString miniBio = ''.obs;
  final RxList<String> travelPreferences = <String>[].obs;

  // Vehicles
  final RxList<UserVehicle> vehicles = <UserVehicle>[].obs;

  String get fullName => '${firstName.value} ${lastName.value}'.trim();

  String get memberBadge =>
      completedCount >= 5 ? 'Verified member' : 'Newcomer';

  String get formattedDob {
    final dob = dateOfBirth.value;
    if (dob == null) return '';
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
    return '${dob.day.toString().padLeft(2, '0')} ${months[dob.month - 1]} ${dob.year}';
  }

  int get completedCount {
    int count = 0;
    if (isEmailVerified.value) count++;
    if (hasProfilePhoto) count++;
    if (dateOfBirth.value != null) count++;
    if (isPhoneVerified.value) count++;
    if (isGovtIdVerified.value) count++;
    if (vehicles.isNotEmpty) count++;
    return count;
  }

  static const int totalSteps = 6;

  double get completionProgress => completedCount / totalSteps;

  String get nextActionLabel {
    if (!hasProfilePhoto) return 'Add profile picture';
    if (dateOfBirth.value == null) return 'Add date of birth';
    if (!isPhoneVerified.value) return 'Confirm phone number';
    if (!isGovtIdVerified.value) return 'Verify your Govt. ID';
    if (vehicles.isEmpty) return 'Add your vehicle';
    return 'Profile complete!';
  }

  void signInWithGoogle({
    required String first,
    required String last,
    required String googleEmail,
  }) {
    firstName.value = first;
    lastName.value = last;
    email.value = googleEmail;
    isEmailVerified.value = true;
  }

  void applyFromApi(ProfileModel data) {
    final user = data.user;
    if (user.resolvedFirstName.isNotEmpty) {
      firstName.value = user.resolvedFirstName;
    }
    if (user.resolvedLastName.isNotEmpty) {
      lastName.value = user.resolvedLastName;
    }
    if (user.email.isNotEmpty) {
      email.value = user.email;
    }
    isEmailVerified.value = data.isEmailVerified || user.isEmailVerified;

    if (user.mobile.isNotEmpty) {
      phoneNumber.value = user.mobile;
    }
    isPhoneVerified.value = data.isPhoneVerified || user.isPhoneVerified;

    if (data.dateOfBirth != null) {
      dateOfBirth.value = data.dateOfBirth;
    }
    if (data.avatarUrl != null && data.avatarUrl!.isNotEmpty) {
      avatarUrl.value = data.avatarUrl!;
    }
    miniBio.value = data.miniBio;
    travelPreferences.assignAll(data.travelPreferences);

    if (data.govtIdType.isNotEmpty) {
      govtIdType.value = data.govtIdType;
    }
    if (data.govtIdNumber.isNotEmpty) {
      govtIdNumber.value = data.govtIdNumber;
    }
    if (data.govtIdPhotoUrl != null && data.govtIdPhotoUrl!.isNotEmpty) {
      govtIdPhotoUrl.value = data.govtIdPhotoUrl!;
    }
    govtIdStatus.value = data.govtIdStatus;
    isGovtIdVerified.value = data.isDriverApproved;

    neverCancels.value = data.neverCancels;
    averageRating.value = data.averageRating;
    totalReviews.value = data.totalReviews;
    memberSince.value = data.memberSince;
    unreadNotifications.value = data.unreadNotifications;
    vehiclesCount.value = data.vehiclesCount;

    if (data.hasVehiclesKey) {
      vehicles.assignAll(data.vehicles);
    }
  }

  void setProfilePhoto(String path) {
    profilePhotoPath.value = path;
  }

  void addVehicle(UserVehicle vehicle) {
    vehicles.add(vehicle);
  }

  void removeVehicle(int index) {
    if (index >= 0 && index < vehicles.length) {
      vehicles.removeAt(index);
    }
  }

  void togglePreference(String pref) {
    if (travelPreferences.contains(pref)) {
      travelPreferences.remove(pref);
    } else {
      travelPreferences.add(pref);
    }
  }

  static Color colorFromName(String name) {
    switch (name.toLowerCase()) {
      case 'red':
        return const Color(0xFFD32F2F);
      case 'white':
        return const Color(0xFFF5F5F5);
      case 'black':
        return const Color(0xFF212121);
      case 'silver':
        return const Color(0xFFB0BEC5);
      case 'grey':
      case 'gray':
        return const Color(0xFF757575);
      case 'blue':
        return const Color(0xFF1976D2);
      default:
        return const Color(0xFF607D8B);
    }
  }
}
