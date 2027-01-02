import 'package:flutter/material.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/init/presentation/controller/init_controller.dart';

/// Splash / Init screen that loads app config, checks for Play Store updates,
/// and routes to either the main shell or auth screen.
class InitPage extends BaseWidget<InitController> {
  const InitPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => true;

  @override
  Widget buildBody(BuildContext context) {
    return ColoredBox(
      color: cs.surfaceContainerLowest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.asset(
                  AppAssets.appLogo,
                  height: 72,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: cs.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
