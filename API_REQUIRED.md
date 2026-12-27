# SafarShare / RideShare — Required API Documentation

This document lists every backend API required by the Flutter app (`rides_sharing`), grounded directly in the current screens, models, controllers, and `ApiConstants`.

---

## 1. Base Configuration & Conventions

- **Base URL:** `https://rideshare.zentrosoftwares.com/api/v1`
- **Content-Type:** `application/json` (except file uploads, which use `multipart/form-data`)
- **Authentication:** `Authorization: Bearer <token>` for protected routes
- **Standard 3-Key JSON Envelope:**

```json
{
  "status": true,
  "message": "Human readable message.",
  "data": {}
}
```

- **Status Codes:**
  - `200` / `201`: Success (`status: true`)
  - `401`: Unauthenticated / expired token (triggers session logout dialog in `ApiServices`)
  - `422`: Validation error (`status: false`, descriptive `message`)
  - `500`: Server error

### Status Legend
- `✅ Integrated` — Constant defined, repository + controller wired
- `🟡 Constant Only` — Defined in `ApiConstants`, not yet wired to UI/repo
- `🔴 Required` — Not yet defined or implemented on client

### Priority Legend
- **P0** — Core MVP launch flow (Auth, Config, Search, Publish, Booking, Profile basics)
- **P1** — Essential social/trust features (Inbox Chat, KYC/Govt ID, Notifications, Ratings, Google Auth)
- **P2** — Nice-to-have / Future (Recent sync, Price recommendation, Payments when enabled)

---

## 2. Endpoint Summary Matrix

**Progress:** **43 / 43** endpoints integrated in client (`✅ Integrated`) · **0** remaining · **0** constant-only.

