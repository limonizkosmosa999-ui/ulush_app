import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/demo_credentials.dart';
import '../../shared/widgets/app_back_button.dart';
import 'fund_dashboard_screen.dart';

class FundAuthScreen extends StatefulWidget {
  const FundAuthScreen({super.key});

  @override
  State<FundAuthScreen> createState() => _FundAuthScreenState();
}

class _FundAuthScreenState extends State<FundAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.p24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: AppBackButton(),
                    ),
                    const SizedBox(height: AppSizes.p24),
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.green,
                      child: Icon(
                        Icons.account_balance_outlined,
                        color: AppColors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p16),
                    Text(
                      'Кабинет фонда',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: AppSizes.p4),
                    Text(
                      'Войдите в аккаунт вашей организации',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySoft,
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Войти как клиент'),
                    ),
                    const SizedBox(height: AppSizes.p24),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() => _error = null),
                      decoration: _decoration('Электронная почта'),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)
                            ? null
                            : 'Введите корректную почту';
                      },
                    ),
                    const SizedBox(height: AppSizes.p12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() => _error = null),
                      decoration: _decoration('Пароль').copyWith(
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
                          ),
                        ),
                      ),
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Введите пароль'
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSizes.p12),
                      Text(
                        _error!,
                        style: AppTextStyles.body.copyWith(
                          color: const Color(0xFFB42318),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSizes.p20),
                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: _signIn,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.cardRadius),
                          ),
                        ),
                        child: Text(
                          'Войти в кабинет',
                          style: AppTextStyles.button.copyWith(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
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
    );
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    if (email != DemoCredentials.foundationEmail ||
        _passwordController.text != DemoCredentials.foundationPassword) {
      setState(() => _error = 'Неверная почта или пароль фонда.');
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const FundDashboardScreen(),
      ),
      (route) => false,
    );
  }
}
