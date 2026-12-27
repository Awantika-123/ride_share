import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_controller.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/components/app_snack_bar.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/components/phone_otp_sheet.dart';
import 'package:rides_sharing/core/error/validation_error_exception.dart';
import 'package:rides_sharing/features/auth/data/model/auth_model.dart';
import 'package:rides_sharing/features/auth/data/repo/auth_repo.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/services/firebase_notification_services.dart';
import 'package:rides_sharing/services/google_auth_service.dart';

class AuthController extends BaseController {
  AuthController({required this.repo});

  final AuthRepo repo;

  final mobileCtrl = AppTextFieldController();
  final otpCtrl = AppTextFieldController();

  final Rxn<SendOtpResponse> lastOtp = Rxn<SendOtpResponse>();
  final RxBool isGoogleSigningIn = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onClose() {
    mobileCtrl.dispose();
    otpCtrl.dispose();
    super.onClose();
  }

  Future<SendOtpResponse?> sendOtp(
    String mobile, {
    String purpose = 'login',
  }) async {
    final cleanedMobile = mobile.trim();
    errorMessage.value = '';
    startLoading();

    try {
      final response = await repo.sendOtp(
        mobile: cleanedMobile,
        purpose: purpose,
      );

      if (!response.status) {
        return _fail(response.message, fallback: 'Failed to send OTP.');
      }

      final otpResponse = SendOtpResponse.fromData(
        response.data,
        fallbackMobile: cleanedMobile,
      );
      lastOtp.value = otpResponse;
      CustomSnackBar.showSuccess(message: response.message);
      return otpResponse;
    } on ValidationErrorException catch (e) {
      printMessage('⚠️ sendOtp validation error: $e');
      return _fail(e.formattedMessage, fallback: 'Failed to send OTP.');
    } catch (e) {
      printMessage('⚠️ sendOtp exception: $e');
      return _fail('', fallback: 'Unable to send OTP. Please try again.');
    } finally {
      stopLoading();
    }
  }

  Future<VerifyOtpResponse?> verifyOtp({
    required String mobile,
    required String otp,
    String deviceName = 'flutter',
  }) async {
    final cleanedMobile = mobile.trim();
    errorMessage.value = '';
    startLoading();

    try {
      final response = await repo.verifyOtp(
        mobile: cleanedMobile,
        otp: otp.trim(),
        deviceName: deviceName,
      );

      if (!response.status) {
        return _fail(
          response.message,
          fallback: 'Invalid OTP. Please try again.',
        );
      }

      final result = VerifyOtpResponse.fromData(
        response.data,
        fallbackMobile: cleanedMobile,
      );

      if (result.hasToken) {
        await session.setAuth(result.token, result.user);
      }

      CustomSnackBar.showSuccess(message: response.message);
      return result;
    } on ValidationErrorException catch (e) {
      printMessage('⚠️ verifyOtp validation error: $e');
      return _fail(
        e.formattedMessage,
        fallback: 'Invalid OTP. Please try again.',
      );
    } catch (e) {
      printMessage('⚠️ verifyOtp exception: $e');
      return _fail('', fallback: 'Unable to verify OTP. Please try again.');
    } finally {
      stopLoading();
    }
  }

  Future<AuthModel?> fetchMe() async {
    errorMessage.value = '';
    try {
      final user = await repo.fetchMe();
      await session.updateUser(user);
      final profile = UserProfileState.to;
      if (user.resolvedFirstName.isNotEmpty) {
        profile.firstName.value = user.resolvedFirstName;
      }
      if (user.resolvedLastName.isNotEmpty) {
        profile.lastName.value = user.resolvedLastName;
      }
      if (user.email.isNotEmpty) {
        profile.email.value = user.email;
      }
      if (user.mobile.isNotEmpty) {
        profile.phoneNumber.value = user.mobile;
        profile.isPhoneVerified.value = true;
      }
      return user;
    } on Exception catch (e) {
      return _fail(
        e.toString().replaceFirst('Exception: ', ''),
        fallback: 'Unable to fetch profile.',
      );
    }
  }

