import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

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
    this.image,
  });

  final String title;
  final String beneficiary;
  final int target;
  final String deadline;
  final String categoryId;
  final List<FundraiserBudgetItem> budget;
  final UploadFile? image;
}

class UploadFile {
  const UploadFile(
      {required this.name,
      required this.bytes,
      required this.mimeType,
      required this.extension});
  final String name;
  final Uint8List bytes;
  final String mimeType;
  final String extension;
}

class FundReport {
  const FundReport({
    required this.campaignId,
    required this.videoUrl,
    required this.spentAmount,
    required this.comment,
    required this.status,
    this.documents = const [],
  });

  final String campaignId;
  final String videoUrl;
  final int spentAmount;
  final String comment;
  final String status;
  final List<UploadFile> documents;
}

abstract interface class FundraiserService {
  Stream<List<Fundraiser>> watchAll();
  Stream<List<Fundraiser>> watchFoundation(String foundationId);
  Stream<Fundraiser?> watchFundraiser(String id);
  Stream<List<FundReport>> watchReports(String foundationId);
  Future<Fundraiser> updateCollectedAmount(
      AppSession session, String fundraiserId, int amount);
  Future<void> publish(AppSession session, FundraiserDraft draft);
  Future<void> submitReport(AppSession session, FundReport report);
}

class SupabaseFundraiserService implements FundraiserService {
  SupabaseFundraiserService(this._client);

  final SupabaseClient _client;
  static const _uuid = Uuid();

  Future<String> _upload(
      String bucket, AppSession session, UploadFile file) async {
    final path = '${session.uid}/${_uuid.v4()}.${file.extension}';
    await _client.storage.from(bucket).uploadBinary(
          path,
          file.bytes,
          fileOptions: FileOptions(contentType: file.mimeType, upsert: false),
        );
    return path;
  }

  @override
  Stream<List<Fundraiser>> watchAll() => _client
      .from('fundraisers')
      .stream(primaryKey: ['id']).map((rows) => rows.map(_parse).toList());

  @override
  Stream<List<Fundraiser>> watchFoundation(String foundationId) => _client
      .from('fundraisers')
      .stream(primaryKey: ['id'])
      .eq('foundation_id', foundationId)
      .map((rows) => rows.map(_parse).toList());

  @override
  Stream<Fundraiser?> watchFundraiser(String id) => _client
      .from('fundraisers')
      .stream(primaryKey: ['id'])
      .eq('id', id)
      .map((rows) => rows.isEmpty ? null : _parse(rows.single));

  @override
  Future<Fundraiser> updateCollectedAmount(
      AppSession session, String fundraiserId, int amount) async {
    final foundationId = session.foundationId;
    if (foundationId == null) {
      throw const AuthException('Foundation access required',
          code: 'permission_denied');
    }
    if (amount < 0 || amount > 1000000000) {
      throw ArgumentError.value(amount, 'amount', 'Invalid collected amount');
    }
    final row = await _client
        .from('fundraisers')
        .update({'collected_amount': amount})
        .eq('id', fundraiserId)
        .eq('foundation_id', foundationId)
        .select()
        .maybeSingle();
    if (row == null) {
      throw const AuthException('Fundraiser access required',
          code: 'permission_denied');
    }
    return _parse(row);
  }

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
      throw const AuthException('Foundation access required',
          code: 'permission_denied');
    }
    final paths = <String>[];
    for (final document in report.documents) {
      paths.add(await _upload('report-documents', session, document));
    }
    await _client.rpc('submit_fund_report', params: {
      'p_foundation_id': foundationId,
      'p_campaign_id': report.campaignId,
      'p_video_url': report.videoUrl,
      'p_spent_amount': report.spentAmount,
      'p_comment': report.comment,
      'p_documents': paths,
    });
  }

  @override
  Future<void> publish(AppSession session, FundraiserDraft draft) async {
    final foundationId = session.foundationId;
    if (foundationId == null) {
      throw const AuthException('Foundation access required',
          code: 'permission_denied');
    }
    final foundation = await _client
        .from('foundations')
        .select('name, status')
        .eq('id', foundationId)
        .maybeSingle();
    final name = foundation?['name'];
    if (foundation?['status'] != 'approved' ||
        name is! String ||
        name.isEmpty) {
      throw const AuthException('Foundation access required',
          code: 'permission_denied');
    }
    final budget =
        draft.budget.map((item) => '${item.title} · ${item.amount}').join('\n');
    final imagePath = draft.image == null
        ? null
        : await _upload('fundraiser-images', session, draft.image!);
    await _client.from('fundraisers').insert({
      'foundation_id': foundationId,
      'foundation_name': name,
      'title': draft.title,
      'beneficiary': draft.beneficiary,
      'target_amount': draft.target,
      'deadline': draft.deadline,
      'category_id': draft.categoryId,
      'budget': budget,
      if (imagePath != null) 'image_path': imagePath,
    });
  }

  Fundraiser _parse(Map<String, dynamic> data) {
    final name = data['foundation_name'] as String;
    final budgetText = data['budget'] as String;
    final budget = budgetText.split('\n').map((line) {
      final separator = line.lastIndexOf(' · ');
      if (separator <= 0) {
        throw const FormatException('Invalid fundraiser budget');
      }
      return FundraiserBudgetItem(
        title: line.substring(0, separator),
        amount: int.parse(line.substring(separator + 3)),
      );
    }).toList();
    return Fundraiser(
      id: data['id'] as String,
      foundationId: data['foundation_id'] as String,
      categoryId: data['category_id'] as String,
      badge: 'СБОР',
      isUrgent: false,
      title: data['title'] as String,
      subtitle: data['beneficiary'] as String,
      imagePath: data['image_path'] == null
          ? ''
          : _client.storage
              .from('fundraiser-images')
              .getPublicUrl(data['image_path'] as String),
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
