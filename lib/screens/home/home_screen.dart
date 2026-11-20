import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/feed_video_item.dart';
import '../../shared/widgets/app_network_or_asset_image.dart';
import '../profile/video_report_detail_screen.dart';
import 'widgets/category_filter.dart';
import 'widgets/fundraiser_card.dart';
import 'widgets/header.dart';

class HomeScreen extends StatefulWidget {
  final bool isAuthenticated;
  final bool isFoundationAccount;

  const HomeScreen({
    super.key,
    this.isAuthenticated = false,
    this.isFoundationAccount = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _showFavorites = false;
  final Set<String> _favoriteFundraiserIds = {};

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final visibleFundraisers = MockData.fundraisers
        .where((fundraiser) =>
            !_showFavorites || _favoriteFundraiserIds.contains(fundraiser.id))
        .where((fundraiser) =>
            _selectedCategoryId == null ||
            fundraiser.categoryId == _selectedCategoryId)
        .where((fundraiser) =>
            normalizedQuery.isEmpty ||
            [
              fundraiser.title,
              fundraiser.subtitle,
              fundraiser.foundationName,
              ...fundraiser.budget.map((item) => item.title),
            ].join(' ').toLowerCase().contains(normalizedQuery))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSizes.p24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(
                isAuthenticated: widget.isAuthenticated,
                isFoundationAccount: widget.isFoundationAccount,
                onSearchChanged: (value) =>
                    setState(() => _searchQuery = value),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  AppSizes.p8,
                  AppSizes.p20,
                  AppSizes.p12,
                ),
                child: _CampaignScopeSwitch(
                  showFavorites: _showFavorites,
                  onChanged: (value) => setState(() => _showFavorites = value),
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
              const SizedBox(height: AppSizes.p12),
              if (visibleFundraisers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p20,
                    vertical: AppSizes.p20,
                  ),
                  child: Text(
                    _showFavorites
                        ? 'Добавьте сборы в избранное, чтобы видеть их здесь'
                        : normalizedQuery.isNotEmpty
                            ? 'Сборы не найдены'
                            : 'В этой категории пока нет сборов',
                    style: AppTextStyles.bodySoft,
                  ),
                )
              else
                ...visibleFundraisers.map(
                  (fundraiser) => FundraiserCard(
                    fundraiser: fundraiser,
                    showHomeActions: true,
                    isFavorite: _favoriteFundraiserIds.contains(fundraiser.id),
                    onToggleFavorite: () => setState(() {
                      if (!_favoriteFundraiserIds.add(fundraiser.id)) {
                        _favoriteFundraiserIds.remove(fundraiser.id);
                      }
                    }),
                  ),
                ),
              const SizedBox(height: AppSizes.p24),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p20,
                ),
                child: Text(
                  'Недавние видеоотчёты',
                  style: AppTextStyles.h2.copyWith(fontSize: 17.0),
                ),
              ),
              const SizedBox(height: AppSizes.p10),
              SizedBox(
                height: 164.0,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p20,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: MockData.feedVideos.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: AppSizes.p10),
                  itemBuilder: (context, index) {
                    final video = MockData.feedVideos[index];
                    return _RecentReportCard(video: video);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampaignScopeSwitch extends StatelessWidget {
  final bool showFavorites;
  final ValueChanged<bool> onChanged;

  const _CampaignScopeSwitch({
    required this.showFavorites,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(AppSizes.p4),
      decoration: BoxDecoration(
        color: const Color(0xFFE1E4E8),
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
      ),
      child: Row(
        children: [
          _ScopeOption(
            label: 'Все сборы',
            selected: !showFavorites,
            onTap: () => onChanged(false),
          ),
          _ScopeOption(
            label: 'Мои избранные',
            selected: showFavorites,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _ScopeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ScopeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.pillRadius),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.chip.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.ink : AppColors.inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentReportCard extends StatelessWidget {
  final FeedVideoItem video;

  const _RecentReportCard({required this.video});

  @override
  Widget build(BuildContext context) {
    final title = switch (video.id) {
      'feed_kids' => 'Продукты для д/д №2',
      'feed_aisha' => 'Тёплая зима для малышей',
      _ => video.description,
    };
    final foundation = switch (video.id) {
      'feed_kids' => 'Умут',
      'feed_aisha' => 'Балаалык',
      _ => video.authorName,
    };

    return SizedBox(
      width: 206.0,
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
              SizedBox(
                height: 103.0,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkOrAssetImage(
                      imagePath: video.videoThumbnail,
                      fallbackIcon: Icons.play_circle_outline_rounded,
                    ),
                    const Center(
                      child: CircleAvatar(
                        radius: 19.0,
                        backgroundColor: AppColors.background,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.ink,
                          size: 25.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p10,
                  AppSizes.p6,
                  AppSizes.p10,
                  AppSizes.p8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(fontSize: 12.0),
                    ),
                    const SizedBox(height: AppSizes.p2),
                    Text(
                      '✓ Фонд «$foundation» · ${video.duration}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.green,
                        fontSize: 10.5,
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
