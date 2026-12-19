import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/components/image_picker_preview.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/features/profile/presentation/widgets/profile_action_sheets.dart';

/// SafarShare Profile tab with real Camera/Gallery photos, full-screen preview,
/// and BlaBlaCar-style profile completion checklist.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _pickProfilePhoto(BuildContext context, UserProfileState state) {
    ImagePickerHelper.showPickSourceSheet(
      context,
      title: 'Profile picture',
      existingImagePath: state.profilePhotoPath.value,
      onImagePicked: state.setProfilePhoto,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = UserProfileState.to;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          final done = state.completedCount;
          final photoPath = state.profilePhotoPath.value;
          final hasPhoto = photoPath.isNotEmpty;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // 1. User Header (Avatar + First Name + Status + Chevron)
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (hasPhoto) {
                        FullScreenImagePreview.open(
                          context,
                          imagePath: photoPath,
                          title: 'Profile picture',
                          onChangeTap: () => _pickProfilePhoto(context, state),
                        );
                      } else {
                        _pickProfilePhoto(context, state);
                      }
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: cs.surfaceContainerHighest,
                          backgroundImage:
                              hasPhoto ? FileImage(File(photoPath)) : null,
                          child: hasPhoto
                              ? null
                              : Icon(
                                  Iconsax.user_copy,
                                  size: 34,
                                  color: cs.onSurfaceVariant,
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () => _pickProfilePhoto(context, state),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: cs.primary,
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
                                size: 12,
                                color: cs.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Get.toNamed(AppRoutes.profileDetails),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.firstName.value,
                                    style: textTheme.headlineLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    state.memberBadge,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Iconsax.arrow_right_3_copy,
                              color: cs.onSurfaceVariant,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Soft Blue "Complete your profile" card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      done >= UserProfileState.totalSteps
                          ? 'Your profile is complete!'
                          : 'Complete your profile',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'This helps build trust, encouraging members to travel with you.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$done out of ${UserProfileState.totalSteps} complete',
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(
                        UserProfileState.totalSteps,
                        (index) => Expanded(
                          child: Container(
                            height: 6,
                            margin: EdgeInsets.only(
                              right: index == UserProfileState.totalSteps - 1
                                  ? 0
                                  : 4,
                            ),
                            decoration: BoxDecoration(
                              color: index < done
                                  ? cs.primary
                                  : cs.surfaceContainerLowest.withValues(
                                      alpha: 0.9,
                                    ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (done < UserProfileState.totalSteps) ...[
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: () {
                          if (!hasPhoto) {
                            _pickProfilePhoto(context, state);
                          } else if (state.dateOfBirth.value == null) {
                            ProfileActionSheets.showPersonalDetailsSheet(
                              context,
                              state,
                            );
                          } else if (!state.isPhoneVerified.value) {
                            ProfileActionSheets.showPhoneOtpSheet(
                              context,
                              state,
                            );
                          } else if (!state.isGovtIdVerified.value) {
                            ProfileActionSheets.showGovtIdSheet(context, state);
                          } else {
                            ProfileActionSheets.showAddVehicleSheet(
                              context,
                              state,
                            );
                          }
                        },
                        child: Text(
                          state.nextActionLabel,
                          style: textTheme.labelLarge?.copyWith(
                            color: cs.primary,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Edit personal details link
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      ProfileActionSheets.showPersonalDetailsSheet(
                    context,
                    state,
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Edit personal details',
                    style: textTheme.labelLarge?.copyWith(
                      color: cs.primary,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
              const SizedBox(height: 20),

              // 4. Verify your profile section
              Text(
                'Verify your profile',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _VerificationRow(
                verified: state.isGovtIdVerified.value,
                label: state.isGovtIdVerified.value
                    ? '${state.govtIdType.value} verified (${state.govtIdNumber.value})'
                    : 'Verify your Govt. ID',
                onTap: () => ProfileActionSheets.showGovtIdSheet(
                  context,
                  state,
                ),
              ),
              if (state.hasGovtIdPhoto) ...[
                const SizedBox(height: 10),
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
                            width: 58,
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
                                '${state.govtIdType.value} photo',
                                style: textTheme.labelMedium,
                              ),
                              Text(
                                'Tap to preview full screen',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(Iconsax.eye_copy, size: 18, color: cs.primary),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _VerificationRow(
                verified: state.isEmailVerified.value,
                label: state.email.value,
                onTap: () => ProfileActionSheets.showPersonalDetailsSheet(
                  context,
                  state,
                ),
              ),
              const SizedBox(height: 14),
              _VerificationRow(
                verified: state.isPhoneVerified.value,
                label: state.isPhoneVerified.value
                    ? '+91 ${state.phoneNumber.value}'
                    : 'Confirm phone number',
                onTap: () => ProfileActionSheets.showPhoneOtpSheet(
                  context,
                  state,
                ),
              ),
              const SizedBox(height: 20),
              Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
              const SizedBox(height: 20),

              // 5. Your carpooling reliability
              Text(
                'Your carpooling reliability',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Iconsax.calendar_tick_copy,
                    color: AppColors.success,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Never cancels bookings as a passenger',
                      style: textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
              const SizedBox(height: 20),

              // 6. About you
              Text(
                'About you',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _AddLinkRow(
                label: state.miniBio.value.isEmpty
                    ? 'Add a mini bio'
                    : state.miniBio.value,
                isFilled: state.miniBio.value.isNotEmpty,
                onTap: () =>
                    ProfileActionSheets.showMiniBioSheet(context, state),
              ),
              const SizedBox(height: 14),
              _AddLinkRow(
                label: state.travelPreferences.isEmpty
                    ? 'Edit travel preferences'
                    : state.travelPreferences.join(' • '),
                isFilled: state.travelPreferences.isNotEmpty,
                onTap: () =>
                    ProfileActionSheets.showPreferencesSheet(context, state),
              ),
              const SizedBox(height: 20),
              Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
              const SizedBox(height: 20),

              // 7. Vehicles section
              Text(
                'Vehicles',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(state.vehicles.length, (i) {
                final v = state.vehicles[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Get.snackbar(
                      v.displayTitle,
                      'Color: ${v.color}${v.plateNumber.isNotEmpty ? ' • ${v.plateNumber}' : ''}',
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(16),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: UserProfileState.colorFromName(v.color),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black26),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                v.displayTitle,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    v.color,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (v.plateNumber.isNotEmpty) ...[
                                    Text(' • ', style: textTheme.bodySmall),
                                    Text(
                                      v.plateNumber,
                                      style: GoogleFonts.sourceCodePro(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Iconsax.arrow_right_3_copy,
                          color: cs.onSurfaceVariant,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              _AddLinkRow(
                label: 'Add vehicle',
                isFilled: false,
                onTap: () =>
                    ProfileActionSheets.showAddVehicleSheet(context, state),
              ),
              const SizedBox(height: 20),
              Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
              const SizedBox(height: 12),

              // 8. Logout
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Get.offAllNamed(AppRoutes.auth),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Icon(Iconsax.logout_copy, color: cs.error, size: 22),
                      const SizedBox(width: 12),
                      Text(
                        'Log out',
                        style: textTheme.labelLarge?.copyWith(
                          color: cs.error,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _VerificationRow extends StatelessWidget {
  const _VerificationRow({
    required this.verified,
    required this.label,
    required this.onTap,
  });

  final bool verified;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              verified ? Iconsax.tick_circle : Iconsax.add_circle_copy,
              color: verified ? AppColors.success : cs.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 14.5,
                  fontWeight: verified ? FontWeight.w500 : FontWeight.w700,
                  color: verified ? cs.onSurfaceVariant : cs.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddLinkRow extends StatelessWidget {
  const _AddLinkRow({
    required this.label,
    required this.isFilled,
    required this.onTap,
  });

  final String label;
  final bool isFilled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              isFilled ? Iconsax.edit_2_copy : Iconsax.add_circle_copy,
              color: cs.primary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 14.5,
                  color: isFilled ? cs.onSurface : cs.primary,
                  fontWeight: isFilled ? FontWeight.w500 : FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
