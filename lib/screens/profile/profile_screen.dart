import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/auth_service.dart';
import '../../data/mock_data.dart';
import '../../models/feed_video_item.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import 'profile_settings_screen.dart';
import 'video_report_detail_screen.dart';
import 'video_reports_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.session});
  final AppSession? session;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String get _name => widget.session?.name.isNotEmpty == true
      ? widget.session!.name
      : 'Пользователь';
  String _email = 'aigerim.s@mail.com';
  late String _phoneNumber;
  String _selectedCard = 'Visa ···· 4242';

  @override
  void initState() {
    super.initState();
    _phoneNumber = widget.session?.phone ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final videos = MockData.donations
        .where((donation) => donation.videoId != null)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720.0,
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
                Expanded(
                  child: Text(
                    'Профиль',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(fontSize: 22),
                  ),
                ),
                IconButton(
                  tooltip: 'Настройки',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileSettingsScreen(),
                    ),
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.card,
                    foregroundColor: AppColors.ink,
                    fixedSize: const Size(52, 52),
                  ),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p16),
            Center(
              child: CircleAvatar(
                radius: 56,
                backgroundColor: AppColors.green,
                child: Text(
                  _initials(_name),
                  style: AppTextStyles.h1.copyWith(
                    color: AppColors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.p8),
            Text(
              _name,
              textAlign: TextAlign.center,
              style: AppTextStyles.h1.copyWith(fontSize: 27),
            ),
            const SizedBox(height: AppSizes.p2),
            Text(
              'Данные пожертвований ниже демонстрационные',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySoft,
            ),
            const SizedBox(height: AppSizes.p20),
            const Row(
              children: [
                Expanded(
                  child: _ProfileStat(
                    value: '1 650',
                    label: 'сом отдано',
                    highlighted: true,
                  ),
                ),
                SizedBox(width: AppSizes.p8),
                Expanded(
                  child: _ProfileStat(value: '4', label: 'сбора'),
                ),
                SizedBox(width: AppSizes.p8),
                Expanded(
                  child: _ProfileStat(value: '2', label: 'видеоотчёта'),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Видеоотчёты',
                    style: AppTextStyles.h2.copyWith(fontSize: 20),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const VideoReportsScreen(),
                    ),
                  ),
                  child: Text(
                    'Все',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.blue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: videos.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSizes.p10),
                itemBuilder: (context, index) {
                  final donation = videos[index];
                  final video = MockData.feedVideos.firstWhere(
                    (item) => item.id == donation.videoId,
                  );
                  return _ProfileVideoCard(
                    title: donation.title,
                    contribution: 'Ваш вклад ${donation.amount}',
                    video: video,
                  );
                },
              ),
            ),
            const SizedBox(height: AppSizes.p24),
            Text(
              'Личные данные',
              style: AppTextStyles.h2.copyWith(fontSize: 20),
            ),
            const SizedBox(height: AppSizes.p10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: Column(
                children: [
                  _PersonalDataRow(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email',
                    value: widget.session?.email ?? _email,
                    onEdit: widget.session == null ? _editEmail : null,
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  _PersonalDataRow(
                    icon: Icons.phone_outlined,
                    label: 'Телефон',
                    value: _phoneNumber.isEmpty ? 'Не указан' : _phoneNumber,
                    onEdit: _editPhoneNumber,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.p24),
            Text(
              'Банковская карта',
              style: AppTextStyles.h2.copyWith(fontSize: 20),
            ),
            const SizedBox(height: AppSizes.p10),
            _BankCard(
              cardLabel: _selectedCard,
              onTap: _selectPaymentCard,
            ),
            const SizedBox(height: AppSizes.p10),
            OutlinedButton.icon(
              onPressed: _showAddCardNotice,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                backgroundColor: AppColors.card,
                side: const BorderSide(
                  color: Color(0xFFD8C5A8),
                  style: BorderStyle.solid,
                ),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Добавить карту',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.ink,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? 'А' : parts.first.substring(0, 1).toUpperCase();
  }

  Future<void> _editEmail() async {
    final value = await _showTextEditor(
      title: 'Изменить email',
      initialValue: _email,
      label: 'Email',
      keyboardType: TextInputType.emailAddress,
    );
    if (value != null && value.isNotEmpty && mounted) {
      setState(() => _email = value);
    }
  }

  Future<void> _editPhoneNumber() async {
    final value = await _showTextEditor(
      title: 'Изменить телефон',
      initialValue: _phoneNumber,
      label: 'Телефон',
      hint: '+996 700 000 000',
      keyboardType: TextInputType.phone,
    );
    if (value != null && value.isNotEmpty && mounted) {
      if (widget.session == null) {
        setState(() => _phoneNumber = value);
        return;
      }
      if (!RegExp(r'^\+?[0-9 ()-]{7,30}$').hasMatch(value) ||
          value.replaceAll(RegExp(r'\D'), '').length < 7) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Введите корректный номер телефона')),
        );
        return;
      }
      try {
        await context.read<AuthService>().updatePhone(value);
        if (mounted) setState(() => _phoneNumber = value);
      } on PostgrestException catch (error) {
        debugPrint('Profile phone update failed: ${error.code}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Не удалось сохранить телефон')),
          );
        }
      }
    }
  }

  Future<String?> _showTextEditor({
    required String title,
    required String initialValue,
    required String label,
    String? hint,
    TextInputType? keyboardType,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _ProfileTextEditorDialog(
        title: title,
        initialValue: initialValue,
        label: label,
        hint: hint,
        keyboardType: keyboardType,
      ),
    );
  }

  Future<void> _selectPaymentCard() async {
    const cards = ['Visa ···· 4242', 'Mastercard ···· 1088'];
    final selectedCard = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.background,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Банковская карта',
                style: AppTextStyles.h2.copyWith(fontSize: 20),
              ),
              const SizedBox(height: AppSizes.p8),
              Text(
                'Тестовые данные для макета. Реальное списание не выполняется.',
                style: AppTextStyles.bodySoft,
              ),
              const SizedBox(height: AppSizes.p12),
              for (final card in cards)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.credit_card_rounded),
                  title: Text(card),
                  trailing: card == _selectedCard
                      ? const Icon(Icons.check_circle, color: AppColors.green)
                      : null,
                  onTap: () => Navigator.pop(context, card),
                ),
            ],
          ),
        ),
      ),
    );
    if (selectedCard != null && mounted) {
      setState(() => _selectedCard = selectedCard);
    }
  }

  void _showAddCardNotice() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Добавить карту'),
        content: const Text(
          'Подключение карты пока недоступно. Не вводите реальные данные '
          'карты в демонстрационной версии.',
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
}

