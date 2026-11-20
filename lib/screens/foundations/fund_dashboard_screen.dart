import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../layout/main_layout.dart';
import '../../shared/widgets/app_back_button.dart';
import 'fund_section_screens.dart';
import 'fundraiser_form_screen.dart';
import 'fundraiser_report_screen.dart';

class FundDashboardScreen extends StatefulWidget {
  const FundDashboardScreen({super.key});

  @override
  State<FundDashboardScreen> createState() => _FundDashboardScreenState();
}

class _FundDashboardScreenState extends State<FundDashboardScreen> {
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

  Future<void> _createCampaign() async {
    final title = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const FundraiserFormScreen(),
      ),
    );
    if (title == null || !mounted) return;
    setState(() {
      _campaigns.insert(
        0,
        _FundCampaign(
          title: title,
          amount: '0 / 20 000 сом',
          details: 'Идёт сбор · только что опубликован',
          progress: 0.001,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Новый сбор опубликован')),
    );
  }

  Future<void> _openReport(_FundCampaign campaign) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FundraiserReportScreen(campaignTitle: campaign.title),
      ),
    );
    if (submitted != true || !mounted) return;
    setState(() {
      campaign
        ..needsReport = false
        ..isReported = true
        ..details = 'Отчёт отправлен · выплата на проверке';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Отчёт отправлен на проверку')),
    );
  }

  void _openFoundationHome() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const MainLayout(
          isAuthenticated: true,
          isFoundationAccount: true,
        ),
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
    final firstReport = _campaigns.firstWhere(
      (campaign) => campaign.needsReport,
      orElse: () => _campaigns.first,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p8,
            AppSizes.p20,
            AppSizes.p12,
          ),
          child: SizedBox(
            height: 56,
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p10,
            AppSizes.p20,
            AppSizes.p20,
          ),
          children: [
            Row(
              children: [
                AppBackButton(
                  onPressed: _openFoundationHome,
                ),
                const SizedBox(width: AppSizes.p12),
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
                const SizedBox(width: AppSizes.p10),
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
              const SizedBox(height: AppSizes.p14),
              Container(
                padding: const EdgeInsets.all(AppSizes.p14),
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
                          color: Color(0xFFE32636),
                          size: 10,
                        ),
                        const SizedBox(width: AppSizes.p8),
                        Text(
                          'НУЖЕН ОТЧЁТ',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.p10),
                    Text(
                      '${firstReport.title} закрыт: 15 000 сом, доноры ждут видео',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: AppSizes.p10),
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
                  child: const Text('Все ›'),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p10),
            for (final campaign in _campaigns) ...[
              _CampaignCard(
                campaign: campaign,
                onTap:
                    campaign.needsReport ? () => _openReport(campaign) : null,
              ),
              const SizedBox(height: AppSizes.p8),
            ],
            const SizedBox(height: AppSizes.p10),
            InkWell(
              onTap: () => _openFundPage(const FundPayoutsScreen()),
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              child: Container(
                padding: const EdgeInsets.all(AppSizes.p14),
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
                    const SizedBox(width: AppSizes.p10),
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
    );
  }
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
      color: highlighted ? AppColors.kit : AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p14),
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

  const _CampaignCard({required this.campaign, this.onTap});

  @override
  Widget build(BuildContext context) {
    final background = campaign.needsReport ? AppColors.kit : AppColors.card;
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p14),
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
              const SizedBox(height: AppSizes.p6),
              Text(
                campaign.details,
                style: AppTextStyles.bodySmallSoft.copyWith(
                  color: campaign.isReported ? AppColors.green : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
