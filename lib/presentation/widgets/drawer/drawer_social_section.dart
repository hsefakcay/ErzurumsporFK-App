import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../utils/external_link.dart';

/// Sosyal medya linki veri modeli.
class _SocialLink {
  final FaIconData icon;
  final String label;
  final String url;
  final Color color;

  const _SocialLink({
    required this.icon,
    required this.label,
    required this.url,
    required this.color,
  });
}

/// Drawer sosyal medya bölümü – 4 sosyal medya butonu.
class DrawerSocialSection extends StatelessWidget {
  const DrawerSocialSection({super.key});

  static const _links = [
    _SocialLink(
      icon: FontAwesomeIcons.facebook,
      label: 'Facebook',
      url: 'https://www.facebook.com/erzurumspor',
      color: Color(0xFF1877F2),
    ),
    _SocialLink(
      icon: FontAwesomeIcons.instagram,
      label: 'Instagram',
      url: 'https://instagram.com/erzurumspor',
      color: Color(0xFFE4405F),
    ),
    _SocialLink(
      icon: FontAwesomeIcons.xTwitter,
      label: 'X (Twitter)',
      url: 'https://twitter.com/erzurumspor',
      color: Color(0xFFFFFFFF),
    ),
    _SocialLink(
      icon: FontAwesomeIcons.youtube,
      label: 'YouTube',
      url: 'https://www.youtube.com/@erzurumsporfk4176',
      color: Color(0xFFFF0000),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _links
          .map(
            (link) => Expanded(
              child: GestureDetector(
                onTap: () => ExternalLink.open(context, link.url),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: link.color.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      FaIcon(link.icon, color: link.color, size: 20),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        link.label,
                        style: AppTextStyles.labelSm.copyWith(
                          fontSize: 9,
                          color: AppColors.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
