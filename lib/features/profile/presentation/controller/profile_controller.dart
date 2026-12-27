import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/features/auth/data/repo/auth_repo.dart';
import 'package:rides_sharing/features/profile/data/repo/profile_repo.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/services/google_auth_service.dart';

class ProfileController extends BaseController {
  ProfileController({required this.repo});

  final ProfileRepo repo;

  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;

  bool get isDarkMode => activeTheme.value == ThemeMode.dark;

  UserProfileState get profileState => UserProfileState.to;

  @override
  void onInit() {
    super.onInit();
    // Defer initial fetch so it never triggers Obx updates during IndexedStack build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (session.isLoggedIn) {
        fetchProfile();
      }
    });
  }

  Future<void> fetchProfile() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        repo.fetchMe(),
        repo.getVehicles().catchError((Object e) {
          printMessage('⚠️ getVehicles error: $e');
          return profileState.vehicles.toList();
        }),
      ]);

      final profile = results[0] as dynamic;
      final vehicles = results[1] as List<UserVehicle>;

      await session.updateUser(profile.user);
      profileState.applyFromApi(profile);
      profileState.vehicles.assignAll(vehicles);
      profileState.vehiclesCount.value = vehicles.length;
    } on Exception catch (e) {
      errorMessage.value = _cleanError(e);
      printMessage('⚠️ Profile /auth/me error: ${errorMessage.value}');
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<bool> savePersonalDetails({
    required String firstName,
    required String lastName,
    DateTime? dateOfBirth,
  }) async {
    final dobStr = dateOfBirth != null
        ? '${dateOfBirth.year.toString().padLeft(4, '0')}-${dateOfBirth.month.toString().padLeft(2, '0')}-${dateOfBirth.day.toString().padLeft(2, '0')}'
        : null;
    try {
      await repo.updateProfile(
        firstName: firstName,
        lastName: lastName,
        dateOfBirth: dobStr,
      );
      profileState.firstName.value = firstName;
      profileState.lastName.value = lastName;
      if (dateOfBirth != null) profileState.dateOfBirth.value = dateOfBirth;
      CustomSnackBar.showSuccess(message: 'Personal details updated.');
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  Future<void> uploadProfilePhoto(String path) async {
    profileState.setProfilePhoto(path);
    try {
      final remoteUrl = await repo.uploadProfilePhoto(path);
      if (remoteUrl != null && remoteUrl.isNotEmpty) {
        profileState.avatarUrl.value = remoteUrl;
      }
      CustomSnackBar.showSuccess(message: 'Profile picture updated.');
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
    }
  }

  Future<bool> saveMiniBio(String bio) async {
    try {
      await repo.updateProfile(miniBio: bio);
      profileState.miniBio.value = bio;
      CustomSnackBar.showSuccess(message: 'Mini bio updated.');
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  Future<bool> savePreferences() async {
    try {
      await repo.updatePreferences(profileState.travelPreferences.toList());
      CustomSnackBar.showSuccess(message: 'Travel preferences saved.');
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  Future<String?> sendPhoneOtp(String mobile) async {
    try {
      await repo.sendPhoneOtp(mobile);
      return null;
    } on Exception catch (e) {
      return _cleanError(e);
    }
  }

  Future<String?> verifyPhoneOtp({
    required String mobile,
    required String otp,
  }) async {
    try {
      await repo.verifyPhoneOtp(mobile: mobile, otp: otp);
      profileState.phoneNumber.value = mobile;
      profileState.isPhoneVerified.value = true;
      CustomSnackBar.showSuccess(message: '+91 $mobile verified successfully.');
      return null;
    } on Exception catch (e) {
      return _cleanError(e);
    }
  }

  Future<bool> submitGovtId({
    required String idType,
    required String idNumber,
    required String photoPath,
  }) async {
    try {
      final data = await repo.submitGovtId(
        idType: idType,
        idNumber: idNumber,
        photoPath: photoPath,
      );
      profileState.govtIdType.value = idType;
      profileState.govtIdNumber.value =
          (data['id_number_masked'] ?? idNumber).toString();
      profileState.govtIdPhotoPath.value = photoPath;
      profileState.govtIdStatus.value =
          (data['status'] ?? 'pending').toString();
      profileState.isGovtIdVerified.value = true;
      CustomSnackBar.showSuccess(
        message: '$idType submitted for verification.',
      );
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  Future<bool> addVehicle(UserVehicle vehicle) async {
    try {
      final saved = await repo.addVehicle(vehicle);
      profileState.addVehicle(saved);
      profileState.vehiclesCount.value = profileState.vehicles.length;
      CustomSnackBar.showSuccess(message: 'Vehicle added successfully.');
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  Future<bool> updateVehicle(int index, UserVehicle vehicle) async {
    if (index < 0 || index >= profileState.vehicles.length) return false;
    try {
      final updated = vehicle.id > 0
          ? await repo.updateVehicle(vehicle)
          : await repo.addVehicle(vehicle);
      profileState.vehicles[index] = updated;
      profileState.vehiclesCount.value = profileState.vehicles.length;
      CustomSnackBar.showSuccess(message: 'Vehicle updated successfully.');
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  Future<bool> deleteVehicle(int index) async {
    if (index < 0 || index >= profileState.vehicles.length) return false;
    final vehicle = profileState.vehicles[index];
    try {
      if (vehicle.id > 0) {
        await repo.deleteVehicle(vehicle.id);
      }
      profileState.removeVehicle(index);
      profileState.vehiclesCount.value = profileState.vehicles.length;
      CustomSnackBar.showSuccess(message: 'Vehicle removed.');
      return true;
    } on Exception catch (e) {
      CustomSnackBar.showError(message: _cleanError(e));
      return false;
    }
  }

  void toggleDarkMode(bool value) {
    setTheme(value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> logout() async {
    try {
      final authRepo = Get.isRegistered<AuthRepo>()
          ? Get.find<AuthRepo>()
          : AuthRepoImpl();
      await authRepo.logout();
    } on Exception catch (e) {
      printMessage('⚠️ /auth/logout error (clearing session anyway): $e');
    }

    if (Get.isRegistered<GoogleAuthService>()) {
      await Get.find<GoogleAuthService>().signOut();
    }
    await session.logout();
    Get.offAllNamed(AppRoutes.auth);
  }

  String _cleanError(Exception e) {
    final raw = e.toString();
    const prefix = 'Exception: ';
    return raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
  }
}