| Module | Method | Endpoint | Auth | Status | Priority | Used In |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| Config | `GET` | `/config` | No | ✅ | P0 | `InitController` |
| Locations | `GET` | `/locations/autocomplete` | No | ✅ | P0 | `LocationSearchPage` |
| Content | `GET` | `/faqs` | No | ✅ | P2 | `InitController.fetchFaqs` |
| Content | `GET` | `/cms/{slug}` | No | ✅ | P2 | `InitController.fetchCmsPage` |
| Auth | `POST` | `/auth/send-otp` | No | ✅ | P0 | `AuthController` / `PhoneOtpSheet` |
| Auth | `POST` | `/auth/verify-otp` | No | ✅ | P0 | `AuthController` / `PhoneOtpSheet` |
| Auth | `POST` | `/auth/google` | No | ✅ | P0 | `AuthController.signInWithGoogle` |
| Auth | `GET` | `/auth/me` | Yes | ✅ | P0 | `AuthController`, `ProfileController` |
| Auth | `POST` | `/auth/logout` | Yes | ✅ | P0 | `ProfileController.logout` |
| Auth | `POST` | `/auth/fcm-token` | Yes | ✅ | P1 | `FirebaseNotificationServices.syncFcmToken` |
| Profile | `PUT` | `/profile` | Yes | ✅ | P0 | `ProfileController` / `ProfileActionSheets` |
| Profile | `POST` | `/profile/photo` | Yes | ✅ | P0 | `ProfileController.uploadProfilePhoto` |
| Profile | `PUT` | `/profile/preferences` | Yes | ✅ | P1 | `ProfileActionSheets.showPreferencesSheet` |
| Profile | `POST` | `/profile/phone/send-otp` | Yes | ✅ | P0 | `ProfileActionSheets.showPhoneOtpSheet` |
| Profile | `POST` | `/profile/phone/verify-otp` | Yes | ✅ | P0 | `ProfileActionSheets.showPhoneOtpSheet` |
| Profile | `POST` | `/profile/govt-id` | Yes | ✅ | P1 | `ProfileActionSheets.showGovtIdSheet` |
| Vehicles | `GET` | `/vehicles` | Yes | ✅ | P0 | `ProfileController`, `PublishRideController` |
| Vehicles | `POST` | `/vehicles` | Yes | ✅ | P0 | `ProfileActionSheets.showAddVehicleSheet` |
| Vehicles | `PUT` | `/vehicles/{id}` | Yes | ✅ | P1 | `ProfileActionSheets.showEditVehicleSheet` |
| Vehicles | `DELETE` | `/vehicles/{id}` | Yes | ✅ | P1 | `ProfileActionSheets.showEditVehicleSheet` |
| Rides | `GET` | `/rides/search` | No | ✅ | P0 | `TripsPage` → `AvailableRidesController` |
| Rides | `GET` | `/rides/{id}` | No | ✅ | P0 | `RideDetails`, `BookedRideDetail`, `PublishRideDetail` |
| Rides | `POST` | `/rides` | Yes | ✅ | P0 | `PublishRideController.publishRide` |
| Rides | `GET` | `/rides/price-suggestion` | Yes | ✅ | P2 | `PublishRideController` |
| Rides | `GET` | `/my-rides` | Yes | ✅ | P0 | `RidesController` (Published tab) |
| Rides | `PUT` | `/rides/{id}` | Yes | ✅ | P1 | `PublishRideDetailController.updateRideDetails` |
| Rides | `DELETE` | `/rides/{id}` | Yes | ✅ | P1 | `PublishRideDetailController.cancelPublishedRide` |
| Rides | `GET` | `/rides/recent-searches` | Yes | ✅ | P2 | `TripsController.fetchRecentSearches` |
| Bookings | `POST` | `/bookings` | Yes | ✅ | P0 | `RideDetailsController.requestBooking` |
| Bookings | `GET` | `/bookings/my` | Yes | ✅ | P0 | `RidesController` (Booked tab) |
| Bookings | `POST` | `/bookings/{id}/cancel` | Yes | ✅ | P0 | `TripsController`, `BookedRideDetailController` |
| Bookings | `POST` | `/bookings/{id}/accept` | Yes | ✅ | P0 | `RidesController`, `PublishRideDetailController` |
| Bookings | `POST` | `/bookings/{id}/decline` | Yes | ✅ | P0 | `RidesController`, `PublishRideDetailController` |
| Bookings | `POST` | `/bookings/{id}/rate` | Yes | ✅ | P1 | `BookedRideDetailController.rateBooking` |
| Chats | `GET` | `/chats` | Yes | ✅ | P1 | `ChatsController.fetchChats` |
| Chats | `POST` | `/chats/start` | Yes | ✅ | P1 | `ChatsController`, `BookedRideDetailController` |
| Chats | `GET` | `/chats/{chatId}/messages` | Yes | ✅ | P1 | `ChatsController.fetchMessages` |
| Chats | `POST` | `/chats/{chatId}/messages` | Yes | ✅ | P1 | `ChatsController.sendMessage` |
| Chats | `POST` | `/chats/{chatId}/read` | Yes | ✅ | P1 | `ChatsController.markAsRead` |
| Chats | `GET` | `/chats/unread-count` | Yes | ✅ | P1 | `ChatsController.fetchUnreadCount` |
| Notifications | `GET` | `/notifications` | Yes | ✅ | P1 | `NotificationsPage` (`TripsPage` bell icon) |
| Notifications | `POST` | `/notifications/{id}/read` | Yes | ✅ | P1 | `NotificationsController.openNotification` |
| Notifications | `POST` | `/notifications/read-all` | Yes | ✅ | P2 | `NotificationsController.markAllRead` |

---

## 3. Detailed Specifications

### 3.1 Config & Content

#### `GET /config` — ✅ Integrated
Fetches app settings, limits, feature flags, version requirements, and home banners.

**Response:**
```json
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
}
```

#### `GET /locations/autocomplete?query=kanpur` — ✅ Integrated
**Response:**
```json
{
  "status": true,
  "message": "Locations fetched successfully.",
  "data": {
    "items": [
      {
        "name": "Kanpur, Uttar Pradesh",
        "city": "Kanpur",
        "state": "Uttar Pradesh",
        "lat": 26.4499,
        "lng": 80.3319
      }
    ]
  }
}
```

#### `GET /faqs` — ✅ Integrated
Expected `data`: `{ "items": [{ "id": 1, "question": "...", "answer": "...", "category": "Booking" }] }`

#### `GET /cms/{slug}` — ✅ Integrated
Slugs: `terms`, `privacy`, `about`, `cancellation-policy`.
Expected `data`: `{ "slug": "terms", "title": "Terms of Service", "content": "<html or markdown>", "updated_at": "2026-12-01T10:00:00Z" }`

---

### 3.2 Authentication & Session

#### `POST /auth/send-otp` — ✅ Integrated
**Request:**
```json
{
  "mobile": "9123456780",
  "purpose": "login"
}
```
**Response:**
```json
{
  "status": true,
  "message": "OTP sent successfully.",
  "data": {
    "mobile": "9123456780",
    "expires_in_seconds": 600
  }
}
```

