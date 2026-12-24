import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/models/league_info.dart';
import '../../../domain/repositories/repositories.dart';
import 'widgets/tab_button.dart';
import 'widgets/fixture_view.dart';
import 'widgets/results_view.dart';
import 'widgets/standings_table.dart';

/// Fikstür, Sonuçlar ve Puan Durumu sayfası.
/// SRP: Sadece tab geçişlerini ve sayfa düzenini yönetir.
/// Alt widget'lar ayrı dosyalarda tanımlıdır.
class FixturePage extends StatefulWidget {
  final IMatchRepository matchRepository;
  final IStandingsRepository standingsRepository;

  const FixturePage({super.key, required this.matchRepository, required this.standingsRepository});

  @override
  State<FixturePage> createState() => _FixturePageState();
}

class _FixturePageState extends State<FixturePage> {
  int _activeTab = 0; // 0: Fikstür, 1: Sonuçlar, 2: Puan Durumu
  late Future<LeagueInfo?> _leagueInfoFuture;

  @override
  void initState() {
    super.initState();
    _leagueInfoFuture = widget.matchRepository.getLeagueInfo();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(),
          const SizedBox(height: AppSpacing.lg),
          _buildTabSwitcher(),
          const SizedBox(height: AppSpacing.lg),
          _buildTabContent(),
        ],
      ),
    );
  }

  /// Sayfa başlığı — lig ve sezon API'den dinamik gelir.
  Widget _buildPageHeader() {
    return Center(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(text: 'Sezon ', style: AppTextStyles.headlineXl),
                  TextSpan(
                    text: 'Merkezi',
                    style: AppTextStyles.headlineXl.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Lig ve sezon bilgisi API'den dinamik çekilir
          FutureBuilder<LeagueInfo?>(
            future: _leagueInfoFuture,
            builder: (context, snapshot) {
              final label = snapshot.data?.headerLabel ?? '—';
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(label, key: ValueKey(label), style: AppTextStyles.bodyLg),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Tab seçici.
  Widget _buildTabSwitcher() {
    return Row(
      children: [
        Expanded(
          child: FixtureTabButton(
            icon: Icons.calendar_month,
            label: 'Fikstür',
            isActive: _activeTab == 0,
            onTap: () => setState(() => _activeTab = 0),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FixtureTabButton(
            icon: Icons.scoreboard_outlined,
            label: 'Sonuçlar',
            isActive: _activeTab == 1,
            onTap: () => setState(() => _activeTab = 1),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FixtureTabButton(
            icon: Icons.format_list_numbered,
            label: 'Puan Durumu',
            isActive: _activeTab == 2,
            onTap: () => setState(() => _activeTab = 2),
          ),
        ),
      ],
    );
  }

  /// Tab içeriği.
  Widget _buildTabContent() {
    if (_activeTab == 0) {
      return FixtureView(matchRepository: widget.matchRepository);
    }
    if (_activeTab == 1) return ResultsView(matchRepository: widget.matchRepository);
    return StandingsTable(
      standingsRepository: widget.standingsRepository,
      leagueInfoFuture: _leagueInfoFuture,
    );
  }
}
