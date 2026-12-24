import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/match_results.dart';
import '../../../../domain/repositories/repositories.dart';
import '../../../widgets/state_views.dart';
import 'fixture_list_item.dart';

/// Sonuçlar sekmesi: bu sezon oynanmış maçlar, en yeniden eskiye.
class ResultsView extends StatefulWidget {
  final IMatchRepository matchRepository;

  const ResultsView({super.key, required this.matchRepository});

  /// Her adımda kaç lig haftası daha yüklenir (ücretsiz API'nin istek sınırı için az tutulur).
  static const int roundsPerStep = 8;

  @override
  State<ResultsView> createState() => _ResultsViewState();
}

class _ResultsViewState extends State<ResultsView> {
  int _roundCount = ResultsView.roundsPerStep;
  MatchResults? _results;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final results = await widget.matchRepository.getResults(roundCount: _roundCount);
    if (!mounted) return;
    setState(() {
      _results = results;
      _isLoading = false;
    });
  }

  void _loadOlder() {
    _roundCount += ResultsView.roundsPerStep;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    if (results == null) return const LoadingView();

    if (results.matches.isEmpty) {
      return MessageView(
        icon: Icons.scoreboard_outlined,
        message: results.isComplete
            ? 'Bu sezon oynanmış maç yok.'
            : 'Sonuçlar yüklenemedi. İnternet bağlantını kontrol et.',
        onRetry: results.isComplete || _isLoading ? null : _load,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.smd,
      children: [
        Text('Oynanan Maçlar', style: AppTextStyles.headlineMd),
        for (final match in results.matches) FixtureListItem(match: match),
        if (_isLoading)
          const LoadingView()
        else if (!results.isComplete)
          MessageView(icon: Icons.cloud_off, message: 'Bazı haftalar yüklenemedi.', onRetry: _load)
        else if (results.hasMore)
          Center(
            child: OutlinedButton.icon(
              onPressed: _loadOlder,
              icon: const Icon(Icons.expand_more, size: 18),
              label: const Text('Önceki maçlar'),
            ),
          ),
      ],
    );
  }
}
