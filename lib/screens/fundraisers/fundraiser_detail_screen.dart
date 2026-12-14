import 'dart:async';
import '../../shared/widgets/verified_label.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/fundraiser_service.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/adaptive_container.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/app_network_or_asset_image.dart';
import 'payment_screen.dart';

class FundraiserDetailScreen extends StatefulWidget {
  final Fundraiser fundraiser;

  const FundraiserDetailScreen({
    super.key,
    required this.fundraiser,
  });

  @override
  State<FundraiserDetailScreen> createState() => _FundraiserDetailScreenState();
}

class _FundraiserDetailScreenState extends State<FundraiserDetailScreen> {
  static const List<int> _amountOptions = [100, 300, 500];

  int _amount = 300;
  bool _isCustomAmount = false;
  bool _savingCollectedAmount = false;
  bool _progressConnectionError = false;
  bool _accessConnectionError = false;
  late Fundraiser _fundraiser;
  AppSession? _session;
  StreamSubscription<Fundraiser?>? _fundraiserSubscription;
  StreamSubscription<AppSession?>? _sessionSubscription;

  @override
  void initState() {
    super.initState();
    _fundraiser = widget.fundraiser;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_fundraiser.isDemo && _fundraiserSubscription == null) {
      _sessionSubscription = context.read<AuthService>().watchSession().listen(
        (session) {
          if (mounted) {
            setState(() {
              _session = session;
              _accessConnectionError = false;
            });
          }
        },
        onError: (Object error, StackTrace stack) {
          debugPrint('Foundation access check failed: $error');
          if (mounted) {
            setState(() {
              _session = null;
              _accessConnectionError = true;
            });
          }
        },
      );
      _fundraiserSubscription = context
          .read<FundraiserService>()
          .watchFundraiser(_fundraiser.id)
          .listen((fundraiser) {
        if (!mounted) return;
        setState(() {
          if (fundraiser != null) _fundraiser = fundraiser;
          _progressConnectionError = fundraiser == null;
        });
      }, onError: (Object error, StackTrace stack) {
        debugPrint('Fundraiser updates failed: $error');
        if (mounted) setState(() => _progressConnectionError = true);
      });
    }
  }

  @override
  void dispose() {
    _fundraiserSubscription?.cancel();
    _sessionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fundraiser = _fundraiser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AdaptiveContainer(
          maxWidth: 720.0,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  AppSizes.p8,
                  AppSizes.p20,
                  AppSizes.p12,
                ),
                child: Row(
                  children: [
                    const AppBackButton(),
                    Expanded(
                      child: Text(
                        'Сбор',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2.copyWith(fontSize: 18.0),
                      ),
                    ),
                    SizedBox(
                      width: 40.0,
                      height: 40.0,
                      child: IconButton(
                        tooltip: 'Поделиться',
                        onPressed: _shareFundraiser,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.ink,
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.ios_share_rounded, size: 19.0),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.p20,
                    0,
                    AppSizes.p20,
                    AppSizes.p20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHero(fundraiser),
                      const SizedBox(height: AppSizes.p16),
                      if (fundraiser.isDemo) ...[
                        Text(
                          'Демонстрационный сбор',
                          style: AppTextStyles.bodySmallSoft,
                        ),
                        const SizedBox(height: AppSizes.p4),
                      ],
                      Text(
                        fundraiser.title,
                        style: AppTextStyles.h1.copyWith(
                          fontSize: 21.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSizes.p2),
                      Text(
                        fundraiser.subtitle,
                        style: AppTextStyles.bodySmallSoft,
                      ),
                      const SizedBox(height: AppSizes.p12),
                      _buildFoundationCard(fundraiser),
                      const SizedBox(height: AppSizes.p12),
                      _buildProgress(fundraiser),
                      if (!fundraiser.isDemo) ...[
                        const SizedBox(height: AppSizes.p8),
                        Text(
                          _progressConnectionError
                              ? 'Не удалось обновить данные сбора. Обновите страницу.'
                              : 'Сумму указывает фонд вручную; оплата пока не подключена.',
                          style: AppTextStyles.bodySmallSoft,
                        ),
                      ],
                      if (_accessConnectionError)
                        const Text(
                            'Не удалось проверить доступ фонда. Обновите страницу.')
                      else if (!fundraiser.isDemo &&
                          fundraiser.foundationId != null &&
                          _session?.foundationId == fundraiser.foundationId)
                        TextButton.icon(
                          onPressed: _savingCollectedAmount
                              ? null
                              : _editCollectedAmount,
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(_savingCollectedAmount
                              ? 'Сохраняем…'
                              : 'Изменить собранную сумму'),
                        ),
                      const SizedBox(height: AppSizes.p20),
                      Text(
                        'Что купит фонд',
                        style: AppTextStyles.h2.copyWith(fontSize: 17.0),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      _buildBudget(fundraiser),
                      const SizedBox(height: AppSizes.p20),
                      Text(
                        'Что будет дальше',
                        style: AppTextStyles.h2.copyWith(fontSize: 17.0),
                      ),
                      const SizedBox(height: AppSizes.p8),
                      _buildNextSteps(fundraiser),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AdaptiveContainer.bottomBar(
        maxWidth: 720.0,
        child: _buildDonationBar(),
      ),
    );
  }

  Future<void> _editCollectedAmount() async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) =>
          _CollectedAmountDialog(initialAmount: _fundraiser.collectedAmount),
    );
    if (amount == null || !mounted) return;
    setState(() => _savingCollectedAmount = true);
    try {
      final session = await context.read<AuthService>().watchSession().first;
      if (!mounted) return;
      if (session?.foundationId == null) {
        throw Exception('Foundation access required');
      }
      final updated =
          await context.read<FundraiserService>().updateCollectedAmount(
                session!,
                _fundraiser.id,
                amount,
              );
      if (!mounted) return;
      setState(() => _fundraiser = updated);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Собранная сумма обновлена')),
        );
    } on Exception catch (error) {
      debugPrint('Updating fundraiser progress failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
            content: Text(
                'Не удалось сохранить сумму. Проверьте доступ и соединение; обновите страницу перед повтором.'),
          ));
      }
    } finally {
      if (mounted) setState(() => _savingCollectedAmount = false);
    }
  }

  Widget _buildHero(Fundraiser fundraiser) {
    final isWide = AdaptiveContainer.isWide(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: SizedBox(
        height: isWide ? 220.0 : 160.0,
        width: double.infinity,
        child: AppNetworkOrAssetImage(
          imagePath: fundraiser.imagePath,
          fit: BoxFit.cover,
          fallbackIcon: Icons.volunteer_activism_outlined,
        ),
      ),
    );
  }

  Widget _buildFoundationCard(Fundraiser fundraiser) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p12,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.smallRadius + 4),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17.0,
            backgroundColor: AppColors.green,
            child: Text(
              fundraiser.foundationInitial,
              style: AppTextStyles.h3.copyWith(color: AppColors.white),
            ),
          ),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Фонд «${fundraiser.foundationName}»',
                  style: AppTextStyles.h3.copyWith(fontSize: 13.0),
                ),
                const SizedBox(height: AppSizes.p2),
                VerifiedLabel(
                  'Проверенный фонд · '
                  '${_formatReportCount(fundraiser.reportCount)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.green,
                    fontSize: 11.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(Fundraiser fundraiser) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.pillRadius),
          child: SizedBox(
            height: 9.0,
            child: LinearProgressIndicator(
              value: fundraiser.progressRatio,
              backgroundColor: AppColors.line,
              color: AppColors.green,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.p8),
        Wrap(
          spacing: AppSizes.p8,
          runSpacing: AppSizes.p4,
          children: [
            Text(
              'Собрано ${_formatAmount(fundraiser.collectedAmount)} сом',
              style: AppTextStyles.h3.copyWith(fontSize: 13.0),
            ),
            Text(
              'из ${_formatAmount(fundraiser.targetAmount)} · '
              '${fundraiser.donorCount} человек',
              style: AppTextStyles.bodySmallSoft.copyWith(fontSize: 11.0),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBudget(Fundraiser fundraiser) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.p12,
        vertical: AppSizes.p4,
      ),
      decoration: BoxDecoration(
        color: AppColors.greenTint,
        borderRadius: BorderRadius.circular(AppSizes.smallRadius + 4),
      ),
      child: Column(
        children: [
          for (var index = 0; index < fundraiser.budget.length; index++) ...[
            if (index > 0) const Divider(height: 1.0, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      fundraiser.budget[index].title,
                      style: AppTextStyles.body.copyWith(fontSize: 13.0),
                    ),
                  ),
                  const SizedBox(width: AppSizes.p8),
                  Text(
                    _formatAmount(fundraiser.budget[index].amount),
                    style: AppTextStyles.h3.copyWith(fontSize: 13.0),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNextSteps(Fundraiser fundraiser) {
    return Column(
      children: [
        for (var index = 0; index < fundraiser.nextSteps.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.p8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13.0,
                  backgroundColor:
                      index == 0 ? AppColors.green : AppColors.card,
                  child: Text(
                    '${index + 1}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: index == 0 ? AppColors.white : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.p12),
                Expanded(
                  child: Text(
                    fundraiser.nextSteps[index],
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12.5,
                      color: index == 0 ? AppColors.ink : AppColors.inkSoft,
                      fontWeight:
                          index == 0 ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDonationBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.p16,
          AppSizes.p8,
          AppSizes.p16,
          AppSizes.p12,
        ),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (var index = 0; index < _amountOptions.length; index++) ...[
                  if (index > 0) const SizedBox(width: AppSizes.p8),
                  Expanded(
                    child: _AmountOption(
                      label: '${_amountOptions[index]}',
                      selected:
                          !_isCustomAmount && _amount == _amountOptions[index],
                      onTap: () => setState(() {
                        _amount = _amountOptions[index];
                        _isCustomAmount = false;
                      }),
                    ),
                  ),
                ],
                const SizedBox(width: AppSizes.p8),
                Expanded(
                  child: _AmountOption(
                    label: 'Своя',
                    selected: _isCustomAmount,
                    onTap: _selectCustomAmount,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.p8),
            SizedBox(
              width: double.infinity,
              height: 46.0,
              child: FilledButton(
                onPressed: _openPayment,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppSizes.smallRadius + 4),
                  ),
                ),
                child: Text(
                  'Помочь ${_formatAmount(_amount)} сом',
                  style: AppTextStyles.button.copyWith(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectCustomAmount() async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => const _CustomAmountDialog(),
    );

    if (amount != null && mounted) {
      setState(() {
        _amount = amount;
        _isCustomAmount = true;
      });
    }
  }

  Future<void> _shareFundraiser() async {
    await Clipboard.setData(ClipboardData(text: widget.fundraiser.title));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Название сбора скопировано')),
      );
  }

  void _openPayment() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaymentScreen(
          fundraiser: _fundraiser,
          amount: _amount,
        ),
      ),
    );
  }
}

class _CollectedAmountDialog extends StatefulWidget {
  const _CollectedAmountDialog({required this.initialAmount});
  final int initialAmount;

  @override
  State<_CollectedAmountDialog> createState() => _CollectedAmountDialogState();
}

class _CollectedAmountDialogState extends State<_CollectedAmountDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialAmount}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Собранная сумма'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Укажите общую сумму, уже поступившую фонду, а не новое поступление.'),
            TextField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(suffixText: 'сом', errorText: _error),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена')),
          FilledButton(
            onPressed: () {
              final amount = int.tryParse(_controller.text);
              if (amount == null || amount < 0 || amount > 1000000000) {
                setState(
                    () => _error = 'Введите сумму от 0 до 1 000 000 000 сом');
                return;
              }
              Navigator.pop(context, amount);
            },
            child: const Text('Сохранить'),
          ),
        ],
      );
}

class _CustomAmountDialog extends StatefulWidget {
  const _CustomAmountDialog();

  @override
  State<_CustomAmountDialog> createState() => _CustomAmountDialogState();
}

class _CustomAmountDialogState extends State<_CustomAmountDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _validationError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Своя сумма'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) {
          if (_validationError != null) {
            setState(() => _validationError = null);
          }
        },
        decoration: const InputDecoration(
          hintText: 'Сумма в сомах',
          suffixText: 'сом',
        ).copyWith(errorText: _validationError),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () {
            final amount = int.tryParse(_controller.text);
            if (amount != null && amount > 0) {
              Navigator.pop(context, amount);
            } else {
              setState(() {
                _validationError = 'Введите сумму больше нуля';
              });
            }
          },
          child: const Text('Выбрать'),
        ),
      ],
    );
  }
}

class _AmountOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AmountOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenTint,
      borderRadius: BorderRadius.circular(AppSizes.smallRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.smallRadius),
        child: Container(
          alignment: Alignment.center,
          height: 36.0,
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.green : Colors.transparent,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(AppSizes.smallRadius),
          ),
          child: Text(
            label,
            style: AppTextStyles.h3.copyWith(fontSize: 13.0),
          ),
        ),
      ),
    );
  }
}

String _formatAmount(int amount) {
  final digits = amount.toString();
  final formatted = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      formatted.write(' ');
    }
    formatted.write(digits[index]);
  }
  return formatted.toString();
}

String _formatReportCount(int count) {
  final lastTwoDigits = count % 100;
  final lastDigit = count % 10;

  if (lastTwoDigits >= 11 && lastTwoDigits <= 14) {
    return '$count отчётов';
  }
  if (lastDigit == 1) {
    return '$count отчёт';
  }
  if (lastDigit >= 2 && lastDigit <= 4) {
    return '$count отчёта';
  }
  return '$count отчётов';
}
