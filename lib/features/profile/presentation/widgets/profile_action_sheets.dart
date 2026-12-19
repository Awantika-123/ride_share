import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/components/image_picker_preview.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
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
                    Text('Google Email (Verified)', style: textTheme.labelSmall),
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
                          lastDate: DateTime(
                            DateTime.now().year - 16,
                            12,
                            31,
                          ),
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
                      onPressed: () {
                        if (firstCtrl.text.trim().isNotEmpty) {
                          state.firstName.value = firstCtrl.text.trim();
                        }
                        if (lastCtrl.text.trim().isNotEmpty) {
                          state.lastName.value = lastCtrl.text.trim();
                        }
                        if (selectedDob != null) {
                          state.dateOfBirth.value = selectedDob;
                        }
                        Navigator.pop(ctx);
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

  static void showPhoneOtpSheet(
    BuildContext context,
    UserProfileState state,
  ) {
    final phoneCtrl = TextEditingController(
      text: state.phoneNumber.value.replaceAll(RegExp(r'\D'), ''),
    );
    final otpCtrls = List.generate(
      6,
      (i) => TextEditingController(text: ['4', '8', '2', '9', '1', '6'][i]),
    );
    bool showOtp = false;
    String? phoneError;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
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
                  Text(
                    showOtp ? 'Enter 6-digit OTP' : 'Confirm phone number',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    showOtp
                        ? 'Code sent to +91 ${phoneCtrl.text.trim()}'
                        : 'Enter your 10-digit Indian mobile number for OTP verification.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  if (!showOtp) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Text(
                            '+91',
                            style: GoogleFonts.sourceCodePro(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: phoneCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (_) {
                              if (phoneError != null) {
                                setSheetState(() => phoneError = null);
                              }
                            },
                            style: GoogleFonts.sourceCodePro(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              hintText: '9876543210',
                              errorText: phoneError,
                              counterText: '${phoneCtrl.text.length}/10',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () {
                        final digits = phoneCtrl.text.trim();
                        if (digits.length != 10) {
                          setSheetState(() {
                            phoneError =
                                'Enter exact 10-digit mobile number (${digits.length}/10)';
                          });
                          return;
                        }
                        setSheetState(() => showOtp = true);
                      },
                      child: const Text('Send OTP'),
                    ),
                  ] else ...[
                    Row(
                      children: List.generate(6, (index) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index == 5 ? 0 : 8,
                            ),
                            child: SizedBox(
                              height: 48,
                              child: TextField(
                                controller: otpCtrls[index],
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(1),
                                ],
                                style: GoogleFonts.sourceCodePro(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Resend in 00:24', style: textTheme.bodySmall),
                        TextButton(
                          onPressed: () => setSheetState(() => showOtp = false),
                          child: const Text('Change number'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        state.phoneNumber.value = phoneCtrl.text.trim();
                        state.isPhoneVerified.value = true;
                        Navigator.pop(ctx);
                        Get.snackbar(
                          'Phone verified',
                          '+91 ${phoneCtrl.text.trim()} verified successfully.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.success,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      },
                      child: const Text('Verify OTP'),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  static void showGovtIdSheet(
    BuildContext context,
    UserProfileState state,
  ) {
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
                      onPressed: () {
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
                        state.govtIdType.value = selectedType;
                        state.govtIdNumber.value = idNum;
                        state.govtIdPhotoPath.value = photoPath;
                        state.isGovtIdVerified.value = true;
                        Navigator.pop(ctx);
                        Get.snackbar(
                          '$selectedType submitted',
                          'ID number and photo saved for verification.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.success,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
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
    final nameCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final plateCtrl = TextEditingController();
    String selectedColor = 'White';
    const colors = ['White', 'Silver', 'Grey', 'Black', 'Red', 'Blue'];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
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
                    Text('Add vehicle', style: textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Passengers see your car name, model and color before booking.',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Text('Vehicle name / brand', style: textTheme.labelSmall),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'e.g. Honda, Hyundai, Maruti',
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
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'e.g. CR-V, Creta, Swift Dzire',
                      ),
                    ),
                    const SizedBox(height: 12),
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
                          onSelected: (_) =>
                              setSheetState(() => selectedColor = c),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Registration number (optional)',
                      style: textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: plateCtrl,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [_UpperCaseTextFormatter()],
                      style: GoogleFonts.sourceCodePro(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'UP 32 AB 1234',
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final model = modelCtrl.text.trim();
                        if (name.isEmpty || model.isEmpty) {
                          Get.snackbar(
                            'Vehicle details needed',
                            'Please enter both vehicle name and model.',
                            snackPosition: SnackPosition.BOTTOM,
                            margin: const EdgeInsets.all(16),
                          );
                          return;
                        }
                        state.addVehicle(
                          UserVehicle(
                            name: name,
                            model: model,
                            color: selectedColor,
                            plateNumber: plateCtrl.text.trim(),
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text('Save vehicle'),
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
                  hintText: 'e.g. Frequent traveller between Lucknow & Delhi...',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  state.miniBio.value = bioCtrl.text.trim();
                  Navigator.pop(ctx);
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
                  onPressed: () => Navigator.pop(ctx),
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
