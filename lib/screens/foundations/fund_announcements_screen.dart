import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';

class FundAnnouncementsScreen extends StatefulWidget {
  const FundAnnouncementsScreen({super.key});

  @override
  State<FundAnnouncementsScreen> createState() =>
      _FundAnnouncementsScreenState();
}

class _FundAnnouncementsScreenState extends State<FundAnnouncementsScreen> {
  final _message = TextEditingController();
  Stream<AppSession?>? _session;
  Stream<List<Fundraiser>>? _campaigns;
  String? _foundationId;
  String? _campaignId;
  bool _sending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session ??= context.read<AuthService>().watchSession();
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit(AppSession session) async {
    final text = _message.text.trim();
    if (text.isEmpty || text.length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Введите объявление длиной от 1 до 2000 символов.'),
      ));
      return;
    }
    final campaignId = _campaignId;
    setState(() => _sending = true);
    try {
      await context
          .read<FundraiserService>()
          .createAnnouncement(session, text, campaignId);
      if (!mounted) return;
      _message.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(campaignId == null
            ? 'Объявление опубликовано для всех пользователей.'
            : 'Черновик сохранён. Рассылка участникам пока недоступна.'),
      ));
    } on Exception catch (error) {
      debugPrint('Announcement creation failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось сохранить объявление. Проверьте доступ и соединение.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: AdaptiveContainer(
            maxWidth: 720,
            child: StreamBuilder<AppSession?>(
              stream: _session,
              builder: (context, session) {
                if (session.hasError) {
                  return const Center(
                      child: Text('Не удалось проверить доступ фонда.'));
                }
                if (session.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final current = session.data;
                if (current?.foundationId == null) {
                  _foundationId = null;
                  _campaignId = null;
                  _campaigns = null;
                  _message.clear();
                  return const Center(
                      child: Text('Доступ фонда не подтверждён.'));
                }
                return _content(current!);
              },
            ),
          ),
        ),
      );

  Widget _content(AppSession session) {
    if (_foundationId != session.foundationId) {
      _foundationId = session.foundationId;
      _campaignId = null;
      _message.clear();
      _campaigns = context
          .read<FundraiserService>()
          .watchFoundation(session.foundationId!);
    }
    return ListView(
      padding: const EdgeInsets.all(AppSizes.p20),
      children: [
        const Row(children: [
          AppBackButton(),
          SizedBox(width: AppSizes.p12),
          Expanded(
              child: Text('Объявления',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)))
        ]),
        const SizedBox(height: AppSizes.p20),
        StreamBuilder<List<Fundraiser>>(
          stream: _campaigns,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Не удалось загрузить сборы.');
            }
            if (!snapshot.hasData) return const CircularProgressIndicator();
            return DropdownButtonFormField<String?>(
              initialValue: _campaignId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Получатели'),
              items: [
                const DropdownMenuItem(
                    value: null, child: Text('Все пользователи')),
                for (final item in snapshot.data!)
                  DropdownMenuItem(
                      value: item.id,
                      child: Text(item.title, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: _sending
                  ? null
                  : (value) => setState(() => _campaignId = value),
            );
          },
        ),
        const SizedBox(height: AppSizes.p12),
        Text(_campaignId == null
            ? 'Объявление появится в уведомлениях всех зарегистрированных пользователей.'
            : 'Платежи ещё не подключены, поэтому участники неизвестны. Объявление сохранится как черновик и не будет отправлено.'),
        const SizedBox(height: AppSizes.p12),
        TextField(
          controller: _message,
          minLines: 3,
          maxLines: 6,
          maxLength: 2000,
          enabled: !_sending,
          decoration: const InputDecoration(
              labelText: 'Комментарий', border: OutlineInputBorder()),
        ),
        FilledButton(
          onPressed: _sending ? null : () => _submit(session),
          child: Text(_sending
              ? 'Сохраняем…'
              : _campaignId == null
                  ? 'Опубликовать'
                  : 'Сохранить черновик'),
        ),
        const SizedBox(height: AppSizes.p24),
        const Text('Мои объявления',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        _FoundationAnnouncements(
          key: ValueKey(session.foundationId),
          foundationId: session.foundationId!,
        ),
        const SizedBox(height: AppSizes.p20),
        const Text('ДЕМО: примеры объявлений',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const Text('Примеры не отправлены и не сохранены в Supabase.'),
        const Card(
          child: ListTile(
            title: Text('Спасибо за поддержку! Мы готовим помощь для детей.'),
            subtitle: Text('Для всех пользователей · пример'),
          ),
        ),
        const Card(
          child: ListTile(
            title: Text('По сбору продуктов: доставка немного задерживается.'),
            subtitle: Text('Новость сбора · пример'),
          ),
        ),
      ],
    );
  }
}

class _FoundationAnnouncements extends StatefulWidget {
  const _FoundationAnnouncements({super.key, required this.foundationId});
  final String foundationId;
  @override
  State<_FoundationAnnouncements> createState() =>
      _FoundationAnnouncementsState();
}

class _FoundationAnnouncementsState extends State<_FoundationAnnouncements> {
  Stream<List<FundAnnouncement>>? _stream;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= context
        .read<FundraiserService>()
        .watchFoundationAnnouncements(widget.foundationId);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<FundAnnouncement>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Text('Не удалось загрузить объявления.');
          }
          if (!snapshot.hasData) return const CircularProgressIndicator();
          if (snapshot.data!.isEmpty) return const Text('Объявлений пока нет.');
          return Column(children: [
            for (final item in snapshot.data!)
              ListTile(
                  title: Text(item.message),
                  subtitle: Text(item.status == 'draft'
                      ? 'Черновик · не отправлен'
                      : 'Опубликовано для всех')),
          ]);
        },
      );
}
