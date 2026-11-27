import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Анимированный сплеш-скрин приложения Ulush.
///
/// Последовательность анимации:
/// 1. Фирменный фон (300мс)
/// 2. Мягкое появление логотипа строго по центру экрана (easeOutCubic)
/// 3. Плавный кинематографичный переход (easeInOutCubic):
///    логотип скользит из центра влево и масштабируется к финальному размеру,
///    а справа близко проявляется название «ulush» с подзаголовком.
/// 4. Пауза для восприятия и мягкий переход на основной экран.
class SplashScreen extends StatefulWidget {
  /// Виджет, на который произойдёт переход после сплеша.
  final Widget nextScreen;

  const SplashScreen({super.key, required this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Контроллер фазы 1: мягкое появление логотипа по центру
  late final AnimationController _appearController;
  late final Animation<double> _appearFade;
  late final Animation<double> _appearScale;

  // Контроллер фазы 2: скольжение логотипа влево и появление текста
  late final AnimationController _slideController;
  late final Animation<double> _slideProgress;
  late final Animation<double> _textFade;
  late final Animation<double> _textSlide;

  // Контроллер фазы 3: растворение перед переходом
  late final AnimationController _exitController;
  late final Animation<double> _exitFade;

  // Размеры логотипа и компоновки
  static const double _finalLogoHeight = 76.0;
  static const double _finalLogoWidth = 65.0; // 76 * (355 / 413)
  static const double _initialScale = 1.45;   // Крупный логотип в центре
  static const double _spacing = 12.0;        // Близкое расстояние между лого и названием
  static const Color _brandColor = Color(0xFF0F7F5E);

  double _measuredTextWidth = 195.0; // Значение по умолчанию до замера

  @override
  void initState() {
    super.initState();
    _measureText();
    _initAnimations();
    _runSequence();
  }

  void _measureText() {
    // Точный расчет ширины блока текста для идеального центрирования в фазе 1
    final titlePainter = TextPainter(
      text: TextSpan(
        text: 'ulush',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 42,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          height: 1.05,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final subtitlePainter = TextPainter(
      text: TextSpan(
        text: 'ПРОЗРАЧНАЯ ПОМОЩЬ • АДРЕСНЫЕ ВКЛАДЫ',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 8.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.9,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final maxWidth = titlePainter.width > subtitlePainter.width
        ? titlePainter.width
        : subtitlePainter.width;

    if (maxWidth > 0) {
      _measuredTextWidth = maxWidth;
    }
  }

  void _initAnimations() {
    // Фаза 1: мягкое появление логотипа (1000мс)
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _appearFade = CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeOutCubic,
    );

    _appearScale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _appearController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Фаза 2: кинематографичное скольжение и появление названия (900мс)
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Кривая easeInOutCubic гарантирует идеальную плавность без рывков
    _slideProgress = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOutCubic,
    );

    _textFade = CurvedAnimation(
      parent: _slideController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
    );

    _textSlide = Tween<double>(begin: 18.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _slideController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // Фаза 3: финальное растворение (450мс)
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _exitController,
        curve: Curves.easeInCubic,
      ),
    );
  }

  Future<void> _runSequence() async {
    // 1. Короткая пауза перед стартом
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    // 2. Плавно проявляем логотип по центру
    await _appearController.forward();
    if (!mounted) return;

    // 3. Пауза фиксации логотипа в центре
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    // 4. Плавно сдвигаем логотип влево и открываем название
    await _slideController.forward();
    if (!mounted) return;

    // 5. Пауза для комфортного чтения названия
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    // 6. Плавное растворение и переход
    await _exitController.forward();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.nextScreen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _appearController.dispose();
    _slideController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Смещение логотипа для того, чтобы в фазе 1 его центр был ровно в центре экрана
    final double centerOffset = (_spacing + _measuredTextWidth) / 2.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _exitFade,
        child: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _appearController,
              _slideController,
            ]),
            builder: (context, _) {
              final slideT = _slideProgress.value; // 0.0 -> 1.0

              // Плавный переход масштаба от начального крупного к финальному
              final scale = _appearScale.value *
                  (_initialScale - (_initialScale - 1.0) * slideT);

              // Смещение логотипа: при slideT = 0 логотип смещен на centerOffset вправо,
              // что ставит его строго по центру экрана.
              // При slideT = 1 смещение = 0, и он встает на свое место рядом с текстом.
              final logoOffsetX = centerOffset * (1.0 - slideT);

              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // --- Логотип ---
                  Transform.translate(
                    offset: Offset(logoOffsetX, 0),
                    child: FadeTransition(
                      opacity: _appearFade,
                      child: Transform.scale(
                        scale: scale,
                        child: Image.asset(
                          'assets/images/splash_logo.png',
                          width: _finalLogoWidth,
                          height: _finalLogoHeight,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  // Отступ между логотипом и названием
                  const SizedBox(width: _spacing),

                  // --- Название и подзаголовок ---
                  Transform.translate(
                    offset: Offset(_textSlide.value, 0),
                    child: FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ulush',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 42,
                              fontWeight: FontWeight.w700,
                              color: _brandColor,
                              letterSpacing: -0.5,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'ПРОЗРАЧНАЯ ПОМОЩЬ • АДРЕСНЫЕ ВКЛАДЫ',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              color: _brandColor,
                              letterSpacing: 0.9,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
