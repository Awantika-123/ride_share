class ApiConstants {
  ApiConstants._();

  // Base Config
  static const baseUrl = 'https://rideshare.zentrosoftwares.com';
  static const defaultApiBaseUrl = '$baseUrl/api/v1';

  /// Set if your RideShare backend requires an `X-App-Key` header.
  static const appKey = '';

  // 1. Config & Locations
  static const config = '/config';
  /*
  {
    "status": true,
    "message": "App configuration fetched successfully.",
    "data": {
        "app_name": "RideShare India",
        "currency": "INR",
        "currency_symbol": "₹",
        "timezone": "Asia/Kolkata",
        "support_email": "support@rideshare.in",
        "support_phone": "+91-9876543210",
        "min_seats": 1,
        "max_seats": 6,
        "pickup_proximity_km": 25,
        "drop_proximity_km": 25,
        "max_detour_km": 20,
        "payments_enabled": false,
        "commission_percent": 10,
        "require_driver_verification": false,
        "maintenance_mode": false,
        "android_version": "1.0.0",
        "ios_version": "1.0.0",
        "force_update": false,
        "banners": [
            {
                "id": 1,
                "title": "Share Your Intercity Journey",
                "subtitle": "Save up to 60% on highway travel across India.",
                "image_url": null,
                "action_url": null
            }
        ]
    }
}*/
  static const locationAutocomplete = '/locations/autocomplete';
  static const faqs = '/faqs';
  static String cmsPage(String slug) => '/cms/$slug';
  static const cmsTerms = '/cms/terms';

  // 2. Auth (OTP & Google)
  static const sendOtp = '/auth/send-otp';
  static const verifyOtp = '/auth/verify-otp';
  static const googleLogin = '/auth/google';
  static const me = '/auth/me';
  static const logout = '/auth/logout';
  static const fcmToken = '/auth/fcm-token';

  // 2b. Profile & Vehicles
  static const profile = '/profile';
  static const profilePhoto = '/profile/photo';
  static const profilePreferences = '/profile/preferences';
  static const profilePhoneSendOtp = '/profile/phone/send-otp';
  static const profilePhoneVerifyOtp = '/profile/phone/verify-otp';
  static const profileGovtId = '/profile/govt-id';
  static const vehicles = '/vehicles';
  static String vehicleById(dynamic id) => '/vehicles/$id';

  // 3. Rides
  static const rides = '/rides';
  static const searchRides = '/rides/search';
  static const ridePriceSuggestion = '/rides/price-suggestion';
  static const recentSearches = '/rides/recent-searches';
  static String rideDetails(dynamic id) => '/rides/$id';
  static const myRides = '/my-rides';

  // 4. Bookings
  static const bookings = '/bookings';
  static const myBookings = '/bookings/my';
  static String bookingCancel(dynamic id) => '/bookings/$id/cancel';
  static String bookingAccept(dynamic id) => '/bookings/$id/accept';
  static String bookingReject(dynamic id) => '/bookings/$id/reject';
  static String bookingDecline(dynamic id) => '/bookings/$id/decline';
  static String bookingRate(dynamic id) => '/bookings/$id/rate';

  // 5. Chats / Inbox
  static const chats = '/chats';
  static const chatsStart = '/chats/start';
  static const chatsUnreadCount = '/chats/unread-count';
  static String chatMessages(dynamic chatId) => '/chats/$chatId/messages';
  static String chatRead(dynamic chatId) => '/chats/$chatId/read';

  // 6. Notifications
  static const notifications = '/notifications';
  static String notificationRead(dynamic id) => '/notifications/$id/read';
  static const notificationsReadAll = '/notifications/read-all';
}
