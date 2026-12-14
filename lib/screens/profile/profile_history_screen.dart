import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/donation_item.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../fundraisers/fundraiser_detail_screen.dart';
import 'video_report_detail_screen.dart';

enum _DonationFilter { all, waitingForVideo, withVideo }

class ProfileHistoryScreen extends StatefulWidget {
  const ProfileHistoryScreen({super.key});

  @override
  State<ProfileHistoryScreen> createState() => _ProfileHistoryScreenState();
}

class _ProfileHistoryScreenState extends State<ProfileHistoryScreen> {
  _DonationFilter _filter = _DonationFilter.all;

  List<DonationItem> get _visibleDonations {
    return MockData.donations.where((donation) {
      return switch (_filter) {
        _DonationFilter.all => true,
        _DonationFilter.waitingForVideo =>
          donation.status == DonationStatus.waitingForVideo,
        _DonationFilter.withVideo =>
          donation.status == DonationStatus.videoReady,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  AppSizes.p12,
                  AppSizes.p20,
                  AppSizes.p8,
                ),
                child: Row(
                  children: [
                    const AppBackButton(),
                    const SizedBox(width: AppSizes.p12),
                    Expanded(
                      child: Text(
                        'Мои пожертвования',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h1.copyWith(fontSize: 24),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSizes.p20),
                child: Text('ДЕМО: пожертвования показаны для примера.'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.p20),
                child: _DonationSummary(
                  amount: '1 650 сом',
                  fundraiserCount: MockData.donations.length,
                ),
              ),
              const SizedBox(height: AppSizes.p16),
              SizedBox(
                height: 46,
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.p20,
                  ),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _FilterChip(
                      label: 'Все',
                      selected: _filter == _DonationFilter.all,
                      onTap: () => _selectFilter(_DonationFilter.all),
                    ),
                    const SizedBox(width: AppSizes.p8),
                    _FilterChip(
                      label: 'Ждём отчёт',
                      selected: _filter == _DonationFilter.waitingForVideo,
                      onTap: () =>
                          _selectFilter(_DonationFilter.waitingForVideo),
                    ),
                    const SizedBox(width: AppSizes.p8),
                    _FilterChip(
                      label: 'С видео',
                      selected: _filter == _DonationFilter.withVideo,
                      onTap: () => _selectFilter(_DonationFilter.withVideo),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.p16),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.p20,
                    0,
                    AppSizes.p20,
                    AppSizes.p20,
                  ),
                  itemCount: _visibleDonations.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSizes.p12),
                  itemBuilder: (context, index) {
                    final donation = _visibleDonations[index];
                    return _DonationCard(
                      donation: donation,
                      onTap: () => _openDonation(context, donation),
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

  void _selectFilter(_DonationFilter filter) {
    setState(() => _filter = filter);
  }

  void _openDonation(BuildContext context, DonationItem donation) {
    if (donation.videoId case final videoId?) {
      final video =
          MockData.feedVideos.firstWhere((item) => item.id == videoId);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VideoReportDetailScreen(video: video),
        ),
      );
      return;
    }

    if (donation.fundraiserId case final fundraiserId?) {
      final fundraiser =
          MockData.fundraisers.firstWhere((item) => item.id == fundraiserId);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FundraiserDetailScreen(fundraiser: fundraiser),
        ),
      );
    }
  }
}

class _DonationSummary extends StatelessWidget {
  final String amount;
  final int fundraiserCount;

  const _DonationSummary({
    required this.amount,
    required this.fundraiserCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p16,
        vertical: AppSizes.p16,
      ),
      decoration: BoxDecoration(
        color: AppColors.greenTint,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius + 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  style: AppTextStyles.h1.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text('всего пожертвовано', style: AppTextStyles.bodySoft),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$fundraiserCount',
                style: AppTextStyles.h1.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('сбора', style: AppTextStyles.bodySoft),
            ],
          ),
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
    return Material(
      color: selected ? AppColors.ink : AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.pillRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.pillRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.p20),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.chip.copyWith(
                color: selected ? AppColors.white : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DonationCard extends StatelessWidget {
  final DonationItem donation;
  final VoidCallback onTap;

  const _DonationCard({
    required this.donation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = switch (donation.status) {
      DonationStatus.videoReady => (
          'Видеоотчёт готов',
          AppColors.green,
          AppColors.white,
          Icons.play_arrow_rounded,
        ),
      DonationStatus.waitingForVideo => (
          'Фонд закупает · ждём видео',
          AppColors.greenTint,
          AppColors.ink,
          null,
        ),
      DonationStatus.fundraiserInProgress => (
          'Сбор идёт · 64%',
          AppColors.background,
          AppColors.ink,
          null,
        ),
    };

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.smallRadius),
                child: Image.asset(
                  donation.imagePath,
                  width: 78,
                  height: 78,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donation.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.p12,
                        vertical: AppSizes.p4,
                      ),
                      decoration: BoxDecoration(
                        color: status.$2,
                        borderRadius:
                            BorderRadius.circular(AppSizes.pillRadius),
                        border: donation.status ==
                                DonationStatus.fundraiserInProgress
                            ? Border.all(color: AppColors.line, width: 1.5)
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (status.$4 case final icon?) ...[
                            Icon(icon, size: 15, color: status.$3),
                            const SizedBox(width: AppSizes.p2),
                          ],
                          Flexible(
                            child: Text(
                              status.$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: status.$3,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Text(
                donation.amount,
                textAlign: TextAlign.end,
                style: AppTextStyles.h3.copyWith(
                  fontSize: 16,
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