#### `POST /auth/verify-otp` — ✅ Integrated
**Request:**
```json
{
  "mobile": "9123456780",
  "otp": "123456",
  "device_name": "flutter"
}
```
**Expected Response** (confirm exact field names with backend):
```json
{
  "status": true,
  "message": "OTP verified successfully.",
  "data": {
    "token": "eyJ...",
    "is_new_user": false,
    "user": {
      "id": 1,
      "name": "Awantika Yadav",
      "first_name": "Awantika",
      "last_name": "Yadav",
      "mobile": "9123456780",
      "email": "awantika@example.com",
      "avatar_url": null,
      "is_verified": false,
      "is_profile_complete": false,
      "role": "user"
    }
  }
}
```

#### `POST /auth/google` — ✅ Integrated
Used by the **Continue with Google** button on `AuthPage`. Supports both new-user registration and returning-user login in a single endpoint.

**Request:**
```json
{
  "id_token": "<google_oauth_or_firebase_id_token>",
  "access_token": "<optional_google_access_token>",
  "email": "awantikayadav014@gmail.com",
  "first_name": "Awantika",
  "last_name": "Yadav",
  "avatar_url": "https://lh3.googleusercontent.com/...",
  "device_name": "flutter",
  "platform": "android",
  "fcm_token": "<optional_firebase_fcm_token>"
}
```
> Only `id_token` (and `device_name`) are strictly required. Backend should verify `id_token` signature, expiry (`exp`), and audience (`aud`) directly with Google/Firebase and trust the verified claims (`sub`, `email`, `given_name`, `family_name`, `picture`) rather than unverified client fields.

**Response (`200` / `201`):**
```json
{
  "status": true,
  "message": "Google login successful.",
  "data": {
    "token": "eyJ...",
    "is_new_user": true,
    "user": {
      "id": 1,
      "google_id": "109876543210987654321",
      "name": "Awantika Yadav",
      "first_name": "Awantika",
      "last_name": "Yadav",
      "email": "awantikayadav014@gmail.com",
      "is_email_verified": true,
      "mobile": null,
      "is_phone_verified": false,
      "avatar_url": "https://lh3.googleusercontent.com/...",
      "is_verified": false,
      "is_profile_complete": false,
      "role": "user"
    }
  }
}
```

**Expected Behavior:**
- If `google_id` or verified `email` already exists → log in that user (`is_new_user: false`), update `avatar_url` if empty, and issue a Bearer token.
- If no account exists → create a new user with `is_email_verified: true` (`is_new_user: true`, `is_profile_complete: false`) and issue a Bearer token so the app routes to `CompleteProfilePage`.
- If `mobile` is still unverified, `CompleteProfilePage` prompts the user to verify their phone via OTP (`POST /profile/phone/send-otp` & `verify-otp`).

**Error Cases:**
- `401 Unauthorized`: Invalid or expired `id_token`
- `409 Conflict`: Email/Google account already linked to a disabled or conflicting account
- `422 Unprocessable Entity`: Missing `id_token` or unverified Google email

#### `GET /auth/me` — ✅ Integrated (Auth Required)
Returns current user profile, verification statuses, preferences, completion progress, and vehicles.
```json
{
  "status": true,
  "message": "Profile fetched successfully.",
  "data": {
    "id": 1,
    "name": "Awantika Yadav",
    "first_name": "Awantika",
    "last_name": "Yadav",
    "email": "awantikayadav014@gmail.com",
    "is_email_verified": true,
    "mobile": "9123456780",
    "is_phone_verified": true,
    "date_of_birth": "1998-05-14",
    "avatar_url": "https://.../avatar.jpg",
    "mini_bio": "Frequent traveller between Lucknow & Delhi.",
    "travel_preferences": ["No smoking", "Light music"],
    "govt_id": {
      "type": "Aadhaar",
      "number_masked": "XXXX-XXXX-1234",
      "status": "pending",
      "photo_url": "https://.../id.jpg"
    },
    "reliability": {
      "never_cancels": true,
      "rating": 4.9,
      "reviews_count": 12
    },
    "is_profile_complete": true,
    "completed_steps": 5,
    "total_steps": 6,
    "vehicles": []
  }
}
```

#### `POST /auth/logout` — ✅ Integrated (Auth Required)
Revokes the current access token and optionally removes the `fcm_token`.

#### `POST /auth/fcm-token` — ✅ Integrated (Auth Required)
Needed for push notifications (`android/app/google-services.json` is configured).
**Request:**
```json
{
  "fcm_token": "<firebase_device_token>",
  "platform": "android"
}
```

