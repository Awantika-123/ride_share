# Go Service — Intercity Ride Sharing & Carpooling App

**Platform:** Flutter (Android & iOS)  
**Package Name:** `rides_sharing`  
**State Management & Routing:** GetX (`get`)  
**Networking:** Dio (`dio`)  
**Map & Location Services:** Geoapify / OpenStreetMap  
**Push Notifications:** Firebase Cloud Messaging (FCM)

---

## 1. App Overview

**Go Service** is an intercity ride-sharing and carpooling mobile application that connects **Drivers** travelling between cities with **Passengers** looking for rides along the same route.

A single registered user can act as both a **Passenger** (searching and booking seats) and a **Driver** (publishing journeys, setting seat prices, and managing booking requests).

### Core Ride-Matching Concept

The app supports both **exact** and **partial-route** matching:

- **Exact Match:** Driver travels `Lucknow → Delhi`; Passenger searches `Lucknow → Delhi`.
- **Partial Match:** Driver travels `Lucknow → Kanpur → Agra → Delhi`; Passenger searches `Kanpur → Agra` and discovers the ride because their pickup and drop points fall along the driver's route in the same travel direction.

---

## 2. Development Rules & Standards

All contributors must follow these rules when building or modifying any feature in the app.

### Rule 1: Maintain Reusability

- **Feature-First Modularity:** Organize every module under `lib/features/<feature_name>/` with clean separation of concerns:
  - `binding/` — GetX `Bindings` for lazy dependency injection (`Get.lazyPut`).
  - `data/model/` — Typed request/response models (never pass raw `Map<String, dynamic>` across UI layers).
  - `data/repo/` — Repository classes calling `ApiServices` and mapping responses to models.
  - `presentation/controller/` — Controllers extending `BaseController` to hold reactive state (`Rx`) and business logic.
  - `presentation/page/` — Screens extending `BaseWidget<T>` and small, composable feature widgets.
- **No Duplicated UI or Logic:** Extract repeated UI blocks (e.g., ride cards, stop timelines, seat selectors, driver badges) into shared widgets. Extract repeated formatting, validation, or mapping logic into helpers/extensions.
- **Keep Screens Thin:** Pages must only render UI and delegate events to their `BaseController` subclass. Never place API calls, `Dio` logic, or complex business rules inside widget `buildBody` methods.
- **Responsive Sizing & Theming:** Use `AppDimens` (`dp`, `sp`, `paddingMedium`, `spaceSmall`, etc.) from `lib/core/utils/app_dimens.dart` and theme colors/styles (`theme`, `textTheme`, `cs`) instead of hardcoded pixel values or hardcoded `Color(0x...)` literals.

---

### Rule 2: Use Centralized Designed Components

Never build raw Material widgets from scratch when a centralized component already exists in `lib/components/` or `lib/core/style/`.

| Need | Centralized Component | File |
|---|---|---|
| Screen Scaffold & AppBar | `AppScaffold` (via `BaseWidget`) | `lib/components/app_scaffold.dart` |
| Primary / Outlined / Loading Buttons | `AppButton` (via `baseButton`) | `lib/components/app_buttons.dart` |
| Text Inputs & Validation | `AppTextFields` + `AppTextFieldController` (via `baseTextField`) | `lib/components/app_text_fields.dart` |
| Dropdown Inputs | `AppDropdownField<V>` (via `baseDropdown`) | `lib/components/app_text_fields.dart` |
| Radio Options | `AppRadio<V>` (via `baseRadio`) | `lib/components/app_state_widgets.dart` |
| Bottom Sheets | `AppBottomSheetContainer` / `AppDecorations.bottomSheet` (via `baseBottomSheet`) | `lib/components/app_state_widgets.dart` |
| Selectable Cards / Chips | `AppSelectableContainer` / `AppDecorations.selection` (via `baseSelectableBackground`) | `lib/components/app_state_widgets.dart` |
| Loading Indicator | `AppLoadingWidget` (via `baseLoadingState`) | `lib/components/app_state_widgets.dart` |
| Empty / No-Data State | `EmptyStateWidget` (via `baseEmptyState`) | `lib/components/empty_state_widget.dart` |
| Snackbars & Alerts | `CustomSnackBar.showSuccess / showWarning / showError / show` | `lib/components/app_snack_bar.dart` |
| Images | `AppImageView` | `lib/components/app_image_view.dart` |
| Colors & Theme | `AppColors` & `AppTheme` (`light` / `dark`) | `lib/core/style/theme/app_theme.dart` |
| Dimensions & Spacing | `AppDimens` | `lib/core/utils/app_dimens.dart` |

