import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/standing.dart';
import 'standing_zone_style.dart';

/// Puan durumu tablosundaki her bir takım satırı.
class StandingsRow extends StatelessWidget {
  final Standing standing;
  final bool? isHighlighted;

  const StandingsRow({super.key, required this.standing, this.isHighlighted});

  @override
  Widget build(BuildContext context) {
    final isErzurum = isHighlighted ?? standing.isErzurumspor;
    final descColor = standing.zone.color;

    final textStyle = AppTextStyles.bodyMd.copyWith(
      fontSize: 12,
      fontWeight: isErzurum ? FontWeight.w700 : FontWeight.w400,
      color: isErzurum ? AppColors.primary : AppColors.onSurface,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.smd),
      decoration: BoxDecoration(
        color: isErzurum ? AppColors.primary.withValues(alpha: 0.08) : Colors.transparent,
      ),
      child: Row(
        children: [
          // Sıra + açıklama rengi
          SizedBox(
            width: 24,
            child: Row(
              children: [
                if (descColor != Colors.transparent)
                  Container(
                    width: 3,
                    height: 16,
                    margin: const EdgeInsets.only(right: AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: descColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                Expanded(
                  child: Text(
                    '${standing.rank}',
                    style: textStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          // Takım adı + logo
          Expanded(
            child: Row(
              children: [
                if (standing.badgeUrl != null && standing.badgeUrl!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: CachedNetworkImage(
                      imageUrl: standing.badgeUrl!,
                      width: 20,
                      height: 20,
                      placeholder: (_, __) => const SizedBox(width: 20, height: 20),
                      errorWidget: (_, __, ___) => Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceContainer,
                        ),
                        child: Center(
                          child: Text(
                            standing.teamName.isNotEmpty ? standing.teamName[0] : '?',
                            style: textStyle.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Text(
                    standing.teamName,
                    style: textStyle,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          // İstatistikler
          SizedBox(
            width: 28,
            child: Text('${standing.played}', style: textStyle, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 28,
            child: Text('${standing.won}', style: textStyle, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 28,
            child: Text('${standing.drawn}', style: textStyle, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 28,
            child: Text('${standing.lost}', style: textStyle, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 32,
            child: Text(
              standing.goalDifference > 0
                  ? '+${standing.goalDifference}'
                  : '${standing.goalDifference}',
              style: textStyle.copyWith(
                color: standing.goalDifference > 0
                    ? AppColors.positive
                    : standing.goalDifference < 0
                    ? AppColors.negative
                    : AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '${standing.points}',
              style: textStyle.copyWith(
                fontWeight: FontWeight.w800,
                color: isErzurum ? AppColors.primary : AppColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
