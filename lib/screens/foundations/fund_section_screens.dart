import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../models/fundraiser.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_images.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../auth/auth_screen.dart';
import 'fundraiser_form_screen.dart';
import 'fundraiser_report_screen.dart';
import '../../shared/widgets/verified_label.dart';

class FundProfileScreen extends StatefulWidget {
  const FundProfileScreen({super.key});

  @override
  State<FundProfileScreen> createState() => _FundProfileScreenState();
}

class _FundProfileScreenState extends State<FundProfileScreen> {
  String _email = 'info@umut.kg';
  String _phone = '+996 312 45 67 89';
  String _address = 'Бишкек, ул. Чуй 120';

  Future<void> _editValue(
    String title,
    String initialValue,
    ValueChanged<String> onSave,
  ) async {
    var input = initialValue;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(title),
        content: TextFormField(
          initialValue: initialValue,
          onChanged: (value) => input = value,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (value != null && value.isNotEmpty && mounted) {
      setState(() => onSave(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
            maxWidth: 720,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p24,
              ),
              children: [
                const FundPageHeader(
                  title: 'Профиль фонда',
                  showSettings: true,
                ),
                const Text('ДЕМО: данные ниже показаны для примера.'),
                const SizedBox(height: AppSizes.p16),
                const Center(
                  child: CircleAvatar(
                    radius: 54,
                    backgroundColor: AppColors.green,
                    child: Text(
                      'У',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                Text(
                  'Фонд «Умут»',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(fontSize: 26),
                ),
                const SizedBox(height: AppSizes.p8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.p12,
                      vertical: AppSizes.p8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.greenTint,
                      borderRadius: BorderRadius.circular(AppSizes.pillRadius),
                    ),
                    child: VerifiedLabel(
                      'Проверен командой Ulush',
                      style:
                          AppTextStyles.body.copyWith(color: AppColors.green),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p12),
                Text(
                  'Помогаем детским домам Чуйской области с 2019 года: питание, одежда, школа.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySoft,
                ),
                const SizedBox(height: AppSizes.p20),
                const Row(
                  children: [
                    Expanded(
                      child: _FundMetric(
                        value: '142 000',
                        label: 'сом собрано',
                        highlighted: true,
                      ),
                    ),
                    SizedBox(width: AppSizes.p8),
                    Expanded(child: _FundMetric(value: '34', label: 'сбора')),
                    SizedBox(width: AppSizes.p8),
                    Expanded(child: _FundMetric(value: '31', label: 'отчёт')),
                  ],
                ),
                const SizedBox(height: AppSizes.p20),
                Text('Контакты',
                    style: AppTextStyles.h2.copyWith(fontSize: 20)),
                const SizedBox(height: AppSizes.p8),
                _FundPanel(
                  children: [
                    _EditableFundDetail(
                      label: 'Email',
                      value: _email,
                      onEdit: () => _editValue(
                        'Электронная почта',
                        _email,
                        (value) => _email = value,
                      ),
                    ),
                    _EditableFundDetail(
                      label: 'Телефон',
                      value: _phone,
                      onEdit: () => _editValue(
                        'Телефон',
                        _phone,
                        (value) => _phone = value,
                      ),
                    ),
                    _EditableFundDetail(
                      label: 'Адрес',
                      value: _address,
                      showDivider: false,
                      onEdit: () => _editValue(
                        'Адрес',
                        _address,
                        (value) => _address = value,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p20),
                Text('Счёт для выплат',
                    style: AppTextStyles.h2.copyWith(fontSize: 20)),
                const SizedBox(height: AppSizes.p8),
                const _BankAccountCard(
                  title: 'Оптима Банк ···· 4821',
                  subtitle: 'ОФ «Умут» · основной счёт',
                  dark: true,
                ),
                const SizedBox(height: AppSizes.p20),
                Text('Документы',
                    style: AppTextStyles.h2.copyWith(fontSize: 20)),
                const SizedBox(height: AppSizes.p8),
                const _FundPanel(
                  children: [
                    _DocumentStatus(
                        title: 'Договор с Ulush', status: 'Подписан'),
                    _DocumentStatus(
                      title: 'Свидетельство о регистрации',
                      status: 'Проверено',
                      showDivider: false,
                    ),
                  ],
                ),
              ],
            )),
      ),
    );
  }
}

class FundCampaignsScreen extends StatefulWidget {
  const FundCampaignsScreen({super.key});

  @override
  State<FundCampaignsScreen> createState() => _FundCampaignsScreenState();
}

class _FundCampaignsScreenState extends State<FundCampaignsScreen> {
  String _filter = 'Все';
  final List<_CampaignData> _campaigns = _initialCampaigns();

  Future<void> _createCampaign() async {
    final title = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const FundraiserFormScreen(),
      ),
    );
    if (title == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Сбор опубликован. Посмотреть его можно в кабинете фонда.'),
    ));
  }

  Future<void> _uploadReport(_CampaignData campaign) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text(
          'Это демо-сбор. Отчёт можно отправить по реальному сбору в кабинете фонда.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final filters = [
      ('Все', _campaigns.length),
      (
        'Идёт сбор',
        _campaigns.where((item) => item.status == _CampaignStatus.active).length
      ),
      (
        'Нужен отчёт',
        _campaigns
            .where((item) => item.status == _CampaignStatus.reportDue)
            .length
      ),
    ];
    final filtered = _campaigns.where((campaign) {
      switch (_filter) {
        case 'Идёт сбор':
          return campaign.status == _CampaignStatus.active;
        case 'Нужен отчёт':
          return campaign.status == _CampaignStatus.reportDue;
        case 'Завершён':
          return campaign.status == _CampaignStatus.completed;
        case 'Черновик':
          return campaign.status == _CampaignStatus.draft;
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _createCampaign,
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.white,
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: AdaptiveContainer(
            maxWidth: 720,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p24,
              ),
              children: [
                const FundPageHeader(title: 'Мои сборы'),
                const SizedBox(height: AppSizes.p12),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final (label, count) in filters)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSizes.p8),
                          child: _FilterChip(
                            label: '$label · $count',
                            selected: _filter == label,
                            onTap: () => setState(() => _filter = label),
                          ),
                        ),
                      for (final label in ['Завершён', 'Черновик'])
                        Padding(
                          padding: const EdgeInsets.only(right: AppSizes.p8),
                          child: _FilterChip(
                            label: label,
                            selected: _filter == label,
                            onTap: () => setState(() => _filter = label),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p12),
                if (filtered.isEmpty)
                  const _EmptyFundState(
                    message: 'В этой категории пока нет сборов.',
                  ),
                for (final campaign in filtered) ...[
                  _CampaignTile(
                    campaign: campaign,
                    onUpload: campaign.status == _CampaignStatus.reportDue
                        ? () => _uploadReport(campaign)
                        : null,
                  ),
                  const SizedBox(height: AppSizes.p12),
                ],
              ],
            )),
      ),
    );
  }
}

