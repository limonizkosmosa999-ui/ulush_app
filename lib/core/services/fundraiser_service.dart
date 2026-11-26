import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/fundraiser.dart';
import 'auth_service.dart';

class FundraiserDraft {
  const FundraiserDraft({
    required this.title,
    required this.beneficiary,
    required this.target,
    required this.deadline,
    required this.categoryId,
    required this.budget,
  });

  final String title;
  final String beneficiary;
  final int target;
  final String deadline;
  final String categoryId;
  final List<FundraiserBudgetItem> budget;
}

class FundReport {
  const FundReport({
    required this.campaignId,
    required this.videoUrl,
    required this.spentAmount,
    required this.comment,
    required this.status,
  });

  final String campaignId;
  final String videoUrl;
  final int spentAmount;
  final String comment;
  final String status;
}

abstract interface class FundraiserService {
  Stream<List<Fundraiser>> watchAll();
  Stream<List<Fundraiser>> watchFoundation(String foundationId);
  Stream<List<FundReport>> watchReports(String foundationId);
  Future<void> publish(AppSession session, FundraiserDraft draft);
  Future<void> submitReport(AppSession session, FundReport report);
}

class SupabaseFundraiserService implements FundraiserService {
  SupabaseFundraiserService(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<Fundraiser>> watchAll() => _client
      .from('fundraisers')
      .stream(primaryKey: ['id'])
      .map((rows) => rows.map(_parse).toList());

  @override
  Stream<List<Fundraiser>> watchFoundation(String foundationId) => _client
      .from('fundraisers')
      .stream(primaryKey: ['id'])
      .eq('foundation_id', foundationId)
      .map((rows) => rows.map(_parse).toList());

  @override
  Stream<List<FundReport>> watchReports(String foundationId) => _client
      .from('fund_reports')
      .stream(primaryKey: ['id'])
      .eq('foundation_id', foundationId)
      .map((rows) => rows.map((data) {
            return FundReport(
              campaignId: data['campaign_id'] as String,
              videoUrl: data['video_url'] as String,
              spentAmount: data['spent_amount'] as int,
              comment: data['comment'] as String,
              status: data['status'] as String,
            );
          }).toList());

  @override
  Future<void> submitReport(AppSession session, FundReport report) async {
    final foundationId = session.foundationId;
    if (foundationId == null) {
      throw const AuthException('Foundation access required', code: 'permission_denied');
    }
    await _client.from('fund_reports').insert({
      'foundation_id': foundationId,
      'campaign_id': report.campaignId,
      'video_url': report.videoUrl,
      'spent_amount': report.spentAmount,
      'comment': report.comment,
    });
  }

  @override
  Future<void> publish(AppSession session, FundraiserDraft draft) async {
    final foundationId = session.foundationId;
    if (foundationId == null) {
      throw const AuthException('Foundation access required', code: 'permission_denied');
    }
    final foundation = await _client.from('foundations').select('name, status')
        .eq('id', foundationId).maybeSingle();
    final name = foundation?['name'];
    if (foundation?['status'] != 'approved' || name is! String || name.isEmpty) {
      throw const AuthException('Foundation access required', code: 'permission_denied');
    }
    final budget = draft.budget.map((item) => '${item.title} · ${item.amount}').join('\n');
    await _client.from('fundraisers').insert({
      'foundation_id': foundationId,
      'foundation_name': name,
      'title': draft.title,
      'beneficiary': draft.beneficiary,
      'target_amount': draft.target,
      'deadline': draft.deadline,
      'category_id': draft.categoryId,
      'budget': budget,
    });
  }

  Fundraiser _parse(Map<String, dynamic> data) {
    final name = data['foundation_name'] as String;
    final budgetText = data['budget'] as String;
    final budget = budgetText.split('\n').map((line) {
      final separator = line.lastIndexOf(' · ');
      if (separator <= 0) throw const FormatException('Invalid fundraiser budget');
      return FundraiserBudgetItem(
        title: line.substring(0, separator),
        amount: int.parse(line.substring(separator + 3)),
      );
    }).toList();
    return Fundraiser(
      id: data['id'] as String,
      categoryId: data['category_id'] as String,
      badge: 'СБОР',
      isUrgent: false,
      title: data['title'] as String,
      subtitle: data['beneficiary'] as String,
      imagePath: '',
      collectedAmount: data['collected_amount'] as int,
      targetAmount: data['target_amount'] as int,
      foundationName: name,
      foundationInitial: name.characters.first.toUpperCase(),
      deadline: data['deadline'] as String,
      donorCount: data['donor_count'] as int,
      reportCount: data['report_count'] as int,
      budget: budget,
      nextSteps: const ['Поддержка сбора', 'Фонд публикует отчёт'],
      isDemo: false,
    );
  }
}
