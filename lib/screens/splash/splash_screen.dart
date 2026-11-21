import 'package:flutter/material.dart';

/// Анимированный сплеш-скрин приложения Ulush.
///
/// Последовательность анимации:
/// 1. Белый экран (400мс)
/// 2. Плавно появляется логотип с масштабированием (400–1400мс)
/// 3. Логотип уменьшается и сдвигается влево, появляется название + подзаголовок (1800–2600мс)
/// 4. Пауза, затем плавный переход на главный экран (~3.5с)
class SplashScreen extends StatefulWidget {
  /// Виджет, на который произойдёт переход после сплеша.
  final Widget nextScreen;

  const SplashScreen({super.key, required this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // --- Фаза 1: появление логотипа ---
  late final AnimationController _logoController;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;

  // --- Фаза 2: переход к полному лого с названием ---
  late final AnimationController _transitionController;
  late final Animation<double> _logoShrinkValue;
  late final Animation<double> _logoSlideX;
  late final Animation<double> _textFade;
  late final Animation<double> _textSlideX;

  // --- Фаза 3: финальное затухание ---
  late final AnimationController _fadeOutController;
  late final Animation<double> _fadeOut;

  bool _showText = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startSequence();
  }

  void _setupAnimations() {
    // Фаза 1: Логотип появляется
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _logoFade = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOut,
    );
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    // Фаза 2: Логотип уменьшается и сдвигается, текст появляется
    _transitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _logoShrinkValue = Tween<double>(begin: 1.0, end: 0.55).animate(
      CurvedAnimation(parent: _transitionController, curve: Curves.easeInOut),
    );

    _logoSlideX = Tween<double>(begin: 0.0, end: -1.0).animate(
      CurvedAnimation(parent: _transitionController, curve: Curves.easeInOut),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _textSlideX = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _transitionController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    // Фаза 3: Финальное затухание всего экрана
    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeOutController, curve: Curves.easeIn),
    );
  }

  Future<void> _startSequence() async {
    // Белый экран (400мс)
    await Future.delayed(const Duration(milliseconds: 400));

    // Фаза 1: появляется логотип по центру
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 1400));

    // Фаза 2: логотип сдвигается, появляется текст
    setState(() => _showText = true);
    _transitionController.forward();
    await Future.delayed(const Duration(milliseconds: 1800));

    // Фаза 3: затухание
    _fadeOutController.forward();
    await Future.delayed(const Duration(milliseconds: 500));

    // Переход на главный экран
    if (mounted) {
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
  }

  @override
  void dispose() {
    _logoController.dispose();
    _transitionController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final logoSize = screenWidth * 0.38;

    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeOut,
        child: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _logoController,
              _transitionController,
            ]),
            builder: (context, _) {
              final slideOffset = _logoSlideX.value * (screenWidth * 0.12);
              final currentScale = _logoScale.value * _logoShrinkValue.value;

              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Логотип
                  Transform.translate(
                    offset: Offset(slideOffset, 0),
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: Transform.scale(
                        scale: currentScale,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/images/splash_logo.jpg',
                            width: logoSize,
                            height: logoSize,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Название и подзаголовок
                  if (_showText)
                    Transform.translate(
                      offset: Offset(
                        _textSlideX.value + slideOffset,
                        0,
                      ),
                      child: Opacity(
                        opacity: _textFade.value,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ulush',
                                style: TextStyle(
                                  fontSize: logoSize * 0.42,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1B7A4E),
                                  letterSpacing: -0.5,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'ПРОЗРАЧНАЯ ПОМОЩЬ\nАДРЕСНЫЕ ВКЛАДЫ',
                                style: TextStyle(
                                  fontSize: logoSize * 0.07,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF1B7A4E),
                                  letterSpacing: 1.0,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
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
