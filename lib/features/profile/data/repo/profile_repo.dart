import 'package:dio/dio.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:rides_sharing/base/base_repository.dart';
import 'package:rides_sharing/core/network/api_constants.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/features/profile/data/model/profile_model.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';

abstract class ProfileRepo extends BaseRepository {
  Future<ProfileModel> fetchMe();

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? dateOfBirth,
    String? miniBio,
  });

  Future<String?> uploadProfilePhoto(String filePath);

  Future<void> updatePreferences(List<String> preferences);

  Future<void> sendPhoneOtp(String mobile);

  Future<void> verifyPhoneOtp({required String mobile, required String otp});

  Future<Map<String, dynamic>> submitGovtId({
    required String idType,
    required String idNumber,
    required String photoPath,
  });

  Future<List<UserVehicle>> getVehicles();

  Future<UserVehicle> addVehicle(UserVehicle vehicle);

  Future<UserVehicle> updateVehicle(UserVehicle vehicle);

  Future<void> deleteVehicle(int id);
}

class ProfileRepoImpl implements ProfileRepo {
  final api = Get.find<ApiServices>();

  @override
  Future<ProfileModel> fetchMe() async {
    final response = await api.get(ApiConstants.me, isUserRequired: true);
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to load profile.',
      );
    }
    if (response.data is! Map) {
      throw Exception('Invalid profile response format.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  @override
  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? dateOfBirth,
    String? miniBio,
  }) async {
    final response = await api.callPutApi(
      ApiConstants.profile,
      req: <String, dynamic>{
        'first_name': ?firstName,
        'last_name': ?lastName,
        'email': ?email,
        'date_of_birth': ?dateOfBirth,
        'mini_bio': ?miniBio,
      },
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to update profile.',
      );
    }
  }

  @override
  Future<String?> uploadProfilePhoto(String filePath) async {
    final formData = FormData.fromMap(<String, dynamic>{
      'photo': await MultipartFile.fromFile(filePath),
    });
    final response = await api.post(
      ApiConstants.profilePhoto,
      multipartRequest: formData,
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to upload profile photo.',
      );
    }
    if (response.data is Map) {
      final map = response.data as Map;
      final url = map['avatar_url'] ?? map['profile_photo_url'];
      return url?.toString();
    }
    return null;
  }

  @override
  Future<void> updatePreferences(List<String> preferences) async {
    final response = await api.callPutApi(
      ApiConstants.profilePreferences,
      req: <String, dynamic>{'travel_preferences': preferences},
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to update travel preferences.',
      );
    }
  }

  @override
  Future<void> sendPhoneOtp(String mobile) async {
    final response = await api.post(
      ApiConstants.profilePhoneSendOtp,
      req: <String, dynamic>{'mobile': mobile},
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty ? response.message : 'Failed to send OTP.',
      );
    }
  }

  @override
  Future<void> verifyPhoneOtp({
    required String mobile,
    required String otp,
  }) async {
    final response = await api.post(
      ApiConstants.profilePhoneVerifyOtp,
      req: <String, dynamic>{'mobile': mobile, 'otp': otp},
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'OTP verification failed.',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> submitGovtId({
    required String idType,
    required String idNumber,
    required String photoPath,
  }) async {
    final formData = FormData.fromMap(<String, dynamic>{
      'id_type': idType,
      'id_number': idNumber,
      'id_photo': await MultipartFile.fromFile(photoPath),
    });
    final response = await api.post(
      ApiConstants.profileGovtId,
      multipartRequest: formData,
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to submit Govt. ID.',
      );
    }
    return response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : <String, dynamic>{};
  }

  @override
  Future<List<UserVehicle>> getVehicles() async {
    final response = await api.get(
      ApiConstants.vehicles,
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch vehicles.',
      );
    }
    final raw = response.data;
    final dynamic items =
        raw is Map ? (raw['items'] ?? raw['vehicles']) : raw;
    if (items is! List) {
      return <UserVehicle>[];
    }
    return items
        .whereType<Map>()
        .map((e) => UserVehicle.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<UserVehicle> addVehicle(UserVehicle vehicle) async {
    final response = await api.post(
      ApiConstants.vehicles,
      req: vehicle.toJson(),
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to add vehicle.',
      );
    }
    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      final vMap = map['vehicle'] is Map
          ? Map<String, dynamic>.from(map['vehicle'] as Map)
          : map;
      return UserVehicle.fromJson(vMap);
    }
    return vehicle;
  }

  @override
  Future<UserVehicle> updateVehicle(UserVehicle vehicle) async {
    final response = await api.callPutApi(
      ApiConstants.vehicleById(vehicle.id),
      req: vehicle.toJson(),
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to update vehicle.',
      );
    }
    if (response.data is Map) {
      final map = Map<String, dynamic>.from(response.data as Map);
      final vMap = map['vehicle'] is Map
          ? Map<String, dynamic>.from(map['vehicle'] as Map)
          : map;
      return UserVehicle.fromJson(vMap);
    }
    return vehicle;
  }

  @override
  Future<void> deleteVehicle(int id) async {
    final response = await api.callDeleteApi(
      ApiConstants.vehicleById(id),
      isUserRequired: true,
    );
    if (!response.status) {
      throw Exception(
        response.message.isNotEmpty
            ? response.message
            : 'Failed to delete vehicle.',
      );
    }
  }
}
