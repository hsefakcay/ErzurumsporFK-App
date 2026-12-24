import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// Tipografi tanımları - Lexend (headline/label) + Inter (body).
/// Yazı tipleri uygulamayla gelir (`assets/fonts`, pubspec.yaml `fonts:`).
abstract final class AppTextStyles {
  static const String _lexend = 'Lexend';
  static const String _inter = 'Inter';

  static const TextStyle headlineXl = TextStyle(
    fontFamily: _lexend,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 56 / 48,
    letterSpacing: -0.02 * 48,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: _lexend,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 40 / 32,
    letterSpacing: -0.01 * 32,
    color: AppColors.onSurface,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: _lexend,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 32 / 24,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: _inter,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 28 / 18,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _inter,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    color: AppColors.onSurface,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: _inter,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: _lexend,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );
  static const TextStyle labelMd = TextStyle(
    fontFamily: _lexend,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0.05 * 14,
    color: AppColors.primary,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: _lexend,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    color: AppColors.onSurface,
  );

  static const TextStyle brandTitle = TextStyle(
    fontFamily: _lexend,
    fontSize: 16,
    fontWeight: FontWeight.w900,
    letterSpacing: 3,
    color: AppColors.primaryContainer,
  );
  static const TextStyle brandSubTitle = TextStyle(
    fontFamily: _lexend,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    letterSpacing: 2,
    color: AppColors.primaryContainer,
  );
}
