import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/repositories/repositories.dart';
import '../../pages/about/about_page.dart';
import '../../pages/board/board_page.dart';
import '../../pages/facilities/facilities_page.dart';
import '../../pages/wallpapers/wallpapers_page.dart';

/// Menü öğesi veri modeli.
class DrawerMenuItem {
  final String label;
  final void Function(BuildContext)? onTap;

  const DrawerMenuItem({required this.label, this.onTap});
}

/// Drawer menü bölümü – Navigasyon linkleri listesi.
class DrawerMenuSection extends StatelessWidget {
  final IClubRepository clubRepository;

  const DrawerMenuSection({super.key, required this.clubRepository});

  static void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  List<DrawerMenuItem> get _items => [
    DrawerMenuItem(
      label: 'Duvar Kağıtları',
      onTap: (context) => _open(context, const WallpapersPage()),
    ),
    DrawerMenuItem(
      label: 'Yönetim Kurulu',
      onTap: (context) => _open(context, BoardPage(clubRepository: clubRepository)),
    ),
    DrawerMenuItem(
      label: 'Tesisler',
      onTap: (context) => _open(context, FacilitiesPage(clubRepository: clubRepository)),
    ),
    DrawerMenuItem(label: 'Hakkımızda', onTap: (context) => _open(context, const AboutPage())),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _items.map((item) => _MenuItemTile(item: item)).toList(),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  final DrawerMenuItem item;

  const _MenuItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap != null ? () => item.onTap!(context) : null,
          borderRadius: BorderRadius.circular(10),
          splashColor: AppColors.primary.withValues(alpha: 0.08),
          highlightColor: AppColors.primary.withValues(alpha: 0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.smd,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.label,
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.4),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
