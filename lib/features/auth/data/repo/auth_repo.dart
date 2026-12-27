import 'dart:io';

import 'package:get/get.dart';
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/auth/data/model/auth_model.dart';

abstract class AuthRepo extends BaseRepository {
  Future<ResponseModel> sendOtp({
    required String mobile,
    String purpose = 'login',
  });

  Future<ResponseModel> verifyOtp({
    required String mobile,
    required String otp,
    String deviceName = 'flutter',
  });

  Future<VerifyOtpResponse> googleLogin({
    required String idToken,
    String? accessToken,
    String? email,
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String deviceName = 'flutter',
    String? fcmToken,
  });

  Future<AuthModel> fetchMe();

  Future<void> logout();

  Future<void> registerFcmToken({
    required String token,
    String? deviceType,
  });
}

class AuthRepoImpl implements AuthRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<ResponseModel> sendOtp({
    required String mobile,
    String purpose = 'login',
  }) {
    return api.post(
      ApiConstants.sendOtp,
      req: <String, dynamic>{'mobile': mobile, 'purpose': purpose},
      isUserRequired: false,
    );
  }

  @override
  Future<ResponseModel> verifyOtp({
    required String mobile,
    required String otp,
    String deviceName = 'flutter',
  }) {
    return api.post(
      ApiConstants.verifyOtp,
      req: <String, dynamic>{
        'mobile': mobile,
        'otp': otp,
        'device_name': deviceName,
      },
      isUserRequired: false,
    );
  }

  @override
  Future<VerifyOtpResponse> googleLogin({
    required String idToken,
    String? accessToken,
    String? email,
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String deviceName = 'flutter',
    String? fcmToken,
  }) async {
    final platform = Platform.isIOS ? 'ios' : 'android';
    final response = await api.post(
      ApiConstants.googleLogin,
      req: <String, dynamic>{
        'id_token': idToken,
        if (accessToken != null && accessToken.isNotEmpty)
          'access_token': accessToken,
        if (email != null && email.isNotEmpty) 'email': email,
        if (firstName != null && firstName.isNotEmpty) 'first_name': firstName,
        if (lastName != null && lastName.isNotEmpty) 'last_name': lastName,
        if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
        'device_name': deviceName,
        'platform': platform,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
      },
      isUserRequired: false,
    );

    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Google login failed.',
      );
    }

    return VerifyOtpResponse.fromData(response.data, fallbackMobile: '');
  }

  @override
  Future<AuthModel> fetchMe() async {
    final response = await api.get(ApiConstants.me, isUserRequired: true);
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch profile.',
      );
    }

    final raw = response.data;
    if (raw is! Map) {
      throw Exception('Invalid profile response format.');
    }

    final userMap = raw['user'] is Map
        ? Map<String, dynamic>.from(raw['user'] as Map)
        : Map<String, dynamic>.from(raw);
    return AuthModel.fromJson(userMap);
  }

  @override
  Future<void> logout() async {
    final response = await api.post(
      ApiConstants.logout,
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty ? response.message : 'Logout failed.',
      );
    }
  }

  @override
  Future<void> registerFcmToken({
    required String token,
    String? deviceType,
  }) async {
    final platform = deviceType ?? (Platform.isIOS ? 'ios' : 'android');
    final response = await api.post(
      ApiConstants.fcmToken,
      req: <String, dynamic>{
        'fcm_token': token,
        'platform': platform,
      },
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to register FCM token.',
      );
    }
  }
}
