import 'dart:ui';
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary Brand ──
  static const Color primary = Color(0xFF218AF2);
  static const Color primaryLight = Color(0xFF6EC6FF);
  static const Color primaryDark = Color(0xFF0D6ECC);

  // ── Light Theme Backgrounds ──
  static const Color backgroundLight = Color(0xFFF5F7F8);
  static const Color surfaceLight = Color(0xFFFFFFFF);

  // ── Dark Theme Backgrounds ──
  static const Color backgroundDark = Color(0xFF101922);
  static const Color surfaceDark = Color(0xFF1E293B);

  // ── Text — Light Mode ──
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // ── Text — Dark Mode ──
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textMutedDark = Color(0xFF94A3B8);

  // ── Functional ──
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // ── Gradients ──
  static const LinearGradient lightBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDBEAFE), Color(0xFFEFF6FF), Colors.white],
  );

  static const LinearGradient darkBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
  );

  static const LinearGradient onboardingGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF6EC6FF), Color(0xFF218AF2)],
  );

  // ── Glassmorphism helpers ──
  static Color glassLight = Colors.white.withValues(alpha: 0.65);
  static Color glassDark = const Color(0xFF101922).withValues(alpha: 0.65);
  static Color glassBorderLight = Colors.white.withValues(alpha: 0.4);
  static Color glassBorderDark = Colors.white.withValues(alpha: 0.1);

  static Color glassCardLight = Colors.white.withValues(alpha: 0.45);
  static Color glassCardDark = const Color(0xFF1E293B).withValues(alpha: 0.45);
  static Color glassCardBorderLight = Colors.white.withValues(alpha: 0.3);
  static Color glassCardBorderDark = Colors.white.withValues(alpha: 0.05);

  // ── Legacy aliases (for easy migration) ──
  static const Color background = backgroundLight;
  static const Color surface = surfaceLight;
  static const Color textPrimary = textPrimaryLight;
  static const Color textSecondary = textSecondaryLight;
  static const Color textMuted = textMutedLight;
  static const Color surfaceLightBorder = Color(0xFFE2E8F0);
}

/// Reusable glassmorphism decoration for panels / headers
BoxDecoration glassPanel({bool isDark = false}) {
  return BoxDecoration(
    color: isDark ? AppColors.glassDark : AppColors.glassLight,
    border: Border.all(
      color: isDark ? AppColors.glassBorderDark : AppColors.glassBorderLight,
    ),
  );
}

/// Reusable glassmorphism decoration for cards
BoxDecoration glassCard({bool isDark = false, double radius = 16}) {
  return BoxDecoration(
    color: isDark ? AppColors.glassCardDark : AppColors.glassCardLight,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: isDark
          ? AppColors.glassCardBorderDark
          : AppColors.glassCardBorderLight,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 6,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

/// A ClipRRect + BackdropFilter wrapper for glass effect
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final bool isDark;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding,
    this.margin,
    this.blur = 12,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: glassCard(isDark: isDark, radius: borderRadius),
            child: child,
          ),
        ),
      ),
    );
  }
}
