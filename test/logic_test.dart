import 'package:flutter_test/flutter_test.dart';
import 'package:ulush/data/mock_data.dart';
import 'package:ulush/logic/feed/feed_cubit.dart';
import 'package:ulush/logic/impact/impact_cubit.dart';
import 'package:ulush/logic/notifications/notifications_cubit.dart';

void main() {
  group('NotificationsCubit Tests (Cubit)', () {
    test('Initial state has unread notifications', () {
      final cubit = NotificationsCubit();
      expect(cubit.state.hasUnread, isTrue);
      expect(cubit.state.unreadCount, greaterThan(0));
    });

    test('markAllAsRead sets all items isUnread to false and emits new state',
        () {
      final cubit = NotificationsCubit();
      cubit.markAllAsRead();

      expect(cubit.state.hasUnread, isFalse);
      expect(cubit.state.unreadCount, 0);
    });
  });

  group('GlobalFeedCubit Tests (Cubit)', () {
    test('Initial state has stories and videos from mock data', () {
      final cubit = GlobalFeedCubit();
      expect(cubit.state.stories.length, MockData.feedStories.length);
      expect(cubit.state.videos.length, MockData.feedVideos.length);
      expect(cubit.state.selectedChannelId, isNull);
    });

    test('selectChannel filters visible videos and marks story as seen', () {
      final cubit = GlobalFeedCubit();
      cubit.selectChannel('story_home2');

      expect(cubit.state.selectedChannelId, 'story_home2');
      final selectedStory =
          cubit.state.stories.firstWhere((s) => s.id == 'story_home2');
      expect(selectedStory.hasUnseenStory, isFalse);

      // Tapping same channel unselects
      cubit.selectChannel('story_home2');
      expect(cubit.state.selectedChannelId, isNull);
    });

    test('togglePlayVideo switches playing video id', () {
      final cubit = GlobalFeedCubit();
      cubit.togglePlayVideo('feed_kids');
      expect(cubit.state.playingVideoId, 'feed_kids');

      cubit.togglePlayVideo('feed_kids');
      expect(cubit.state.playingVideoId, isNull);
    });
  });

  group('ImpactCubit Tests (Cubit)', () {
    test('Initial state has impact stats and active orders', () {
      final cubit = ImpactCubit();
      expect(cubit.state.stats.peopleHelped, 23);
      expect(cubit.state.stats.videosWatched, 5);
      expect(cubit.state.activeOrders.length, 2);
    });

    test('recordVideoWatched increments videos watched by 1', () {
      final cubit = ImpactCubit();
      cubit.recordVideoWatched('order_school');

      expect(cubit.state.stats.videosWatched, 6);
    });

    test(
        'advanceOrderStatus updates order to delivered and increments kits delivered',
        () {
      final cubit = ImpactCubit();
      cubit.advanceOrderStatus('order_food');

      final updatedOrder =
          cubit.state.activeOrders.firstWhere((o) => o.id == 'order_food');
      expect(updatedOrder.isDelivered, isTrue);
      expect(updatedOrder.completedSteps, 4);
      expect(cubit.state.stats.kitsDelivered, 7);
    });
  });
}
