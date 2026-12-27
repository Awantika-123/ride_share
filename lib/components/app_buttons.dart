import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.title,
    this.onTap,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String title;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isOutlined;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    VoidCallback? effectiveOnTap;
    if (isLoading == false) {
      effectiveOnTap = onTap;
    }

    Color spinnerColor = foregroundColor ?? colorScheme.onPrimary;
    if (isOutlined && foregroundColor == null) {
      spinnerColor = colorScheme.onSurface;
    }

    Widget child;
    if (isLoading) {
      child = SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2.2, color: spinnerColor),
      );
    } else {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 8)],
          Text(title),
        ],
      );
    }

    if (isOutlined) {
      final isLight = Theme.of(context).brightness == Brightness.light;
      return OutlinedButton(
        onPressed: effectiveOnTap,
        style: OutlinedButton.styleFrom(
          backgroundColor:
              backgroundColor ?? colorScheme.surfaceContainerLowest,
          foregroundColor: foregroundColor ?? colorScheme.onSurface,
          disabledForegroundColor: colorScheme.onSurfaceVariant,
          side: BorderSide(
            color: isLight
                ? colorScheme.surfaceContainerHighest
                : colorScheme.outline,
            width: 1.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: child,
      );
    }

    return ElevatedButton(
      onPressed: effectiveOnTap,
      style: (backgroundColor != null || foregroundColor != null)
          ? ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            )
          : null,
      child: child,
    );
  }
}
