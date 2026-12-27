import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/components/image_picker_preview.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/profile/binding/profile_binding.dart';
import 'package:rides_sharing/features/profile/presentation/controller/profile_controller.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/features/profile/presentation/widgets/profile_action_sheets.dart';

/// Full-page view showing every detail filled in the user's SafarShare profile.
/// Opened by tapping the Name / chevron row on the Profile tab.
class ProfileDetailsPage extends StatelessWidget {
  const ProfileDetailsPage({super.key});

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

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Iconsax.arrow_left_2_copy, size: 22),
        ),
        title: Text('Profile details', style: textTheme.titleLarge),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: cs.outlineVariant, height: 1),
        ),
      ),
      body: Obx(() {
        final photoPath = state.profilePhotoPath.value;
        final hasPhoto = photoPath.isNotEmpty;
        final done = state.completedCount;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // 1. Identity Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Column(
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
                          radius: 44,
                          backgroundColor: cs.surfaceContainerHighest,
                          backgroundImage:
                              hasPhoto ? FileImage(File(photoPath)) : null,
                          child: hasPhoto
                              ? null
                              : Icon(
                                  Iconsax.user_copy,
                                  size: 40,
                                  color: cs.onSurfaceVariant,
                                ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () => _pickProfilePhoto(context, state),
                            child: Container(
                              width: 28,
                              height: 28,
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
                                size: 14,
                                color: cs.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.fullName,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.email.value,
                    style: textTheme.bodySmall?.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _StatusBadge(
                        icon: done >= 5
                            ? Iconsax.verify
                            : Iconsax.user_tick_copy,
                        label: state.memberBadge,
                        color: done >= 5 ? AppColors.success : cs.primary,
                      ),
                      _StatusBadge(
                        icon: Iconsax.chart_2_copy,
                        label: '$done/${UserProfileState.totalSteps} complete',
                        color: cs.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Personal Details Card
            _SectionCard(
              title: 'Personal details',
              actionLabel: 'Edit',
              onActionTap: () =>
                  ProfileActionSheets.showPersonalDetailsSheet(context, state),
              children: [
                _DetailRow(
                  icon: Iconsax.user_copy,
                  label: 'First name',
                  value: state.firstName.value,
                ),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                _DetailRow(
                  icon: Iconsax.user_copy,
                  label: 'Last name',
                  value: state.lastName.value.isEmpty
                      ? 'Not added'
                      : state.lastName.value,
                  isMuted: state.lastName.value.isEmpty,
                ),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                _DetailRow(
                  icon: Iconsax.calendar_copy,
                  label: 'Date of birth',
                  value: state.dateOfBirth.value != null
                      ? state.formattedDob
                      : 'Not added',
                  isMuted: state.dateOfBirth.value == null,
                ),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                _DetailRow(
                  icon: Iconsax.sms_copy,
                  label: 'Email address',
                  value: state.email.value,
                  trailingBadge: state.isEmailVerified.value ? 'Verified' : null,
                ),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () =>
                      ProfileActionSheets.showPhoneOtpSheet(context, state),
                  child: _DetailRow(
                    icon: Iconsax.call_copy,
                    label: 'Mobile number',
                    value: state.isPhoneVerified.value
                        ? '+91 ${state.phoneNumber.value}'
                        : 'Tap to verify with OTP',
                    isMonospace: state.isPhoneVerified.value,
                    isMuted: !state.isPhoneVerified.value,
                    trailingBadge:
                        state.isPhoneVerified.value ? 'OTP Verified' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Govt. ID Card
            _SectionCard(
              title: 'Government ID',
              actionLabel: state.isGovtIdVerified.value ? 'Update' : 'Verify',
              onActionTap: () =>
                  ProfileActionSheets.showGovtIdSheet(context, state),
              children: [
                _DetailRow(
                  icon: Iconsax.personalcard_copy,
                  label: 'ID type',
                  value: state.isGovtIdVerified.value
                      ? state.govtIdType.value
                      : 'Not submitted yet',
                  isMuted: !state.isGovtIdVerified.value,
                  trailingBadge:
                      state.isGovtIdVerified.value ? 'Submitted' : null,
                ),
                if (state.isGovtIdVerified.value) ...[
                  Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                  _DetailRow(
                    icon: Iconsax.card_copy,
                    label: 'ID number',
                    value: state.govtIdNumber.value,
                    isMonospace: true,
                  ),
                ],
                if (state.hasGovtIdPhoto) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => FullScreenImagePreview.open(
                      context,
                      imagePath: state.govtIdPhotoPath.value,
                      title: '${state.govtIdType.value} Photo',
                      onChangeTap: () =>
                          ProfileActionSheets.showGovtIdSheet(context, state),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        children: [
                          Image.file(
                            File(state.govtIdPhotoPath.value),
                            width: double.infinity,
                            height: 160,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.eye_copy,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'View full screen',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // 4. About You Card
            _SectionCard(
              title: 'About you',
              actionLabel: 'Edit',
              onActionTap: () =>
                  ProfileActionSheets.showMiniBioSheet(context, state),
              children: [
                _DetailRow(
                  icon: Iconsax.document_text_copy,
                  label: 'Mini bio',
                  value: state.miniBio.value.isEmpty
                      ? 'No bio added yet'
                      : state.miniBio.value,
                  isMuted: state.miniBio.value.isEmpty,
                ),
                Divider(color: cs.outlineVariant.withValues(alpha: 0.6)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Travel preferences',
                            style: textTheme.bodySmall,
                          ),
                          GestureDetector(
                            onTap: () =>
                                ProfileActionSheets.showPreferencesSheet(
                              context,
                              state,
                            ),
                            child: Text(
                              'Change',
                              style: textTheme.labelSmall?.copyWith(
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (state.travelPreferences.isEmpty)
                        Text(
                          'No preferences selected',
                          style: textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: state.travelPreferences
                              .map(
                                (pref) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.secondaryContainer
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    pref,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 5. Vehicles Card
            _SectionCard(
              title: 'Vehicles (${state.vehicles.length})',
              actionLabel: 'Add',
              onActionTap: () =>
                  ProfileActionSheets.showAddVehicleSheet(context, state),
              children: state.vehicles.isEmpty
                  ? [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No vehicle added yet. Add your car to publish rides.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ]
                  : List.generate(state.vehicles.length, (i) {
                      final v = state.vehicles[i];
                      return Column(
                        children: [
                          if (i > 0)
                            Divider(
                              color: cs.outlineVariant.withValues(alpha: 0.6),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: cs.secondaryContainer
                                        .withValues(alpha: 0.55),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Iconsax.car_copy,
                                    size: 20,
                                    color: cs.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        v.displayTitle,
                                        style: textTheme.labelLarge,
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: UserProfileState
                                                  .colorFromName(v.color),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.black26,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            v.color,
                                            style: textTheme.bodySmall,
                                          ),
                                          if (v.plateNumber.isNotEmpty) ...[
                                            Text(
                                              ' • ',
                                              style: textTheme.bodySmall,
                                            ),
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
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
            ),
          ],
        );
      }),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
    required this.children,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: textTheme.titleMedium),
              TextButton(
                onPressed: onActionTap,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(actionLabel),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isMuted = false,
    this.isMonospace = false,
    this.trailingBadge,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isMuted;
  final bool isMonospace;
  final String? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: isMonospace
                      ? GoogleFonts.sourceCodePro(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: isMuted ? cs.onSurfaceVariant : cs.onSurface,
                        )
                      : textTheme.bodyMedium?.copyWith(
                          fontWeight:
                              isMuted ? FontWeight.w400 : FontWeight.w600,
                          color: isMuted ? cs.onSurfaceVariant : cs.onSurface,
                        ),
                ),
              ],
            ),
          ),
          if (trailingBadge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                trailingBadge!,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.success,
                  fontSize: 10.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
