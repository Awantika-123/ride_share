import 'package:rides_sharing/base/base_data_model.dart';

class AppBannerModel extends BaseDataModel {
  AppBannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.actionUrl,
  });

  final int id;
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String? actionUrl;

  factory AppBannerModel.fromJson(Map<String, dynamic> json) {
    final m = _InitModelParser();
    return AppBannerModel(
      id: m.safeInt(json['id']),
      title: m.safeString(json['title']),
      subtitle: m.safeString(json['subtitle']),
      imageUrl: json['image_url']?.toString(),
      actionUrl: json['action_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'action_url': actionUrl,
    };
  }
}

class InitModel extends BaseDataModel {
  InitModel({
    this.appName = 'RideShare India',
    this.currency = 'INR',
    this.currencySymbol = '₹',
    this.timezone = 'Asia/Kolkata',
    this.supportEmail = '',
    this.supportPhone = '',
    this.minSeats = 1,
    this.maxSeats = 6,
    this.pickupProximityKm = 25,
    this.dropProximityKm = 25,
    this.maxDetourKm = 20,
    this.paymentsEnabled = false,
    this.commissionPercent = 0,
    this.requireDriverVerification = false,
    this.maintenanceMode = false,
    this.androidVersion = '',
    this.iosVersion = '',
    this.forceUpdate = false,
    this.banners = const <AppBannerModel>[],
  });

  final String appName;
  final String currency;
  final String currencySymbol;
  final String timezone;
  final String supportEmail;
  final String supportPhone;
  final int minSeats;
  final int maxSeats;
  final num pickupProximityKm;
  final num dropProximityKm;
  final num maxDetourKm;
  final bool paymentsEnabled;
  final num commissionPercent;
  final bool requireDriverVerification;
  final bool maintenanceMode;
  final String androidVersion;
  final String iosVersion;
  final bool forceUpdate;
  final List<AppBannerModel> banners;

  factory InitModel.fromJson(Map<String, dynamic> json) {
    final m = _InitModelParser();
    return InitModel(
      appName: m.safeString(json['app_name'], defaultValue: 'RideShare India'),
      currency: m.safeString(json['currency'], defaultValue: 'INR'),
      currencySymbol: m.safeString(json['currency_symbol'], defaultValue: '₹'),
      timezone: m.safeString(json['timezone'], defaultValue: 'Asia/Kolkata'),
      supportEmail: m.safeString(json['support_email']),
      supportPhone: m.safeString(json['support_phone']),
      minSeats: m.safeInt(json['min_seats'], defaultValue: 1),
      maxSeats: m.safeInt(json['max_seats'], defaultValue: 6),
      pickupProximityKm: m.safeNum(
        json['pickup_proximity_km'],
        defaultValue: 25,
      ),
      dropProximityKm: m.safeNum(json['drop_proximity_km'], defaultValue: 25),
      maxDetourKm: m.safeNum(json['max_detour_km'], defaultValue: 20),
      paymentsEnabled: m.safeBool(json['payments_enabled']),
      commissionPercent: m.safeNum(json['commission_percent']),
      requireDriverVerification: m.safeBool(json['require_driver_verification']),
      maintenanceMode: m.safeBool(json['maintenance_mode']),
      androidVersion: m.safeString(json['android_version']),
      iosVersion: m.safeString(json['ios_version']),
      forceUpdate: m.safeBool(json['force_update']),
      banners: m.safeList<AppBannerModel>(
        json['banners'],
        (item) => AppBannerModel.fromJson(
          item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{},
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'app_name': appName,
      'currency': currency,
      'currency_symbol': currencySymbol,
      'timezone': timezone,
      'support_email': supportEmail,
      'support_phone': supportPhone,
      'min_seats': minSeats,
      'max_seats': maxSeats,
      'pickup_proximity_km': pickupProximityKm,
      'drop_proximity_km': dropProximityKm,
      'max_detour_km': maxDetourKm,
      'payments_enabled': paymentsEnabled,
      'commission_percent': commissionPercent,
      'require_driver_verification': requireDriverVerification,
      'maintenance_mode': maintenanceMode,
      'android_version': androidVersion,
      'ios_version': iosVersion,
      'force_update': forceUpdate,
      'banners': banners.map((b) => b.toJson()).toList(),
    };
  }
}

class FaqItemModel extends BaseDataModel {
  FaqItemModel({
    required this.id,
    required this.question,
    required this.answer,
    this.category = '',
  });

  final int id;
  final String question;
  final String answer;
  final String category;

  factory FaqItemModel.fromJson(Map<String, dynamic> json) {
    final m = _InitModelParser();
    return FaqItemModel(
      id: m.safeInt(json['id']),
      question: m.safeString(json['question']),
      answer: m.safeString(json['answer']),
      category: m.safeString(json['category']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'question': question,
      'answer': answer,
      'category': category,
    };
  }
}

class CmsPageModel extends BaseDataModel {
  CmsPageModel({
    required this.slug,
    required this.title,
    required this.content,
    this.updatedAt = '',
  });

  final String slug;
  final String title;
  final String content;
  final String updatedAt;

  factory CmsPageModel.fromJson(Map<String, dynamic> json) {
    final m = _InitModelParser();
    return CmsPageModel(
      slug: m.safeString(json['slug']),
      title: m.safeString(json['title']),
      content: m.safeString(json['content'] ?? json['body']),
      updatedAt: m.safeString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'slug': slug,
      'title': title,
      'content': content,
      'updated_at': updatedAt,
    };
  }
}

class _InitModelParser extends BaseDataModel {}
