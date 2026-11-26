import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../layout/main_layout.dart';
import '../../layout/session_home.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../foundations/fund_auth_screen.dart';

enum _AuthMode { signIn, signUp }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _signInError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSignIn = _mode == _AuthMode.signIn;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: AdaptiveContainer.bottomBar(
          maxWidth: 440,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p24,
              AppSizes.p8,
              AppSizes.p24,
              AppSizes.p12,
            ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const ValueKey('continue-as-guest'),
                      onPressed: _continueAsGuest,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        side: const BorderSide(color: AppColors.line),
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                        ),
                      ),
                      icon: const Icon(Icons.person_outline_rounded),
                      label: Text(
                        'Продолжить как гость',
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.ink,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.p6),
                  Text(
                    'Можно помогать без аккаунта',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmallSoft,
                  ),
                ],
              ),
            ),
          ),
        ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p24,
              AppSizes.p24,
              AppSizes.p24,
              AppSizes.p32,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSizes.p10),
                  Center(
                    child: Image.asset(
                      AppImages.ulushLogo,
                      width: 88,
                      height: 88,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: AppSizes.p12),
                  Text(
                    'Ulush',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.logo.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: AppSizes.p4),
                  Text(
                    'Помощь начинается с участия',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySoft,
                  ),
                  const SizedBox(height: AppSizes.p24),
                  Container(
                    padding: const EdgeInsets.all(AppSizes.p4),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppSizes.pillRadius),
                    ),
                    child: Row(
                      children: [
                        _ModeTab(
                          label: 'Войти',
                          selected: isSignIn,
                          onTap: () => _setMode(_AuthMode.signIn),
                        ),
                        _ModeTab(
                          label: 'Регистрация',
                          selected: !isSignIn,
                          onTap: () => _setMode(_AuthMode.signUp),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.p20),
                  Text(
                    isSignIn ? 'С возвращением!' : 'Создать аккаунт',
                    style: AppTextStyles.h1.copyWith(fontSize: 25),
                  ),
                  const SizedBox(height: AppSizes.p6),
                  Text(
                    isSignIn
                        ? 'Войдите, чтобы продолжить помогать.'
                        : 'Расскажите немного о себе, чтобы создать аккаунт.',
                    style: AppTextStyles.bodySoft,
                  ),
                  if (isSignIn) ...[
                    const SizedBox(height: AppSizes.p8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const FundAuthScreen(),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.green,
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(
                          Icons.account_balance_outlined,
                          size: 18,
                        ),
                        label: const Text('Войти как фонд'),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSizes.p20),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!isSignIn) ...[
                          _field(
                            controller: _nameController,
                            label: 'Ваше имя',
                            hint: 'Например, Айгерим',
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                    ? 'Введите имя'
                                    : null,
                          ),
                          const SizedBox(height: AppSizes.p12),
                        ],
                        _field(
                          controller: _emailController,
                          label: 'Электронная почта',
                          hint: 'name@example.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: AppSizes.p12),
                        _field(
                          controller: _passwordController,
                          label: 'Пароль',
                          hint: 'Не менее 6 символов',
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Показать пароль'
                                : 'Скрыть пароль',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.inkSoft,
                            ),
                          ),
                          validator: (value) =>
                              (value == null || value.length < 6)
                                  ? 'Пароль должен содержать минимум 6 символов'
                                  : null,
                        ),
                        if (_signInError != null) ...[
                          const SizedBox(height: AppSizes.p12),
                          Text(
                            _signInError!,
                            key: const ValueKey('sign-in-error'),
                            style: AppTextStyles.body.copyWith(
                              color: const Color(0xFFB42318),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSizes.p20),
                        SizedBox(
                          height: 56,
                          child: FilledButton(
                            onPressed: _busy
                                ? null
                                : isSignIn
                                    ? _signIn
                                    : _signUp,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.cardRadius,
                                ),
                              ),
                            ),
                            child: Text(
                              _busy
                                  ? 'Подождите…'
                                  : isSignIn
                                      ? 'Войти'
                                      : 'Зарегистрироваться',
                              style: AppTextStyles.button.copyWith(
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        if (isSignIn)
                          TextButton(
                            onPressed: _busy ? null : _resetPassword,
                            child: const Text('Забыли пароль?'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.p16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      validator: validator,
      onChanged: (_) {
        if (_signInError != null) setState(() => _signInError = null);
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.white,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          borderSide: const BorderSide(color: AppColors.green, width: 1.5),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Введите электронную почту';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Введите корректную электронную почту';
    }
    return null;
  }

  void _setMode(_AuthMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _signInError = null;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _signIn() => _authenticate(signUp: false);

  Future<void> _signUp() => _authenticate(signUp: true);

  Future<void> _authenticate({required bool signUp}) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _signInError = null;
    });
    try {
      final auth = context.read<AuthService>();
      final email = _emailController.text.trim();
      if (signUp) {
        final signedIn = await auth.signUp(_nameController.text.trim(), email, _passwordController.text);
        if (!signedIn) {
          if (mounted) setState(() => _signInError = 'Проверьте почту и подтвердите регистрацию, затем войдите.');
          return;
        }
      } else {
        await auth.signIn(email, _passwordController.text);
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const SessionHome()),
        (_) => false,
      );
    } on AuthException catch (error) {
      if (mounted) setState(() => _signInError = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final error = _validateEmail(_emailController.text);
    if (error != null) {
      setState(() => _signInError = error);
      return;
    }
    setState(() {
      _busy = true;
      _signInError = null;
    });
    try {
      await context.read<AuthService>().sendPasswordReset(_emailController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Если аккаунт существует, письмо для восстановления отправлено.'),
      ));
    } on AuthException catch (error) {
      if (mounted) setState(() => _signInError = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _continueAsGuest() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainLayout()),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.background : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.pillRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.p10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.chip.copyWith(
                color: selected ? AppColors.ink : AppColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
