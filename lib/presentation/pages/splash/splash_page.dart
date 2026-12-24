import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

/// Animasyonlu açılış sayfası.
///
/// İlk karesi native açılış ekranıyla birebir aynıdır (lacivert zemin, ekranın tam
/// ortasında [_logoSize] boyutunda logo); geçiş fark edilmeden animasyon başlar.
/// Zemin rengi veya logo boyutu değişirse native taraf da güncellenmeli:
/// `android/app/src/main/res` (colors.xml, splash_*) ve iOS `LaunchScreen.storyboard`.
class SplashPage extends StatefulWidget {
  final Widget child;

  const SplashPage({super.key, required this.child});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  static const double _logoSize = 140;

  late final _background = _controller(1400);
  late final _logo = _controller(1100);
  late final _text = _controller(700);
  late final _fadeOut = _controller(450);

  late final _backgroundOpacity = CurvedAnimation(parent: _background, curve: Curves.easeOut);
  late final _backgroundScale = Tween<double>(
    begin: 1.15,
    end: 1,
  ).animate(CurvedAnimation(parent: _background, curve: Curves.easeOutCubic));

  /// Logo olduğu yerde hafifçe geri çekilip yaylanarak yerine oturur.
  late final _logoScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(begin: 1, end: 0.86).chain(CurveTween(curve: Curves.easeOut)),
      weight: 22,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: 0.86, end: 1).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 78,
    ),
  ]).animate(_logo);
  late final _glow = CurvedAnimation(
    parent: _logo,
    curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
  );

  late final _textOpacity = CurvedAnimation(parent: _text, curve: Curves.easeOut);
  late final _textSlide = Tween<double>(
    begin: 24,
    end: 0,
  ).animate(CurvedAnimation(parent: _text, curve: Curves.easeOutCubic));

  bool _started = false;

  /// Uygulama açılış ekranının arkasında kurulur; veriler o sırada yüklenmeye başlar.
  bool _isChildMounted = false;
  bool _isFinished = false;

  AnimationController _controller(int milliseconds) => AnimationController(
    vsync: this,
    duration: Duration(milliseconds: milliseconds),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Görseller hazır olana kadar native ekran kalsın; yoksa logo bir an kaybolur.
    WidgetsBinding.instance.deferFirstFrame();
    _run();
  }

  Future<void> _run() async {
    try {
      await Future.wait([
        precacheImage(const AssetImage(AppAssets.logoPath), context),
        precacheImage(const AssetImage(AppAssets.splashBgPath), context),
      ]);
    } finally {
      WidgetsBinding.instance.allowFirstFrame();
    }

    if (!await _wait(150)) return;
    _background.forward();
    _logo.forward();
    if (!await _wait(450)) return;
    _text.forward();
    setState(() => _isChildMounted = true);
    if (!await _wait(1700)) return;
    await _fadeOut.forward().orCancel.catchError((_) {});
    if (mounted) setState(() => _isFinished = true);
  }

  /// Bekler; bu sırada sayfa kapandıysa `false` döner.
  Future<bool> _wait(int milliseconds) async {
    await Future<void>.delayed(Duration(milliseconds: milliseconds));
    return mounted;
  }

  @override
  void dispose() {
    _background.dispose();
    _logo.dispose();
    _text.dispose();
    _fadeOut.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_isChildMounted) KeyedSubtree(key: const ValueKey('app'), child: widget.child),
        if (!_isFinished)
          FadeTransition(
            key: const ValueKey('splash'),
            opacity: ReverseAnimation(_fadeOut),
            child: Scaffold(
              backgroundColor: AppColors.navy,
              body: Stack(
                fit: StackFit.expand,
                children: [_buildBackground(), _buildText(), _buildLogo()],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBackground() {
    return FadeTransition(
      opacity: _backgroundOpacity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ScaleTransition(
            scale: _backgroundScale,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 1.5, sigmaY: 1.5),
              child: Image.asset(AppAssets.splashBgPath, fit: BoxFit.cover),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.navy.withValues(alpha: 0.3),
                  AppColors.navy.withValues(alpha: 0.5),
                  AppColors.navy.withValues(alpha: 0.85),
                  AppColors.navy.withValues(alpha: 0.95),
                ],
                stops: const [0.0, 0.4, 0.7, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: ScaleTransition(
        scale: _logoScale,
        child: Stack(
          alignment: Alignment.center,
          children: [
            FadeTransition(
              opacity: _glow,
              child: Container(
                width: _logoSize,
                height: _logoSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navyLight.withValues(alpha: 0.4),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.1),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
            Image.asset(AppAssets.logoPath, width: _logoSize, height: _logoSize),
          ],
        ),
      ),
    );
  }

  /// Kulüp adı logonun altında belirir; logo ekranın ortasından kaymaz.
  Widget _buildText() {
    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: EdgeInsets.only(top: constraints.maxHeight / 2 + _logoSize / 2 + AppSpacing.xl),
        child: AnimatedBuilder(
          animation: _text,
          builder: (context, child) => Opacity(
            opacity: _textOpacity.value,
            child: Transform.translate(offset: Offset(0, _textSlide.value), child: child),
          ),
          child: Column(
            children: [
              const Text(
                'ERZURUMSPOR',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 6,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'FUTBOL KULÜBÜ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  color: Colors.white.withValues(alpha: 0.7),
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizeTransition(
                sizeFactor: _textOpacity,
                axis: Axis.horizontal,
                child: Container(
                  width: 60,
                  height: 2,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1),
                    gradient: const LinearGradient(
                      colors: [AppColors.navyLight, AppColors.clubBlue, AppColors.navyLight],
                    ),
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
