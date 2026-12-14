import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../layout/session_home.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../fundraisers/fundraiser_detail_screen.dart';
import 'fund_section_screens.dart';
import 'fundraiser_form_screen.dart';
import 'fundraiser_report_screen.dart';

class FundDashboardScreen extends StatefulWidget {
  const FundDashboardScreen({super.key});

  @override
  State<FundDashboardScreen> createState() => _FundDashboardScreenState();
}

class _FundDashboardScreenState extends State<FundDashboardScreen> {
  Stream<AppSession?>? _session;
  final List<_FundCampaign> _campaigns = [
    _FundCampaign(
      title: 'Продукты для д/д №2',
      amount: '14 200 / 20 000 сом',
      details: 'Идёт сбор · 38 доноров · осталось 5 дней',
      progress: 0.71,
    ),
    _FundCampaign(
      title: 'Операция для Гульсары',
      amount: '64 200 / 100 000 сом',
      details: 'Идёт сбор · 212 доноров · без срока',
      progress: 0.64,
    ),
    _FundCampaign(
      title: 'Игрушки и книги для 30 детей',
      amount: '2 100 / 10 000 сом',
      details: 'Идёт сбор · 9 доноров · осталось 10 дней',
      progress: 0.21,
    ),
    _FundCampaign(
      title: 'Школьные принадлежности',
      amount: '15 000 сом',
      details: 'Закрыт · выплата 15 000 после отчёта',
      needsReport: true,
    ),
    _FundCampaign(
      title: 'Тёплая зима',
      amount: '24 100 сом',
      details: 'Завершён · отчёт опубликован',
      isReported: true,
    ),
  ];

