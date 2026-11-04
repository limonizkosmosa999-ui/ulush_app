import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/foundation_item.dart';
import '../../shared/widgets/app_back_button.dart';
import '../home/widgets/fundraiser_card.dart';
import 'foundation_card.dart';

class FoundationsScreen extends StatefulWidget {
  const FoundationsScreen({super.key});

  @override
  State<FoundationsScreen> createState() => _FoundationsScreenState();
}

class _FoundationsScreenState extends State<FoundationsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.p20,
                AppSizes.p12,
                AppSizes.p20,
                AppSizes.p10,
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
              child: foundations.isEmpty
                  ? Center(
                      child: Text(
                        'Фонды не найдены',
                        style: AppTextStyles.bodySoft,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.p24,
                        0,
                        AppSizes.p24,
                        AppSizes.p20,
                      ),
                      itemCount: foundations.length,
                      itemBuilder: (context, index) {
                        final foundation = foundations[index];
                        return FoundationCard(
                          foundation: foundation,
                          onTap: () => _openFoundation(context, foundation),
                        );
                      },
                    ),
            ),
          ],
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
                          Text(
                            '✓ Проверенный фонд',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.green,
                              fontWeight: FontWeight.w700,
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
                AppSizes.p10,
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
