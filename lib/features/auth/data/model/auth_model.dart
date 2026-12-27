import 'package:rides_sharing/base/base_data_model.dart';

class SendOtpResponse extends BaseDataModel {
  SendOtpResponse({
    required this.mobile,
    required this.expiresInSeconds,
  });

  final String mobile;
  final int expiresInSeconds;

  factory SendOtpResponse.fromJson(
    Map<String, dynamic> json, {
    String fallbackMobile = '',
  }) {
    final m = _AuthModelParser();
    final parsedMobile = m.safeString(json['mobile']);
    return SendOtpResponse(
      mobile: parsedMobile.isNotEmpty ? parsedMobile : fallbackMobile,
      expiresInSeconds: m.safeInt(json['expires_in_seconds'], defaultValue: 600),
    );
  }

  factory SendOtpResponse.fromData(
    dynamic data, {
    required String fallbackMobile,
  }) {
    if (data is Map) {
      return SendOtpResponse.fromJson(
        Map<String, dynamic>.from(data),
        fallbackMobile: fallbackMobile,
      );
    }
    return SendOtpResponse(mobile: fallbackMobile, expiresInSeconds: 600);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'mobile': mobile,
      'expires_in_seconds': expiresInSeconds,
    };
  }
}

class VerifyOtpResponse {
  const VerifyOtpResponse({
    required this.token,
    required this.user,
    this.isNewUser = false,
  });

  final String token;
  final AuthModel user;
  final bool isNewUser;

  bool get hasToken => token.isNotEmpty;

  factory VerifyOtpResponse.fromJson(
    Map<String, dynamic> json, {
    String fallbackMobile = '',
  }) {
    final m = _AuthModelParser();
    final rawToken = json['token'] ?? json['access_token'] ?? '';
    final rawUser = json['user'];
    final userMap = rawUser is Map ? Map<String, dynamic>.from(rawUser) : json;
    final parsedUser = AuthModel.fromJson(userMap);

    return VerifyOtpResponse(
      token: m.safeString(rawToken),
      user: parsedUser.mobile.isNotEmpty || fallbackMobile.isEmpty
          ? parsedUser
          : parsedUser.copyWith(mobile: fallbackMobile),
      isNewUser: m.safeBool(json['is_new_user']),
    );
  }

  factory VerifyOtpResponse.fromData(
    dynamic data, {
    required String fallbackMobile,
  }) {
    final map = data is Map
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    return VerifyOtpResponse.fromJson(map, fallbackMobile: fallbackMobile);
  }
}

class AuthModel extends BaseDataModel {
  AuthModel({
    this.id = 0,
    this.googleId = '',
    this.name = '',
    this.firstName = '',
    this.lastName = '',
    this.mobile = '',
    this.email = '',
    this.avatarUrl,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isVerified = false,
    this.isProfileComplete = false,
    this.role = '',
  });

  final int id;
  final String googleId;
  final String name;
  final String firstName;
  final String lastName;
  final String mobile;
  final String email;
  final String? avatarUrl;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isVerified;
  final bool isProfileComplete;
  final String role;

  /// Resolves first name from `first_name`, falling back to the first word of `name`.
  String get resolvedFirstName {
    if (firstName.isNotEmpty) return firstName;
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.first;
  }

  /// Resolves last name from `last_name`, falling back to remaining words of `name`.
  String get resolvedLastName {
    if (lastName.isNotEmpty) return lastName;
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  AuthModel copyWith({
    int? id,
    String? googleId,
    String? name,
    String? firstName,
    String? lastName,
    String? mobile,
    String? email,
    String? avatarUrl,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isVerified,
    bool? isProfileComplete,
    String? role,
  }) {
    return AuthModel(
      id: id ?? this.id,
      googleId: googleId ?? this.googleId,
      name: name ?? this.name,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isVerified: isVerified ?? this.isVerified,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      role: role ?? this.role,
    );
  }

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    final m = _AuthModelParser();
    return AuthModel(
      id: m.safeInt(json['id']),
      googleId: m.safeString(json['google_id']),
      name: m.safeString(json['name']),
      firstName: m.safeString(json['first_name']),
      lastName: m.safeString(json['last_name']),
      mobile: m.safeString(json['mobile']),
      email: m.safeString(json['email']),
      avatarUrl: json['avatar_url']?.toString(),
      isEmailVerified: m.safeBool(json['is_email_verified']),
      isPhoneVerified: m.safeBool(json['is_phone_verified']),
      isVerified: m.safeBool(json['is_verified']),
      isProfileComplete: m.safeBool(json['is_profile_complete']),
      role: m.safeString(json['role']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'google_id': googleId,
      'name': name,
      'first_name': firstName,
      'last_name': lastName,
      'mobile': mobile,
      'email': email,
      'avatar_url': avatarUrl,
      'is_email_verified': isEmailVerified,
      'is_phone_verified': isPhoneVerified,
      'is_verified': isVerified,
      'is_profile_complete': isProfileComplete,
      'role': role,
    };
  }
}

class _AuthModelParser extends BaseDataModel {}
