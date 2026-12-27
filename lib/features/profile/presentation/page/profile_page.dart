import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/app/app_routes.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/components/app_buttons.dart';
import 'package:rides_sharing/components/image_picker_preview.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/profile/presentation/controller/profile_controller.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/features/profile/presentation/widgets/profile_action_sheets.dart';

/// Dynamic Profile tab synced with `GET /auth/me` and pull-to-refresh.
class ProfilePage extends BaseWidget<ProfileController> {
  const ProfilePage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  void _pickProfilePhoto(BuildContext context, UserProfileState state) {
    ImagePickerHelper.showPickSourceSheet(
      context,
      title: 'Profile picture',
      existingImagePath: state.profilePhotoPath.value,
      onImagePicked: controller.uploadProfilePhoto,
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    final state = controller.profileState;
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return ColoredBox(
      color: cs.surfaceContainerLowest,
      child: SafeArea(
        bottom: false,
        child: Obx(() {
          final done = state.completedCount;
          final localPhoto = state.profilePhotoPath.value;
          final remotePhoto = state.avatarUrl.value;
          final hasLocalPhoto = localPhoto.isNotEmpty;
          final hasRemotePhoto = remotePhoto.startsWith('http');
          final hasAnyPhoto = hasLocalPhoto || hasRemotePhoto;

          final ImageProvider<Object>? avatarImage = hasLocalPhoto
              ? FileImage(File(localPhoto))
              : (hasRemotePhoto ? NetworkImage(remotePhoto) : null);

          return RefreshIndicator(
            color: accentColor,
            onRefresh: controller.fetchProfile,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                if (controller.errorMessage.value.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: cs.errorContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Iconsax.warning_2_copy, size: 18, color: cs.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            controller.errorMessage.value,
                            style: textTheme.bodySmall?.copyWith(
                              color: cs.onErrorContainer,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: controller.fetchProfile,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(0, 28),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            foregroundColor: cs.onErrorContainer,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ],

                // 1. User Header (Avatar + Name + Status + Chevron)
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (hasLocalPhoto) {
                          FullScreenImagePreview.open(
                            context,
                            imagePath: localPhoto,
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
                            backgroundImage: avatarImage,
                            child: hasAnyPhoto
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
                                  hasAnyPhoto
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
                                      state.firstName.value.isNotEmpty
                                          ? state.firstName.value
                                          : 'Traveller',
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
                              if (controller.isRefreshing.value)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: accentColor,
                                    ),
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

                // 2. "Complete your profile" card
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
                            if (!hasAnyPhoto) {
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
                              ProfileActionSheets.showGovtIdSheet(
                                context,
                                state,
                              );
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
                              color: accentColor,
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
                      foregroundColor: accentColor,
                    ),
                    child: const Text(
                      'Edit personal details',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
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
                  accentColor: accentColor,
                  label: state.isGovtIdVerified.value
                      ? '${state.govtIdType.value} verified'
                          '${state.govtIdNumber.value.isNotEmpty ? ' (${state.govtIdNumber.value})' : ''}'
                      : 'Verify your Govt. ID',
                  onTap: () =>
                      ProfileActionSheets.showGovtIdSheet(context, state),
                ),
                if (state.govtIdPhotoPath.value.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => FullScreenImagePreview.open(
                      context,
                      imagePath: state.govtIdPhotoPath.value,
                      title: '${state.govtIdType.value} Photo',
                      onChangeTap: () =>
                          ProfileActionSheets.showGovtIdSheet(context, state),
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
                          Icon(
                            Iconsax.eye_copy,
                            size: 18,
                            color: accentColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _VerificationRow(
                  verified: state.isEmailVerified.value,
                  accentColor: accentColor,
                  label: state.email.value.isNotEmpty
                      ? state.email.value
                      : 'Add email address',
                  onTap: () => ProfileActionSheets.showPersonalDetailsSheet(
                    context,
                    state,
                  ),
                ),
                const SizedBox(height: 14),
                _VerificationRow(
                  verified: state.isPhoneVerified.value,
                  accentColor: accentColor,
                  label: state.isPhoneVerified.value
                      ? '+91 ${state.phoneNumber.value}'
                      : 'Confirm phone number',
                  onTap: () =>
                      ProfileActionSheets.showPhoneOtpSheet(context, state),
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
                    Icon(
                      state.neverCancels.value
                          ? Iconsax.calendar_tick_copy
                          : Iconsax.info_circle_copy,
                      color: state.neverCancels.value
                          ? AppColors.success
                          : cs.onSurfaceVariant,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.neverCancels.value
                            ? 'Never cancels bookings as a passenger'
                            : 'Check booking reliability in your ride history',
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
                  accentColor: accentColor,
                  onTap: () =>
                      ProfileActionSheets.showMiniBioSheet(context, state),
                ),
                const SizedBox(height: 14),
                _AddLinkRow(
                  label: state.travelPreferences.isEmpty
                      ? 'Edit travel preferences'
                      : state.travelPreferences.join(' • '),
                  isFilled: state.travelPreferences.isNotEmpty,
                  accentColor: accentColor,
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
                    onTap: () => ProfileActionSheets.showEditVehicleSheet(
                      context,
                      state,
                      vehicle: v,
                      index: i,
                    ),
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
                                    Text(
                                      ' • ${v.seatsLabel}',
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                                if (v.isApproved) ...[
                                  const SizedBox(height: 3),
                                  const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Iconsax.tick_circle,
                                        size: 13,
                                        color: AppColors.success,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Approved',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
                  accentColor: accentColor,
                  onTap: () =>
                      ProfileActionSheets.showAddVehicleSheet(context, state),
                ),
                const SizedBox(height: 20),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                const SizedBox(height: 12),

                // 8. Logout
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _showLogoutDialog(context),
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
            ),
          );
        }),
      ),
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    bool isLoggingOut = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        final dialogCs = Theme.of(dialogCtx).colorScheme;
        final dialogText = Theme.of(dialogCtx).textTheme;

        return StatefulBuilder(
          builder: (ctx, setState) => PopScope(
            canPop: !isLoggingOut,
            child: Dialog(
              backgroundColor: dialogCs.surfaceContainerLowest,
              surfaceTintColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: dialogCs.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: dialogCs.errorContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Iconsax.logout_copy,
                        size: 26,
                        color: dialogCs.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Log out?',
                      style: dialogText.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Are you sure you want to log out of your account? You will need to sign in again to access your rides and messages.',
                      style: dialogText.bodySmall?.copyWith(
                        color: dialogCs.onSurfaceVariant,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            title: 'Cancel',
                            isOutlined: true,
                            onTap: isLoggingOut
                                ? null
                                : () => Navigator.of(dialogCtx).pop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            title: 'Log out',
                            isLoading: isLoggingOut,
                            backgroundColor: dialogCs.error,
                            foregroundColor: dialogCs.onError,
                            onTap: () async {
                              setState(() => isLoggingOut = true);
                              await controller.logout();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VerificationRow extends StatelessWidget {
  const _VerificationRow({
    required this.verified,
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  final bool verified;
  final String label;
  final Color accentColor;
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
              color: verified ? AppColors.success : accentColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 14.5,
                  fontWeight: verified ? FontWeight.w500 : FontWeight.w700,
                  color: verified ? cs.onSurfaceVariant : accentColor,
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
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool isFilled;
  final Color accentColor;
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
              color: accentColor,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 14.5,
                  color: isFilled ? cs.onSurface : accentColor,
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
