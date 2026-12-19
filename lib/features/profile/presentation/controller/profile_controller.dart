import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/profile/data/repo/profile_repo.dart';

class ProfileController extends BaseController {
  ProfileController({required this.repo});

  final ProfileRepo repo;

  final RxString userName = 'Vibhav Singh'.obs;
  final RxString phone = '+91 98765 43210'.obs;
  final RxString vehicleInfo = 'Hyundai Creta • UP32 AB 1234'.obs;
  final RxDouble rating = 4.9.obs;
  final RxInt completedRides = 18.obs;
  final RxBool isVerified = true.obs;

  bool get isDarkMode => activeTheme.value == ThemeMode.dark;

  void toggleDarkMode(bool value) {
    setTheme(value ? ThemeMode.dark : ThemeMode.light);
  }

  void openEditProfileNotice() {
    CustomSnackBar.showInfo(message: 'Profile editing will sync with API.');
  }

  void logout() {
    session.clearSession();
    Get.offAllNamed(AppRoutes.auth);
  }
}