  int get _unreportedCount =>
      _campaigns.where((campaign) => campaign.needsReport).length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session ??= context.read<AuthService>().watchSession();
  }

  Future<void> _createCampaign() async {
    final title = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const FundraiserFormScreen(),
      ),
    );
    if (title == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Новый сбор опубликован')),
    );
  }

  Future<void> _openReport(_FundCampaign campaign) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Это демо-сбор. Отчёт можно отправить по реальному сбору вверху страницы.')),
    );
  }

  Future<void> _openRealReport(Fundraiser fundraiser) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FundraiserReportScreen(
          campaignTitle: fundraiser.title,
          campaignId: fundraiser.id,
          fundraiser: fundraiser,
        ),
      ),
    );
    if (submitted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Отчёт отправлен на проверку')),
      );
    }
  }

  void _openFoundationHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const SessionHome(),
      ),
      (route) => false,
    );
  }

  void _openFundPage(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppSession?>(
      stream: _session,
      builder: (context, sessionSnapshot) {
        if (sessionSnapshot.hasError) {
          return const Scaffold(
              body: Center(child: Text('Не удалось проверить доступ фонда.')));
        }
        if (!sessionSnapshot.hasData) {
          if (sessionSnapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          return const Scaffold(
              body: Center(child: Text('Доступ фонда не подтверждён.')));
        }
        final foundationId = sessionSnapshot.data!.foundationId;
        if (foundationId == null) {
          return const Scaffold(
              body: Center(child: Text('Доступ фонда не подтверждён.')));
        }
        return _FoundationDashboardContent(
          key: ValueKey(foundationId),
          foundationId: foundationId,
          builder: _buildDashboard,
        );
      },
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    AsyncSnapshot<List<Fundraiser>> snapshot,
    AsyncSnapshot<List<FundReport>> reportSnapshot,
  ) {
    final firstReport = _campaigns.firstWhere(
      (campaign) => campaign.needsReport,
      orElse: () => _campaigns.first,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.p20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: SizedBox(
            height: 56,
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _createCampaign,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Новый сбор',
                style: AppTextStyles.button.copyWith(fontSize: 16),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 960.0,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.p20,
              AppSizes.p12,
              AppSizes.p20,
              100,
            ),
            children: [
              AppBackButton(onPressed: _openFoundationHome),
              const SizedBox(height: AppSizes.p12),
              Text('Реальные сборы фонда', style: AppTextStyles.h2),
              const SizedBox(height: AppSizes.p8),
              if (snapshot.hasError)
                const Text(
                    'Не удалось загрузить сборы фонда. Проверьте соединение.')
              else if (!snapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.data!.isEmpty)
                const Text('Вы ещё не создали сборы.')
              else
                for (final fundraiser in snapshot.data!) ...[
                  _CampaignCard(
                    campaign: _FundCampaign(
                      title: fundraiser.title,
                      amount:
                          '${fundraiser.collectedAmount} / ${fundraiser.targetAmount} сом',
                      details: 'Опубликован · оплата пока недоступна',
                      progress: fundraiser.progressRatio,
                    ),
                    onTap: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) =>
                          FundraiserDetailScreen(fundraiser: fundraiser),
                    )),
                    onReport: () => _openRealReport(fundraiser),
                  ),
                  const SizedBox(height: AppSizes.p8),
                ],
              const SizedBox(height: AppSizes.p16),
              Text('Отчёты фонда', style: AppTextStyles.h2),
              if (reportSnapshot.hasError)
                const Text('Не удалось загрузить отчёты. Проверьте соединение.')
              else if (!reportSnapshot.hasData)
                const Center(child: CircularProgressIndicator())
              else if (reportSnapshot.data!.isEmpty)
                const Text('Отчётов пока нет.')
              else
                for (final report in reportSnapshot.data!)
                  ListTile(
                    title: Text(
                      snapshot.data
                              ?.where((item) => item.id == report.campaignId)
                              .firstOrNull
                              ?.title ??
                          'Отчёт по сбору',
                    ),
                    subtitle: Text(switch (report.status) {
                      'approved' => 'Одобрен',
                      'rejected' => 'Отклонён',
                      _ => 'На проверке',
                    }),
                    onTap: () => _openFundPage(const FundReportsScreen()),
                  ),
              const SizedBox(height: AppSizes.p16),
              const Text(
                  'ДЕМО: данные ниже показаны для примера и не относятся к вашему фонду.'),
              const SizedBox(height: AppSizes.p12),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.green,
                    child: Text(
                      'У',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Фонд «Умут»', style: AppTextStyles.h2),
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.green,
                              size: 14,
                            ),
                            const SizedBox(width: AppSizes.p4),
                            Text(
                              'Проверенный фонд',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Настройки фонда',
                    onPressed: () => _openFundPage(const FundSettingsScreen()),
                    icon: const Icon(Icons.settings_outlined),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.card,
                      fixedSize: const Size(44, 44),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p16),
              Row(
                children: [
                  Expanded(
                    child: _FundStatCard(
                      value: '38 400',
                      label: 'к выплате · Выплаты ›',
                      highlighted: true,
                      onTap: () => _openFundPage(const FundPayoutsScreen()),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: _FundStatCard(
                      value:
                          '${_campaigns.where((item) => item.progress > 0).length}',
                      label: 'активных · Сборы ›',
                      onTap: () => _openFundPage(const FundCampaignsScreen()),
                    ),
                  ),
                ],
              ),
              if (_unreportedCount > 0) ...[
                const SizedBox(height: AppSizes.p16),
                Container(
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(color: AppColors.ink, width: 1.5),
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            color: Color(0xFFB42318),
                            size: 10,
                          ),
                          const SizedBox(width: AppSizes.p8),
                          Text(
                            'Нужен отчёт',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.p12),
                      Text(
                        '${firstReport.title} закрыт: 15 000 сом, доноры ждут видео',
                        style: AppTextStyles.h3,
                      ),
                      const SizedBox(height: AppSizes.p12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => _openReport(firstReport),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: AppColors.white,
                          ),
                          child: const Text('Загрузить отчёт'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.p20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Мои сборы',
                      style: AppTextStyles.h2.copyWith(fontSize: 20),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _openFundPage(const FundCampaignsScreen()),
                    child: const Text('Демо-сборы ›'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p12),
              for (final campaign in _campaigns) ...[
                _CampaignCard(
                  campaign: campaign,
                  onTap:
                      campaign.needsReport ? () => _openReport(campaign) : null,
                ),
                const SizedBox(height: AppSizes.p8),
              ],
              const SizedBox(height: AppSizes.p12),
              InkWell(
                onTap: () => _openFundPage(const FundPayoutsScreen()),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.p16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_outlined,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: AppSizes.p12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Счёт для выплат', style: AppTextStyles.h3),
                            Text(
                              'Фонд «Умут» ····4821',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text('38 400 сом', style: AppTextStyles.body),
                    ],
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

class _FoundationDashboardContent extends StatefulWidget {
  const _FoundationDashboardContent({
    super.key,
    required this.foundationId,
    required this.builder,
  });

  final String foundationId;
  final Widget Function(
    BuildContext,
    AsyncSnapshot<List<Fundraiser>>,
    AsyncSnapshot<List<FundReport>>,
  ) builder;

  @override
  State<_FoundationDashboardContent> createState() =>
      _FoundationDashboardContentState();
}

class _FoundationDashboardContentState
    extends State<_FoundationDashboardContent> {
  Stream<List<Fundraiser>>? _fundraisers;
  Stream<List<FundReport>>? _reports;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fundraisers ??=
        context.read<FundraiserService>().watchFoundation(widget.foundationId);
    _reports ??=
        context.read<FundraiserService>().watchReports(widget.foundationId);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Fundraiser>>(
        stream: _fundraisers,
        builder: (context, fundraisers) => StreamBuilder<List<FundReport>>(
          stream: _reports,
          builder: (context, reports) =>
              widget.builder(context, fundraisers, reports),
        ),
      );
}

class _FundCampaign {
  final String title;
  final String amount;
  String details;
  final double progress;
  bool needsReport;
  bool isReported;

  _FundCampaign({
    required this.title,
    required this.amount,
    required this.details,
    this.progress = 0,
    this.needsReport = false,
    this.isReported = false,
  });
}

class _FundStatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool highlighted;
  final VoidCallback? onTap;

  const _FundStatCard({
    required this.value,
    required this.label,
    this.highlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.greenTint : AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppTextStyles.h2.copyWith(fontSize: 22)),
              Text(label, style: AppTextStyles.bodySmallSoft),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final _FundCampaign campaign;
  final VoidCallback? onTap;
  final VoidCallback? onReport;

  const _CampaignCard({required this.campaign, this.onTap, this.onReport});

  @override
  Widget build(BuildContext context) {
    final background = campaign.needsReport ? AppColors.greenTint : AppColors.card;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                      child: Text(campaign.title, style: AppTextStyles.h3)),
                  Text(campaign.amount, style: AppTextStyles.body),
                ],
              ),
              if (campaign.progress > 0) ...[
                const SizedBox(height: AppSizes.p8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.pillRadius),
                  child: LinearProgressIndicator(
                    value: campaign.progress,
                    minHeight: 8,
                    backgroundColor: AppColors.line,
                    color: AppColors.green,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.p8),
              Text(
                campaign.details,
                style: AppTextStyles.bodySmallSoft.copyWith(
                  color: campaign.isReported ? AppColors.green : null,
                ),
              ),
              if (onReport != null)
                TextButton(
                  onPressed: onReport,
                  child: const Text('Отправить отчёт'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
