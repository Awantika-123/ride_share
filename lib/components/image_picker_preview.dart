import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';

/// Helper for picking images from Camera or Gallery and viewing them full-screen.
class ImagePickerHelper {
  ImagePickerHelper._();

  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      return file?.path;
    } catch (e) {
      Get.snackbar(
        'Could not open ${source == ImageSource.camera ? 'camera' : 'gallery'}',
        'Please allow permission in device settings and try again.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return null;
    }
  }

  /// Shows a bottom sheet letting the user choose Camera or Gallery.
  static Future<void> showPickSourceSheet(
    BuildContext context, {
    required String title,
    required ValueChanged<String> onImagePicked,
    String? existingImagePath,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.headlineMedium),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _SourceOptionCard(
                      icon: Iconsax.camera_copy,
                      label: 'Camera',
                      subtitle: 'Take a photo',
                      color: cs.primary,
                      onTap: () async {
                        Navigator.pop(ctx);
                        final path = await pickImage(ImageSource.camera);
                        if (path != null) onImagePicked(path);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SourceOptionCard(
                      icon: Iconsax.gallery_copy,
                      label: 'Gallery',
                      subtitle: 'Choose existing',
                      color: cs.primary,
                      onTap: () async {
                        Navigator.pop(ctx);
                        final path = await pickImage(ImageSource.gallery);
                        if (path != null) onImagePicked(path);
                      },
                    ),
                  ),
                ],
              ),
              if (existingImagePath != null &&
                  existingImagePath.isNotEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    FullScreenImagePreview.open(
                      context,
                      imagePath: existingImagePath,
                      title: title,
                    );
                  },
                  icon: const Icon(Iconsax.eye_copy, size: 18),
                  label: const Text('View full screen'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SourceOptionCard extends StatelessWidget {
  const _SourceOptionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: cs.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(label, style: textTheme.labelLarge),
              const SizedBox(height: 2),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-screen pinch-to-zoom preview for profile picture & Govt. ID photos.
class FullScreenImagePreview extends StatelessWidget {
  const FullScreenImagePreview({
    super.key,
    required this.imagePath,
    required this.title,
    this.onChangeTap,
  });

  final String imagePath;
  final String title;
  final VoidCallback? onChangeTap;

  static void open(
    BuildContext context, {
    required String imagePath,
    required String title,
    VoidCallback? onChangeTap,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => FullScreenImagePreview(
          imagePath: imagePath,
          title: title,
          onChangeTap: onChangeTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = File(imagePath);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Iconsax.close_circle_copy, color: Colors.white),
        ),
        actions: [
          if (onChangeTap != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onChangeTap!();
              },
              child: const Text(
                'Change',
                style: TextStyle(color: Color(0xFF86CFFF)),
              ),
            ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: file.existsSync()
              ? Image.file(
                  file,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                )
              : const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Iconsax.gallery_slash_copy,
                      color: Colors.white54,
                      size: 48,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Image preview unavailable',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
