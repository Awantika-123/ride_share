import 'package:rides_sharing/base/base_data_model.dart';
import 'package:rides_sharing/features/auth/data/model/auth_model.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';

/// Strongly typed response model for `GET /auth/me`.
class ProfileModel extends BaseDataModel {
  ProfileModel({
    required this.user,
    this.gender,
    this.dateOfBirth,
    this.avatarUrl,
    this.miniBio = '',
    this.travelPreferences = const <String>[],
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isDriverVerified = false,
    this.isVerified = false,
    this.driverVerificationStatus = 'none',
    this.accountStatus = 'active',
    this.isProfileComplete = false,
    this.govtIdType = '',
    this.govtIdNumber = '',
    this.govtIdStatus = '',
    this.govtIdPhotoUrl,
    this.neverCancels = true,
    this.averageRating = 0,
    this.totalReviews = 0,
    this.memberSince = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.deletionRequestedAt,
    this.unreadNotifications = 0,
    this.vehiclesCount = 0,
    this.hasVehiclesKey = false,
    this.vehicles = const <UserVehicle>[],
  });

  final AuthModel user;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? avatarUrl;
  final String miniBio;
  final List<String> travelPreferences;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isDriverVerified;
  final bool isVerified;
  final String driverVerificationStatus;
  final String accountStatus;
  final bool isProfileComplete;
  final String govtIdType;
  final String govtIdNumber;
  final String govtIdStatus;
  final String? govtIdPhotoUrl;
  final bool neverCancels;
  final double averageRating;
  final int totalReviews;
  final String memberSince;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final DateTime? deletionRequestedAt;
  final int unreadNotifications;
  final int vehiclesCount;
  final bool hasVehiclesKey;
  final List<UserVehicle> vehicles;

  bool get isDriverApproved =>
      isDriverVerified ||
      isVerified ||
      driverVerificationStatus.toLowerCase() == 'approved' ||
      govtIdStatus.toLowerCase() == 'approved' ||
      govtIdStatus.toLowerCase() == 'verified';

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final m = _ProfileParser();
    final userMap = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : json;

    final reliability = userMap['reliability'] is Map
        ? Map<String, dynamic>.from(userMap['reliability'] as Map)
        : const <String, dynamic>{};

    final govtId = userMap['govt_id'] is Map
        ? Map<String, dynamic>.from(userMap['govt_id'] as Map)
        : const <String, dynamic>{};

    final rawVehicles = userMap['vehicles'];
    final hasVehiclesKey = rawVehicles is List;
    final vehicles = rawVehicles is List
        ? rawVehicles
              .whereType<Map>()
              .map(
                (entry) =>
                    UserVehicle.fromJson(Map<String, dynamic>.from(entry)),
              )
              .toList()
        : <UserVehicle>[];

    final avatarRaw = userMap['profile_photo_url'] ?? userMap['avatar_url'];
    final avatarUrl =
        avatarRaw != null && avatarRaw.toString().trim().isNotEmpty
            ? avatarRaw.toString().trim()
            : null;

    final driverVerificationStatus = m.safeString(
      userMap['driver_verification_status'],
      defaultValue: 'none',
    );
    final govtStatus = m.safeString(
      govtId['status'],
      defaultValue: driverVerificationStatus,
    );

    final isPhoneVerified =
        m.safeBool(userMap['is_phone_verified']) ||
        m.safeBool(userMap['mobile_verified']);
    final isProfileComplete =
        m.safeBool(userMap['is_profile_complete']) ||
        m.safeBool(userMap['profile_completed']);

    return ProfileModel(
      user: AuthModel.fromJson(userMap),
      gender: m.parseNullableString(userMap['gender']),
      dateOfBirth: m.parseNullableDateTime(
        userMap['date_of_birth'] ?? userMap['dob'],
      ),
      avatarUrl: avatarUrl,
      miniBio: m.safeString(userMap['mini_bio'] ?? userMap['bio']),
      travelPreferences: m.safeList<String>(
        userMap['travel_preferences'],
        (e) => e.toString(),
      ),
      isEmailVerified: m.safeBool(userMap['is_email_verified']),
      isPhoneVerified: isPhoneVerified,
      isDriverVerified: m.safeBool(userMap['is_driver_verified']),
      isVerified: m.safeBool(userMap['is_verified']),
      driverVerificationStatus: driverVerificationStatus,
      accountStatus: m.safeString(userMap['status'], defaultValue: 'active'),
      isProfileComplete: isProfileComplete,
      govtIdType: m.safeString(govtId['type'] ?? govtId['id_type']),
      govtIdNumber: m.safeString(
        govtId['number_masked'] ?? govtId['number'] ?? govtId['id_number'],
      ),
      govtIdStatus: govtStatus,
      govtIdPhotoUrl: m.parseNullableString(govtId['photo_url']),
      neverCancels: m.safeBool(
        reliability['never_cancels'],
        defaultValue: true,
      ),
      averageRating: m.safeDouble(
        userMap['average_rating'] ?? reliability['rating'],
      ),
      totalReviews: m.safeInt(
        userMap['total_reviews'] ?? reliability['reviews_count'],
      ),
      memberSince: m.safeString(userMap['member_since']),
      emergencyContactName: m.safeString(userMap['emergency_contact_name']),
      emergencyContactPhone: m.safeString(userMap['emergency_contact_phone']),
      deletionRequestedAt: m.parseNullableDateTime(
        userMap['deletion_requested_at'],
      ),
      unreadNotifications: m.safeInt(json['unread_notifications']),
      vehiclesCount: m.safeInt(json['vehicles_count']),
      hasVehiclesKey: hasVehiclesKey,
      vehicles: vehicles,
    );
  }
}

class _ProfileParser extends BaseDataModel {
  String? parseNullableString(dynamic v) {
    if (v == null) return null;
    final trimmed = v.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  DateTime? parseNullableDateTime(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }
}
