import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/services/auth_service.dart';
import '../../foundations/fund_dashboard_screen.dart';
import '../../foundations/fund_application_screen.dart';
import '../../foundations/fund_section_screens.dart';
import '../../foundations/fundraiser_form_screen.dart';
import '../../foundations/foundations_screen.dart';
import '../../profile/profile_history_screen.dart';
import '../../profile/profile_screen.dart';

/// Всплывающее меню профиля и переходы из него.
abstract final class ProfileMenu {
  static const String _whatsAppNumber = '996706406011';

  static Future<void> show(
    BuildContext context, {
    bool isFoundationAccount = false,
    AppSession? session,
  }) async {
    final action = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close profile menu',
      barrierColor: AppColors.ink.withValues(alpha: 0.38),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final mediaQuery = MediaQuery.of(dialogContext);
        return SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(
                top: 62.0,
                left: AppSizes.p16,
                right: AppSizes.p16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 360.0,
                  maxHeight: mediaQuery.size.height -
                      mediaQuery.padding.vertical -
                      88.0,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.circular(AppSizes.cardRadius + 8),
                  ),
                  padding: const EdgeInsets.all(AppSizes.p12),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isFoundationAccount) ...[
                          _FoundationMenuHeader(
                            name: session?.name,
                            onTap: () =>
                                Navigator.pop(dialogContext, 'fund_profile'),
                          ),
                          const SizedBox(height: AppSizes.p8),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.favorite_border_rounded),
                            label: 'Мои пожертвования',
                            onTap: () => Navigator.pop(
                              dialogContext,
                              'donations',
                            ),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.people_outline_rounded),
                            label: 'Фонды',
                            trailing: '12',
                            onTap: () => Navigator.pop(
                              dialogContext,
                              'fundraisers',
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSizes.p8,
                              vertical: AppSizes.p4,
                            ),
                            child: Divider(
                              height: AppSizes.p8,
                              color: AppColors.line,
                            ),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(
                              Icons.account_balance_outlined,
                            ),
                            label: 'Кабинет фонда',
                            highlighted: true,
                            trailingIcon: true,
                            onTap: () => Navigator.pop(
                              dialogContext,
                              'fund_dashboard',
                            ),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.flag_outlined),
                            label: 'Мои сборы',
                            trailing: '1',
                            onTap: () => Navigator.pop(
                              dialogContext,
                              'my_fundraisers',
                            ),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.add_rounded),
                            label: 'Создать сбор',
                            onTap: () => Navigator.pop(
                              dialogContext,
                              'create_fundraiser',
                            ),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.fact_check_outlined),
                            label: 'Отчёты',
                            onTap: () =>
                                Navigator.pop(dialogContext, 'reports'),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.payments_outlined),
                            label: 'Выплаты',
                            onTap: () =>
                                Navigator.pop(dialogContext, 'payouts'),
                          ),
                        ] else ...[
                          _ProfileHeader(
                            name: session?.name,
                            onTap: () => Navigator.pop(
                              dialogContext,
                              'profile',
                            ),
                          ),
                          const SizedBox(height: AppSizes.p8),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.favorite_border_rounded),
                            label: 'Мои пожертвования',
                            onTap: () =>
                                Navigator.pop(dialogContext, 'donations'),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.flag_outlined),
                            label: 'Фонды',
                            onTap: () =>
                                Navigator.pop(dialogContext, 'fundraisers'),
                          ),
                          _ProfileMenuItem(
                            leading: const Icon(Icons.account_balance_outlined),
                            label: 'Подать заявку от фонда',
                            onTap: () =>
                                Navigator.pop(dialogContext, 'fund_application'),
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSizes.p8,
                            vertical: AppSizes.p4,
                          ),
                          child: Divider(
                            height: AppSizes.p8,
                            color: AppColors.line,
                          ),
                        ),
                        _ProfileMenuItem(
                          leading:
                              const Icon(Icons.chat_bubble_outline_rounded),
                          label: 'Связаться с нами',
                          onTap: () => Navigator.pop(dialogContext, 'contact'),
                        ),
                        _ProfileMenuItem(
                          leading: const Icon(Icons.share_outlined),
                          label: 'Наши соцсети',
                          onTap: () => Navigator.pop(dialogContext, 'socials'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );

    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case 'profile':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProfileScreen(session: session),
          ),
        );
        return;
      case 'donations':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ProfileHistoryScreen(),
          ),
        );
        return;
      case 'fundraisers':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FoundationsScreen(),
          ),
        );
        return;
      case 'fund_application':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FundApplicationScreen(),
          ),
        );
        return;
      case 'home':
        return;
      case 'fund_dashboard':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FundDashboardScreen(),
          ),
        );
        return;
      case 'my_fundraisers':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FundDashboardScreen(),
          ),
        );
        return;
      case 'reports':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FundReportsScreen(),
          ),
        );
        return;
      case 'payouts':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FundPayoutsScreen(),
          ),
        );
        return;
      case 'fund_profile':
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FundProfileScreen(),
          ),
        );
        return;
      case 'create_fundraiser':
        await Navigator.of(context).push(
          MaterialPageRoute<String>(
            builder: (_) => const FundraiserFormScreen(),
          ),
        );
        return;
      case 'contact':
        await _showContactOptions(context);
        return;
      case 'socials':
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Социальные сети появятся позже')),
          );
        return;
    }
  }

  static Future<void> _showContactOptions(BuildContext context) async {
    final contactMethod = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.background,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.call_outlined),
                title: const Text('Позвонить'),
                subtitle: const Text('+996 706 406 011'),
                onTap: () => Navigator.pop(context, 'call'),
              ),
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline_rounded),
                title: const Text('Написать в WhatsApp'),
                subtitle: const Text('+996 706 406 011'),
                onTap: () => Navigator.pop(context, 'whatsapp'),
              ),
            ],
          ),
        ),
      ),
    );

    if (contactMethod == null || !context.mounted) {
      return;
    }

    final uri = contactMethod == 'call'
        ? Uri(scheme: 'tel', path: '+996706406011')
        : Uri.parse('https://wa.me/$_whatsAppNumber');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            contactMethod == 'call'
                ? 'Не удалось открыть приложение для звонка'
                : 'Не удалось открыть WhatsApp',
          ),
        ),
      );
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  final VoidCallback onTap;
  final String? name;

  const _ProfileHeader({required this.onTap, this.name});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25.0,
                backgroundColor: AppColors.green,
                child: Text(
                  name == null || name!.isEmpty ? 'А' : name!.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name == null || name!.isEmpty ? 'Пользователь' : name!,
                      style: AppTextStyles.h3.copyWith(fontSize: 15.0),
                    ),
                    Text(
                      'Мой профиль',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoundationMenuHeader extends StatelessWidget {
  final VoidCallback onTap;
  final String? name;

  const _FoundationMenuHeader({required this.onTap, this.name});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p10),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.green,
                child: Text(
                  'У',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name == null || name!.isEmpty ? 'Фонд' : name!,
                      style: AppTextStyles.h3,
                    ),
                    Text(
                      'Мой профиль',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final Widget leading;
  final String label;
  final VoidCallback onTap;
  final String? trailing;
  final bool highlighted;
  final bool trailingIcon;

  const _ProfileMenuItem({
    required this.leading,
    required this.label,
    required this.onTap,
    this.trailing,
    this.highlighted = false,
    this.trailingIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48.0,
      child: Material(
        color: highlighted ? AppColors.kit : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p8),
            child: Row(
              children: [
                SizedBox(
                  width: AppSizes.iconLarge - 2,
                  height: AppSizes.iconLarge - 2,
                  child: Center(
                    child: IconTheme(
                      data: const IconThemeData(
                        color: AppColors.ink,
                        size: AppSizes.iconLarge - 2,
                      ),
                      child: leading,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p14),
                Expanded(child: Text(label, style: AppTextStyles.body)),
                if (trailing != null || trailingIcon) ...[
                  const SizedBox(width: AppSizes.p8),
                  if (!trailingIcon)
                    Container(
                      constraints: const BoxConstraints(minWidth: 24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p6,
                        vertical: AppSizes.p2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius:
                            BorderRadius.circular(AppSizes.pillRadius),
                      ),
                      child: Text(
                        trailing!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    )
                  else
                    const IconTheme(
                      data: IconThemeData(
                        color: AppColors.ink,
                        size: AppSizes.iconLarge,
                      ),
                      child: Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
