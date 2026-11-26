import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/fundraiser.dart';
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
  Stream<List<Fundraiser>>? _fundraisers;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fundraisers ??= context.read<FundraiserService>().watchAll();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Fundraiser>>(
      stream: _fundraisers,
      builder: (context, snapshot) => _buildScreen(context, snapshot),
    );
  }

  Widget _buildScreen(BuildContext context, AsyncSnapshot<List<Fundraiser>> snapshot) {
    final all = [...?snapshot.data, ...MockData.fundraisers];
    final visibleFundraisers = _selectedCategoryId == null
        ? all
        : all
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
            if (snapshot.hasError)
              const Text('Не удалось загрузить реальные сборы. Проверьте соединение.')
            else if (!snapshot.hasData)
              const Center(child: CircularProgressIndicator()),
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
