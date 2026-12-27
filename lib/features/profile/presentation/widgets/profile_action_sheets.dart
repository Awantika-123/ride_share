import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/components/image_picker_preview.dart';
import 'package:rides_sharing/components/phone_otp_sheet.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/profile/binding/profile_binding.dart';
import 'package:rides_sharing/features/profile/presentation/controller/profile_controller.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';

class _GovtIdRule {
  const _GovtIdRule({
    required this.label,
    required this.hint,
    required this.helperText,
    required this.maxLength,
    required this.keyboardType,
    required this.inputFormatters,
    required this.validate,
  });

  final String label;
  final String hint;
  final String helperText;
  final int maxLength;
  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final String? Function(String value) validate;

  static _GovtIdRule forType(String type) {
    switch (type) {
      case 'Aadhaar':
        return _GovtIdRule(
          label: 'Aadhaar number (12 digits)',
          hint: '123456789012',
          helperText: 'Numbers only • Exact 12 digits required',
          maxLength: 12,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
          ],
          validate: (v) {
            if (v.isEmpty) return 'Enter your 12-digit Aadhaar number';
            if (v.length != 12) {
              return 'Aadhaar number must be exactly 12 digits (${v.length}/12)';
            }
            return null;
          },
        );
      case 'PAN Card':
        return _GovtIdRule(
          label: 'PAN number (10 characters)',
          hint: 'ABCDE1234F',
          helperText: 'Format: 5 letters, 4 digits, 1 letter',
          maxLength: 10,
          keyboardType: TextInputType.text,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            _UpperCaseTextFormatter(),
            LengthLimitingTextInputFormatter(10),
          ],
          validate: (v) {
            if (v.isEmpty) return 'Enter your 10-character PAN number';
            if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(v)) {
              return 'Invalid PAN format (example: ABCDE1234F)';
            }
            return null;
          },
        );
      case 'Driving Licence':
        return _GovtIdRule(
          label: 'Driving Licence number',
          hint: 'UP3220190012345',
          helperText: '15–16 characters, state code followed by digits',
          maxLength: 16,
          keyboardType: TextInputType.text,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            _UpperCaseTextFormatter(),
            LengthLimitingTextInputFormatter(16),
          ],
          validate: (v) {
            if (v.isEmpty) return 'Enter your Driving Licence number';
            if (!RegExp(r'^[A-Z]{2}[0-9]{2}[0-9A-Z]{11,12}$').hasMatch(v)) {
              return 'Invalid DL format (example: UP3220190012345)';
            }
            return null;
          },
        );
      case 'Passport':
      default:
        return _GovtIdRule(
          label: 'Passport number (8 characters)',
          hint: 'A1234567',
          helperText: 'Format: 1 letter followed by 7 digits',
          maxLength: 8,
          keyboardType: TextInputType.text,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            _UpperCaseTextFormatter(),
            LengthLimitingTextInputFormatter(8),
          ],
          validate: (v) {
            if (v.isEmpty) return 'Enter your 8-character Passport number';
            if (!RegExp(r'^[A-Z][0-9]{7}$').hasMatch(v)) {
              return 'Invalid Passport format (example: A1234567)';
            }
            return null;
          },
        );
    }
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

/// Collection of polished bottom sheets for completing & verifying a SafarShare profile.
class ProfileActionSheets {
  ProfileActionSheets._();

  static ProfileController _profileCtrl() {
    if (!Get.isRegistered<ProfileController>()) {
      ProfileBinding().dependencies();
    }
    return Get.find<ProfileController>();
  }

