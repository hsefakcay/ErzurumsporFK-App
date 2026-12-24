import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/match.dart';
import '../../../../domain/repositories/repositories.dart';
import 'fixture_match_card.dart';
import 'fixture_list_item.dart';

/// Fikstür sekmesi görünümü.
/// Sıradaki maçı ve gelecek maçları listeler.
class FixtureView extends StatefulWidget {
  final IMatchRepository matchRepository;

  const FixtureView({super.key, required this.matchRepository});

  /// "Gelecek Fikstür" listesinde sıradaki maçtan sonra gösterilecek maç sayısı.
  static const int followingMatchCount = 5;

  @override
  State<FixtureView> createState() => _FixtureViewState();
}

class _FixtureViewState extends State<FixtureView> {
  // Future state'te tutulur; her rebuild'de API'ye tekrar istek atılmaz.
  late final Future<List<Match>> _upcomingFuture = widget.matchRepository.getUpcomingMatches();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Match>>(
      future: _upcomingFuture,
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
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Text(
                'Fikstür yüklenemedi',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ),
          );
        }

        final matches = snapshot.data ?? const <Match>[];
        final nextMatch = matches.isNotEmpty ? matches.first : null;
        // Sıradaki maç kartta, sonraki maçlar listede gösterilir.
        final upcoming = matches.skip(1).take(FixtureView.followingMatchCount).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sıradaki maç başlığı
            Row(
              children: [
                const Icon(Icons.event_available, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: Text('Sıradaki Maç', style: AppTextStyles.headlineMd)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (nextMatch != null)
              FixtureMatchCard(match: nextMatch)
            else
              Text(
                'Planlanmış maç bulunamadı',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              ),
            const SizedBox(height: AppSpacing.lg),
            // Gelecek fikstür başlığı
            Text('Gelecek Fikstür', style: AppTextStyles.headlineMd),
            const SizedBox(height: AppSpacing.smd),
            if (upcoming.isEmpty)
              Text(
                'Gelecek maç bulunamadı',
                style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
              )
            else
              ...upcoming.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.smd),
                  child: FixtureListItem(match: m),
                ),
              ),
          ],
        );
      },
    );
  }
}
