import 'package:get/get.dart';
import 'package:rides_sharing/features/auth/binding/auth_binding.dart';
import 'package:rides_sharing/features/auth/presentation/page/auth_page.dart';
import 'package:rides_sharing/features/chats/binding/chats_binding.dart';
import 'package:rides_sharing/features/chats/presentation/page/chat_list_page.dart';
import 'package:rides_sharing/features/chats/presentation/page/chats_page.dart';
import 'package:rides_sharing/features/init/binding/init_binding.dart';
import 'package:rides_sharing/features/init/presentation/page/init_page.dart';
import 'package:rides_sharing/features/location_search/binding/location_search_binding.dart';
import 'package:rides_sharing/features/location_search/presentation/page/location_search_page.dart';
import 'package:rides_sharing/features/main/binding/main_binding.dart';
import 'package:rides_sharing/features/main/presentation/page/main_nav_page.dart';
import 'package:rides_sharing/features/notifications/binding/notifications_binding.dart';
import 'package:rides_sharing/features/notifications/presentation/page/notifications_page.dart';
import 'package:rides_sharing/features/profile/binding/profile_binding.dart';
import 'package:rides_sharing/features/profile/presentation/page/complete_profile_page.dart';
import 'package:rides_sharing/features/profile/presentation/page/profile_details_page.dart';
import 'package:rides_sharing/features/profile/presentation/page/profile_page.dart';
import 'package:rides_sharing/features/publish_ride/binding/publish_ride_binding.dart';
import 'package:rides_sharing/features/publish_ride/presentation/page/publish_ride_page.dart';
import 'package:rides_sharing/features/rides/binding/available_rides_binding.dart';
import 'package:rides_sharing/features/rides/binding/booked_ride_detail_binding.dart';
import 'package:rides_sharing/features/rides/binding/publish_ride_detail_binding.dart';
import 'package:rides_sharing/features/rides/binding/ride_details_binding.dart';
import 'package:rides_sharing/features/rides/binding/rides_binding.dart';
import 'package:rides_sharing/features/rides/presentation/page/available_rides_page.dart';
import 'package:rides_sharing/features/rides/presentation/page/booked_ride_detail_page.dart';
import 'package:rides_sharing/features/rides/presentation/page/publish_ride_detail_page.dart';
import 'package:rides_sharing/features/rides/presentation/page/ride_details_page.dart';
import 'package:rides_sharing/features/rides/presentation/page/rides_page.dart';
import 'package:rides_sharing/features/trips/binding/trips_binding.dart';
import 'package:rides_sharing/features/trips/presentation/page/trips_page.dart';

class AppRoutes {
  AppRoutes._();

  // Root & Main Shell
  static const String init = '/init';
  static const String auth = '/auth';
  static const String login = '/login';
  static const String completeProfile = '/complete-profile';
  static const String main = '/main';

  // Main Navigation Tabs
  static const String trips = '/trips';
  static const String chatList = '/chat-list';
  static const String chats = '/chats';
  static const String publishRide = '/publish-ride';
  static const String rides = '/rides';
  static const String availableRides = '/available-rides';
  static const String rideDetails = '/ride-details';
  static const String bookedRideDetails = '/booked-ride-details';
  static const String publishRideDetails = '/publish-ride-details';
  static const String locationSearch = '/location-search';
  static const String profile = '/profile';
  static const String profileDetails = '/profile-details';
  static const String notifications = '/notifications';
}

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.auth;

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.init,
      page: () => const InitPage(),
      binding: InitBinding(),
    ),
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const AuthPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.completeProfile,
      page: () => const CompleteProfilePage(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainNavPage(),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.trips,
      page: () => const TripsPage(),
      binding: TripsBinding(),
    ),
    GetPage(
      name: AppRoutes.chatList,
      page: () => const ChatListPage(),
      binding: ChatsBinding(),
    ),
    GetPage(
      name: AppRoutes.chats,
      page: () => const ChatsPage(),
      binding: ChatsBinding(),
    ),
    GetPage(
      name: AppRoutes.publishRide,
      page: () => const PublishRidePage(),
      binding: PublishRideBinding(),
    ),
    GetPage(
      name: AppRoutes.rides,
      page: () => const RidesPage(),
      binding: RidesBinding(),
    ),
    GetPage(
      name: AppRoutes.availableRides,
      page: () => const AvailableRidesPage(),
      binding: AvailableRidesBinding(),
    ),
    GetPage(
      name: AppRoutes.rideDetails,
      page: () => const RideDetailsPage(),
      binding: RideDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.bookedRideDetails,
      page: () => const BookedRideDetailPage(),
      binding: BookedRideDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.publishRideDetails,
      page: () => const PublishRideDetailPage(),
      binding: PublishRideDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.locationSearch,
      page: () => const LocationSearchPage(),
      binding: LocationSearchBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.profileDetails,
      page: () => const ProfileDetailsPage(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsPage(),
      binding: NotificationsBinding(),
    ),
  ];
}
