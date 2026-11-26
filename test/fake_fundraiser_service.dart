import 'dart:async';

import 'package:ulush/core/services/auth_service.dart';
import 'package:ulush/core/services/fundraiser_service.dart';
import 'package:ulush/models/fundraiser.dart';

class FakeFundraiserService implements FundraiserService {
  final List<Fundraiser> items = [];
  final _changes = StreamController<List<Fundraiser>>.broadcast();
  final List<FundReport> reports = [];
  final _reportChanges = StreamController<List<FundReport>>.broadcast();

  @override
  Stream<List<Fundraiser>> watchAll() async* {
    yield List.of(items);
    yield* _changes.stream;
  }

  @override
  Stream<List<Fundraiser>> watchFoundation(String foundationId) => watchAll();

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