class FundReportsScreen extends StatefulWidget {
  const FundReportsScreen({super.key});

  @override
  State<FundReportsScreen> createState() => _FundReportsScreenState();
}

class _FundReportsScreenState extends State<FundReportsScreen> {
  void _uploadReport() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content:
          Text('Это пример. Отчёт можно отправить по реальному сбору выше.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
            maxWidth: 720,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p24,
              ),
              children: [
                const FundPageHeader(title: 'Отчёты'),
                const SizedBox(height: AppSizes.p12),
                const _RealFundReports(),
                const SizedBox(height: AppSizes.p20),
                const Text('ДЕМО: примеры ниже не относятся к вашему фонду.'),
                const SizedBox(height: AppSizes.p12),
                Text('Ждут отчёта', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.p8),
                _WaitingReportCard(onUpload: _uploadReport),
                const SizedBox(height: AppSizes.p24),
                Text('Опубликованы', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.p8),
                const _PublishedReportTile(
                  image: AppImages.kitJoy,
                  title: 'Тёплая зима для малышей',
                  dateAndDuration: '12 окт · 1:48',
                  donors: 'Пуш получили 67 доноров',
                ),
                const SizedBox(height: AppSizes.p8),
                const _PublishedReportTile(
                  image: AppImages.notifKids,
                  title: 'Продукты для д/д №2',
                  dateAndDuration: '28 сен · 2:14',
                  donors: 'Пуш получили 52 донора',
                ),
                const SizedBox(height: AppSizes.p8),
                const _PublishedReportTile(
                  image: AppImages.kitFood,
                  title: 'Гигиена для приюта «Закат»',
                  dateAndDuration: '3 сен · 1:32',
                  donors: 'Пуш получили 29 доноров',
                ),
              ],
            )),
      ),
    );
  }
}

class _RealFundReports extends StatefulWidget {
  const _RealFundReports();

  @override
  State<_RealFundReports> createState() => _RealFundReportsState();
}

