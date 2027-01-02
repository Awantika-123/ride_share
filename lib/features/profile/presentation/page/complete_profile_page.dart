import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/components/image_picker_preview.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/profile/binding/profile_binding.dart';
import 'package:rides_sharing/features/profile/presentation/controller/profile_controller.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/features/profile/presentation/widgets/profile_action_sheets.dart';

/// Post-Google-Login Profile Completion Screen.
/// Uses real Camera/Gallery pickers and full-screen image preview.
class CompleteProfilePage extends StatelessWidget {
  const CompleteProfilePage({super.key});

  ProfileController _profileCtrl() {
    if (!Get.isRegistered<ProfileController>()) {
      ProfileBinding().dependencies();
    }
    return Get.find<ProfileController>();
  }

  void _pickProfilePhoto(BuildContext context, UserProfileState state) {
    ImagePickerHelper.showPickSourceSheet(
      context,
      title: 'Profile picture',
      existingImagePath: state.profilePhotoPath.value,
      onImagePicked: _profileCtrl().uploadProfilePhoto,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = UserProfileState.to;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Get.offAllNamed(AppRoutes.main);
        }
      },
      child: Scaffold(
        backgroundColor: cs.surface,
        body: SafeArea(
        child: Obx(() {
          final done = state.completedCount;
          final photoPath = state.profilePhotoPath.value;
          final hasPhoto = photoPath.isNotEmpty;

          return Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Complete your profile', style: textTheme.titleLarge),
                    TextButton(
                      onPressed: () => Get.offAllNamed(AppRoutes.main),
                      child: const Text('Skip for now'),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    // Soft Blue Progress Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (hasPhoto) {
                                    FullScreenImagePreview.open(
                                      context,
                                      imagePath: photoPath,
                                      title: 'Profile picture',
                                      onChangeTap: () =>
                                          _pickProfilePhoto(context, state),
                                    );
                                  } else {
                                    _pickProfilePhoto(context, state);
                                  }
                                },
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    CircleAvatar(
                                      radius: 28,
                                      backgroundColor:
                                          cs.surfaceContainerHighest,
                                      backgroundImage: hasPhoto
                                          ? FileImage(File(photoPath))
                                          : null,
                                      child: hasPhoto
                                          ? null
                                          : Icon(
                                              Iconsax.user_copy,
                                              size: 28,
                                              color: cs.onSurfaceVariant,
                                            ),
                                    ),
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: GestureDetector(
                                        onTap: () =>
                                            _pickProfilePhoto(context, state),
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(
                                            color: hasPhoto
                                                ? AppColors.success
                                                : cs.primary,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: cs.surfaceContainerLowest,
                                              width: 2,
                                            ),
                                          ),
                                          child: Icon(
                                            hasPhoto
                                                ? Iconsax.edit_2_copy
                                                : Iconsax.camera_copy,
                                            size: 11,
                                            color: hasPhoto
                                                ? Colors.white
                                                : cs.onPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.fullName,
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      'Synced from Google • ${state.memberBadge}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'This helps build trust, encouraging members to travel with you.',
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onSurface,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '$done out of ${UserProfileState.totalSteps} complete',
                            style: textTheme.labelMedium,
                          ),
                          const SizedBox(height: 8),
                          _SegmentedProgressBar(
                            completed: done,
                            total: UserProfileState.totalSteps,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    _SetupTile(
                      icon: Iconsax.sms_copy,
                      title: 'Google account connected',
                      subtitle: state.email.value,
                      completed: state.isEmailVerified.value,
                      onTap: () => ProfileActionSheets.showPersonalDetailsSheet(
                        context,
                        state,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SetupTile(
                      icon: Iconsax.camera_copy,
                      title: 'Profile picture',
                      subtitle: hasPhoto
                          ? 'Photo added • Tap to view or change'
                          : 'Capture with camera or pick from gallery',
                      completed: hasPhoto,
                      onTap: () => _pickProfilePhoto(context, state),
                    ),
                    const SizedBox(height: 10),
                    _SetupTile(
                      icon: Iconsax.calendar_copy,
                      title: 'Date of birth',
                      subtitle: state.dateOfBirth.value != null
                          ? state.formattedDob
                          : 'Required for safe intercity travel',
                      completed: state.dateOfBirth.value != null,
                      onTap: () => ProfileActionSheets.showPersonalDetailsSheet(
                        context,
                        state,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SetupTile(
                      icon: Iconsax.call_copy,
                      title: 'Mobile number (OTP verified)',
                      subtitle: state.isPhoneVerified.value
                          ? '+91 ${state.phoneNumber.value} • Verified'
                          : 'Confirm via 6-digit SMS OTP',
                      completed: state.isPhoneVerified.value,
                      onTap: () => ProfileActionSheets.showPhoneOtpSheet(
                        context,
                        state,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SetupTile(
                      icon: Iconsax.personalcard_copy,
                      title: 'Govt. ID (Photo & Number)',
                      subtitle: state.isGovtIdVerified.value
                          ? '${state.govtIdType.value} • ${state.govtIdNumber.value}'
                          : 'Aadhaar (12 digits), DL, PAN or Passport',
                      completed: state.isGovtIdVerified.value,
                      onTap: () => ProfileActionSheets.showGovtIdSheet(
                        context,
                        state,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SetupTile(
                      icon: Iconsax.car_copy,
                      title: 'Vehicle details',
                      subtitle: state.vehicles.isNotEmpty
                          ? '${state.vehicles.first.displayTitle} • ${state.vehicles.first.color}'
                          : 'Add car name, model & color',
                      completed: state.vehicles.isNotEmpty,
                      onTap: () => ProfileActionSheets.showAddVehicleSheet(
                        context,
                        state,
                      ),
                    ),

                    if (state.hasGovtIdPhoto) ...[
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () => FullScreenImagePreview.open(
                          context,
                          imagePath: state.govtIdPhotoPath.value,
                          title: '${state.govtIdType.value} Photo',
                          onChangeTap: () => ProfileActionSheets.showGovtIdSheet(
                            context,
                            state,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(state.govtIdPhotoPath.value),
                                  width: 56,
                                  height: 40,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${state.govtIdType.value} attached',
                                      style: textTheme.labelMedium,
                                    ),
                                    Text(
                                      state.govtIdNumber.value,
                                      style: GoogleFonts.sourceCodePro(
                                        fontSize: 11.5,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Iconsax.eye_copy,
                                size: 18,
                                color: cs.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Bottom CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: ElevatedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.main),
                  child: Text(
                    done >= UserProfileState.totalSteps
                        ? 'Continue to Pushpak Cabs'
                        : 'Save & continue',
                  ),
                ),
              ),
            ],
          );
        }),
      ),
      ),
    );
  }
}

class _SetupTile extends StatelessWidget {
  const _SetupTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: completed
                  ? AppColors.success.withValues(alpha: 0.45)
                  : cs.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: completed
                      ? AppColors.success.withValues(alpha: 0.12)
                      : cs.secondaryContainer.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  completed ? Iconsax.tick_circle : icon,
                  size: 20,
                  color: completed ? AppColors.success : cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: completed
                            ? AppColors.success
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                completed ? Iconsax.edit_2_copy : Iconsax.add_circle_copy,
                size: 20,
                color: completed ? cs.onSurfaceVariant : cs.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedProgressBar extends StatelessWidget {
  const _SegmentedProgressBar({
    required this.completed,
    required this.total,
  });

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: List.generate(total, (index) {
        final filled = index < completed;
        return Expanded(
          child: Container(
            height: 6,
            margin: EdgeInsets.only(right: index == total - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: filled
                  ? cs.primary
                  : cs.surfaceContainerLowest.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}
