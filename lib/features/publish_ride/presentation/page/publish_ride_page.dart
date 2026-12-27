import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/components/app_buttons.dart';
import 'package:rides_sharing/components/app_text_fields.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/features/profile/presentation/controller/user_profile_state.dart';
import 'package:rides_sharing/features/profile/presentation/widgets/profile_action_sheets.dart';
import 'package:rides_sharing/features/publish_ride/presentation/controller/publish_ride_controller.dart';

/// Publish a Ride tab wired to `POST /rides` via [PublishRideController].
class PublishRidePage extends BaseWidget<PublishRideController> {
  const PublishRidePage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return Column(
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 14,
            left: 16,
            right: 16,
            bottom: 14,
          ),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            border: Border(bottom: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Publish a ride', style: textTheme.headlineMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Share empty seats along your intercity route',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.routing_copy,
                  color: cs.onSecondaryContainer,
                  size: 20,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: Obx(
            () => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Route details card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Route details', style: textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Text('Starting location', style: textTheme.labelSmall),
                      const SizedBox(height: 4),
                      _LocationSelectorField(
                        value: controller.originLocation.value?.fullLabel ?? '',
                        hint: 'Select starting city or landmark',
                        icon: Iconsax.record_circle_copy,
                        iconColor: accentColor,
                        onTap: () => controller.pickLocation(isOrigin: true),
                      ),
                      const SizedBox(height: 12),
                      Text('Destination', style: textTheme.labelSmall),
                      const SizedBox(height: 4),
                      _LocationSelectorField(
                        value:
                            controller.destinationLocation.value?.fullLabel ??
                            '',
                        hint: 'Select destination city or landmark',
                        icon: Iconsax.location,
                        iconColor: cs.tertiary,
                        onTap: () => controller.pickLocation(isOrigin: false),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Intermediate stopovers (optional)',
                        style: textTheme.labelSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ...List.generate(controller.stopovers.length, (
                            index,
                          ) {
                            final stop = controller.stopovers[index];
                            return Chip(
                              label: Text(
                                stop.city,
                                style: textTheme.labelMedium?.copyWith(
                                  color: cs.onSecondaryContainer,
                                ),
                              ),
                              backgroundColor: cs.secondaryContainer,
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              deleteIcon: Icon(
                                Iconsax.close_circle_copy,
                                size: 16,
                                color: cs.onSecondaryContainer,
                              ),
                              onDeleted: () => controller.removeStopover(index),
                            );
                          }),
                          ActionChip(
                            avatar: Icon(
                              Iconsax.add_copy,
                              size: 16,
                              color: accentColor,
                            ),
                            label: Text(
                              'Add stop',
                              style: textTheme.labelMedium?.copyWith(
                                color: accentColor,
                              ),
                            ),
                            backgroundColor: cs.surfaceContainerLow,
                            side: BorderSide(color: cs.outlineVariant),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                            onPressed: controller.addStopover,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Schedule & vehicle card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Schedule & vehicle', style: textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Date', style: textTheme.labelSmall),
                                const SizedBox(height: 4),
                                _PickerBox(
                                  icon: Iconsax.calendar_copy,
                                  value: controller.formattedDate,
                                  onTap: () => controller.pickDate(context),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Departure', style: textTheme.labelSmall),
                                const SizedBox(height: 4),
                                _PickerBox(
                                  icon: Iconsax.clock_copy,
                                  value: controller.formattedTime,
                                  onTap: () => controller.pickTime(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _VehicleSelectorCard(
                        controller: controller,
                        accentColor: accentColor,
                        onTap: () =>
                            _openVehiclePickerSheet(context, accentColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Seats & Price per seat card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available seats',
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                'Max 2 in back recommended',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _RoundBtn(
                                icon: Iconsax.minus_copy,
                                onTap: controller.decrementSeats,
                              ),
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '${controller.availableSeats.value}',
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              _RoundBtn(
                                icon: Iconsax.add_copy,
                                onTap: controller.incrementSeats,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(color: cs.outlineVariant, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Price per seat',
                                style: textTheme.titleMedium,
                              ),
                              Text(
                                'Set your fare per seat',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _RoundBtn(
                                icon: Iconsax.minus_copy,
                                onTap: controller.decrementPrice,
                              ),
                              const SizedBox(width: 6),
                              Material(
                                color: cs.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => _openCustomPriceDialog(
                                    context,
                                    accentColor,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      '${controller.currencySymbol}${controller.pricePerSeat.value}',
                                      style: textTheme.titleLarge?.copyWith(
                                        color: accentColor,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              _RoundBtn(
                                icon: Iconsax.add_copy,
                                onTap: controller.incrementPrice,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Optional notes
                baseTextField(
                  controller: controller.notesCtrl,
                  hint: 'Optional notes (luggage limit, pickup gate, etc.)',
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                // Publish CTA
                baseButton(
                  'Publish ride',
                  isLoading: controller.isPublishing.value,
                  onTap: controller.publishRide,
                  icon: baseIcon(
                    Iconsax.send_2_copy,
                    size: 20,
                    color: cs.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openCustomPriceDialog(
    BuildContext context,
    Color accentColor,
  ) async {
    controller.prepareCustomPriceInput();

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.customPriceCtrl.requestFocus();
        });

        void submit() {
          if (controller.applyCustomPrice()) {
            Navigator.of(dialogCtx).pop();
          }
        }

        final dialogCs = Theme.of(dialogCtx).colorScheme;
        final dialogText = Theme.of(dialogCtx).textTheme;
        final currency = controller.currencySymbol;

        return Dialog(
          backgroundColor: dialogCs.surfaceContainerLowest,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: dialogCs.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: dialogCs.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: currency == '₹'
                            ? Icon(
                                Icons.currency_rupee_rounded,
                                size: 20,
                                color: dialogCs.onSecondaryContainer,
                              )
                            : Text(
                                currency,
                                style: dialogText.titleMedium?.copyWith(
                                  color: dialogCs.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Set price per seat',
                            style: dialogText.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Between $currency${PublishRideController.minPrice} and $currency${PublishRideController.maxPrice}',
                            style: dialogText.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Obx(
                  () => AppTextFields(
                    controller: controller.customPriceCtrl,
                    autofocus: true,
                    label: 'Price per seat',
                    hint: '${controller.pricePerSeat.value}',
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    prefixIcon: currency == '₹'
                        ? Icon(
                            Icons.currency_rupee_rounded,
                            size: 20,
                            color: accentColor,
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  currency,
                                  style: dialogText.titleMedium?.copyWith(
                                    color: accentColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    onChanged: (_) => controller.customPriceCtrl.clearError(),
                    onFieldSubmitted: (_) => submit(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        title: 'Cancel',
                        isOutlined: true,
                        onTap: () => Navigator.of(dialogCtx).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(title: 'Update', onTap: submit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openVehiclePickerSheet(BuildContext context, Color accentColor) {
    if (controller.vehicles.isEmpty) {
      ProfileActionSheets.showAddVehicleSheet(context, UserProfileState.to);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetCtx) {
        final sheetCs = Theme.of(sheetCtx).colorScheme;
        final sheetText = Theme.of(sheetCtx).textTheme;
        return Obx(() {
          final list = controller.vehicles;
          final activeId = controller.activeVehicle?.id;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select vehicle',
                        style: sheetText.headlineMedium,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        ProfileActionSheets.showAddVehicleSheet(
                          context,
                          UserProfileState.to,
                        );
                      },
                      icon: const Icon(Iconsax.add_copy, size: 16),
                      label: const Text('Add new'),
                      style: TextButton.styleFrom(foregroundColor: accentColor),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...list.map((v) {
                  final selected = v.id == activeId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: selected
                          ? sheetCs.secondaryContainer
                          : sheetCs.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: selected
                              ? sheetCs.primary
                              : sheetCs.outlineVariant,
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          controller.selectVehicle(v);
                          Navigator.of(sheetCtx).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: UserProfileState.colorFromName(
                                    v.color,
                                  ),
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
                                      style: sheetText.labelLarge,
                                    ),
                                    Text(
                                      v.metaLabel,
                                      style: sheetText.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (v.isApproved)
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Icon(
                                    Iconsax.tick_circle,
                                    size: 16,
                                    color: AppColors.success,
                                  ),
                                ),
                              Icon(
                                selected
                                    ? Iconsax.tick_square
                                    : Iconsax.record_copy,
                                size: 20,
                                color: selected ? accentColor : sheetCs.outline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        });
      },
    );
  }
}

class _VehicleSelectorCard extends StatelessWidget {
  const _VehicleSelectorCard({
    required this.controller,
    required this.accentColor,
    required this.onTap,
  });

  final PublishRideController controller;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Obx(() {
      final isLoading = controller.isLoadingVehicles.value;
      final error = controller.vehiclesError.value;
      final vehicleList = controller.vehicles;
      final vehicle = controller.activeVehicle;
      final _ = controller.selectedVehicleId.value;

      if (isLoading && vehicleList.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 12),
              Text('Loading your vehicles...', style: textTheme.bodySmall),
            ],
          ),
        );
      }

      if (error.isNotEmpty && vehicleList.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: cs.errorContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.error.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(Iconsax.warning_2_copy, color: cs.error, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  error,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: cs.error),
                ),
              ),
              TextButton(
                onPressed: controller.fetchVehicles,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: cs.error,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      return Material(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Iconsax.car_copy, color: accentColor, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              vehicle?.displayTitle ?? 'Add a vehicle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium,
                            ),
                          ),
                          if (vehicle?.isApproved ?? false) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Iconsax.tick_circle,
                              size: 14,
                              color: AppColors.success,
                            ),
                          ],
                        ],
                      ),
                      if (vehicle == null)
                        Text(
                          'Tap to add your vehicle details',
                          style: textTheme.bodySmall,
                        )
                      else
                        Row(
                          children: [
                            if (vehicle.plateNumber.isNotEmpty)
                              Text(
                                vehicle.plateNumber,
                                style: GoogleFonts.sourceCodePro(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            if (vehicle.plateNumber.isNotEmpty)
                              Text(' • ', style: textTheme.bodySmall),
                            Text(
                              '${vehicle.typeLabel} • ${vehicle.seatsLabel}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Icon(
                  vehicle == null
                      ? Iconsax.add_circle_copy
                      : Iconsax.arrow_down_1_copy,
                  size: 18,
                  color: vehicle == null ? accentColor : cs.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _LocationSelectorField extends StatelessWidget {
  const _LocationSelectorField({
    required this.value,
    required this.hint,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String value;
  final String hint;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isEmpty = value.trim().isEmpty;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isEmpty ? hint : value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isEmpty ? cs.onSurfaceVariant : cs.onSurface,
                  ),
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
      ),
    );
  }
}

class _PickerBox extends StatelessWidget {
  const _PickerBox({
    required this.icon,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: cs.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLow,
      shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: cs.onSurface),
        ),
      ),
    );
  }
}