class _RealFundReportsState extends State<_RealFundReports> {
  Stream<AppSession?>? _session;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session ??= context.read<AuthService>().watchSession();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AppSession?>(
        stream: _session,
        builder: (context, session) {
          if (session.hasError) {
            return const Text('Не удалось проверить доступ фонда.');
          }
          if (session.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator();
          }
          final id = session.data?.foundationId;
          if (id == null) return const Text('Доступ фонда не подтверждён.');
          return _RealFundReportList(key: ValueKey(id), foundationId: id);
        },
      );
}

class _RealFundReportList extends StatefulWidget {
  const _RealFundReportList({super.key, required this.foundationId});
  final String foundationId;

  @override
  State<_RealFundReportList> createState() => _RealFundReportListState();
}

class _RealFundReportListState extends State<_RealFundReportList> {
  Stream<List<Fundraiser>>? _campaigns;
  Stream<List<FundReport>>? _reports;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = context.read<FundraiserService>();
    _campaigns ??= service.watchFoundation(widget.foundationId);
    _reports ??= service.watchReports(widget.foundationId);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Fundraiser>>(
        stream: _campaigns,
        builder: (context, campaigns) => StreamBuilder<List<FundReport>>(
          stream: _reports,
          builder: (context, reports) {
            if (campaigns.hasError || reports.hasError) {
              return const Text('Не удалось загрузить сборы и отчёты.');
            }
            if (!campaigns.hasData || !reports.hasData) {
              return const CircularProgressIndicator();
            }
            if (campaigns.data!.isEmpty) {
              return const Text(
                  'Создайте реальный сбор, чтобы отправить отчёт.');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Реальные сборы', style: AppTextStyles.caption),
                for (final campaign in campaigns.data!)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(campaign.title),
                    subtitle: Text(
                        'Отчётов: ${reports.data!.where((r) => r.campaignId == campaign.id).length}'),
                    trailing: TextButton(
                      onPressed: () async {
                        final sent = await Navigator.of(context)
                            .push<bool>(MaterialPageRoute(
                          builder: (_) => FundraiserReportScreen(
                              campaignTitle: campaign.title,
                              campaignId: campaign.id,
                              fundraiser: campaign),
                        ));
                        if (sent == true && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('Отчёт отправлен на проверку')));
                        }
                      },
                      child: const Text('Отчёт'),
                    ),
                  ),
                for (final report in reports.data!)
                  ExpansionTile(
                    title: Text(campaigns.data!
                            .where((c) => c.id == report.campaignId)
                            .firstOrNull
                            ?.title ??
                        'Сбор'),
                    subtitle: Text(switch (report.status) {
                      'approved' => 'Одобрен',
                      'rejected' => 'Отклонён',
                      _ => 'На проверке',
                    }),
                    children: [
                      if (campaigns.data!
                              .where((c) => c.id == report.campaignId)
                              .firstOrNull
                          case final fundraiser?)
                        Padding(
                          padding: const EdgeInsets.all(AppSizes.p12),
                          child:
                              FundraiserReportSummary(fundraiser: fundraiser),
                        ),
                      ListTile(
                          title: Text('Потрачено: ${report.spentAmount} сом')),
                      ListTile(title: Text('Видео: ${report.videoUrl}')),
                      if (report.comment.isNotEmpty)
                        ListTile(title: Text(report.comment)),
                    ],
                  ),
              ],
            );
          },
        ),
      );
}

class FundPayoutsScreen extends StatefulWidget {
  const FundPayoutsScreen({super.key});

  @override
  State<FundPayoutsScreen> createState() => _FundPayoutsScreenState();
}

class _FundPayoutsScreenState extends State<FundPayoutsScreen> {
  String _bankAccount = 'Оптима Банк ···· 4821';

