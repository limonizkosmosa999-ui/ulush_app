import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../layout/main_layout.dart';

enum _AuthMode { signIn, signUp }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const _demoEmail = 'demo@ulush.kg';
  static const _demoPassword = 'ulush123';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  _AuthMode _mode = _AuthMode.signIn;
  String? _selectedFoundation;
  bool _obscurePassword = true;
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
                        : 'Расскажите немного о себе и выберите фонд.',
                    style: AppTextStyles.bodySoft,
                  ),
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
                        if (!isSignIn) ...[
                          const SizedBox(height: AppSizes.p12),
                          _foundationPicker(),
                        ],
                        if (_signInError != null && isSignIn) ...[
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
                            onPressed: isSignIn ? _signIn : _signUp,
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
                              isSignIn ? 'Войти' : 'Зарегистрироваться',
                              style: AppTextStyles.button.copyWith(
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSignIn) ...[
                    const SizedBox(height: AppSizes.p16),
                    const _DemoCredentials(
                      email: _demoEmail,
                      password: _demoPassword,
                    ),
                  ],
                  const SizedBox(height: AppSizes.p16),
                  Text(
                    'Продолжая, вы соглашаетесь с условиями использования Ulush.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmallSoft,
                  ),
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

  Widget _foundationPicker() {
    final foundations = MockData.fundraisers
        .map((fundraiser) => fundraiser.foundationName)
        .toSet()
        .toList()
      ..sort();

    return DropdownButtonFormField<String>(
      initialValue: _selectedFoundation,
      decoration: InputDecoration(
        labelText: 'Фонд',
        hintText: 'Выберите фонд',
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          borderSide: const BorderSide(color: AppColors.line),
        ),
      ),
      items: foundations
          .map(
            (foundation) => DropdownMenuItem(
              value: foundation,
              child: Text('Фонд «$foundation»'),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedFoundation = value),
      validator: (value) => value == null ? 'Выберите фонд' : null,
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

  void _signIn() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    if (email != _demoEmail || password != _demoPassword) {
      setState(() => _signInError = 'Неверная почта или пароль.');
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const MainLayout()),
    );
  }

  void _signUp() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Пока недоступно'),
        content: const Text(
          'Регистрация аккаунтов и подключение фондов пока недоступны. '
          'Сейчас можно войти с тестовыми данными.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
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

class _DemoCredentials extends StatelessWidget {
  final String email;
  final String password;

  const _DemoCredentials({
    required this.email,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: AppColors.kit,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Тестовый аккаунт',
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSizes.p4),
          Text('Почта: $email', style: AppTextStyles.bodySmall),
          Text('Пароль: $password', style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