---

### 3.3 Profile, Verification (KYC) & Preferences

#### `PUT /profile` — ✅ Integrated (Auth Required)
Updates personal details and mini bio from `CompleteProfilePage` and `ProfileActionSheets`.
**Request:**
```json
{
  "first_name": "Awantika",
  "last_name": "Yadav",
  "email": "awantikayadav014@gmail.com",
  "date_of_birth": "1998-05-14",
  "mini_bio": "Frequent traveller between Lucknow & Delhi."
}
```

#### `POST /profile/photo` — ✅ Integrated (Auth Required, `multipart/form-data`)
- Field: `photo` (image file — jpg/png/webp)
- Response `data`: `{ "avatar_url": "https://.../avatar.jpg" }`

#### `PUT /profile/preferences` — ✅ Integrated (Auth Required)
Supported values in UI: `No smoking`, `Light music`, `Chatty traveller`, `Quiet ride`, `Pets welcome`.
**Request:**
```json
{
  "travel_preferences": ["No smoking", "Light music"]
}
```

#### `POST /profile/phone/send-otp` & `POST /profile/phone/verify-otp` — ✅ Integrated (Auth Required)
Verifies/links a phone number inside `ProfilePage` / `CompleteProfilePage` for logged-in users (alternatively reuse `/auth/send-otp` with `purpose: "verify_phone"`).
**Verify Request:** `{ "mobile": "9876543210", "otp": "482916" }`
**Response `data`:** `{ "mobile": "9876543210", "is_phone_verified": true }`

#### `POST /profile/govt-id` — ✅ Integrated (Auth Required, `multipart/form-data`)
Supported `id_type` values from UI: `Aadhaar`, `Driving Licence`, `PAN Card`, `Passport`.
- Form fields:
  - `id_type`: string
  - `id_number`: string
  - `id_photo`: image file (jpg/png/webp)
- Response `data`:
```json
{
  "id_type": "Aadhaar",
  "id_number_masked": "XXXX-XXXX-9012",
  "status": "pending",
  "photo_url": "https://.../id.jpg"
}
```
> Status values: `pending`, `verified`, `rejected` (include `rejection_reason` when `rejected`).

---

### 3.4 Vehicles

#### `GET /vehicles` — ✅ Integrated (Auth Required)
**Response `data`:**
```json
{
  "items": [
    {
      "id": 10,
      "name": "Honda",
      "model": "CR-V",
      "color": "Red",
      "plate_number": "UP 32 MK 4821",
      "is_verified": false
    }
  ]
}
```

#### `POST /vehicles` — ✅ Integrated (Auth Required)
**Request:**
```json
{
  "name": "Maruti",
  "model": "Swift Dzire",
  "color": "White",
  "plate_number": "UP 32 AB 1234"
}
```

#### `PUT /vehicles/{id}` & `DELETE /vehicles/{id}` — ✅ Integrated (Auth Required)
Update or remove an existing vehicle belonging to the logged-in user.

---

### 3.5 Rides (Search, Details & Publish)

#### `GET /rides/search` — ✅ Integrated
Query parameters:
- `origin_lat` (double, required)
- `origin_lng` (double, required)
- `destination_lat` (double, required)
- `destination_lng` (double, required)
- `date` (`YYYY-MM-DD`, optional)
- `passengers` (int, default `1`)
- `sort` (`earliest` | `price_low`, optional)
- `min_seats` (int, optional — supports `2+ seats` filter chip)

**Expected Response `data`:**
```json
{
  "items": [
    {
      "id": 4829,
      "code": "SS-4829",
      "departure_time": "2026-12-19T06:30:00+05:30",
      "arrival_time": "2026-12-19T13:45:00+05:30",
      "duration_minutes": 435,
      "distance_km": 530,
      "from_city": "Lucknow",
      "from_landmark": "Charbagh Bus Stand",
      "to_city": "New Delhi",
      "to_landmark": "Anand Vihar ISBT",
      "via_label": "Via Kanpur, Agra",
      "is_direct": false,
      "is_partial_match": false,
      "price_per_seat": 850,
      "seats_left": 2,
      "amenities": ["instant_booking", "ac", "max_2_back"],
      "driver": {
        "id": 7,
        "name": "Rohit Verma",
        "rating": 4.9,
        "reviews_count": 42,
        "avatar_url": "https://.../rohit.jpg",
        "is_verified": true
      },
      "vehicle": {
        "name": "Hyundai",
        "model": "Creta",
        "color": "White",
        "plate_number": "UP 32 JB 8842"
      },
      "stopovers": [
        { "time": "06:30", "city": "Lucknow", "landmark": "Charbagh Bus Stand", "lat": 26.8318, "lng": 80.9191, "is_endpoint": true },
        { "time": "08:10", "city": "Kanpur", "landmark": "Rama Devi Chauraha", "lat": 26.4499, "lng": 80.3319, "is_endpoint": false }
      ]
    }
  ]
}
```

