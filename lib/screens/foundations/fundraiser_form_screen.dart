import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/services/upload_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/mock_data.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/adaptive_container.dart';

class FundraiserFormScreen extends StatefulWidget {
  const FundraiserFormScreen({super.key});

  @override
  State<FundraiserFormScreen> createState() => _FundraiserFormScreenState();
}

class _FundraiserFormScreenState extends State<FundraiserFormScreen> {
  final _titleController = TextEditingController();
  final _beneficiaryController = TextEditingController();
  final _targetController = TextEditingController();
  DateTime? _deadline;
  final _itemControllers = <(TextEditingController, TextEditingController)>[
    (TextEditingController(), TextEditingController()),
  ];
  UploadFile? _image;
  String _categoryId = 'other';
  bool _publishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _beneficiaryController.dispose();
    _targetController.dispose();
    for (final (name, amount) in _itemControllers) {
      name.dispose();
      amount.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _itemControllers.add((TextEditingController(), TextEditingController()));
    });
  }

  Future<void> _selectImage() async {
    try {
      final files = await pickUploads(documents: false);
      if (files != null && mounted) setState(() => _image = files.single);
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on PlatformException catch (error) {
      debugPrint('Image selection failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Не удалось выбрать фото.')));
      }
    }
  }

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate:
          _deadline != null && !_deadline!.isBefore(today) ? _deadline : today,
      firstDate: today,
      lastDate: DateTime(today.year + 10, 12, 31),
      helpText: 'Выберите срок сбора',
    );
    if (selected != null && mounted) setState(() => _deadline = selected);
  }

  String get _deadlineText => _deadline == null
      ? 'Без срока'
      : '${_deadline!.day.toString().padLeft(2, '0')}.${_deadline!.month.toString().padLeft(2, '0')}.${_deadline!.year}';

  int get _budgetTotal => _itemControllers.fold(
      0,
      (total, item) =>
          total + (int.tryParse(item.$2.text.replaceAll(' ', '')) ?? 0));

  Future<void> _publish() async {
    if (_publishing) return;
    final targetText = _targetController.text.trim();
    final target = int.tryParse(
      targetText.replaceAll(' ', ''),
    );
    final title = _titleController.text.trim();
    final beneficiary = _beneficiaryController.text.trim();
    if (_deadline != null &&
        _deadline!.isBefore(DateUtils.dateOnly(DateTime.now()))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Выберите актуальную дату окончания сбора.'),
      ));
      return;
    }
    final budget = <FundraiserBudgetItem>[];
    for (final (name, price) in _itemControllers) {
      final itemTitle = name.text.trim();
      final amount = int.tryParse(price.text.replaceAll(' ', ''));
      if (itemTitle.isEmpty ||
          itemTitle.length > 120 ||
          itemTitle.contains('·') ||
          itemTitle.contains('\n') ||
          amount == null ||
          amount <= 0 ||
          amount > 1000000000) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Заполните название и сумму каждой позиции сметы.'),
        ));
        return;
      }
      budget.add(FundraiserBudgetItem(title: itemTitle, amount: amount));
    }
    if (title.isEmpty ||
        title.length > 120 ||
        beneficiary.isEmpty ||
        beneficiary.length > 300 ||
        !RegExp(r'^[0-9 ]+$').hasMatch(targetText) ||
        target == null ||
        target <= 0 ||
        target > 1000000000 ||
        budget.length > 20 ||
        budget
                .map((item) => '${item.title} · ${item.amount}')
                .join('\n')
                .length >
            2000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Проверьте название, получателя и сумму сбора')),
      );
      return;
    }
    setState(() => _publishing = true);
    try {
      final auth = context.read<AuthService>();
      final service = context.read<FundraiserService>();
      final session = await auth.watchSession().first;
      if (session?.foundationId == null) {
        throw const AuthException('Foundation access required',
            code: 'permission_denied');
      }
      await service.publish(
        session!,
        FundraiserDraft(
          title: title,
          beneficiary: beneficiary,
          target: target,
          deadline: _deadlineText,
          categoryId: _categoryId,
          budget: budget,
          image: _image,
        ),
      );
      if (mounted) Navigator.of(context).pop(title);
    } on PostgrestException catch (error) {
      debugPrint('Fundraiser publication failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось опубликовать сбор. Проверьте доступ и соединение.'),
        ));
      }
    } on StorageException catch (error) {
      debugPrint('Fundraiser image upload failed: ${error.statusCode}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось загрузить фото. Проверьте настройки хранилища и соединение.'),
        ));
      }
    } on AuthException catch (error) {
      debugPrint('Fundraiser publication failed: ${error.code}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Не удалось опубликовать сбор. Проверьте доступ и соединение.'),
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
        child: AdaptiveContainer.bottomBar(
          maxWidth: 720,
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
                        borderRadius:
                            BorderRadius.circular(AppSizes.cardRadius),
                      ),
                    ),
                    child: Text(
                      _publishing ? 'Публикуем…' : 'Опубликовать сбор',
                      style: AppTextStyles.button.copyWith(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.p8),
                Text(
                  'Платёжная система пока не подключена.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmallSoft,
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720,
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
                  Expanded(
                    child: Text('Новый сбор',
                        style: AppTextStyles.h1.copyWith(fontSize: 23)),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.p16),
              InkWell(
                onTap: _publishing ? null : _selectImage,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                child: Container(
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(
                      color: const Color(0xFFD6C5AA),
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate_outlined, size: 26),
                      const SizedBox(height: AppSizes.p8),
                      Text(
                          _image == null ? 'Добавить фото сбора' : _image!.name,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: AppSizes.p2),
                      const Text(
                        'JPG, PNG или WEBP · до 5 МБ',
                        style:
                            TextStyle(color: AppColors.inkSoft, fontSize: 12),
                      ),
                    ],
                  ),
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
                      DropdownMenuItem(
                          value: category.id, child: Text(category.title)),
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
                    color: AppColors.greenTint,
                    borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                  ),
                  child: Column(
                    children: [
                      for (var index = 0;
                          index < _itemControllers.length;
                          index++) ...[
                        if (index > 0)
                          const Divider(height: 1, color: AppColors.line),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _itemControllers[index].$1,
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Название товара'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _itemControllers[index].$2,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: 'Сумма',
                                    suffixText: 'сом'),
                              ),
                            ),
                          ],
                        ),
                      ],
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed:
                              _publishing || _itemControllers.length >= 20
                                  ? null
                                  : _addItem,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.green,
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Добавить позицию'),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text('Итого по товарам: $_budgetTotal сом',
                            style: AppTextStyles.h3),
                      ),
                      const SizedBox(height: AppSizes.p8),
                    ],
                  ),
                ),
              ),
              _FormLabel(
                label: 'СУММА СБОРА',
                child: _InputField(
                  controller: _targetController,
                  suffixText: 'сом',
                  keyboardType: TextInputType.number,
                ),
              ),
              _FormLabel(
                label: 'СРОК',
                child: Row(children: [
                  Expanded(
                      child: OutlinedButton.icon(
                    onPressed: _publishing ? null : _selectDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_deadlineText),
                  )),
                  if (_deadline != null)
                    IconButton(
                      tooltip: 'Убрать срок',
                      onPressed: _publishing
                          ? null
                          : () => setState(() => _deadline = null),
                      icon: const Icon(Icons.clear),
                    ),
                ]),
              ),
            ],
          ),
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
          const SizedBox(height: AppSizes.p8),
          child,
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String? suffixText;
  final TextInputType? keyboardType;

  const _InputField({
    required this.controller,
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
        suffixText: suffixText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.p16,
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