  Future<void> signInWithGoogle() async {
    if (isGoogleSigningIn.value) return;
    isGoogleSigningIn.value = true;
    errorMessage.value = '';
    startLoading();

    final googleAuthService = Get.find<GoogleAuthService>();
    try {
      final result = await googleAuthService.signInWithGoogle();
      if (result == null) return; // User canceled

      final fcmToken = Get.isRegistered<FirebaseNotificationServices>()
          ? Get.find<FirebaseNotificationServices>().fcmToken.value
          : '';
      final loginResponse = await repo.googleLogin(
        idToken: result.googleIdToken,
        accessToken: result.accessToken,
        email: result.email,
        firstName: result.firstName,
        lastName: result.lastName,
        avatarUrl: result.photoUrl,
        fcmToken: fcmToken.isNotEmpty ? fcmToken : null,
      );

      if (loginResponse.hasToken) {
        await session.setAuth(loginResponse.token, loginResponse.user);
      }

      CustomSnackBar.showSuccess(message: 'Google login successful.');
      _syncProfileAndNavigate(loginResponse, fromGoogle: true);
    } on Exception catch (e) {
      await googleAuthService.signOut();
      final msg = e.toString().replaceFirst('Exception: ', '');
      _fail(msg, fallback: 'Google Sign-In failed. Please try again.');
      CustomSnackBar.showError(message: errorMessage.value);
    } finally {
      isGoogleSigningIn.value = false;
      stopLoading();
    }
  }

  Future<void> loginWithPhone(BuildContext context) async {
    VerifyOtpResponse? verifiedResult;

    final verifiedPhone = await PhoneOtpSheet.show(
      context,
      initialPhone: mobileCtrl.text,
      phoneTitle: 'Login with phone',
      phoneSubtitle:
          'Enter your 10-digit mobile number to receive a login OTP.',
      otpTitle: 'Verify login OTP',
      verifyButtonLabel: 'Verify & continue',
      onSendOtp: (phone) async {
        mobileCtrl.setText(phone);
        final res = await sendOtp(phone);
        return res == null ? errorMessage.value : null;
      },
      onVerifyOtp: (phone, otp) async {
        otpCtrl.setText(otp);
        verifiedResult = await verifyOtp(mobile: phone, otp: otp);
        return verifiedResult == null ? errorMessage.value : null;
      },
    );

    if (verifiedPhone == null || verifiedResult == null) return;
    _syncProfileAndNavigate(verifiedResult!);
  }

  void _syncProfileAndNavigate(
    VerifyOtpResponse result, {
    bool fromGoogle = false,
  }) {
    final user = result.user;
    final profile = UserProfileState.to;

    if (user.mobile.isNotEmpty) {
      profile.phoneNumber.value = user.mobile;
      profile.isPhoneVerified.value = fromGoogle ? user.isPhoneVerified : true;
    } else if (fromGoogle) {
      profile.isPhoneVerified.value = user.isPhoneVerified;
    }
    if (user.resolvedFirstName.isNotEmpty) {
      profile.firstName.value = user.resolvedFirstName;
    }
    if (user.resolvedLastName.isNotEmpty) {
      profile.lastName.value = user.resolvedLastName;
    }
    if (user.email.isNotEmpty) {
      profile.email.value = user.email;
      profile.isEmailVerified.value = fromGoogle ? true : user.isEmailVerified;
    }

    if (Get.isRegistered<FirebaseNotificationServices>()) {
      Get.find<FirebaseNotificationServices>().syncFcmToken();
    }

    Get.offAllNamed(
      user.isProfileComplete ? AppRoutes.main : AppRoutes.completeProfile,
    );
  }

  Null _fail(String message, {required String fallback}) {
    final resolved = message.isNotEmpty ? message : fallback;
    errorMessage.value = resolved;
    printMessage('⚠️ Auth error: $resolved');
    return null;
  }
}