  Future<void> _editBankAccount() async {
    var input = _bankAccount;
    final account = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Счёт для выплат'),
        content: TextFormField(
          initialValue: _bankAccount,
          onChanged: (value) => input = value,
          decoration: const InputDecoration(
            labelText: 'Банк и последние цифры счёта',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (account != null && account.isNotEmpty && mounted) {
      setState(() => _bankAccount = account);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
            maxWidth: 720,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p24,
              ),
              children: [
                const FundPageHeader(title: 'Выплаты'),
                const Text('ДЕМО: выплаты и счёт показаны для примера.'),
                const SizedBox(height: AppSizes.p12),
                Container(
                  padding: const EdgeInsets.all(AppSizes.p20),
                  decoration: BoxDecoration(
                    color: AppColors.greenTint,
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Доступно к выплате', style: AppTextStyles.bodySoft),
                      const SizedBox(height: AppSizes.p4),
                      Text(
                        '38 400 сом',
                        style: AppTextStyles.h1.copyWith(fontSize: 34),
                      ),
                      Text(
                        'Выплата приходит на счёт после проверки отчёта',
                        style: AppTextStyles.bodySoft,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.p12),
                const Row(
                  children: [
                    Expanded(
                      child: _FundMetric(value: '15 000', label: 'ждёт отчёта'),
                    ),
                    SizedBox(width: AppSizes.p12),
                    Expanded(
                      child: _FundMetric(
                          value: '142 000', label: 'выплачено всего'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p12),
                _BankAccountCard(
                  title: _bankAccount,
                  subtitle: 'Счёт для выплат',
                  onTap: _editBankAccount,
                  showEdit: true,
                ),
                const SizedBox(height: AppSizes.p24),
                Text('История', style: AppTextStyles.h2.copyWith(fontSize: 20)),
                const SizedBox(height: AppSizes.p8),
                const _PayoutHistoryTile(
                  title: 'Школьные принадлежности',
                  status: 'Ждёт отчёта',
                  amount: '15 000',
                ),
                const SizedBox(height: AppSizes.p8),
                const _PayoutHistoryTile(
                  title: 'Тёплая зима для малышей',
                  status: 'Выплачено · 15 окт',
                  amount: '24 100',
                  paid: true,
                ),
                const SizedBox(height: AppSizes.p8),
                const _PayoutHistoryTile(
                  title: 'Продукты для д/д №2',
                  status: 'Выплачено · 30 сен',
                  amount: '20 000',
                  paid: true,
                ),
                const SizedBox(height: AppSizes.p8),
                const _PayoutHistoryTile(
                  title: 'Гигиена для приюта «Закат»',
                  status: 'Выплачено · 5 сен',
                  amount: '12 000',
                  paid: true,
                ),
              ],
            )),
      ),
    );
  }
}

class FundSettingsScreen extends StatefulWidget {
  const FundSettingsScreen({super.key});

  @override
  State<FundSettingsScreen> createState() => _FundSettingsScreenState();
}

class _FundSettingsScreenState extends State<FundSettingsScreen> {
  bool _newDonationNotifications = true;
  bool _reportReminders = true;
  bool _productUpdates = false;
  String _language = 'Русский';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
            maxWidth: 720,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p24,
              ),
              children: [
                const FundPageHeader(title: 'Настройки фонда'),
                const SizedBox(height: AppSizes.p20),
                Text('Уведомления', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.p8),
                _FundSettingsGroup(
                  children: [
                    _FundSettingsSwitch(
                      title: 'Новые пожертвования',
                      subtitle: 'Уведомлять о каждом пожертвовании',
                      value: _newDonationNotifications,
                      onChanged: (value) =>
                          setState(() => _newDonationNotifications = value),
                    ),
                    _FundSettingsSwitch(
                      title: 'Напоминания об отчётах',
                      subtitle: 'Когда по сбору нужно загрузить отчёт',
                      value: _reportReminders,
                      onChanged: (value) =>
                          setState(() => _reportReminders = value),
                    ),
                    _FundSettingsSwitch(
                      title: 'Новости Ulush',
                      value: _productUpdates,
                      onChanged: (value) =>
                          setState(() => _productUpdates = value),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p20),
                Text('Аккаунт', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.p8),
                _FundSettingsGroup(
                  children: [
                    _FundSettingsAction(
                      title: 'Язык приложения',
                      trailing: _language,
                      onTap: _selectLanguage,
                    ),
                    _FundSettingsAction(
                      title: 'Документы фонда',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FundProfileScreen(),
                        ),
                      ),
                    ),
                    _FundSettingsAction(
                      title: 'Безопасность и пароль',
                      onTap: () => _showInfo(
                        'Безопасность и пароль',
                        'Чтобы изменить пароль, обратитесь в службу поддержки Ulush.',
                      ),
                    ),
                    _FundSettingsAction(
                      title: 'Конфиденциальность',
                      onTap: () => _showInfo(
                        'Конфиденциальность',
                        'Данные фонда используются для работы кабинета и выплат.',
                      ),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p20),
                Text('Поддержка', style: AppTextStyles.caption),
                const SizedBox(height: AppSizes.p8),
                _FundSettingsGroup(
                  children: [
                    _FundSettingsAction(
                      title: 'Связаться с Ulush',
                      onTap: () => _showInfo(
                        'Поддержка фонда',
                        'Напишите нам: support@ulush.kg',
                      ),
                    ),
                    _FundSettingsAction(
                      title: 'О приложении',
                      trailing: 'Ulush · 1.0.0',
                      onTap: () => _showInfo(
                        'Ulush',
                        'Платформа помощи и благотворительных сборов.',
                      ),
                      showDivider: false,
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.p24),
                OutlinedButton.icon(
                  onPressed: _confirmSignOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                    side: const BorderSide(color: Color(0xFFE9B7B3)),
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(
                    'Выйти из кабинета',
                    style: AppTextStyles.button.copyWith(
                      color: const Color(0xFFB42318),
                    ),
                  ),
                ),
              ],
            )),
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
        title: const Text('Выйти из кабинета?'),
        content: const Text('Чтобы продолжить, потребуется снова войти.'),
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

class FundPageHeader extends StatelessWidget {
  final String title;
  final bool showSettings;

  const FundPageHeader({
    super.key,
    required this.title,
    this.showSettings = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppBackButton(),
        const SizedBox(width: AppSizes.p12),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.h1.copyWith(fontSize: 24),
          ),
        ),
        if (showSettings)
          IconButton(
            tooltip: 'Настройки фонда',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FundSettingsScreen(),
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
    );
  }
}

class _FundMetric extends StatelessWidget {
  final String value;
  final String label;
  final bool highlighted;

  const _FundMetric({
    required this.value,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.greenTint : AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTextStyles.h2.copyWith(fontSize: 19)),
          ),
          Text(label, style: AppTextStyles.bodySmallSoft),
        ],
      ),
    );
  }
}

