import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserVehicle {
  const UserVehicle({
    required this.name,
    required this.model,
    required this.color,
    this.plateNumber = '',
  });

  final String name;
  final String model;
  final String color;
  final String plateNumber;

  String get displayTitle => '$name $model'.trim().toUpperCase();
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

  // From Google Sign-In
  final RxString firstName = 'Awantika'.obs;
  final RxString lastName = 'Yadav'.obs;
  final RxString email = 'awantikayadav014@gmail.com'.obs;
  final RxBool isEmailVerified = true.obs;

  // Profile picture (real file path from camera/gallery)
  final RxString profilePhotoPath = ''.obs;
  bool get hasProfilePhoto => profilePhotoPath.value.isNotEmpty;

  // Personal details
  final Rxn<DateTime> dateOfBirth = Rxn<DateTime>();

  // Phone verification with OTP
  final RxString phoneNumber = ''.obs;
  final RxBool isPhoneVerified = false.obs;

  // Govt ID verification (number + real photo path)
  final RxString govtIdType = 'Aadhaar'.obs;
  final RxString govtIdNumber = ''.obs;
  final RxString govtIdPhotoPath = ''.obs;
  final RxBool isGovtIdVerified = false.obs;
  bool get hasGovtIdPhoto => govtIdPhotoPath.value.isNotEmpty;

  // About you
  final RxString miniBio = ''.obs;
  final RxList<String> travelPreferences = <String>[
    'No smoking',
    'Light music',
  ].obs;

  // Vehicles
  final RxList<UserVehicle> vehicles = <UserVehicle>[
    const UserVehicle(
      name: 'Honda',
      model: 'CR-V',
      color: 'Red',
      plateNumber: 'UP 32 MK 4821',
    ),
  ].obs;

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
