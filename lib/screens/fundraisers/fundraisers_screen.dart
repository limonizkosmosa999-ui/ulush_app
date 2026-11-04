import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../shared/widgets/app_back_button.dart';
import '../home/widgets/category_filter.dart';
import '../home/widgets/fundraiser_card.dart';

class FundraisersScreen extends StatefulWidget {
  const FundraisersScreen({super.key});

  @override
  State<FundraisersScreen> createState() => _FundraisersScreenState();
}

class _FundraisersScreenState extends State<FundraisersScreen> {
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final visibleFundraisers = _selectedCategoryId == null
        ? MockData.fundraisers
        : MockData.fundraisers
            .where((item) => item.categoryId == _selectedCategoryId)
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
                AppSizes.p8,
                AppSizes.p20,
                AppSizes.p8,
              ),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: AppSizes.p12),
                  Text(
                    'Сборы',
                    style: AppTextStyles.h1.copyWith(fontSize: 26.0),
                  ),
                ],
              ),
            ),
            CategoryFilter(
              categories: MockData.fundraiserCategories,
              selectedCategoryId: _selectedCategoryId,
              allLabel: 'Все',
              onCategorySelected: (categoryId) {
                setState(() => _selectedCategoryId = categoryId);
              },
            ),
            const SizedBox(height: AppSizes.p8),
            Expanded(
              child: visibleFundraisers.isEmpty
                  ? Center(
                      child: Text(
                        'В этой категории пока нет сборов',
                        style: AppTextStyles.bodySoft,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        top: AppSizes.p4,
                        bottom: AppSizes.p20,
                      ),
                      itemCount: visibleFundraisers.length,
                      itemBuilder: (context, index) => FundraiserCard(
                        fundraiser: visibleFundraisers[index],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