#### `GET /rides/{id}` — ✅ Integrated
Returns the full ride object above (including `stopovers`, `route_map_url` / polyline if available, `driver`, `vehicle`, `seats_left`, `instant_booking`, `notes`).

#### `POST /rides` — ✅ Integrated (Auth Required)
Used by `PublishRidePage`.
**Request:**
```json
{
  "origin": {
    "name": "Lucknow, Gomti Nagar",
    "city": "Lucknow",
    "lat": 26.8467,
    "lng": 80.9462
  },
  "destination": {
    "name": "New Delhi, Anand Vihar",
    "city": "New Delhi",
    "lat": 28.6469,
    "lng": 77.316
  },
  "stopovers": [
    { "name": "Kanpur, Rama Devi", "city": "Kanpur", "lat": 26.4499, "lng": 80.3319 },
    { "name": "Agra, ISBT", "city": "Agra", "lat": 27.1767, "lng": 78.0081 }
  ],
  "departure_date": "2026-12-20",
  "departure_time": "07:00",
  "vehicle_id": 10,
  "available_seats": 3,
  "price_per_seat": 850,
  "notes": ""
}
```

#### `GET /rides/price-suggestion` — ✅ Integrated (Auth Required, P2)
Query params: `origin_lat`, `origin_lng`, `destination_lat`, `destination_lng`
Response `data`: `{ "recommended_min": 800, "recommended_max": 900, "currency_symbol": "₹" }`

#### `GET /my-rides` — ✅ Integrated (Auth Required)
Returns driver's published rides along with pending passenger booking requests (used by `RidesPage` → **Published** tab).

#### `PUT /rides/{id}` & `DELETE /rides/{id}` — ✅ Integrated (Auth Required)
Edit or cancel a published ride.

#### `GET /rides/recent-searches` — ✅ Integrated (Auth Required, P2)
Returns user's recent search routes for `TripsPage`.

---

### 3.6 Bookings & Requests

#### `POST /bookings` — ✅ Integrated (Auth Required)
**Request:**
```json
{
  "ride_id": 1,
  "pickup_name": "Kanpur Central",
  "pickup_lat": 26.4499,
  "pickup_lng": 80.3319,
  "drop_name": "Agra Expressway Exit",
  "drop_lat": 27.1767,
  "drop_lng": 78.0081,
  "seats_booked": 1
}
```
**Expected Response `data`:** Booking record with `id`, `booking_code` (e.g. `SS-4829`), `status` (`pending` | `confirmed` | `declined` | `cancelled` | `completed`), `total_fare`.

#### `GET /bookings/my` — ✅ Integrated (Auth Required)
Optional query: `?status=upcoming|completed|cancelled`.
Used by `RidesPage` (**Booked** tab) & `TripsController`.

#### `POST /bookings/{id}/cancel` — ✅ Integrated (Auth Required)
Request: `{ "reason": "Change of plans" }`

#### `POST /bookings/{id}/accept` — ✅ Integrated (Auth Required)
Driver accepts a pending booking request from `RidesPage` (**Published** tab).

#### `POST /bookings/{id}/decline` — ✅ Integrated (Auth Required)
Driver declines a pending booking request. Optional request: `{ "reason": "..." }`.

#### `POST /bookings/{id}/rate` — ✅ Integrated (Auth Required)
Used by `RidesPage` Past rides (`Rate 5★`).
**Request:** `{ "rating": 5, "review": "Smooth ride and punctual driver." }`

---

### 3.7 Chats / Inbox

#### `GET /chats` — ✅ Integrated (Auth Required)
Optional query params: `search`, `unread_only` (`true`|`false`).
**Expected Response `data`:**
```json
{
  "total_unread": 3,
  "items": [
    {
      "id": "CHT-1",
      "ride_id": 4829,
      "route_title": "Lucknow → New Delhi • Today 06:30",
      "seat_label": "1 seat",
      "last_message": "Hi! I will be at Charbagh Metro gate 2 by 06:20 AM.",
      "time_label": "06:05 AM",
      "unread_count": 2,
      "participant": {
        "id": 7,
        "name": "Rohit Verma",
        "avatar_url": "https://.../rohit.jpg",
        "role_label": "Verified driver",
        "is_verified": true,
        "is_online": true
      }
    }
  ]
}
```

