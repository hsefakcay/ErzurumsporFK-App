import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/match.dart';
import '../../../widgets/common_widgets.dart';
import '../../../widgets/team_logo.dart';
import '../utils/date_utils.dart';

/// Fikstür listesindeki maç satırı.
/// Oynanmamış maçta tarih ve saati, biten maçta skoru ve sonucu (G/B/M) gösterir.
class FixtureListItem extends StatelessWidget {
  final Match match;

  const FixtureListItem({super.key, required this.match});

  /// Sol (tarih) ve sağ (sonuç) sütunlar eşit genişlikte; takımlar ortada kalır.
  static const double _sideWidth = 60;

  bool get _isFinished => match.outcome != null;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.md),
      child: Row(
        children: [
          // Tarih bilgisi
          SizedBox(
            width: _sideWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${match.matchDate.day} ${monthShort(match.matchDate.month)}',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                Text(
                  _isFinished
                      ? match.roundLabel
                      // Saat açıklanmadıysa API'nin varsayılan saati yerine "--:--" gösterilir.
                      : match.isTimeConfirmed
                      ? DateFormatter.time(match.matchDate)
                      : '--:--',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.7),
                    fontSize: _isFinished ? 11 : 13,
                  ),
                ),
              ],
            ),
          ),
          // Takım bilgileri
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    match.homeTeamShort,
                    style: AppTextStyles.labelMd.copyWith(
                      color: match.isHome
                          ? AppColors.primary
                          : AppColors.onSurface.withValues(alpha: 0.8),
                      fontWeight: match.isHome ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  TeamLogo(
                    url: match.homeTeamLogoUrl,
                    isErzurum: match.homeTeam.toLowerCase().contains('erzurum'),
                    size: 28,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Text(
                      _isFinished ? '${match.homeScore} - ${match.awayScore}' : '-',
                      style: AppTextStyles.labelMd.copyWith(
                        color: _isFinished ? AppColors.onSurface : AppColors.onSurfaceVariant,
                        fontWeight: _isFinished ? FontWeight.bold : null,
                        fontSize: _isFinished ? 16 : null,
                      ),
                    ),
                  ),
                  TeamLogo(
                    url: match.awayTeamLogoUrl,
                    isErzurum: match.awayTeam.toLowerCase().contains('erzurum'),
                    size: 28,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    match.awayTeamShort,
                    style: AppTextStyles.labelMd.copyWith(
                      color: !match.isHome
                          ? AppColors.primary
                          : AppColors.onSurface.withValues(alpha: 0.8),
                      fontWeight: !match.isHome ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: _sideWidth,
            child: switch (match.outcome) {
              final outcome? => Align(
                alignment: Alignment.centerRight,
                child: _OutcomeBadge(outcome: outcome),
              ),
              null => null,
            },
          ),
        ],
      ),
    );
  }
}

/// Galibiyet, beraberlik veya mağlubiyet rozeti (G / B / M).
class _OutcomeBadge extends StatelessWidget {
  final MatchOutcome outcome;

  const _OutcomeBadge({required this.outcome});

  @override
  Widget build(BuildContext context) {
    final (letter, label, color) = switch (outcome) {
      MatchOutcome.win => ('G', 'Galibiyet', AppColors.positive),
      MatchOutcome.draw => ('B', 'Beraberlik', AppColors.primary),
      MatchOutcome.loss => ('M', 'Mağlubiyet', AppColors.negative),
    };

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
      child: Text(
        letter,
        semanticsLabel: label,
        style: AppTextStyles.labelMd.copyWith(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
