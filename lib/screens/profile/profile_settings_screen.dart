import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../auth/auth_screen.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  bool _notificationsEnabled = true;
  bool _videoAlertsEnabled = true;
  bool _anonymousByDefault = true;
  String _language = 'Русский';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 680.0,
          child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p12,
            AppSizes.p20,
            AppSizes.p24,
          ),
          children: [
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: AppSizes.p12),
                Text(
                  'Настройки',
                  style: AppTextStyles.h1.copyWith(fontSize: 25.0),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p20),
            _SettingsGroup(
              children: [
                _SettingsSwitch(
                  title: 'Пожертвовать анонимно',
                  subtitle: 'Можно изменить для каждого заказа',
                  value: _anonymousByDefault,
                  onChanged: (value) =>
                      setState(() => _anonymousByDefault = value),
                ),
                _SettingsSwitch(
                  title: 'Уведомления',
                  value: _notificationsEnabled,
                  onChanged: (value) =>
                      setState(() => _notificationsEnabled = value),
                ),
                _SettingsSwitch(
                  title: 'Видеоотчёты',
                  subtitle: 'Сообщать о новых видео',
                  value: _videoAlertsEnabled,
                  onChanged: (value) =>
                      setState(() => _videoAlertsEnabled = value),
                ),
                _SettingsAction(
                  title: 'Язык',
                  trailing: _language,
                  onTap: _selectLanguage,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p24),
            Text(
              'Приложение',
              style: AppTextStyles.h2.copyWith(fontSize: 19.0),
            ),
            const SizedBox(height: AppSizes.p12),
            _SettingsGroup(
              children: [
                _SettingsAction(
                  title: 'Конфиденциальность',
                  onTap: () => _showInfo(
                    'Конфиденциальность',
                    'Настройки приватности будут доступны здесь.',
                  ),
                ),
                _SettingsAction(
                  title: 'Условия использования',
                  onTap: () => _showInfo(
                    'Условия использования',
                    'Информация появится после публикации правил сервиса.',
                  ),
                ),
                _SettingsAction(
                  title: 'О приложении',
                  trailing: 'Ulush · 1.0.0',
                  onTap: () => _showInfo(
                    'Ulush',
                    'Платформа помощи и благотворительных наборов.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p24),
            OutlinedButton.icon(
              onPressed: _confirmSignOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB42318),
                side: const BorderSide(color: Color(0xFFE9B7B3)),
                minimumSize: const Size.fromHeight(54.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                'Выйти',
                style: AppTextStyles.button.copyWith(
                  color: const Color(0xFFB42318),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Future<void> _selectLanguage() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.background,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final language in ['Русский', 'Кыргызча', 'English'])
              ListTile(
                title: Text(language),
                trailing: language == _language
                    ? const Icon(Icons.check_rounded, color: AppColors.green)
                    : null,
                onTap: () => Navigator.pop(context, language),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _language = selected);
    }
  }

  void _showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Понятно'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выйти из профиля?'),
        content: const Text(
          'Чтобы продолжить, потребуется снова войти в приложение.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );

    if (shouldSignOut == true && mounted) {
      try {
        await context.read<AuthService>().signOut();
      } on AuthException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(authErrorMessage(error))),
          );
        }
        return;
      }
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
        (route) => false,
      );
    }
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const Divider(height: 1.0, color: AppColors.line),
            children[index],
          ],
        ],
      ),
    );
  }
}

class _SettingsSwitch extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitch({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60.0),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.p8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: AppTextStyles.h3.copyWith(fontSize: 15.0)),
                  if (subtitle != null)
                    Text(subtitle!, style: AppTextStyles.bodySmallSoft),
                ],
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.green,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SettingsAction extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback onTap;

  const _SettingsAction({
    required this.title,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56.0,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(child: Text(title, style: AppTextStyles.h3)),
            if (trailing != null)
              Text(trailing!, style: AppTextStyles.bodySoft),
            const SizedBox(width: AppSizes.p4),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.inkSoft,
            ),
          ],
        ),
      ),
    );
  }
}
