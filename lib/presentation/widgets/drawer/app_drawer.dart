import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/repositories/repositories.dart';
import 'drawer_contact_section.dart';
import 'drawer_header.dart';
import 'drawer_menu_section.dart';
import 'drawer_social_section.dart';
import 'drawer_utils.dart';

/// Erzurumspor FK yan menü (drawer) widget'ı.
/// Menü, sosyal medya ve iletişim bölümlerini bir araya getirir.
class AppDrawer extends StatelessWidget {
  final IClubRepository clubRepository;

  const AppDrawer({super.key, required this.clubRepository});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.8,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xF0101014),
          border: Border(
            left: BorderSide(color: AppColors.primaryContainer.withValues(alpha: 0.25)),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const AppDrawerHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Menü ──
                      const DrawerSectionTitle('MENÜ'),
                      DrawerMenuSection(clubRepository: clubRepository),
                      const SizedBox(height: 24),
                      const DrawerDivider(),
                      const SizedBox(height: 24),

                      // ── Sosyal Medya ──
                      const DrawerSectionTitle('SOSYAL MEDYA'),
                      const SizedBox(height: 8),
                      const DrawerSocialSection(),
                      const SizedBox(height: 24),
                      const DrawerDivider(),
                      const SizedBox(height: 24),

                      // ── İletişim ──
                      const DrawerSectionTitle('İLETİŞİM'),
                      const SizedBox(height: 12),
                      const DrawerContactSection(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
