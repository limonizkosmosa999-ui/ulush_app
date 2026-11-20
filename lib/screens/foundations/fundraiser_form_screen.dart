import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../shared/widgets/app_back_button.dart';

class FundraiserFormScreen extends StatefulWidget {
  const FundraiserFormScreen({super.key});

  @override
  State<FundraiserFormScreen> createState() => _FundraiserFormScreenState();
}

class _FundraiserFormScreenState extends State<FundraiserFormScreen> {
  final _titleController =
      TextEditingController(text: 'Продукты для детского дома №2');
  final _beneficiaryController =
      TextEditingController(text: 'Детский дом №2, Токмок · 24 ребёнка');
  final _targetController = TextEditingController(text: '20 000');
  final _deadlineController = TextEditingController(text: '7 ноября');
  final _itemControllers = <TextEditingController>[
    TextEditingController(text: 'Крупы и макароны · 6 200'),
    TextEditingController(text: 'Овощи и фрукты · 6 700'),
  ];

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

  void _publish() {
    final target = int.tryParse(
      _targetController.text.replaceAll(RegExp(r'\D'), ''),
    );
    if (_titleController.text.trim().isEmpty ||
        _beneficiaryController.text.trim().isEmpty ||
        target == null ||
        target <= 0 ||
        _deadlineController.text.trim().isEmpty ||
        _itemControllers.any((item) => item.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля сбора')),
      );
      return;
    }
    Navigator.of(context).pop(_titleController.text.trim());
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
                  onPressed: _publish,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                    ),
                  ),
                  child: Text(
                    'Опубликовать сбор',
                    style: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p6),
              Text(
                'После закупки загрузите видео или чек — пуш получат все доноры.',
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
                  Text('Добавить фото'),
                  SizedBox(height: AppSizes.p2),
                  Text(
                    'Детдом, дети или то, что нужно купить',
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
                        onPressed: _addItem,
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
            const SizedBox(height: AppSizes.p8),
            Container(
              padding: const EdgeInsets.all(AppSizes.p14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.cardRadius),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_outlined),
                  const SizedBox(width: AppSizes.p10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Счёт для выплаты', style: AppTextStyles.h3),
                        Text(
                          '✓ Фонд «Умут» ····4821',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
