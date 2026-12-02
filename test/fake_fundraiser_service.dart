import 'dart:async';

import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/models/fundraiser.dart';

class FakeFundraiserService implements FundraiserService {
  final List<Fundraiser> items = [];
  bool failProgressUpdate = false;
  final _changes = StreamController<List<Fundraiser>>.broadcast();
  final List<FundReport> reports = [];
  final _reportChanges = StreamController<List<FundReport>>.broadcast();
  final List<FundAnnouncement> announcements = [];
  final _announcementChanges =
      StreamController<List<FundAnnouncement>>.broadcast();
  final _readIds = <String, Set<String>>{};
  final favorites = <String, Set<String>>{};
  bool failFavoritesLoad = false;
  bool failFavoritesSave = false;
  final List<PublicFoundation> foundations = [];

  @override
  Future<Set<String>> loadFavorites(String userId) async {
    if (failFavoritesLoad) throw Exception('Test favorites load failure');
    return Set.of(favorites[userId] ?? {});
  }

  @override
  Future<void> setFavorite(
      String userId, String fundraiserId, bool favorite) async {
    if (failFavoritesSave) throw Exception('Test favorites save failure');
    final items = favorites.putIfAbsent(userId, () => {});
    if (favorite) {
      items.add(fundraiserId);
    } else {
      items.remove(fundraiserId);
    }
  }

  @override
  Stream<List<PublicFoundation>> watchFoundations() =>
      Stream.value(List.of(foundations));

  @override
  Stream<List<FundAnnouncement>> watchFoundationAnnouncements(
      String foundationId) async* {
    yield List.of(announcements);
    yield* _announcementChanges.stream;
  }

  @override
  Stream<List<FundAnnouncement>> watchAnnouncements(String userId) async* {
    List<FundAnnouncement> visible() => announcements
        .where((a) => a.status == 'published')
        .map((a) => FundAnnouncement(
            id: a.id,
            foundationName: a.foundationName,
            message: a.message,
            createdAt: a.createdAt,
            status: a.status,
            isRead: _readIds[userId]?.contains(a.id) ?? false))
        .toList();
    yield visible();
    await for (final _ in _announcementChanges.stream) {
      yield visible();
    }
  }

  @override
  Future<void> createAnnouncement(
      AppSession session, String message, String? campaignId) async {
    announcements.add(FundAnnouncement(
      id: 'announcement-${announcements.length}',
      foundationName: 'Тестовый фонд',
      message: message,
      createdAt: DateTime.now(),
      status: campaignId == null ? 'published' : 'draft',
      campaignId: campaignId,
    ));
    _announcementChanges.add(List.of(announcements));
  }

  @override
  Future<void> markAnnouncementsRead(String userId, List<String> ids) async {
    _readIds.putIfAbsent(userId, () => {}).addAll(ids);
    _announcementChanges.add(List.of(announcements));
  }

  @override
  Stream<List<Fundraiser>> watchAll() async* {
    yield List.of(items);
    yield* _changes.stream;
  }

  @override
  Stream<List<Fundraiser>> watchFoundation(String foundationId) =>
      watchAll().map((items) =>
          items.where((item) => item.foundationId == foundationId).toList());

  @override
  Stream<Fundraiser?> watchFundraiser(String id) => watchAll()
      .map((items) => items.where((item) => item.id == id).firstOrNull);

  @override
  Future<Fundraiser> updateCollectedAmount(
      AppSession session, String fundraiserId, int amount) async {
    if (failProgressUpdate) throw Exception('Test update failure');
    final index = items.indexWhere((item) => item.id == fundraiserId);
    if (session.foundationId == null || index < 0) {
      throw StateError('Fundraiser access required');
    }
    final updated = items[index].withCollectedAmount(amount);
    items[index] = updated;
    _changes.add(List.of(items));
    return updated;
  }

  @override
  Stream<List<FundReport>> watchReports(String foundationId) async* {
    yield List.of(reports);
    yield* _reportChanges.stream;
  }

  @override
  Future<void> submitReport(AppSession session, FundReport report) async {
    reports.add(report);
    _reportChanges.add(List.of(reports));
  }

  @override
  Future<void> publish(AppSession session, FundraiserDraft draft) async {
    items.add(Fundraiser(
      id: 'real-${items.length}',
      foundationId: session.foundationId,
      categoryId: draft.categoryId,
      badge: 'СБОР',
      isUrgent: false,
      title: draft.title,
      subtitle: draft.beneficiary,
      imagePath: '',
      collectedAmount: 0,
      targetAmount: draft.target,
      foundationName: 'Тестовый фонд',
      foundationInitial: 'Т',
      deadline: draft.deadline,
      donorCount: 0,
      reportCount: 0,
      budget: draft.budget,
      nextSteps: const [],
      isDemo: false,
    ));
    _changes.add(List.of(items));
  }
}
