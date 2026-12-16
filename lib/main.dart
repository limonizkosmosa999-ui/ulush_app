import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/services/auth_service.dart';
import 'core/services/fundraiser_service.dart';
import 'logic/feed/feed_cubit.dart';
import 'logic/impact/impact_cubit.dart';
import 'logic/notifications/notifications_cubit.dart';
import 'layout/session_home.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/auth/password_reset_screen.dart';
import 'core/services/clear_auth_url_stub.dart'
    if (dart.library.js_interop) 'core/services/clear_auth_url_web.dart';

/// Точка входа в мобильное приложение благотворительной платформы «Ulush».
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  final initialUri = Uri.base;

  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://psbhfjtlqmfpqdwlsrxn.supabase.co',
    ),
    publishableKey: const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
      defaultValue: 'sb_publishable_xIAMd1KeKOayRjoYpLI0Iw_p1C9brtq',
    ),
    authOptions: const FlutterAuthClientOptions(
      detectSessionInUri: !kIsWeb,
      // PKCE ломает ссылки из писем, открытые не в том браузере, где их запросили.
      authFlowType: AuthFlowType.implicit,
    ),
  );

  var recoveryLink = false;
  String? callbackError;
  if (kIsWeb) {
    final fragment = Uri.splitQueryString(initialUri.fragment);
    final params = {...initialUri.queryParameters, ...fragment};
    final hasCallback = [
      'code',
      'access_token',
      'error',
      'error_code',
      'error_description'
    ].any(params.containsKey);
    if (hasCallback) {
      try {
        final response =
            await Supabase.instance.client.auth.getSessionFromUrl(initialUri);
        recoveryLink = response.redirectType == 'passwordRecovery' ||
            response.redirectType == 'recovery';
      } on AuthException catch (error) {
        debugPrint(
            'Authentication link failed: ${error.code} ${error.statusCode}');
        callbackError = initialUri.queryParameters['reset'] == '1'
            ? 'Не удалось открыть ссылку восстановления. Запросите новое '
                'письмо и используйте ссылку из последнего.'
            : 'Не удалось войти по ссылке. Возможно, почта уже подтверждена: '
                'попробуйте войти с паролем. Если не получится, '
                'зарегистрируйтесь ещё раз, чтобы получить новое письмо.';
      } finally {
        clearAuthUrl();
      }
    } else if (initialUri.queryParameters['reset'] == '1') {
      callbackError =
          'Ссылка восстановления недействительна. Запросите новое письмо.';
      clearAuthUrl();
    }
  }
  runApp(UlushApp(recoveryLink: recoveryLink, callbackError: callbackError));
}

/// Корневой виджет приложения.
///
/// Регистрирует менеджеры состояний в корне дерева:
/// Регистрирует ленту, уведомления и историю личного вклада.
class UlushApp extends StatelessWidget {
  final bool showSplash;
  final AuthService? authService;
  final FundraiserService? fundraiserService;
  final bool recoveryLink;
  final String? callbackError;

  const UlushApp({
    super.key,
    this.showSplash = true,
    this.authService,
    this.fundraiserService,
    this.recoveryLink = false,
    this.callbackError,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthService>(
          create: (_) =>
              authService ?? SupabaseAuthService(Supabase.instance.client),
        ),
        RepositoryProvider<FundraiserService>(
          create: (_) =>
              fundraiserService ??
              SupabaseFundraiserService(Supabase.instance.client),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => NotificationsCubit()),
          BlocProvider(create: (_) => GlobalFeedCubit()),
          BlocProvider(create: (_) => ImpactCubit()),
        ],
        child: MaterialApp(
          title: 'Ulush',
          debugShowCheckedModeBanner: false,
          scrollBehavior: const AppScrollBehavior(),
          theme: AppTheme.lightTheme,
          home: callbackError != null
              ? Builder(
                  builder: (context) => Scaffold(
                          body: SafeArea(
                              child: Center(
                                  child: Padding(
                        padding: const EdgeInsets.all(24),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(callbackError!),
                          TextButton(
                            onPressed: () =>
                                Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                  builder: (_) => const AuthScreen()),
                            ),
                            child: const Text('Войти'),
                          ),
                        ]),
                      )))))
              : recoveryLink
                  ? const PasswordResetScreen()
                  : showSplash
                      ? const SplashScreen(nextScreen: OnboardingGate())
                      : const SessionHome(),
        ),
      ),
    );
  }
}
