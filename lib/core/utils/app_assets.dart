import 'package:flutter/widgets.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Centralized icon and asset declarations for SafarShare.
class AppAssets {
  AppAssets._();

  // Image assets (downloaded from Stitch project)
  static const String appLogo = 'assets/images/app_logo.png';
  static const String heroCarpool = 'assets/images/hero_intercity_carpool.jpg';
  static const String routeMap = 'assets/images/route_map_lucknow_delhi.jpg';
  static const String driverRohit = 'assets/images/driver_rohit.jpg';
  static const String driverPriya = 'assets/images/driver_priya.jpg';
  static const String driverVikram = 'assets/images/driver_vikram.jpg';
  static const String userAarav = 'assets/images/user_aarav.jpg';

  // Bottom Navigation Icons
  static const IconData trips = Iconsax.briefcase_copy;
  static const IconData tripsActive = Iconsax.briefcase;

  static const IconData chats = Iconsax.message_copy;
  static const IconData chatsActive = Iconsax.message;

  static const IconData addRide = Iconsax.add_circle_copy;

  static const IconData rides = Iconsax.car_copy;
  static const IconData ridesActive = Iconsax.car;

  static const IconData profile = Iconsax.user_copy;
  static const IconData profileActive = Iconsax.user;

  // Ride & Route Icons
  static const IconData ticket = Iconsax.ticket_copy;
  static const IconData origin = Iconsax.gps_copy;
  static const IconData destination = Iconsax.location_copy;
  static const IconData addLocation = Iconsax.location_add_copy;
  static const IconData route = Iconsax.routing_copy;
  static const IconData swap = Iconsax.arrow_right_copy;
  static const IconData calendar = Iconsax.calendar_copy;
  static const IconData filter = Iconsax.setting_4_copy;

  // General UI Icons
  static const IconData search = Iconsax.search_normal_copy;
  static const IconData star = Iconsax.star_1;
  static const IconData verified = Iconsax.verify;
  static const IconData money = Iconsax.money_copy;
  static const IconData minusCircle = Iconsax.minus_cirlce_copy;
  static const IconData addCircle = Iconsax.add_circle_copy;

  // Profile & Settings Icons
  static const IconData editProfile = Iconsax.user_edit_copy;
  static const IconData vehicle = Iconsax.car_copy;
  static const IconData darkMode = Iconsax.moon_copy;
  static const IconData help = Iconsax.message_question_copy;
  static const IconData chevronRight = Iconsax.arrow_right_3_copy;
  static const IconData logout = Iconsax.logout_copy;
}
