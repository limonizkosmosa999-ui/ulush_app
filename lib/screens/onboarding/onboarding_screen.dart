import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import '../../layout/session_home.dart';

const _onboardingKey = 'onboarding_completed';

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late Future<SharedPreferences> _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = SharedPreferences.getInstance();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: _preferences,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Не удалось открыть настройки приложения.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _preferences = SharedPreferences.getInstance();
                    }),
                    child: const Text('Попробовать снова'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final preferences = snapshot.data!;
        if (preferences.getBool(_onboardingKey) == true) {
          return const SessionHome();
        }
        return OnboardingScreen(preferences: preferences);
      },
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  var _page = 0;
  var _saving = false;

  static const _content = [
    (
      image: AppImages.kitFood,
      eyebrow: 'ДОБРО ПО РУКЕ',
      title: 'Помощь начинается с тебя',
      description:
          'Находи сборы благотворительных фондов и узнавай, кому нужна поддержка.',
    ),
    (
      image: AppImages.kitSchool,
      eyebrow: 'ВЫБИРАЙ СЕРДЦЕМ',
      title: 'Каждый вклад важен',
      description:
          'Выбирай близкое тебе дело: еда, обучение, тепло и многое другое.',
    ),
    (
      image: AppImages.kitJoy,
      eyebrow: 'ВМЕСТЕ МЫ СИЛЬНЕЕ',
      title: 'Добро объединяет',
      description:
          'Следи за сборами и узнавай больше о работе благотворительных фондов.',
    ),
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await widget.preferences.setBool(_onboardingKey, true);
      if (!mounted) return;
      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось сохранить настройки. Попробуйте ещё раз.'),
        ));
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const SessionHome()),
      );
    } on PlatformException catch (error) {
      debugPrint('Could not save onboarding state: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось сохранить настройки. Попробуйте ещё раз.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _page == _content.length - 1;
    final compact = MediaQuery.sizeOf(context).width < 320 ||
        MediaQuery.sizeOf(context).height < 600;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: compact ? 14 : 24, vertical: 8),
                  child: Row(
                    children: [
                      Image.asset(AppImages.splashLogo,
                          width: compact ? 27 : 35, height: 40),
                      const SizedBox(width: 8),
                      Flexible(
                          child: Text('ulush',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: AppColors.green,
                                fontWeight: FontWeight.w800,
                                fontSize: compact ? 18 : null,
                              ),
                              overflow: TextOverflow.ellipsis)),
                      const Spacer(),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: compact ? 4 : 12),
                        ),
                        onPressed: _saving ? null : _finish,
                        child: Text('Пропустить',
                            style: TextStyle(fontSize: compact ? 12 : 14)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _content.length,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, index) {
                      final item = _content[index];
                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                            compact ? 18 : 28, 8, compact ? 18 : 28, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            AspectRatio(
                              aspectRatio: compact ? 1.65 : 1.1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(32),
                                child:
                                    Image.asset(item.image, fit: BoxFit.cover),
                              ),
                            ),
                            SizedBox(height: compact ? 14 : 28),
                            Text(item.eyebrow,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.green,
                                  letterSpacing: 1.4,
                                  fontWeight: FontWeight.w700,
                                )),
                            SizedBox(height: compact ? 6 : 10),
                            Text(item.title,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.12,
                                  fontSize: compact ? 24 : null,
                                )),
                            SizedBox(height: compact ? 8 : 14),
                            Text(item.description,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: AppColors.inkSoft,
                                  height: 1.5,
                                  fontSize: compact ? 13 : null,
                                )),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(compact ? 18 : 28, 8,
                      compact ? 18 : 28, compact ? 12 : 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                            _content.length,
                            (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: index == _page ? 28 : 8,
                                  height: 8,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: index == _page
                                        ? AppColors.green
                                        : AppColors.line,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                )),
                      ),
                      SizedBox(height: compact ? 12 : 22),
                      FilledButton(
                        onPressed: _saving
                            ? null
                            : last
                                ? _finish
                                : () => _pages.nextPage(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    ),
                        style: FilledButton.styleFrom(
                          minimumSize: Size.fromHeight(compact ? 46 : 56),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18)),
                        ),
                        child: Text(last ? 'Начать' : 'Далее'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