class _ProfileTextEditorDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;

  const _ProfileTextEditorDialog({
    required this.title,
    required this.initialValue,
    required this.label,
    required this.hint,
    required this.keyboardType,
  });

  @override
  State<_ProfileTextEditorDialog> createState() =>
      _ProfileTextEditorDialogState();
}

class _ProfileTextEditorDialogState extends State<_ProfileTextEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        autofocus: true,
        controller: _controller,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final bool highlighted;

  const _ProfileStat({
    required this.value,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 82,
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.kit : AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            style: AppTextStyles.h2.copyWith(fontSize: 23),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmallSoft.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ProfileVideoCard extends StatelessWidget {
  final String title;
  final String contribution;
  final FeedVideoItem video;

  const _ProfileVideoCard({
    required this.title,
    required this.contribution,
    required this.video,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 266,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => VideoReportDetailScreen(video: video),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(video.videoThumbnail, fit: BoxFit.cover),
                    const Center(
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: AppColors.white,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.ink,
                          size: 32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p12,
                  AppSizes.p8,
                  AppSizes.p12,
                  AppSizes.p10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(fontSize: 15),
                    ),
                    Text(contribution, style: AppTextStyles.bodySoft),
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

class _PersonalDataRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onEdit;

  const _PersonalDataRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodySmallSoft),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h3.copyWith(fontSize: 16),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            TextButton(
              onPressed: onEdit,
              child: Text(
                'Изменить',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.blue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BankCard extends StatelessWidget {
  final String cardLabel;
  final VoidCallback onTap;

  const _BankCard({required this.cardLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p16,
            vertical: AppSizes.p14,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.credit_card_outlined,
                color: AppColors.white,
                size: 28,
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cardLabel,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.white,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'до 12/28 · для быстрой оплаты',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.line,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p10,
                  vertical: AppSizes.p4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(AppSizes.pillRadius),
                ),
                child: Text(
                  'Основная',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
