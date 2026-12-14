import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/fundraiser_service.dart';
import '../../data/mock_data.dart';
import '../../models/foundation_item.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../home/widgets/fundraiser_card.dart';
import 'foundation_card.dart';
import '../../shared/widgets/verified_label.dart';

class FoundationsScreen extends StatefulWidget {
  const FoundationsScreen({super.key});

  @override
  State<FoundationsScreen> createState() => _FoundationsScreenState();
}

class _FoundationsScreenState extends State<FoundationsScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  Stream<List<PublicFoundation>>? _foundations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _foundations ??= context.read<FundraiserService>().watchFoundations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final foundations = MockData.foundations.where((foundation) {
      return foundation.name.toLowerCase().contains(normalizedQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  AppSizes.p12,
                  AppSizes.p20,
                  AppSizes.p12,
                ),
                child: Row(
                  children: [
                    const AppBackButton(),
                    const SizedBox(width: AppSizes.p12),
                    Text(
                      'Фонды',
                      style: AppTextStyles.h1.copyWith(fontSize: 25),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p24),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Найти фонд',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Очистить поиск',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSizes.p12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p16),
              Expanded(
                child: StreamBuilder<List<PublicFoundation>>(
                  stream: _foundations,
                  builder: (context, snapshot) {
                    final realFoundations = (snapshot.data ?? [])
                        .where((f) =>
                            f.name.toLowerCase().contains(normalizedQuery))
                        .toList();
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.p24,
                        0,
                        AppSizes.p24,
                        AppSizes.p20,
                      ),
                      children: [
                        if (snapshot.hasError)
                          const Text('Не удалось загрузить реальные фонды.')
                        else if (!snapshot.hasData)
                          const Center(child: CircularProgressIndicator()),
                        for (final foundation in realFoundations)
                          ListTile(
                            title: Text(foundation.name),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => _RealFoundationDetail(
                                    foundation: foundation),
                              ),
                            ),
                          ),
                        if (foundations.isNotEmpty)
                          const Padding(
                            padding:
                                EdgeInsets.symmetric(vertical: AppSizes.p8),
                            child: Text('ДЕМО: фонды для примера'),
                          ),
                        for (final foundation in foundations)
                          FoundationCard(
                            foundation: foundation,
                            onTap: () => _openFoundation(context, foundation),
                          ),
                        if (snapshot.hasData &&
                            realFoundations.isEmpty &&
                            foundations.isEmpty)
                          Center(
                            child: Text('Фонды не найдены',
                                style: AppTextStyles.bodySoft),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openFoundation(BuildContext context, FoundationItem foundation) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FoundationDetailScreen(foundation: foundation),
      ),
    );
  }
}

class _RealFoundationDetail extends StatefulWidget {
  const _RealFoundationDetail({required this.foundation});
  final PublicFoundation foundation;

  @override
  State<_RealFoundationDetail> createState() => _RealFoundationDetailState();
}

class _RealFoundationDetailState extends State<_RealFoundationDetail> {
  Stream<List<Fundraiser>>? _fundraisers;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fundraisers ??=
        context.read<FundraiserService>().watchFoundation(widget.foundation.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: AdaptiveContainer(
            maxWidth: 720,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.p20),
                child: Row(children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child:
                        Text(widget.foundation.name, style: AppTextStyles.h1),
                  ),
                ]),
              ),
              Expanded(
                child: StreamBuilder<List<Fundraiser>>(
                  stream: _fundraisers,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                          child: Text('Не удалось загрузить сборы.'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.data!.isEmpty) {
                      return const Center(
                          child: Text('У фонда пока нет сборов.'));
                    }
                    return ListView(children: [
                      for (final item in snapshot.data!)
                        FundraiserCard(fundraiser: item),
                    ]);
                  },
                ),
              ),
            ]),
          ),
        ),
      );
}

class FoundationDetailScreen extends StatelessWidget {
  final FoundationItem foundation;

  const FoundationDetailScreen({super.key, required this.foundation});

  @override
  Widget build(BuildContext context) {
    final fundraisers = MockData.fundraisers
        .where((item) => item.foundationName == foundation.name)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p16,
              ),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSizes.p12),
                  Expanded(
                    child: Text(
                      'Фонд «${foundation.name}»',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h1.copyWith(fontSize: 23),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.p20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.p16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(foundation.colorValue),
                      child: Text(
                        foundation.initial,
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.white,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.p12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VerifiedLabel(
                            'Проверенный фонд',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${foundation.reportCount} видеоотчётов · '
                            '${foundation.activeCampaignCount} активных сбора',
                            style: AppTextStyles.bodySmallSoft,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p20,
                AppSizes.p20,
                AppSizes.p12,
              ),
              child: Text(
                'Сборы фонда',
                style: AppTextStyles.h2.copyWith(fontSize: 19),
              ),
            ),
            Expanded(
              child: fundraisers.isEmpty
                  ? Center(
                      child: Text(
                        'У фонда пока нет активных сборов',
                        style: AppTextStyles.bodySoft,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: AppSizes.p20),
                      itemCount: fundraisers.length,
                      itemBuilder: (context, index) =>
                          FundraiserCard(fundraiser: fundraisers[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
