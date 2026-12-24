import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Duvar kağıtları: story gibi dokunarak veya kaydırarak gezilir, indirilebilir.
class WallpapersPage extends StatefulWidget {
  const WallpapersPage({super.key});

  @override
  State<WallpapersPage> createState() => _WallpapersPageState();
}

class _WallpapersPageState extends State<WallpapersPage> {
  /// Sayfa sayısı sınırsızdır, görsel `index % adet` ile seçilir; böylece sondan
  /// sonra başa, baştan önce sona dönülür. Geriye de gidilebilsin diye ortadan başlar.
  static final int _firstPage = _wallpapers.length * 1000;

  final PageController _pageController = PageController(initialPage: _firstPage);
  int _currentPage = 0;
  bool _isDownloading = false;

  static const _wallpapers = AppAssets.wallpapers;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Ekranın sol üçte birine dokununca önceki, kalanına dokununca sonraki görsel.
  void _onTapUp(TapUpDetails details) {
    final isBack = details.localPosition.dx < MediaQuery.sizeOf(context).width / 3;
    const duration = Duration(milliseconds: 250);
    if (isBack) {
      _pageController.previousPage(duration: duration, curve: Curves.easeOut);
    } else {
      _pageController.nextPage(duration: duration, curve: Curves.easeOut);
    }
  }

  Future<void> _downloadWallpaper(BuildContext context) async {
    setState(() => _isDownloading = true);
    try {
      // 1. Aktif wallpaper'ın asset'ini byte olarak oku
      final currentPath = _wallpapers[_currentPage];
      final byteData = await rootBundle.load(currentPath);
      final bytes = byteData.buffer.asUint8List();

      // 2. Geçici bir dosya oluştur
      final tempDir = await getTemporaryDirectory();
      final ext = currentPath.split('.').last;
      final tempFile = File('${tempDir.path}/erzurumspor_wallpaper_$_currentPage.$ext');
      await tempFile.writeAsBytes(bytes);

      // 3. Galeriye kaydet
      await Gal.putImage(tempFile.path);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Duvar kağıdı galeriye kaydedildi!', style: AppTextStyles.labelSm),
            backgroundColor: AppColors.inversePrimary,
          ),
        );
      }
    } catch (e) {
      debugPrint('Duvar kağıdı kaydedilemedi: $e');
      if (context.mounted) {
        final isDenied = e is GalException && e.type == GalExceptionType.accessDenied;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isDenied
                  ? 'Kaydetmek için telefonun ayarlarından fotoğraf iznini aç.'
                  : 'Duvar kağıdı kaydedilemedi. Tekrar dene.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Kaydırılabilir Tam Ekran Görseller ──────────────────────────
          GestureDetector(
            onTapUp: _onTapUp,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index % _wallpapers.length),
              itemBuilder: (context, index) =>
                  Image.asset(_wallpapers[index % _wallpapers.length], fit: BoxFit.cover),
            ),
          ),

          // ── Üst Bar ve Kontroller ────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // İlerleme Çubuğu (Segmented)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: List.generate(_wallpapers.length, (index) {
                      return Expanded(
                        child: Container(
                          margin: EdgeInsets.only(
                            right: index < _wallpapers.length - 1 ? AppSpacing.xs : 0,
                          ),
                          height: 2,
                          decoration: BoxDecoration(
                            color: index == _currentPage
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                // Başlık ve Kapat Butonu
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    children: [
                      Text('Duvar Kağıtları', style: AppTextStyles.labelLarge),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Sağ Alt İndirme Butonu ──────────────────────────────────────
          Positioned(
            right: 24,
            bottom: 48,
            child: GestureDetector(
              onTap: _isDownloading ? null : () => _downloadWallpaper(context),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: Center(
                  child: _isDownloading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded, color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