#### `POST /chats/start` — ✅ Integrated (Auth Required)
Creates or returns an existing thread when tapping **Chat** / **Message** from `RideDetailsPage` or `RidesPage`.
**Request:** `{ "ride_id": 4829, "recipient_id": 7 }`

#### `GET /chats/{chatId}/messages` — ✅ Integrated (Auth Required)
Optional query params: `page`, `per_page`.
**Response `data`:**
```json
{
  "items": [
    {
      "id": 101,
      "sender_id": 7,
      "text": "I will be at Charbagh Metro gate 2 by 06:20 AM.",
      "is_mine": false,
      "is_read": true,
      "created_at": "2026-12-19T06:05:00+05:30"
    }
  ]
}
```

#### `POST /chats/{chatId}/messages` — ✅ Integrated (Auth Required)
**Request:** `{ "text": "Sounds great, see you in 10 mins!" }`
*(For real-time delivery, consider WebSocket / Pusher / Firebase RTDB or polling fallback.)*

#### `POST /chats/{chatId}/read` — ✅ Integrated (Auth Required)
Marks all messages in the thread as read and returns updated `total_unread`.

#### `GET /chats/unread-count` — ✅ Integrated (Auth Required)
Drives the red dot badge on the **Inbox** bottom navigation tab (`MainController.unreadChatsCount`).

---

### 3.8 Notifications

#### `GET /notifications` — ✅ Integrated (Auth Required)
Used by the notification bell button on `TripsPage`.
**Response `data`:** `{ "unread_count": 1, "items": [{ "id": 1, "title": "...", "body": "...", "type": "booking_request", "data": {}, "is_read": false, "created_at": "..." }] }`

#### `POST /notifications/{id}/read` & `POST /notifications/read-all` — ✅ Integrated (Auth Required)
Marks individual or all notifications as read.

---

## 4. App Integration Gaps to Resolve

1. **Resolved — Coordinates Flow in Search & Publish:** `TripsPage` and `PublishRidePage` now retain full `LocationItem` objects with `lat`/`lng`. `POST /rides` sends flat fields (`origin_name`, `origin_lat`, `origin_lng`, `destination_name`, `destination_lat`, `destination_lng`, `departure_at`, `total_seats`, plus optional `origin_city`, `destination_city`, `price_per_seat`, `vehicle_id`, `instructions`, `stops`).
2. **Resolved — Validation Errors:** `ApiServices.checkResponseModel` now parses `data.errors` / `errors` into `ValidationErrorException` using `BaseDataModel.parseStringList` (`\n`-joined).
3. **Cold-Start Config Loading:** `main.dart` routes directly to `AppRoutes.main` (when logged in) or `AppRoutes.auth` rather than `AppRoutes.init`, so `InitController.fetchConfig()` is not triggered automatically on cold launch.
4. **Firebase / Google Auth Setup:** Current package name is `com.puspak.cab` (to be updated later when ready). Still need `GoogleAuthService.serverClientId` populated from Firebase Console and `ios/Runner/GoogleService-Info.plist` added.
5. **Resolved — Secondary Profile Photo Uploads:** `ProfileDetailsPage` and `CompleteProfilePage` now upload through `ProfileController.uploadProfilePhoto` (`POST /profile/photo`).
6. **Backend Keys Needed for Smart Chat → Ride Routing:** `GET /chats` currently returns `booking_id: null` and no role flag. Adding `"ride_role": "driver" | "passenger"` (or `"is_owner": true | false` inside `ride_summary`) lets `ChatsPage._openRideDetails()` always jump directly to `PublishRideDetailPage` vs `BookedRideDetailPage` without depending on `RidesController` lists being preloaded.
7. **Push Token Dependency:** `POST /auth/fcm-token` is wired via `FirebaseNotificationServices.syncFcmToken(token)`. Add `firebase_messaging` package to fetch and push live device FCM tokens automatically.
8. **Payments (Deferred):** `/config` currently returns `"payments_enabled": false`. When payments are turned on, add order creation, payment verification, wallet/earnings, and payout APIs.
9. **File Upload Limits:** Align client/backend on max file size and allowed MIME types for `/profile/photo` and `/profile/govt-id`.