class _FundPanel extends StatelessWidget {
  final List<Widget> children;

  const _FundPanel({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
        child: Column(children: children),
      ),
    );
  }
}

class _EditableFundDetail extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onEdit;
  final bool showDivider;

  const _EditableFundDetail({
    required this.label,
    required this.value,
    required this.onEdit,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.bodySmallSoft),
                    Text(value, style: AppTextStyles.h3),
                  ],
                ),
              ),
              TextButton(onPressed: onEdit, child: const Text('Изменить')),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.line),
      ],
    );
  }
}

class _DocumentStatus extends StatelessWidget {
  final String title;
  final String status;
  final bool showDivider;

  const _DocumentStatus({
    required this.title,
    required this.status,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
          child: Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.body)),
              Text(
                status,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.line),
      ],
    );
  }
}

class _BankAccountCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool dark;
  final bool showEdit;
  final VoidCallback? onTap;

  const _BankAccountCard({
    required this.title,
    required this.subtitle,
    this.dark = false,
    this.showEdit = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? AppColors.white : AppColors.ink;
    return Material(
      color: dark ? AppColors.ink : AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p16),
          child: Row(
            children: [
              Icon(Icons.account_balance_outlined, color: foreground),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.h3.copyWith(color: foreground),
                    ),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmallSoft.copyWith(
                        color: dark ? AppColors.card : AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (showEdit)
                Text(
                  'Изменить',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CampaignStatus { active, reportDue, completed, draft }

class _CampaignData {
  final String title;
  final String image;
  final String amount;
  String details;
  final double progress;
  _CampaignStatus status;

  _CampaignData({
    required this.title,
    required this.image,
    this.amount = '',
    required this.details,
    this.progress = 0,
    required this.status,
  });
}

List<_CampaignData> _initialCampaigns() => [
      _CampaignData(
        title: 'Школьные принадлежности для 18 ребят',
        image: AppImages.kitSchool,
        amount: '15 000 сом',
        details: 'Закрыт · 15 000 сом · 41 донор ждёт видео',
        status: _CampaignStatus.reportDue,
      ),
      _CampaignData(
        title: 'Продукты для д/д №2',
        image: AppImages.kitFood,
        amount: '14 200 / 20 000',
        details: 'Идёт сбор · 38 доноров · 5 дн.',
        progress: .71,
        status: _CampaignStatus.active,
      ),
      _CampaignData(
        title: 'Операция для Гульсары',
        image: AppImages.bannerGulsara,
        amount: '64 200 / 100 000',
        details: 'Идёт сбор · 212 доноров · без срока',
        progress: .64,
        status: _CampaignStatus.active,
      ),
      _CampaignData(
        title: 'Тёплая зима для малышей',
        image: AppImages.kitJoy,
        amount: '24 100 сом',
        details: 'Завершён · отчёт опубликован',
        status: _CampaignStatus.completed,
      ),
      _CampaignData(
        title: 'Игрушки и книги для 30 детей',
        image: AppImages.notifKids,
        details: 'Черновик · не опубликован',
        status: _CampaignStatus.draft,
      ),
    ];

class _CampaignTile extends StatelessWidget {
  final _CampaignData campaign;
  final VoidCallback? onUpload;

  const _CampaignTile({required this.campaign, this.onUpload});

  @override
  Widget build(BuildContext context) {
    final needsReport = campaign.status == _CampaignStatus.reportDue;
    final highlighted = needsReport ? AppColors.background : AppColors.card;
    return Container(
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: highlighted,
        border:
            needsReport ? Border.all(color: AppColors.ink, width: 1.5) : null,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.smallRadius),
                child: Image.asset(
                  campaign.image,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 64,
                    height: 64,
                    color: AppColors.greenTint,
                    child: const Icon(Icons.volunteer_activism_outlined),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(campaign.title, style: AppTextStyles.h3),
                    if (campaign.amount.isNotEmpty)
                      Text(
                        campaign.amount,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (campaign.progress > 0) ...[
                      const SizedBox(height: AppSizes.p4),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppSizes.pillRadius),
                        child: LinearProgressIndicator(
                          value: campaign.progress,
                          minHeight: 8,
                          backgroundColor: AppColors.line,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSizes.p4),
                    Text(
                      campaign.details,
                      style: AppTextStyles.bodySmallSoft.copyWith(
                        color: campaign.status == _CampaignStatus.completed
                            ? AppColors.green
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onUpload != null) ...[
            const SizedBox(height: AppSizes.p8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onUpload,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Загрузить отчёт'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: AppColors.card,
      selectedColor: AppColors.ink,
      labelStyle: AppTextStyles.chip.copyWith(
        color: selected ? AppColors.white : AppColors.ink,
      ),
      side: BorderSide.none,
      shape: const StadiumBorder(),
    );
  }
}

class _EmptyFundState extends StatelessWidget {
  final String message;

  const _EmptyFundState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Text(message, style: AppTextStyles.bodySoft),
    );
  }
}

class _WaitingReportCard extends StatelessWidget {
  final VoidCallback onUpload;

  const _WaitingReportCard({required this.onUpload});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border.all(color: AppColors.ink, width: 1.5),
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.smallRadius),
                child: Image.asset(
                  AppImages.kitSchool,
                  width: 64,
                  height: 72,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Школьные принадлежности для 18 ребят',
                      style: AppTextStyles.h3,
                    ),
                    Text(
                      'Закрыт 3 дня назад · 41 донор ждёт видео',
                      style: AppTextStyles.bodySmallSoft,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onUpload,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Загрузить отчёт'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PublishedReportTile extends StatelessWidget {
  final String image;
  final String title;
  final String dateAndDuration;
  final String donors;

  const _PublishedReportTile({
    required this.image,
    required this.title,
    required this.dateAndDuration,
    required this.donors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.smallRadius),
                child: Image.asset(
                  image,
                  width: 112,
                  height: 82,
                  fit: BoxFit.cover,
                ),
              ),
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.background,
                child: Icon(Icons.play_arrow_rounded, color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3),
                Text(dateAndDuration, style: AppTextStyles.bodySmallSoft),
                Text(
                  donors,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PayoutHistoryTile extends StatelessWidget {
  final String title;
  final String status;
  final String amount;
  final bool paid;

  const _PayoutHistoryTile({
    required this.title,
    required this.status,
    required this.amount,
    this.paid = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3),
                Text(
                  status,
                  style: AppTextStyles.body.copyWith(
                    color: paid ? AppColors.green : AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.p8),
          Text(amount, style: AppTextStyles.price),
        ],
      ),
    );
  }
}

class _FundSettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _FundSettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
        child: Column(children: children),
      ),
    );
  }
}

class _FundSettingsSwitch extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _FundSettingsSwitch({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: AppTextStyles.body),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      activeThumbColor: AppColors.green,
      onChanged: onChanged,
    );
  }
}

class _FundSettingsAction extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback onTap;
  final bool showDivider;

  const _FundSettingsAction({
    required this.title,
    this.trailing,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title, style: AppTextStyles.body),
            trailing: trailing == null
                ? const Icon(Icons.chevron_right_rounded)
                : Text(trailing!, style: AppTextStyles.bodySmallSoft),
            onTap: onTap,
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.line),
      ],
    );
  }
}