- If a new global UI pattern is needed across multiple modules, add it to `lib/components/` and expose a helper in `BaseWidget` if appropriate, rather than duplicating it per feature.

---

### Rule 3: Use `BaseWidget` Properly (`lib/base/base_widget.dart`)

Every screen/page in `lib/features/<feature>/presentation/page/` **must extend `BaseWidget<YourController>`** (where `YourController extends BaseController`) instead of `StatelessWidget`, `StatefulWidget`, or `GetView` directly.

#### How to Use `BaseWidget<T>` Correctly

1. **Do NOT wrap `buildBody` in a `Scaffold`:**  
   `BaseWidget.build()` already returns `AppScaffold(...)` and delegates the body to `buildBody(BuildContext context)`.
2. **Configure the `AppBar` and `Scaffold` via `BaseWidget` getters:**
   - `title` (`String?`): Sets the `AppBar` title when `showAppBar` is `true`.
   - `showAppBar` (`bool`, default `true`): Set to `false` on dashboard/tabbed home screens (`isOnDashboard: !showAppBar`).
   - `useSafeArea` (`bool`, default `true`): Set to `false` for full-bleed map or splash screens.
   - `actions` (`List<Widget>?`), `leading` (`Widget?`): Customize `AppBar` actions and leading widget.
   - `bottomNavigationBar` (`Widget?`), `floatingActionButton` (`Widget?`): Attach persistent bottom bars or FABs.
3. **Use `BaseWidget` theme & controller getters:**
   - `controller` — Automatically resolved `T` instance from `GetWidget<T>`.
   - `theme` (`Get.theme`), `textTheme` (`Get.theme.textTheme`), `cs` (`Get.theme.colorScheme`).
4. **Always prefer `BaseWidget` UI helper methods over raw widgets:**
   - `baseButton(title, onTap: ..., isLoading: ..., isOutlined: ..., icon: ...)`
   - `baseTextField(controller: ..., hint: ..., label: ..., validator: ..., ...)`
   - `baseDropdown<V>(items: ..., onChanged: ..., value: ..., hint: ..., label: ...)`
   - `baseRadio<V>(value: ..., groupValue: ..., onChanged: ..., title: ...)`
   - `baseBottomSheet(child: ..., showDragHandle: ...)` & `baseBottomSheetDecoration(context)`
   - `baseSelectableBackground(isSelected: ..., child: ..., onTap: ...)` & `baseSelectionDecoration(context, isSelected: ...)`
   - `baseIcon(source, color: ..., size: ...)` & `baseIconButton(source, onTap: ..., size: ..., color: ...)` (supports `IconData`, `Widget`, `.svg` asset/URL, `assets/` image, `http` image)
   - `baseLoadingState(message: ...)`
   - `baseEmptyState(title: ..., subtitle: ..., icon: ..., actionTitle: ..., onAction: ...)`

#### Minimal `BaseWidget` Page Example

```dart
class ExamplePage extends BaseWidget<ExampleController> {
  const ExamplePage({super.key});

  @override
  String? get title => 'Example';

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return baseLoadingState(message: 'Loading...');
      }
      if (controller.items.isEmpty) {
        return baseEmptyState(
          title: 'No items found',
          actionTitle: 'Retry',
          onAction: controller.fetchItems,
        );
      }
      return Padding(
        padding: EdgeInsets.all(AppDimens.paddingMedium),
        child: Column(
          children: [
            baseTextField(
              controller: controller.searchCtrl,
              hint: 'Search...',
            ),
            SizedBox(height: AppDimens.spaceMedium),
            baseButton(
              'Continue',
              isLoading: controller.isSubmitting.value,
              onTap: controller.submit,
            ),
          ],
        ),
      );
    });
  }
}
```

