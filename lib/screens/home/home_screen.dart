import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../data/mock_data.dart';
import '../../models/feed_video_item.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_network_or_asset_image.dart';
import '../profile/video_report_detail_screen.dart';
import 'widgets/category_filter.dart';
import 'widgets/fundraiser_card.dart';
import 'widgets/header.dart';
import '../../shared/widgets/verified_label.dart';

class HomeScreen extends StatefulWidget {
  final bool isAuthenticated;
  final bool isFoundationAccount;
  final AppSession? session;

  const HomeScreen({
    super.key,
    this.isAuthenticated = false,
    this.isFoundationAccount = false,
    this.session,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _showFavorites = false;
  final Set<String> _favoriteFundraiserIds = {};
  final Set<String> _pendingFavoriteIds = {};
  bool _favoritesInitialized = false;
  bool _favoritesLoading = false;
  bool _favoritesLoadFailed = false;
  int _favoritesGeneration = 0;
  Stream<List<Fundraiser>>? _fundraisers;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fundraisers ??= context.read<FundraiserService>().watchAll();
    if (!_favoritesInitialized) {
      _favoritesInitialized = true;
      _initializeFavorites();
    }
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session?.uid != widget.session?.uid) {
      _initializeFavorites();
    }
  }

  void _initializeFavorites() {
    _favoritesGeneration++;
    _favoriteFundraiserIds.clear();
    _pendingFavoriteIds.clear();
    _favoritesLoadFailed = false;
    final userId = widget.session?.uid;
    _favoritesLoading = userId != null;
    if (userId != null) {
      _loadFavorites(userId, _favoritesGeneration);
    }
  }

  Future<void> _loadFavorites(String userId, int generation) async {
    try {
      final favorites =
          await context.read<FundraiserService>().loadFavorites(userId);
      if (!mounted || generation != _favoritesGeneration) return;
      setState(() {
        _favoriteFundraiserIds
          ..clear()
          ..addAll(favorites);
        _favoritesLoading = false;
        _favoritesLoadFailed = false;
      });
    } catch (error) {
      debugPrint('Failed to load favorites: $error');
      if (!mounted || generation != _favoritesGeneration) return;
      setState(() {
        _favoritesLoading = false;
        _favoritesLoadFailed = true;
      });
    }
  }

  void _retryLoadingFavorites() {
    final userId = widget.session?.uid;
    if (userId == null) return;
    setState(() {
      _favoritesLoading = true;
      _favoritesLoadFailed = false;
    });
    _loadFavorites(userId, _favoritesGeneration);
  }

  Future<void> _toggleFavorite(String fundraiserId) async {
    final userId = widget.session?.uid;
    if (userId != null &&
        (_favoritesLoading ||
            _favoritesLoadFailed ||
            _pendingFavoriteIds.contains(fundraiserId))) {
      return;
    }

    final favorite = !_favoriteFundraiserIds.contains(fundraiserId);
    setState(() {
      if (favorite) {
        _favoriteFundraiserIds.add(fundraiserId);
      } else {
        _favoriteFundraiserIds.remove(fundraiserId);
      }
      if (userId != null) _pendingFavoriteIds.add(fundraiserId);
    });
    if (userId == null) return;

    final generation = _favoritesGeneration;
    try {
      await context
          .read<FundraiserService>()
          .setFavorite(userId, fundraiserId, favorite);
    } catch (error) {
      debugPrint('Failed to save favorite: $error');
      if (!mounted || generation != _favoritesGeneration) return;
      setState(() {
        if (favorite) {
          _favoriteFundraiserIds.remove(fundraiserId);
        } else {
          _favoriteFundraiserIds.add(fundraiserId);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Не удалось сохранить избранное. Попробуйте ещё раз.'),
      ));
    } finally {
      if (mounted && generation == _favoritesGeneration) {
        setState(() => _pendingFavoriteIds.remove(fundraiserId));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Fundraiser>>(
      stream: _fundraisers,
      builder: (context, snapshot) => _buildHome(context, snapshot),
    );
  }

  Widget _buildHome(BuildContext context, AsyncSnapshot<List<Fundraiser>> snapshot) {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final visibleFundraisers = [...?snapshot.data, ...MockData.fundraisers]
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
        child: AdaptiveContainer(
          maxWidth: 1040.0,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: AppSizes.p24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeHeader(
                  isAuthenticated: widget.isAuthenticated,
                  isFoundationAccount: widget.isFoundationAccount,
                  session: widget.session,
                  onSearchChanged: (value) =>
                      setState(() => _searchQuery = value),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.p20),
                  child: Text(
                    'Сборы с пометкой «Демо» и видеоотчёты показаны для примера.',
                    style: AppTextStyles.bodySmallSoft,
                  ),
                ),
                if (snapshot.hasError)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSizes.p20),
                    child: Text('Не удалось загрузить реальные сборы. Проверьте соединение.'),
                  )
                else if (!snapshot.hasData)
                  const Center(child: CircularProgressIndicator()),
                if (_favoritesLoadFailed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.p20),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Не удалось загрузить избранное.'),
                        ),
                        TextButton(
                          onPressed: _retryLoadingFavorites,
                          child: const Text('Повторить'),
                        ),
                      ],
                    ),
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
                          ? _favoritesLoading
                              ? 'Загружаем избранное...'
                              : _favoritesLoadFailed
                                  ? 'Избранное недоступно'
                                  : 'Добавьте сборы в избранное, чтобы видеть их здесь'
                          : normalizedQuery.isNotEmpty
                              ? 'Сборы не найдены'
                              : 'В этой категории пока нет сборов',
                      style: AppTextStyles.bodySoft,
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 768;
                      if (!isWide) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: visibleFundraisers
                              .map((f) => _buildCard(f))
                              .toList(),
                        );
                      }

                      // 2 колонки на экранах планшетов, ноутбуков и десктопа
                      final rows = <Widget>[];
                      for (int i = 0; i < visibleFundraisers.length; i += 2) {
                        final f1 = visibleFundraisers[i];
                        final f2 = i + 1 < visibleFundraisers.length
                            ? visibleFundraisers[i + 1]
                            : null;

                        rows.add(
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSizes.p12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildCard(
                                    f1,
                                    margin: EdgeInsets.zero,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.p16),
                                Expanded(
                                  child: f2 != null
                                      ? _buildCard(
                                          f2,
                                          margin: EdgeInsets.zero,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.p20,
                        ),
                        child: Column(children: rows),
                      );
                    },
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
              const SizedBox(height: AppSizes.p12),
              SizedBox(
                height: 164.0,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p20,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: MockData.feedVideos.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: AppSizes.p12),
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
    ),
  );
}

  Widget _buildCard(Fundraiser fundraiser, {EdgeInsetsGeometry? margin}) {
    return FundraiserCard(
      fundraiser: fundraiser,
      showHomeActions: true,
      margin: margin,
      isFavorite: _favoriteFundraiserIds.contains(fundraiser.id),
      onToggleFavorite: _favoritesLoading ||
              _favoritesLoadFailed ||
              _pendingFavoriteIds.contains(fundraiser.id)
          ? null
          : () => _toggleFavorite(fundraiser.id),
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
        color: const Color(0xFFF0E9DF),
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
      width: 208.0,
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
                height: 104.0,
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
                        radius: 20.0,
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
                  AppSizes.p12,
                  AppSizes.p8,
                  AppSizes.p12,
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
                    VerifiedLabel(
                      'Фонд «$foundation» · ${video.duration}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.green,
                        fontSize: 11.0,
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
