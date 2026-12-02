import 'dart:async';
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

class FundAnnouncement {
  const FundAnnouncement({
    required this.id,
    required this.foundationName,
    required this.message,
    required this.createdAt,
    required this.status,
    this.campaignId,
    this.isRead = false,
  });
  final String id;
  final String foundationName;
  final String message;
  final DateTime createdAt;
  final String status;
  final String? campaignId;
  final bool isRead;
}

class PublicFoundation {
  const PublicFoundation({required this.id, required this.name});
  final String id;
  final String name;
}

abstract interface class FundraiserService {
  Stream<List<Fundraiser>> watchAll();
  Stream<List<PublicFoundation>> watchFoundations();
  Stream<List<Fundraiser>> watchFoundation(String foundationId);
  Stream<Fundraiser?> watchFundraiser(String id);
  Stream<List<FundReport>> watchReports(String foundationId);
  Future<Fundraiser> updateCollectedAmount(
      AppSession session, String fundraiserId, int amount);
  Stream<List<FundAnnouncement>> watchAnnouncements(String userId);
  Stream<List<FundAnnouncement>> watchFoundationAnnouncements(
      String foundationId);
  Future<void> createAnnouncement(
      AppSession session, String message, String? campaignId);
  Future<void> markAnnouncementsRead(String userId, List<String> ids);
  Future<Set<String>> loadFavorites(String userId);
  Future<void> setFavorite(String userId, String fundraiserId, bool favorite);
  Future<void> publish(AppSession session, FundraiserDraft draft);
  Future<void> submitReport(AppSession session, FundReport report);
}

class SupabaseFundraiserService implements FundraiserService {
  SupabaseFundraiserService(this._client);

  final SupabaseClient _client;
  static const _uuid = Uuid();

  @override
  Future<Set<String>> loadFavorites(String userId) async {
    final rows = await _client
        .from('favorite_fundraisers')
        .select('fundraiser_id')
        .eq('user_id', userId);
    return rows.map((row) => row['fundraiser_id'] as String).toSet();
  }

  @override
  Future<void> setFavorite(
      String userId, String fundraiserId, bool favorite) async {
    if (favorite) {
      await _client.from('favorite_fundraisers').upsert(
        {'user_id': userId, 'fundraiser_id': fundraiserId},
        onConflict: 'user_id,fundraiser_id',
        ignoreDuplicates: true,
      );
    } else {
      await _client
          .from('favorite_fundraisers')
          .delete()
          .eq('user_id', userId)
          .eq('fundraiser_id', fundraiserId);
    }
  }

  @override
  Stream<List<PublicFoundation>> watchFoundations() => _client
      .from('foundations')
      .stream(primaryKey: ['id'])
      .eq('status', 'approved')
      .map((rows) => rows
          .map((row) => PublicFoundation(
              id: row['id'] as String, name: row['name'] as String))
          .toList());

  FundAnnouncement _parseAnnouncement(Map<String, dynamic> row,
          {bool isRead = false}) =>
      FundAnnouncement(
        id: row['id'] as String,
        foundationName: row['foundation_name'] as String,
        message: row['message'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        status: row['status'] as String,
        campaignId: row['campaign_id'] as String?,
        isRead: isRead,
      );

  @override
  Stream<List<FundAnnouncement>> watchFoundationAnnouncements(
          String foundationId) =>
      _client
          .from('foundation_announcements')
          .stream(primaryKey: ['id'])
          .eq('foundation_id', foundationId)
          .order('created_at', ascending: false)
          .map((rows) => rows.map((row) => _parseAnnouncement(row)).toList());

  @override
  Stream<List<FundAnnouncement>> watchAnnouncements(String userId) =>
      Stream.multi((controller) {
        List<Map<String, dynamic>>? announcements;
        List<Map<String, dynamic>>? reads;
        void emit() {
          if (announcements == null || reads == null) return;
          final readIds = reads!.map((row) => row['announcement_id']).toSet();
          controller.add(announcements!
              .map((row) =>
                  _parseAnnouncement(row, isRead: readIds.contains(row['id'])))
              .toList());
        }

        final a = _client
            .from('foundation_announcements')
            .stream(primaryKey: ['id'])
            .eq('status', 'published')
            .order('created_at', ascending: false)
            .listen((rows) {
              announcements = rows;
              emit();
            }, onError: controller.addError);
        final r = _client
            .from('announcement_reads')
            .stream(primaryKey: ['user_id', 'announcement_id'])
            .eq('user_id', userId)
            .listen((rows) {
              reads = rows;
              emit();
            }, onError: controller.addError);
        controller.onCancel = () async {
          await a.cancel();
          await r.cancel();
        };
      });

  @override
  Future<void> markAnnouncementsRead(String userId, List<String> ids) async {
    if (ids.isEmpty) return;
    await _client.from('announcement_reads').upsert(
          ids.map((id) => {'user_id': userId, 'announcement_id': id}).toList(),
          onConflict: 'user_id,announcement_id',
          ignoreDuplicates: true,
        );
  }

  @override
  Future<void> createAnnouncement(
      AppSession session, String message, String? campaignId) async {
    final id = session.foundationId;
    if (id == null) {
      throw const AuthException('Foundation access required',
          code: 'permission_denied');
    }
    final foundation = await _client
        .from('foundations')
        .select('name, status')
        .eq('id', id)
        .maybeSingle();
    if (foundation == null || foundation['status'] != 'approved') {
      throw const AuthException('Foundation access required',
          code: 'permission_denied');
    }
    await _client.from('foundation_announcements').insert({
      'foundation_id': id,
      'foundation_name': foundation['name'],
      'campaign_id': campaignId,
      'message': message.trim(),
      'status': campaignId == null ? 'published' : 'draft',
    });
  }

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