---

## 3. App Project Structure

```text
lib/
├── main.dart                          # Entry point, GetMaterialApp & reactive AppTheme
├── app/
│   ├── app_routes.dart                # Centralized route constants (AppRoutes) & GetPages (AppPages)
│   └── init_app.dart                  # Service initialization (SessionService, ApiServices)
├── base/
│   ├── base_controller.dart           # BaseController (isLoading, api, session, theme switching)
│   ├── base_data_model.dart           # Shared base response/model helpers
│   └── base_widget.dart               # BaseWidget<T> wrapping AppScaffold & centralized UI helpers
├── components/                        # Centralized reusable UI components & CustomSnackBar
├── core/
│   ├── error/                         # Validation & exception classes
│   ├── network/                       # ApiConstants, ApiServices (Dio), RetryInterceptor
│   ├── style/                         # AppColors & AppTheme (light / dark)
│   └── utils/                         # AppAssets & AppDimens
├── services/                          # SessionService, FirebaseNotificationServices, AppUpdateService
└── features/                          # Feature modules (auth, home, rides, booking, chat, etc.)
```

---

## 4. Module-Wise Explanation & Implementation Guidelines

### Module 1: Authentication & Registration

**Purpose:** Allow users to register, verify their mobile number via OTP, complete onboarding, and maintain an authenticated session.

#### App Features
- Mobile number registration & login
- OTP verification with resend timer
- Profile setup for new users (name, email, photo, date of birth, gender)
- Account/login recovery
- Persistent session & logout

#### User Flow
1. User enters mobile number → app requests OTP.
2. User enters OTP → app verifies OTP and receives auth token + user state.
3. New users are routed to profile completion; existing users go directly to Home.

#### Implementation Guidelines
- **Folder:** `lib/features/auth/` (`binding/`, `data/model/`, `data/repo/`, `presentation/controller/`, `presentation/page/`).
- **Controller:** Extend `BaseController`; manage `AppTextFieldController` instances for phone/OTP/profile fields and dispose them in `onClose()`.
- **UI:** Extend `BaseWidget<AuthController>`, use `baseTextField`, `baseButton(isLoading: controller.isLoading.value)`, and `CustomSnackBar` for OTP/validation feedback.
- **Session:** Persist auth token and user info via `SessionService` (`session` getter on `BaseController`).

---

### Module 2: User Profile Management

**Purpose:** Allow users to view and edit personal information, emergency contacts, ratings, published rides, and booking history.

#### App Features
- View & edit profile details and profile photo
- Manage contact & emergency contact details
- View user ratings and reviews
- Quick access to published rides & booking history
- Account deletion request

#### Implementation Guidelines
- **Folder:** `lib/features/profile/`.
- **UI:** Use `BaseWidget<ProfileController>` with `baseTextField`, `baseDropdown` (e.g., gender), `AppImageView` for avatar display, and `baseButton` for saving updates.
- **Confirmation Flows:** Use `baseBottomSheet` for photo picker options or account deletion confirmation.
- **State Sync:** Update `SessionService` when profile data changes so headers/cards across the app reflect the latest name and photo.

---

### Module 3: Home & Ride Search

**Purpose:** Provide the primary passenger search interface to find intercity rides between two locations.

#### App Features
- Pickup & destination location search with autocomplete (Indian cities, localities, landmarks via Geoapify)
- Current location detection
- Swap pickup and destination
- Travel date picker & passenger seat count selector
- Recent searches & suggestions

#### User Flow
1. User selects pickup and destination from autocomplete suggestions.
2. User picks travel date and seat count.
3. App navigates to Available Rides Listing with the search parameters.

#### Implementation Guidelines
- **Folder:** `lib/features/home/` (or `lib/features/ride_search/`).
- **Dashboard Mode:** Set `bool get showAppBar => false;` on the main Home `BaseWidget` so `AppScaffold` runs in dashboard mode with `bottomNavigationBar`.
- **Input Debouncing:** Debounce autocomplete queries in the controller before calling the location-search API to avoid excessive requests.
- **Recent Searches:** Cache recent search pairs locally via `SessionService` / `SharedPreferences`.

