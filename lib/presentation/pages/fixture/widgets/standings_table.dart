import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/league_info.dart';
import '../../../../domain/models/standing.dart';
import '../../../../domain/repositories/repositories.dart';
import '../../../widgets/common_widgets.dart';
import 'standings_row.dart';
import 'standings_legend.dart';

/// Puan durumu tablosu.
/// Tüm takımları sıralı olarak gösterir.
/// leagueInfoFuture üzerinden lig/sezon dinamik olarak alınır.
class StandingsTable extends StatefulWidget {
  final IStandingsRepository standingsRepository;

  /// Lig ve sezon bilgisi — fixture_page.dart'tan geliyor, tek API çağrısı yapılır.
  final Future<LeagueInfo?> leagueInfoFuture;

  const StandingsTable({
    super.key,
    required this.standingsRepository,
    required this.leagueInfoFuture,
  });

  @override
  State<StandingsTable> createState() => _StandingsTableState();
}

class _StandingsTableState extends State<StandingsTable> {
  late Future<_StandingsData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchData();
  }

  /// Önce lig bilgisini alır, sonra o lig/sezon için puan durumunu çeker.
  Future<_StandingsData> _fetchData() async {
    final leagueInfo = await widget.leagueInfoFuture;
    final standings = await widget.standingsRepository.getStandings(
      leagueId: leagueInfo?.leagueId,
      season: leagueInfo?.season,
    );
    return _StandingsData(standings: standings, leagueInfo: leagueInfo);
  }

  void _refresh() {
    setState(() {
      _dataFuture = _fetchData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_StandingsData>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xxl),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          return _ErrorWidget(onRetry: _refresh);
        }

        final data = snapshot.data;
        final standings = data?.standings ?? [];
        final leagueInfo = data?.leagueInfo;

        if (standings.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Text(
                'Puan durumu bulunamadı.',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ),
          );
        }

        // Erzurumspor'u bul — vurgulamak için index lazım
        final erzurumsporIndex = standings.indexWhere((s) => s.isErzurumspor);

        return Column(
          children: [
            // Başlık
            Row(
              children: [
                const Icon(Icons.emoji_events, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Text('Puan Durumu', style: AppTextStyles.headlineMd),
                const Spacer(),
                // Lig/sezon API'den dinamik
                if (leagueInfo != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        leagueInfo.displaySeason,
                        style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                      Text(
                        leagueInfo.displayName,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    standings.first.season,
                    style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Tablo
            GlassCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const _TableHeader(),
                  const Divider(height: 1, color: AppColors.outlineVariant, thickness: 0.5),
                  ...standings.asMap().entries.map((entry) {
                    final index = entry.key;
                    final standing = entry.value;
                    return Column(
                      children: [
                        StandingsRow(standing: standing, isHighlighted: index == erzurumsporIndex),
                        if (index < standings.length - 1)
                          Divider(
                            height: 1,
                            color: AppColors.outlineVariant.withValues(alpha: 0.3),
                            thickness: 0.5,
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StandingsLegend(standings: standings),
          ],
        );
      },
    );
  }
}

/// Standings + LeagueInfo birlikte taşıyan yardımcı sınıf.
class _StandingsData {
  final List<Standing> standings;
  final LeagueInfo? leagueInfo;
  const _StandingsData({required this.standings, this.leagueInfo});
}

/// Tablo başlık satırı.
class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.labelSm.copyWith(
      color: AppColors.onSurfaceVariant,
      fontSize: 10,
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.smd),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          SizedBox(width: 24, child: Text('#', style: style)),
          Expanded(child: Text('TAKIM', style: style)),
          SizedBox(
            width: 28,
            child: Text('O', style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 28,
            child: Text('G', style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 28,
            child: Text('B', style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 28,
            child: Text('M', style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 32,
            child: Text('AV', style: style, textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 32,
            child: Text('P', style: style, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

/// Hata durumu widget'ı.
class _ErrorWidget extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorWidget({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            const Icon(Icons.cloud_off, color: AppColors.onSurfaceVariant, size: 48),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Veri yüklenemedi',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.smd),
            GoldButton(label: 'Tekrar Dene', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
