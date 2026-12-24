import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Ağa ulaşılamadığında ince bir şeritle kayıtlı verilerin gösterildiğini bildirir.
class OfflineBanner extends StatelessWidget {
  final ValueListenable<bool> isOffline;

  const OfflineBanner({super.key, required this.isOffline});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isOffline,
      builder: (context, offline, _) => AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: offline
            ? Container(
                width: double.infinity,
                color: AppColors.surfaceContainerHigh,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    const Icon(Icons.cloud_off, size: 16, color: AppColors.onSurfaceVariant),
                    Flexible(
                      child: Text(
                        'Çevrimdışı. Son kaydedilen bilgiler gösteriliyor.',
                        style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}