---

### Module 4: Route-Based Ride Matching (App Integration)

**Purpose:** Send accurate geographical search parameters and clearly present exact vs. partial route matches returned by the matching engine.

#### App Features
- Send pickup & destination coordinates (`lat`, `lng`), travel date, and seat count
- Display match type indicators (Exact Route vs. Partial Route / Intermediate Stop)
- Show pickup/drop proximity and route relevance order

#### Implementation Guidelines
- **Data Models:** Model both the search query (`lat`, `lng`, `address`, `date`, `seats`) and match metadata (`matchType`, `pickupDistanceKm`, `dropDistanceKm`, `matchedStops`) in `data/model/`.
- **UI Indicators:** Create a reusable match-badge widget so both the Rides Listing and Ride Details screens render exact/partial match status consistently.

---

### Module 5: Available Rides Listing

**Purpose:** Display matching rides in a scannable, filterable, and sortable list.

#### App Features
- Ride cards showing driver photo, name, rating, verified badge, departure/arrival times, route summary, available seats, price per seat, and vehicle info
- Sort by price or departure time
- Filter by available seats and driver preferences
- Pagination / pull-to-refresh

#### Implementation Guidelines
- **Folder:** `lib/features/rides_listing/`.
- **States:** In `buildBody`, handle loading with `baseLoadingState()`, empty results with `baseEmptyState(title: ..., actionTitle: 'Modify Search', onAction: ...)`, and list rendering with a reusable `RideCard` widget.
- **Filters & Sort:** Present filter/sort options inside `baseBottomSheet` using `baseRadio` and `baseSelectableBackground`.

---

### Module 6: Ride Details

**Purpose:** Show complete journey, route map, driver, vehicle, and pricing details before booking.

#### App Features
- Interactive route map (OpenStreetMap) with start, intermediate stops, and destination markers
- Driver profile summary, verified status, ratings & reviews
- Vehicle details, total distance, departure & estimated arrival time
- Pickup & drop stop selection along the route
- Book seat CTA

#### Implementation Guidelines
- **Folder:** `lib/features/ride_details/`.
- **UI:** Extend `BaseWidget<RideDetailsController>`. Keep map rendering in a dedicated reusable `RouteMapWidget` so it can be shared with Publish Ride preview and My Published Rides.
- **Stop Selection:** Use `baseSelectableBackground` or `baseRadio` for selecting eligible pickup/drop points.

---

### Module 7: Publish a Ride

**Purpose:** Allow eligible users (drivers) to publish intercity journeys with intermediate stops, seat count, and per-seat pricing.

#### App Features
- Select origin & destination + add intermediate stops
- Select departure date & time
- Select/enter vehicle information
- Set available seats & price per seat
- Route preview on map before publishing
- Edit or cancel published ride

#### User Flow
1. Driver selects origin, destination, and optional intermediate stops.
2. Driver chooses date, time, vehicle, seats, and price.
3. App previews the calculated route → Driver confirms and publishes.

#### Implementation Guidelines
- **Folder:** `lib/features/publish_ride/`.
- **Multi-Step / Form State:** Manage step state and `AppTextFieldController`s inside `PublishRideController`. Validate each step before advancing.
- **UI:** Use `baseTextField`, `baseDropdown` (vehicle selection), `baseSelectableBackground` (seat count chips), and `baseButton` for route preview and publish actions.

---

### Module 8: My Published Rides

**Purpose:** Enable drivers to track and manage all their upcoming, active, completed, and cancelled rides.

#### App Features
- Tabbed view: Upcoming, Active, Completed, Cancelled
- View incoming booking requests and confirmed passengers per ride
- Edit ride details / update available seats
- Cancel journey

#### Implementation Guidelines
- **Folder:** `lib/features/my_rides/`.
- **Reusability:** Reuse the `RideCard` component with a driver-mode variant rather than building a separate card from scratch.
- **Empty States:** Use `baseEmptyState` per tab with a quick CTA to publish a ride.

