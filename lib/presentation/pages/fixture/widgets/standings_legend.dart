import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/standing.dart';
import 'standing_zone_style.dart';

/// Puan durumu açıklama renkleri.
/// Yalnızca tabloda gerçekten bulunan bölgeleri gösterir (lige göre değişir).
class StandingsLegend extends StatelessWidget {
  final List<Standing> standings;

  const StandingsLegend({super.key, required this.standings});

  @override
  Widget build(BuildContext context) {
    final zones = standings.map((s) => s.zone).where((z) => z != StandingZone.none).toSet().toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    if (zones.isEmpty) return const SizedBox.shrink();

    final style = AppTextStyles.labelSm.copyWith(fontSize: 10);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        for (final zone in zones) _LegendItem(color: zone.color, label: zone.label, style: style),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final TextStyle style;

  const _LegendItem({required this.color, required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: style),
      ],
    );
  }
}
