import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/channel_story.dart';
import 'feed_state.dart';

/// Cubit управления состоянием ленты видео-отчетов Global Feed (BLoC / Cubit).
///
/// Отвечает за:
/// 1. Фильтрацию видео по выбранному каналу/сторис.
/// 2. Воспроизведение и паузу видео (с интерактивной индикацией).
/// 3. Отметку историй как просмотренных.
/// 4. Лайки/реакции на видеоотчеты.
class GlobalFeedCubit extends Cubit<FeedState> {
  GlobalFeedCubit() : super(const FeedState());

  /// Выбор канала-сторис для фильтрации ленты.
  /// Если канал уже выбран, сбрасывает фильтр (показывает все).
  void selectChannel(String channelId) {
    // Отмечаем историю как просмотренную (снимаем зеленый ободок)
    final updatedStories = state.stories.map((story) {
      if (story.id == channelId) {
        return ChannelStory(
          id: story.id,
          title: story.title,
          imagePath: story.imagePath,
          hasUnseenStory: false,
        );
      }
      return story;
    }).toList();

    if (state.selectedChannelId == channelId) {
      emit(state.copyWith(
        stories: updatedStories,
        selectedChannelId: () => null,
      ));
    } else {
      emit(state.copyWith(
        stories: updatedStories,
        selectedChannelId: () => channelId,
      ));
    }
  }

  /// Переключение воспроизведения видео по ID.
  void togglePlayVideo(String videoId) {
    if (state.playingVideoId == videoId) {
      // Ставим на паузу
      emit(state.copyWith(
        playingVideoId: () => null,
      ));
    } else {
      // Включаем выбранное видео
      emit(state.copyWith(
        playingVideoId: () => videoId,
      ));
    }
  }

  /// Поставить / убрать лайк с видео-отчета.
  void toggleLike(String videoId) {
    final updatedVideos = state.videos.map((video) {
      if (video.id != videoId) return video;

      final newLiked = !video.isLiked;
      final newLikesCount = newLiked ? video.likesCount + 1 : video.likesCount - 1;

      return video.copyWith(
        isLiked: newLiked,
        likesCount: newLikesCount,
      );
    }).toList();

    emit(state.copyWith(videos: updatedVideos));
  }
}
