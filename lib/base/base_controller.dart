import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rides_sharing/components/app_logger.dart';
import 'package:rides_sharing/core/network/api_services.dart';
import 'package:rides_sharing/core/style/theme/app_theme.dart';
import 'package:rides_sharing/services/session_service.dart';

class BaseController extends GetxController {
  static bool _isCheckingInAppUpdate = false;

  final isLoading = false.obs;

  void startLoading() {
    isLoading.value = true;
  }

  void stopLoading() {
    isLoading.value = false;
  }

  final api = Get.find<ApiServices>();
  final session = Get.find<SessionService>();

  final appName = "Pushpak Cabs".obs;

  // --------------------------------------------------
  // THEME
  // --------------------------------------------------

  /// Mirrors [SessionService.themeMode] so the entire widget tree reacts
  /// whenever the user changes the theme preference.
  late final Rx<ThemeMode> activeTheme = session.themeMode;

  /// Returns the [ThemeData] that corresponds to the given [ThemeMode].
  /// For [ThemeMode.system] it reads the current platform brightness.
  ThemeData getThemeData(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return AppTheme.dark;
      case ThemeMode.light:
        return AppTheme.light;
      case ThemeMode.system:
        final brightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        return brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;
    }
  }

  /// Persists and applies a new [ThemeMode] through [SessionService].
  Future<void> setTheme(ThemeMode mode) => session.setThemeMode(mode);

  // --------------------------------------------------
  // APP INFO
  // --------------------------------------------------

  Future<void> onAppOpen() async {
    final app = await PackageInfo.fromPlatform();
    appName.value = app.appName;
    update();
  }

  // --------------------------------------------------
  // IN-APP UPDATE (Google Play)
  // --------------------------------------------------

  /// Checks Google Play for an available update on Android.
  /// Runs immediate update when [forceImmediate] or `/config`'s `force_update`
  /// is enabled; otherwise attempts a flexible update.
  Future<void> checkForInAppUpdate({bool forceImmediate = false}) async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (_isCheckingInAppUpdate) return;
    _isCheckingInAppUpdate = true;

    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) {
        return;
      }

      final requireImmediate =
          forceImmediate || (session.appConfig.value?.forceUpdate ?? false);

      if (requireImmediate && info.immediateUpdateAllowed) {
        final result = await InAppUpdate.performImmediateUpdate();
        printMessage('ℹ️ Immediate in-app update result: $result');
      } else if (info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        printMessage('ℹ️ Flexible in-app update result: $result');
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }
      } else if (info.immediateUpdateAllowed) {
        final result = await InAppUpdate.performImmediateUpdate();
        printMessage('ℹ️ Fallback immediate in-app update result: $result');
      }
    } catch (e) {
      // Expected on debug/sideloaded APKs not installed from Play Store.
      printMessage('⚠️ In-app update check skipped/failed: $e');
    } finally {
      _isCheckingInAppUpdate = false;
    }
  }
}
