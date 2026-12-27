import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/services/firebase_notification_services.dart';
import 'package:rides_sharing/services/google_auth_service.dart';
import 'package:rides_sharing/services/session_service.dart';

import '../core/network/api_services.dart';

Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    printMessage('⚠️ Firebase initialization failed: $e');
  }
  final session = await Get.putAsync(() => SessionService.init());
  final user = session.currentUser.value;
  if (session.isLoggedIn && user != null) {
    final profile = UserProfileState.to;
    if (user.resolvedFirstName.isNotEmpty) {
      profile.firstName.value = user.resolvedFirstName;
    }
    if (user.resolvedLastName.isNotEmpty) {
      profile.lastName.value = user.resolvedLastName;
    }
    if (user.email.isNotEmpty) {
      profile.email.value = user.email;
      profile.isEmailVerified.value = user.isEmailVerified;
    }
    if (user.mobile.isNotEmpty) {
      profile.phoneNumber.value = user.mobile;
      profile.isPhoneVerified.value = user.isPhoneVerified;
    }
  }
  Get.put(GoogleAuthService());
  Get.put(ApiServices());
  Get.put(BaseController());
  final fcmService = Get.put(FirebaseNotificationServices());
  unawaited(fcmService.init());
}
