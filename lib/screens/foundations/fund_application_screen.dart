import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/auth_service.dart';
import '../../shared/widgets/app_back_button.dart';
import '../auth/auth_screen.dart';

typedef SubmitFundApplication = Future<void> Function({
  required String foundationName,
  required String contactName,
  required String email,
  required String phone,
});

class FundApplicationScreen extends StatefulWidget {
  const FundApplicationScreen({super.key, this.submitApplication});

  final SubmitFundApplication? submitApplication;

  @override
  State<FundApplicationScreen> createState() => _FundApplicationScreenState();
}

class _FundApplicationScreenState extends State<FundApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _foundation = TextEditingController();
  final _contact = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  bool _sending = false;
  bool _submitted = false;
  String? _error;
  Stream<AppSession?>? _session;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session ??= context.read<AuthService>().watchSession();
  }

  @override
  void dispose() {
    _foundation.dispose();
    _contact.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_sending || !_formKey.currentState!.validate()) return;

    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final submit = widget.submitApplication ?? _saveApplication;
      await submit(
        foundationName: _foundation.text.trim(),
        contactName: _contact.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
      );
      if (mounted) setState(() => _submitted = true);
    } on PostgrestException catch (error) {
      debugPrint('Foundation application failed: ${error.code}');
      if (mounted) {
        setState(() {
          _error = error.code == '23505'
              ? 'Этот аккаунт уже отправил заявку.'
              : 'Не удалось отправить заявку. Проверьте соединение и '
                  'попробуйте ещё раз.';
        });
      }
    } on AuthException catch (error) {
      debugPrint('Foundation application failed: ${error.code}');
      if (mounted) setState(() => _error = 'Войдите в аккаунт и попробуйте ещё раз.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _saveApplication({
    required String foundationName,
    required String contactName,
    required String email,
    required String phone,
  }) async {
    final session = await context.read<AuthService>().watchSession().first;
    if (session == null) {
      throw const AuthException('Sign in required', code: 'session_not_found');
    }
    await Supabase.instance.client.from('foundation_applications').insert({
      'user_id': session.uid,
      'foundation_name': foundationName,
      'contact_name': contactName,
      'email': email,
      'phone': phone,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<AppSession?>(
        stream: _session,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Не удалось проверить аккаунт. Проверьте соединение.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data == null) {
            return SafeArea(child: Center(child: Padding(
              padding: const EdgeInsets.all(AppSizes.p24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppBackButton(),
                  const SizedBox(height: AppSizes.p24),
                  const Text('Для заявки войдите или создайте обычный аккаунт. '
                      'После входа откройте меню профиля и выберите «Подать заявку от фонда».'),
                  const SizedBox(height: AppSizes.p16),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
                    ),
                    child: const Text('Войти или зарегистрироваться'),
                  ),
                ],
              ),
            )));
          }
          return SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.p24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _submitted
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: AppBackButton(),
                        ),
                        const SizedBox(height: AppSizes.p24),
                        Text('Заявка отправлена', style: AppTextStyles.h1),
                        const SizedBox(height: AppSizes.p12),
                        Text(
                          'Мы свяжемся с вами для проверки фонда и документов. '
                          'Права фонда появятся только после одобрения.',
                          style: AppTextStyles.bodySoft,
                        ),
                      ],
                    )
                  : Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: AppBackButton(),
                          ),
                          const SizedBox(height: AppSizes.p24),
                          Text('Заявка фонда', style: AppTextStyles.h1),
                          const SizedBox(height: AppSizes.p12),
                          Text(
                            'Одна заявка на аккаунт. Мы свяжемся с вами и отдельно '
                            'запросим документы для проверки.',
                            style: AppTextStyles.bodySoft,
                          ),
                          const SizedBox(height: AppSizes.p20),
                          _field(_foundation, 'Название фонда', 120),
                          _field(_contact, 'Контактное лицо', 120),
                          _field(
                            _email,
                            'Электронная почта',
                            254,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              final email = value?.trim() ?? '';
                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                  .hasMatch(email)) {
                                return 'Введите корректную почту';
                              }
                              return null;
                            },
                          ),
                          _field(
                            _phone,
                            'Телефон',
                            30,
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              final phone = value?.trim() ?? '';
                              if (!RegExp(r'^\+?[0-9 ()-]{7,30}$')
                                      .hasMatch(phone) ||
                                  phone.replaceAll(RegExp(r'\D'), '').length <
                                      7) {
                                return 'Введите корректный номер телефона';
                              }
                              return null;
                            },
                          ),
                          if (_error != null) ...[
                            Text(
                              _error!,
                              style: AppTextStyles.body.copyWith(
                                color: const Color(0xFFB42318),
                              ),
                            ),
                            const SizedBox(height: AppSizes.p12),
                          ],
                          FilledButton(
                            onPressed: _sending ? null : _submit,
                            child: Text(
                              _sending ? 'Отправляем…' : 'Отправить заявку',
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
          );
        },
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    int maxLength, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        enabled: !_sending,
        validator: validator ??
            (value) => (value == null || value.trim().isEmpty)
                ? 'Заполните поле'
                : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          ),
        ),
      ),
    );
  }
}
