import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../logic/feed/feed_cubit.dart';
import '../../../logic/feed/feed_state.dart';
import '../../../models/channel_story.dart';

/// Горизонтальная карусель историй и каналов помощи со скриншота Global Feed.
///
/// Управляется через [GlobalFeedCubit]: при нажатии на аватар канал выбирается
/// для фильтрации видео-ленты, а зеленая обводка обновляется.
class StoriesCarousel extends StatelessWidget {
  const StoriesCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GlobalFeedCubit, FeedState>(
      builder: (context, state) {
        final stories = state.stories;
        final selectedId = state.selectedChannelId;

        return SizedBox(
          height: 104.0,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
            scrollDirection: Axis.horizontal,
            itemCount: stories.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSizes.p14),
            itemBuilder: (context, index) {
              final story = stories[index];
              final isSelected = story.id == selectedId;
              final hasRing = story.hasUnseenStory || isSelected;

              return _StoryItem(
                story: story,
                hasRing: hasRing,
                isSelected: isSelected,
                onTap: () => context.read<GlobalFeedCubit>().selectChannel(story.id),
              );
            },
          ),
        );
      },
    );
  }
}

class _StoryItem extends StatelessWidget {
  final ChannelStory story;
  final bool hasRing;
  final bool isSelected;
  final VoidCallback onTap;

  const _StoryItem({
    required this.story,
    required this.hasRing,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: hasRing
                    ? AppColors.greenBright
                    : AppColors.line.withValues(alpha: 0.9),
                width: hasRing ? 2.6 : 1.5,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.greenBright.withValues(alpha: 0.3),
                        blurRadius: 8.0,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Container(
              padding: const EdgeInsets.all(2.0),
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: SizedBox(
                  width: 58.0,
                  height: 58.0,
                  child: Image.asset(
                    story.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.card,
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.p6),
          Text(
            story.title,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 12.0,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? AppColors.ink : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
