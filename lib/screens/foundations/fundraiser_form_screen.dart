import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/app_back_button.dart';

class FundraiserFormScreen extends StatefulWidget {
  const FundraiserFormScreen({super.key});

  @override
  State<FundraiserFormScreen> createState() => _FundraiserFormScreenState();
}

class _FundraiserFormScreenState extends State<FundraiserFormScreen> {
  final _titleController = TextEditingController();
  final _beneficiaryController = TextEditingController();
  final _targetController = TextEditingController();
  final _deadlineController = TextEditingController();
  final _itemControllers = <TextEditingController>[
    TextEditingController(),
  ];
  String _categoryId = 'other';
  bool _publishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _beneficiaryController.dispose();
    _targetController.dispose();
    _deadlineController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _itemControllers.add(TextEditingController());
    });
  }

  Future<void> _publish() async {
    if (_publishing) return;
    final targetText = _targetController.text.trim();
    final target = int.tryParse(
      targetText.replaceAll(' ', ''),
    );
    final title = _titleController.text.trim();
    final beneficiary = _beneficiaryController.text.trim();
    final deadline = _deadlineController.text.trim();
    final budget = <FundraiserBudgetItem>[];
    for (final controller in _itemControllers) {
      final item = controller.text.trim();
      final separator = item.lastIndexOf(' · ');
      final amount = separator < 0
          ? null
          : int.tryParse(item.substring(separator + 3).replaceAll(' ', ''));
      final itemTitle = separator < 0 ? '' : item.substring(0, separator).trim();
      if (itemTitle.isEmpty || itemTitle.length > 120 ||
          itemTitle.contains('·') || itemTitle.contains('\n') ||
          amount == null || amount <= 0 || amount > 1000000000) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Введите позиции сметы в формате «Название · сумма»'),
        ));
        return;
      }
      budget.add(FundraiserBudgetItem(title: itemTitle, amount: amount));
    }
    if (title.isEmpty || title.length > 120 ||
        beneficiary.isEmpty || beneficiary.length > 300 ||
        !RegExp(r'^[0-9 ]+$').hasMatch(targetText) ||
        target == null ||
        target <= 0 ||
        target > 1000000000 ||
        deadline.length > 100 ||
        budget.length > 20 ||
        budget.map((item) => '${item.title} · ${item.amount}').join('\n').length > 2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Проверьте название, получателя и сумму сбора')),
      );
      return;
    }
    setState(() => _publishing = true);
    try {
      final auth = context.read<AuthService>();
      final service = context.read<FundraiserService>();
      final session = await auth.watchSession().first;
      if (session?.foundationId == null) {
        throw const AuthException('Foundation access required', code: 'permission_denied');
      }
      await service.publish(
        session!,
        FundraiserDraft(
          title: title,
          beneficiary: beneficiary,
          target: target,
          deadline: deadline.isEmpty ? 'Без срока' : deadline,
          categoryId: _categoryId,
          budget: budget,
        ),
      );
      if (mounted) Navigator.of(context).pop(title);
    } on PostgrestException catch (error) {
      debugPrint('Fundraiser publication failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось опубликовать сбор. Проверьте доступ и соединение.'),
        ));
      }
    } on AuthException catch (error) {
      debugPrint('Fundraiser publication failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Не удалось опубликовать сбор. Проверьте доступ и соединение.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p8,
            AppSizes.p20,
            AppSizes.p12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 56,
                width: double.infinity,
                child: FilledButton(
                  onPressed: _publishing ? null : _publish,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    ),
                  ),
                  child: Text(
                    _publishing ? 'Публикуем…' : 'Опубликовать сбор',
                    style: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p6),
              Text(
                'Платёжная система пока не подключена.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmallSoft,
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p20,
            AppSizes.p12,
            AppSizes.p20,
            AppSizes.p24,
          ),
          children: [
            Row(
              children: [
                const AppBackButton(),
                const SizedBox(width: AppSizes.p12),
                Text('Новый сбор',
                    style: AppTextStyles.h1.copyWith(fontSize: 23)),
              ],
            ),
            const SizedBox(height: AppSizes.p16),
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border.all(
                  color: const Color(0xFFD6C5AA),
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 26),
                  SizedBox(height: AppSizes.p6),
                  Text('Загрузка фото пока недоступна'),
                  SizedBox(height: AppSizes.p2),
                  Text(
                    'Будет доступна после настройки хранилища',
                    style: TextStyle(color: AppColors.inkSoft, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.p16),
            _FormLabel(
              label: 'НАЗВАНИЕ',
              child: _InputField(controller: _titleController),
            ),
            _FormLabel(
              label: 'КОМУ ПОМОГАЕМ',
              child: _InputField(controller: _beneficiaryController),
            ),
            _FormLabel(
              label: 'КАТЕГОРИЯ',
              child: DropdownButtonFormField<String>(
                initialValue: _categoryId,
                items: [
                  for (final category in MockData.fundraiserCategories)
                    DropdownMenuItem(value: category.id, child: Text(category.title)),
                ],
                onChanged: _publishing
                    ? null
                    : (value) => setState(() => _categoryId = value!),
              ),
            ),
            _FormLabel(
              label: 'ЧТО КУПИМ',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.p12,
                  vertical: AppSizes.p4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.kit,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: Column(
                  children: [
                    for (var index = 0;
                        index < _itemControllers.length;
                        index++) ...[
                      if (index > 0)
                        const Divider(height: 1, color: Color(0xFFBFE4F6)),
                      TextField(
                        controller: _itemControllers[index],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Позиция · сумма',
                        ),
                        style: AppTextStyles.body,
                      ),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _publishing || _itemControllers.length >= 20
                            ? null
                            : _addItem,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.blue,
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Добавить позицию'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _FormLabel(
                    label: 'СУММА',
                    child: _InputField(
                      controller: _targetController,
                      suffixText: 'сом',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p10),
                Expanded(
                  child: _FormLabel(
                    label: 'СРОК',
                    child: _InputField(
                      controller: _deadlineController,
                      hintText: 'Без срока',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;
  final Widget child;

  const _FormLabel({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.p12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.p6),
          child,
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? suffixText;
  final TextInputType? keyboardType;

  const _InputField({
    required this.controller,
    this.hintText,
    this.suffixText,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.card,
        hintText: hintText,
        suffixText: suffixText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p14,
          vertical: AppSizes.p12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          borderSide: BorderSide.none,
        ),
      ),
      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