---

### Module 9: Booking Management

**Purpose:** Handle seat reservation requests for passengers and request approval/rejection for drivers.

#### App Features
- **Passenger:** Select pickup/drop points and seat count, view total fare, send booking request, track status (`requested`, `accepted`, `rejected`, `cancelled`, `completed`), cancel booking, view booking history.
- **Driver:** View incoming booking requests, inspect passenger profile & requested pickup/drop points, accept or reject requests, view confirmed passengers.

#### Implementation Guidelines
- **Folder:** `lib/features/booking/`.
- **Concurrency & UX:** Disable action buttons via `baseButton(isLoading: ...)` while booking/accepting/rejecting requests are in flight to prevent duplicate submissions.
- **Feedback:** Show clear status updates using `CustomSnackBar.showSuccess` / `CustomSnackBar.showError` and refresh the ride/booking state immediately after action.

---

### Module 10: Notifications

**Purpose:** Keep drivers and passengers updated on booking requests, confirmations, cancellations, ride updates, chat messages, and reminders.

#### App Features
- Real-time push notifications via Firebase Cloud Messaging (FCM)
- Deep-linking from notification tap to the relevant ride, booking, or chat screen
- In-app notification history list with read/unread states

#### Implementation Guidelines
- **Service:** Handle FCM token registration, foreground/background listeners, and tap routing in `lib/services/firebase_notification_services.dart`.
- **Feature Folder:** `lib/features/notifications/` for the in-app notification center using `BaseWidget<NotificationController>`, `baseLoadingState`, and `baseEmptyState`.

---

### Module 11: Chat & Communication

**Purpose:** Provide ride/booking-scoped messaging between confirmed/requesting passengers and drivers.

#### App Features
- Booking-specific conversation threads
- Real-time text messaging (WebSockets)
- Timestamps, read status, and unread message indicators
- Push notifications for new messages

#### Implementation Guidelines
- **Folder:** `lib/features/chat/`.
- **UI:** Separate conversation list page and chat room page, both extending `BaseWidget`. Use `baseTextField` for the message composer and `baseEmptyState` when no conversations exist.
- **Lifecycle:** Connect/subscribe to the conversation channel in the controller's `onInit()` and clean up listeners in `onClose()`.

---

### Module 12: Ratings & Reviews

**Purpose:** Allow drivers and passengers to rate and review each other after a completed journey.

#### App Features
- Star rating & written review submission after ride completion
- View driver/passenger average rating and past reviews
- Report inappropriate reviews

#### Implementation Guidelines
- **Folder:** `lib/features/reviews/`.
- **UI:** Present the rating/review submission inside `baseBottomSheet` with `baseTextField` for comments and `baseButton` for submission.
- **Validation:** Enforce rating selection before enabling submit and handle already-reviewed states gracefully.

---

### Module 13: Help & Support

**Purpose:** Provide in-app assistance, issue reporting, and legal/informational pages.

#### App Features
- Submit support tickets / complaints
- Report a driver, passenger, or ride
- View submitted support request statuses
- FAQs, Terms & Conditions, and Privacy Policy

#### Implementation Guidelines
- **Folder:** `lib/features/support/`.
- **UI:** Use `baseDropdown` for report/issue category, `baseTextField(maxLines: 4)` for description, and `baseButton` to submit. Display FAQs and policy pages in clean scrollable `BaseWidget` views.

---

## 5. Core App User Flows

### Flow A: Passenger Searches & Books a Ride
1. Open Home (`showAppBar => false`) → select pickup, destination, date, and passengers.
2. View Available Rides Listing (exact matches prioritized over partial matches).
3. Open Ride Details → inspect route map, driver profile, and select pickup/drop points.
4. Submit booking request → track status in Bookings until driver accepts.

### Flow B: Driver Publishes & Manages a Ride
1. Open Publish Ride → enter origin, destination, intermediate stops, date/time, vehicle, seats, and price.
2. Preview route on map → publish ride.
3. Receive booking notification → open My Published Rides / Booking Requests → accept or reject passenger requests.
