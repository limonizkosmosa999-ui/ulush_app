import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';
import '../auth/auth_screen.dart';
import 'fund_application_screen.dart';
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
  bool _busy = false;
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
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppBackButton(onPressed: _openClientSignIn),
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
                      onPressed: _openClientSignIn,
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
                        onPressed: _busy ? null : _signIn,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSizes.cardRadius),
                          ),
                        ),
                        child: Text(
                          _busy ? 'Подождите…' : 'Войти в кабинет',
                          style: AppTextStyles.button.copyWith(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.p12),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FundApplicationScreen(),
                        ),
                      ),
                      child: const Text('Подать заявку от фонда'),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _resetPassword,
                      child: const Text('Забыли пароль?'),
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

  void _openClientSignIn() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
      );
    }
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

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final approved = await context.read<AuthService>().signInFoundation(
            _emailController.text.trim(),
            _passwordController.text,
          );
      if (!mounted) return;
      if (!approved) {
        setState(() => _error = 'Для этого аккаунта доступ фонда не одобрен.');
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const FundDashboardScreen()),
        (route) => false,
      );
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } on PostgrestException catch (error) {
      debugPrint('Foundation sign-in failed: ${error.code}');
      if (mounted) {
        setState(() =>
            _error = 'Не удалось проверить доступ фонда. Попробуйте позже.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Введите корректную почту.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthService>().sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Если аккаунт существует, письмо для восстановления отправлено.'),
      ));
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
