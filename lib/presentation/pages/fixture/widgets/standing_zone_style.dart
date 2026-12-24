import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/models/standing.dart';

/// [StandingZone] için renk ve Türkçe etiket.
extension StandingZoneStyle on StandingZone {
  Color get color => switch (this) {
    StandingZone.championsLeague || StandingZone.promotion => AppColors.positive,
    StandingZone.europe || StandingZone.promotionPlayoff => AppColors.clubBlue,
    StandingZone.qualificationPlayoff => AppColors.warning,
    StandingZone.relegation => AppColors.negative,
    StandingZone.none => Colors.transparent,
  };

  String get label => switch (this) {
    StandingZone.championsLeague => 'Şampiyonlar Ligi',
    StandingZone.europe => 'Avrupa Kupaları',
    StandingZone.promotion => 'Direkt Çıkma',
    StandingZone.promotionPlayoff => 'Terfi Playoff',
    StandingZone.qualificationPlayoff => 'Eleme Playoff',
    StandingZone.relegation => 'Küme Düşme',
    StandingZone.none => '',
  };
}