  static void showPersonalDetailsSheet(
    BuildContext context,
    UserProfileState state,
  ) {
    final firstCtrl = TextEditingController(text: state.firstName.value);
    final lastCtrl = TextEditingController(text: state.lastName.value);
    DateTime? selectedDob = state.dateOfBirth.value;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            String dobText = 'Select date of birth';
            if (selectedDob != null) {
              dobText =
                  '${selectedDob!.day.toString().padLeft(2, '0')}/${selectedDob!.month.toString().padLeft(2, '0')}/${selectedDob!.year}';
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Personal details', style: textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Name and email are synced from your Google account.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('First name', style: textTheme.labelSmall),
                              const SizedBox(height: 6),
                              TextField(
                                controller: firstCtrl,
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Last name', style: textTheme.labelSmall),
                              const SizedBox(height: 6),
                              TextField(
                                controller: lastCtrl,
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Google Email (Verified)',
                      style: textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Iconsax.tick_circle,
                            color: AppColors.success,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.email.value,
                              style: textTheme.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Date of birth', style: textTheme.labelSmall),
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: selectedDob ?? DateTime(1999, 5, 15),
                          firstDate: DateTime(1940),
                          lastDate: DateTime(DateTime.now().year - 16, 12, 31),
                        );
                        if (picked != null) {
                          setSheetState(() => selectedDob = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Iconsax.calendar_copy,
                              color: cs.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                dobText,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: selectedDob == null
                                      ? cs.onSurfaceVariant
                                      : cs.onSurface,
                                ),
                              ),
                            ),
                            Icon(
                              Iconsax.arrow_right_3_copy,
                              size: 16,
                              color: cs.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        final first = firstCtrl.text.trim().isNotEmpty
                            ? firstCtrl.text.trim()
                            : state.firstName.value;
                        final last = lastCtrl.text.trim().isNotEmpty
                            ? lastCtrl.text.trim()
                            : state.lastName.value;
                        final ok = await _profileCtrl().savePersonalDetails(
                          firstName: first,
                          lastName: last,
                          dateOfBirth: selectedDob,
                        );
                        if (ok && ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Save details'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void showPhoneOtpSheet(BuildContext context, UserProfileState state) {
    final ctrl = _profileCtrl();
    PhoneOtpSheet.show(
      context,
      initialPhone: state.phoneNumber.value,
      phoneTitle: 'Confirm phone number',
      phoneSubtitle:
          'Enter your 10-digit Indian mobile number for OTP verification.',
      onSendOtp: ctrl.sendPhoneOtp,
      onVerifyOtp: (phone, otp) => ctrl.verifyPhoneOtp(mobile: phone, otp: otp),
    );
  }

  static void showGovtIdSheet(BuildContext context, UserProfileState state) {
    final numberCtrl = TextEditingController(text: state.govtIdNumber.value);
    String selectedType = state.govtIdType.value;
    String photoPath = state.govtIdPhotoPath.value;
    String? idError;
    String? photoError;
    const idTypes = ['Aadhaar', 'Driving Licence', 'PAN Card', 'Passport'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final rule = _GovtIdRule.forType(selectedType);
            final hasPhoto = photoPath.isNotEmpty;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verify your Govt. ID',
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select your ID type, enter the exact ID number, and attach a clear photo.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Text('Select ID type', style: textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: idTypes.map((type) {
                        final selected = type == selectedType;
                        return ChoiceChip(
                          label: Text(type),
                          selected: selected,
                          selectedColor: cs.secondaryContainer,
                          labelStyle: TextStyle(
                            color: selected ? cs.primary : cs.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                            side: BorderSide(
                              color: selected ? cs.primary : cs.outlineVariant,
                            ),
                          ),
                          onSelected: (_) {
                            setSheetState(() {
                              selectedType = type;
                              numberCtrl.clear();
                              idError = null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(rule.label, style: textTheme.labelSmall),
                    const SizedBox(height: 6),
                    TextField(
                      key: ValueKey('govt_id_$selectedType'),
                      controller: numberCtrl,
                      keyboardType: rule.keyboardType,
                      inputFormatters: rule.inputFormatters,
                      onChanged: (val) {
                        setSheetState(() {
                          idError = null;
                        });
                      },
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                      decoration: InputDecoration(
                        hintText: rule.hint,
                        helperText: rule.helperText,
                        errorText: idError,
                        counterText:
                            '${numberCtrl.text.length}/${rule.maxLength}',
                        prefixIcon: Icon(
                          Iconsax.card_copy,
                          color: cs.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$selectedType photo (Front side)',
                          style: textTheme.labelSmall,
                        ),
                        if (hasPhoto)
                          TextButton(
                            onPressed: () {
                              ImagePickerHelper.showPickSourceSheet(
                                ctx,
                                title: 'Update $selectedType photo',
                                existingImagePath: photoPath,
                                onImagePicked: (picked) {
                                  setSheetState(() {
                                    photoPath = picked;
                                    photoError = null;
                                  });
                                },
                              );
                            },
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 28),
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Change'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (!hasPhoto)
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          ImagePickerHelper.showPickSourceSheet(
                            ctx,
                            title: 'Upload $selectedType photo',
                            onImagePicked: (picked) {
                              setSheetState(() {
                                photoPath = picked;
                                photoError = null;
                              });
                            },
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 22,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: photoError != null
                                  ? cs.error
                                  : cs.outlineVariant,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Iconsax.document_upload_copy,
                                size: 30,
                                color: photoError != null
                                    ? cs.error
                                    : cs.primary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to capture or choose from gallery',
                                style: textTheme.labelMedium?.copyWith(
                                  color: cs.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                photoError ?? 'Camera or Gallery • Clear photo',
                                style: textTheme.bodySmall?.copyWith(
                                  color: photoError != null
                                      ? cs.error
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () {
                          FullScreenImagePreview.open(
                            ctx,
                            imagePath: photoPath,
                            title: '$selectedType Photo',
                            onChangeTap: () {
                              ImagePickerHelper.showPickSourceSheet(
                                ctx,
                                title: 'Update $selectedType photo',
                                existingImagePath: photoPath,
                                onImagePicked: (picked) {
                                  setSheetState(() {
                                    photoPath = picked;
                                    photoError = null;
                                  });
                                },
                              );
                            },
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                height: 150,
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.success),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Image.file(
                                  File(photoPath),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                              Positioned(
                                right: 8,
                                bottom: 8,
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
                                        'Tap to zoom',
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
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        final idNum = numberCtrl.text.trim();
                        final validationMsg = rule.validate(idNum);
                        if (validationMsg != null || photoPath.isEmpty) {
                          setSheetState(() {
                            idError = validationMsg;
                            photoError = photoPath.isEmpty
                                ? 'Please attach your $selectedType photo'
                                : null;
                          });
                          return;
                        }
                        final ok = await _profileCtrl().submitGovtId(
                          idType: selectedType,
                          idNumber: idNum,
                          photoPath: photoPath,
                        );
                        if (ok && ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Submit Govt. ID'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void showAddVehicleSheet(
    BuildContext context,
    UserProfileState state,
  ) {
    _showVehicleSheet(context, state);
  }

  static void showEditVehicleSheet(
    BuildContext context,
    UserProfileState state, {
    required UserVehicle vehicle,
    required int index,
  }) {
    _showVehicleSheet(
      context,
      state,
      existingVehicle: vehicle,
      editIndex: index,
    );
  }

  static void _showVehicleSheet(
    BuildContext context,
    UserProfileState state, {
    UserVehicle? existingVehicle,
    int? editIndex,
  }) {
    final isEditing = existingVehicle != null && editIndex != null;
    final nameCtrl = TextEditingController(text: existingVehicle?.name ?? '');
    final modelCtrl = TextEditingController(text: existingVehicle?.model ?? '');
    final plateCtrl = TextEditingController(
      text: existingVehicle?.plateNumber ?? '',
    );
    const vehicleTypes = ['car', 'suv', 'sedan', 'hatchback', 'muv', 'bike'];
    const colors = ['White', 'Silver', 'Grey', 'Black', 'Red', 'Blue'];

    String selectedType = existingVehicle != null &&
            vehicleTypes.contains(existingVehicle.vehicleType.toLowerCase())
        ? existingVehicle.vehicleType.toLowerCase()
        : 'car';
    String selectedColor = existingVehicle != null &&
            colors.any(
              (c) => c.toLowerCase() == existingVehicle.color.toLowerCase(),
            )
        ? colors.firstWhere(
            (c) => c.toLowerCase() == existingVehicle.color.toLowerCase(),
          )
        : 'White';
    int totalSeats = (existingVehicle?.totalSeats ?? 4).clamp(1, 8);
    bool acAvailable = existingVehicle?.acAvailable ?? true;
    bool luggageAllowed = existingVehicle?.luggageAllowed ?? true;
    bool smokingAllowed = existingVehicle?.smokingAllowed ?? false;
    bool petsAllowed = existingVehicle?.petsAllowed ?? false;
    bool isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final status = existingVehicle?.verificationStatus ?? '';
            final isApproved = existingVehicle?.isApproved ?? false;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              isEditing ? 'Edit vehicle' : 'Add vehicle',
                              style: textTheme.headlineMedium,
                            ),
                            if (isEditing && status.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: isApproved
                                      ? AppColors.success.withValues(alpha: 0.14)
                                      : cs.secondaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  status[0].toUpperCase() + status.substring(1),
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 10.5,
                                    color: isApproved
                                        ? AppColors.success
                                        : cs.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (isEditing)
                          TextButton.icon(
                            onPressed: isSaving
                                ? null
                                : () async {
                                    setSheetState(() => isSaving = true);
                                    final ok = await _profileCtrl()
                                        .deleteVehicle(editIndex);
                                    if (!ctx.mounted) return;
                                    setSheetState(() => isSaving = false);
                                    if (ok) Navigator.pop(ctx);
                                  },
                            style: TextButton.styleFrom(
                              foregroundColor: cs.error,
                              minimumSize: const Size(0, 32),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            icon: const Icon(Iconsax.trash_copy, size: 16),
                            label: const Text('Remove'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Passengers see your car details and rules before booking.',
                      style: textTheme.bodySmall,
                    ),
                    if (isEditing &&
                        (existingVehicle.rejectionReason?.isNotEmpty ??
                            false)) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Rejected: ${existingVehicle.rejectionReason}',
                          style: textTheme.bodySmall?.copyWith(
                            color: cs.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Vehicle Type
                    Text('Vehicle type', style: textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: vehicleTypes.map((type) {
                        final selected = type == selectedType;
                        final label =
                            '${type[0].toUpperCase()}${type.substring(1)}';
                        return ChoiceChip(
                          label: Text(label == 'Suv' || label == 'Muv'
                              ? label.toUpperCase()
                              : label),
                          selected: selected,
                          selectedColor: cs.secondaryContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                            side: BorderSide(
                              color: selected ? cs.primary : cs.outlineVariant,
                            ),
                          ),
                          onSelected: isSaving
                              ? null
                              : (_) => setSheetState(() => selectedType = type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Brand & Model
                    Text('Brand', style: textTheme.labelSmall),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      enabled: !isSaving,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'e.g. Mahindra, Honda, Hyundai',
                        prefixIcon: Icon(
                          Iconsax.car_copy,
                          color: cs.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Model', style: textTheme.labelSmall),
                    const SizedBox(height: 6),
                    TextField(
                      controller: modelCtrl,
                      enabled: !isSaving,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Scorpio S11, CR-V, Creta',
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Color
                    Text('Vehicle color', style: textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: colors.map((c) {
                        final selected = c == selectedColor;
                        return ChoiceChip(
                          avatar: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: UserProfileState.colorFromName(c),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                          label: Text(c),
                          selected: selected,
                          selectedColor: cs.secondaryContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                            side: BorderSide(
                              color: selected ? cs.primary : cs.outlineVariant,
                            ),
                          ),
                          onSelected: isSaving
                              ? null
                              : (_) => setSheetState(() => selectedColor = c),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    // Registration Number
                    Text('Registration number', style: textTheme.labelSmall),
                    const SizedBox(height: 6),
                    TextField(
                      controller: plateCtrl,
                      enabled: !isSaving,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [_UpperCaseTextFormatter()],
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'UP32ME5298',
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Total Seats Stepper
                    Material(
                      color: cs.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: cs.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total seats',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Passenger capacity in your vehicle',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton.outlined(
                                  onPressed: isSaving || totalSeats <= 1
                                      ? null
                                      : () => setSheetState(() => totalSeats--),
                                  icon: const Icon(Iconsax.minus_copy, size: 16),
                                  visualDensity: VisualDensity.compact,
                                ),
                                SizedBox(
                                  width: 28,
                                  child: Text(
                                    '$totalSeats',
                                    textAlign: TextAlign.center,
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                                IconButton.outlined(
                                  onPressed: isSaving || totalSeats >= 8
                                      ? null
                                      : () => setSheetState(() => totalSeats++),
                                  icon: const Icon(Iconsax.add_copy, size: 16),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Amenities & Rules
                    Text('Amenities & rules', style: textTheme.labelSmall),
                    const SizedBox(height: 8),
                    Material(
                      color: cs.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: cs.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          SwitchListTile(
                            value: acAvailable,
                            onChanged: isSaving
                                ? null
                                : (v) => setSheetState(() => acAvailable = v),
                            title: Text(
                              'AC available',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            activeThumbColor: cs.onPrimary,
                            activeTrackColor: cs.primary,
                            dense: true,
                          ),
                          Divider(height: 1, color: cs.outlineVariant),
                          SwitchListTile(
                            value: luggageAllowed,
                            onChanged: isSaving
                                ? null
                                : (v) =>
                                    setSheetState(() => luggageAllowed = v),
                            title: Text(
                              'Luggage allowed',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            activeThumbColor: cs.onPrimary,
                            activeTrackColor: cs.primary,
                            dense: true,
                          ),
                          Divider(height: 1, color: cs.outlineVariant),
                          SwitchListTile(
                            value: smokingAllowed,
                            onChanged: isSaving
                                ? null
                                : (v) =>
                                    setSheetState(() => smokingAllowed = v),
                            title: Text(
                              'Smoking allowed',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            activeThumbColor: cs.onPrimary,
                            activeTrackColor: cs.primary,
                            dense: true,
                          ),
                          Divider(height: 1, color: cs.outlineVariant),
                          SwitchListTile(
                            value: petsAllowed,
                            onChanged: isSaving
                                ? null
                                : (v) => setSheetState(() => petsAllowed = v),
                            title: Text(
                              'Pets allowed',
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            activeThumbColor: cs.onPrimary,
                            activeTrackColor: cs.primary,
                            dense: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final name = nameCtrl.text.trim();
                              final model = modelCtrl.text.trim();
                              if (name.isEmpty || model.isEmpty) {
                                Get.snackbar(
                                  'Vehicle details needed',
                                  'Please enter both brand and model.',
                                  snackPosition: SnackPosition.BOTTOM,
                                  margin: const EdgeInsets.all(16),
                                );
                                return;
                              }
                              setSheetState(() => isSaving = true);
                              final payload = UserVehicle(
                                id: existingVehicle?.id ?? 0,
                                name: name,
                                model: model,
                                color: selectedColor,
                                plateNumber: plateCtrl.text.trim(),
                                vehicleType: selectedType,
                                totalSeats: totalSeats,
                                acAvailable: acAvailable,
                                luggageAllowed: luggageAllowed,
                                smokingAllowed: smokingAllowed,
                                petsAllowed: petsAllowed,
                                verificationStatus:
                                    existingVehicle?.verificationStatus ?? '',
                                rejectionReason:
                                    existingVehicle?.rejectionReason,
                                status: existingVehicle?.status ?? 'active',
                              );
                              final ok = isEditing
                                  ? await _profileCtrl().updateVehicle(
                                      editIndex,
                                      payload,
                                    )
                                  : await _profileCtrl().addVehicle(payload);
                              if (!ctx.mounted) return;
                              setSheetState(() => isSaving = false);
                              if (ok) Navigator.pop(ctx);
                            },
                      child: isSaving
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: cs.onPrimary,
                              ),
                            )
                          : Text(isEditing ? 'Update vehicle' : 'Save vehicle'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void showMiniBioSheet(BuildContext context, UserProfileState state) {
    final bioCtrl = TextEditingController(text: state.miniBio.value);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final textTheme = Theme.of(ctx).textTheme;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add a mini bio', style: textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Tell co-travellers a little about yourself.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'e.g. Frequent traveller between Lucknow & Delhi...',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final ok =
                      await _profileCtrl().saveMiniBio(bioCtrl.text.trim());
                  if (ok && ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save bio'),
              ),
            ],
          ),
        );
      },
    );
  }

  static void showPreferencesSheet(
    BuildContext context,
    UserProfileState state,
  ) {
    const allPrefs = [
      'No smoking',
      'Light music',
      'Chatty traveller',
      'Quiet ride',
      'Pets welcome',
    ];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return Obx(
          () => Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Travel preferences', style: textTheme.headlineMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: allPrefs.map((pref) {
                    final selected = state.travelPreferences.contains(pref);
                    return FilterChip(
                      label: Text(pref),
                      selected: selected,
                      selectedColor: cs.secondaryContainer,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(
                          color: selected ? cs.primary : cs.outlineVariant,
                        ),
                      ),
                      onSelected: (_) => state.togglePreference(pref),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    final ok = await _profileCtrl().savePreferences();
                    if (ok && ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
