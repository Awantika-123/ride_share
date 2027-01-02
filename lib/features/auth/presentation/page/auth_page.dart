import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rides_sharing/base/base_widget.dart';
import 'package:rides_sharing/core/style/color/app_color.dart';
import 'package:rides_sharing/core/utils/app_assets.dart';
import 'package:rides_sharing/features/auth/presentation/controller/auth_controller.dart';

/// SafarShare Auth Screen built on centralized [BaseWidget] and [AuthController].
class AuthPage extends BaseWidget<AuthController> {
  const AuthPage({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => true;

  @override
  Widget buildBody(BuildContext context) {
    final isLight = theme.brightness == Brightness.light;
    final accentColor = isLight ? cs.tertiary : cs.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          // Brand Top Bar
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: baseIcon(Iconsax.car, color: cs.onPrimary, size: 20),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Pushpak Cabs',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 28),
                  // Hero Illustration Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: Image.asset(
                            AppAssets.heroCarpool,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Container(color: cs.primaryContainer),
                          ),
                        ),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.45),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          bottom: 14,
                          right: 16,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    baseIcon(
                                      Iconsax.shield_tick,
                                      size: 14,
                                      color: AppColors.success,
                                    )!,
                                    const SizedBox(width: 4),
                                    Text(
                                      'Verified intercity carpooling',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: const Color(0xFF111827),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  Text(
                    'Share rides, save money on every trip',
                    style: textTheme.displayLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Sign in with your mobile number using OTP or continue with your Google account to get started in under a minute.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Primary Phone OTP Login Button
                  SizedBox(
                    height: 54,
                    child: baseButton(
                      'Continue with Phone',
                      onTap: () => controller.loginWithPhone(context),
                      icon: baseIcon(
                        Iconsax.mobile_copy,
                        size: 20,
                        color: cs.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Divider
                  Row(
                    children: [
                      Expanded(child: Divider(color: cs.outlineVariant)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or', style: textTheme.bodySmall),
                      ),
                      Expanded(child: Divider(color: cs.outlineVariant)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Google Login Button
                  Obx(
                    () => SizedBox(
                      height: 54,
                      child: baseButton(
                        'Continue with Google',
                        onTap: controller.signInWithGoogle,
                        isLoading: controller.isGoogleSigningIn.value,
                        isOutlined: true,
                        backgroundColor: cs.surfaceContainerLowest,
                        foregroundColor: cs.onSurface,
                        icon: const _GoogleLogoMark(size: 22),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Trust highlights
                  _TrustLine(
                    icon: baseIcon(
                      Iconsax.mobile_copy,
                      size: 18,
                      color: accentColor,
                    )!,
                    text: 'Instant OTP sign-in with your mobile number',
                  ),
                  const SizedBox(height: 10),
                  _TrustLine(
                    icon: baseIcon(
                      Iconsax.user_tick_copy,
                      size: 18,
                      color: accentColor,
                    )!,
                    text: 'Name & email auto-filled via Google',
                  ),
                  const SizedBox(height: 10),
                  _TrustLine(
                    icon: baseIcon(
                      Iconsax.car_copy,
                      size: 18,
                      color: accentColor,
                    )!,
                    text: 'Add your vehicle details to publish rides',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          Text(
            "By continuing, you agree to Pushpak Cabs's Terms of Service and Privacy Policy.",
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TrustLine extends StatelessWidget {
  const _TrustLine({required this.icon, required this.text});

  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        icon,
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: textTheme.bodySmall?.copyWith(fontSize: 13)),
        ),
      ],
    );
  }
}

/// Crisp multi-color Google "G" mark without external asset dependencies.
class _GoogleLogoMark extends StatelessWidget {
  const _GoogleLogoMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GoogleGPainter());
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Blue arc (right)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.35, 1.45, false, paint);

    // Green arc (bottom)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 1.1, 1.45, false, paint);

    // Yellow arc (left)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.55, 1.2, false, paint);

    // Red arc (top)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, 3.75, 1.65, false, paint);

    // Horizontal blue crossbar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final midY = size.height / 2;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.5,
        midY - stroke / 2,
        size.width * 0.45,
        stroke,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
