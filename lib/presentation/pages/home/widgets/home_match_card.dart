import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/models/match.dart';
import '../../../widgets/common_widgets.dart';
import '../../../widgets/team_logo.dart';

/// Ana sayfadaki maç kartı.
/// Oynanmamış maçta geri sayım ve "VS", canlı veya biten maçta skor ve durum etiketi gösterir.
class HomeMatchCard extends StatelessWidget {
  final Match match;

  const HomeMatchCard({super.key, required this.match});

  bool get _hasScore =>
      match.status != MatchStatus.upcoming && match.homeScore != null && match.awayScore != null;

  @override
  Widget build(BuildContext context) {
    final diff = match.matchDate.difference(DateTime.now());
    final days = diff.inDays.clamp(0, 99).toString().padLeft(2, '0');
    final hours = (diff.inHours % 24).clamp(0, 23).toString().padLeft(2, '0');
    final mins = (diff.inMinutes % 60).clamp(0, 59).toString().padLeft(2, '0');

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          // Lig ve hafta bilgisi
          Text(
            match.isCup
                ? match.leagueDisplayName
                : '${match.leagueDisplayName} - ${match.roundLabel}',
            style: AppTextStyles.labelMd.copyWith(color: AppColors.primary, letterSpacing: 2),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          // Stadyum bilgisi
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, size: 14, color: AppColors.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  match.stadium,
                  style: AppTextStyles.bodySm,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Tarih
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              match.isTimeConfirmed
                  ? DateFormatter.dayWithTime(match.matchDate)
                  : '${DateFormatter.dayWithWeekday(match.matchDate)} • Saat açıklanmadı',
              style: AppTextStyles.headlineMd,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Takımlar
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.smd,
              horizontal: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceBright.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TeamLogo(
                        url: match.homeTeamLogoUrl,
                        isErzurum: match.homeTeam.toLowerCase().contains('erzurum'),
                        size: 48,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        match.homeTeamShort,
                        style: AppTextStyles.headlineMd.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd),
                  child: Text(
                    _hasScore ? '${match.homeScore} - ${match.awayScore}' : 'VS',
                    style: AppTextStyles.headlineLg.copyWith(
                      color: _hasScore ? AppColors.onSurface : AppColors.primaryContainer,
                      fontSize: _hasScore ? 32 : 24,
                    ),
                  ),
                ),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TeamLogo(
                        url: match.awayTeamLogoUrl,
                        isErzurum: match.awayTeam.toLowerCase().contains('erzurum'),
                        size: 48,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        match.awayTeamShort,
                        style: AppTextStyles.headlineMd.copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Oynanmamış maçta geri sayım, diğer durumlarda durum etiketi
          if (match.status != MatchStatus.upcoming)
            _StatusBadge(status: match.status)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CountdownDigit(value: days, label: 'GÜN'),
                  const _CountdownSeparator(),
                  _CountdownDigit(value: hours, label: 'SAAT'),
                  const _CountdownSeparator(),
                  _CountdownDigit(value: mins, label: 'DAK'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Canlı / bitti durum etiketi.
class _StatusBadge extends StatelessWidget {
  final MatchStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isLive = status == MatchStatus.live;
    final color = isLive ? AppColors.negative : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isLive ? Icons.circle : Icons.flag_outlined, size: 12, color: color),
          const SizedBox(width: AppSpacing.sm),
          Text(
            isLive ? 'CANLI' : 'MAÇ SONU',
            style: AppTextStyles.labelMd.copyWith(color: color, letterSpacing: 2),
          ),
        ],
      ),
    );
  }
}

/// Geri sayım rakam kutusu.
class _CountdownDigit extends StatelessWidget {
  final String value;
  final String label;

  const _CountdownDigit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTextStyles.headlineXl.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 40,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: AppTextStyles.labelMd.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Geri sayım ayırıcısı (iki nokta üst üste).
class _CountdownSeparator extends StatelessWidget {
  const _CountdownSeparator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: AppSpacing.lg,
        left: AppSpacing.xs,
        right: AppSpacing.xs,
      ),
      child: Text(':', style: AppTextStyles.headlineLg.copyWith(color: AppColors.surfaceBright)),
    );
  }
}
