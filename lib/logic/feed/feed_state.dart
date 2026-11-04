import '../../data/mock_data.dart';
import '../../models/channel_story.dart';
import '../../models/feed_video_item.dart';

/// Состояние экрана Global Feed (State Management: BLoC / Cubit).
///
/// Хранит список историй-каналов, видео-отчетов, фильтр выбранного канала
/// и состояние воспроизведения/просмотра прозрачной квитанции.
class FeedState {
  /// Список сторис-каналов сверху ленты.
  final List<ChannelStory> stories;

  /// Все видео-отчеты.
  final List<FeedVideoItem> videos;

  /// ID выбранного канала для фильтрации (null — показывать все).
  final String? selectedChannelId;

  /// ID видео, которое сейчас проигрывается.
  final String? playingVideoId;

  const FeedState({
    this.stories = MockData.feedStories,
    this.videos = MockData.feedVideos,
    this.selectedChannelId,
    this.playingVideoId,
  });

  /// Отфильтрованный список видео согласно выбранному каналу.
  List<FeedVideoItem> get visibleVideos {
    if (selectedChannelId == null) {
      return videos;
    }
    final filtered = videos.where((v) => v.channelId == selectedChannelId).toList();
    // Если по конкретному каналу еще нет отдельных видео, возвращаем все, чтобы не пугать пустым экраном
    return filtered.isNotEmpty ? filtered : videos;
  }

  FeedState copyWith({
    List<ChannelStory>? stories,
    List<FeedVideoItem>? videos,
    String? Function()? selectedChannelId,
    String? Function()? playingVideoId,
  }) {
    return FeedState(
      stories: stories ?? this.stories,
      videos: videos ?? this.videos,
      selectedChannelId: selectedChannelId != null ? selectedChannelId() : this.selectedChannelId,
      playingVideoId: playingVideoId != null ? playingVideoId() : this.playingVideoId,
    );
  }
}
