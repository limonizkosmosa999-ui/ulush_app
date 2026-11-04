import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/fundraiser.dart';
import '../../shared/widgets/app_back_button.dart';
import 'payment_success_screen.dart';

enum _PaymentMethod {
  bankCard,
  mbank,
  oMoney,
  optima,
}

class PaymentScreen extends StatefulWidget {
  final Fundraiser fundraiser;
  final int amount;

  const PaymentScreen({
    super.key,
    required this.fundraiser,
    required this.amount,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  _PaymentMethod _selectedMethod = _PaymentMethod.bankCard;
  bool _coverCommission = true;

  int get _commission {
    if (!_coverCommission || _selectedMethod != _PaymentMethod.bankCard) {
      return 0;
    }
    return (widget.amount * 0.03).ceil();
  }

  int get _total => widget.amount + _commission;

  @override
  Widget build(BuildContext context) {
    final fundraiser = widget.fundraiser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.p20,
                  AppSizes.p8,
                  AppSizes.p20,
                  AppSizes.p12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AppBackButton(),
                        const SizedBox(width: AppSizes.p14),
                        Text(
                          'Оплата',
                          style: AppTextStyles.h1.copyWith(
                            fontSize: 26.0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.p20),
                    Text(
                      'Ваш вклад · ${fundraiser.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p4),
                    Text(
                      '${_formatAmount(widget.amount)} сом',
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 48.0,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p16),
                    Text(
                      'СПОСОБ ОПЛАТЫ',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 12.0,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSizes.p8),
                    for (final method in _PaymentMethod.values) ...[
                      _PaymentMethodTile(
                        method: method,
                        selected: _selectedMethod == method,
                        onTap: () => setState(() => _selectedMethod = method),
                      ),
                      if (method != _PaymentMethod.values.last)
                        const SizedBox(height: AppSizes.p8),
                    ],
                    const SizedBox(height: AppSizes.p14),
                    _CommissionTile(
                      amount: widget.amount,
                      commission: _commission,
                      total: _total,
                      selected: _coverCommission,
                      enabled: _selectedMethod == _PaymentMethod.bankCard,
                      onTap: _selectedMethod != _PaymentMethod.bankCard
                          ? null
                          : () => setState(
                                () => _coverCommission = !_coverCommission,
                              ),
                    ),
                    const SizedBox(height: AppSizes.p16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSizes.p14),
                      decoration: BoxDecoration(
                        color: AppColors.kit,
                        borderRadius:
                            BorderRadius.circular(AppSizes.cardRadius),
                      ),
                      child: Text(
                        'Деньги получит фонд «${fundraiser.foundationName}» '
                        'после закрытия сбора. Вам придут чек и пуш, когда '
                        'будет готов видеоотчёт.',
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13.0,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
                width: double.infinity,
                height: 54.0,
                child: FilledButton(
                  onPressed: _completePayment,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.smallRadius + 4),
                    ),
                  ),
                  child: Text(
                    'Оплатить ${_formatAmount(_total)} сом',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.p8),
              SizedBox(
                width: double.infinity,
                height: 48.0,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.card,
                    foregroundColor: AppColors.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.smallRadius + 4),
                    ),
                  ),
                  child: Text(
                    'Отмена',
                    style: AppTextStyles.h3.copyWith(fontSize: 15.0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _completePayment() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PaymentSuccessScreen(
          fundraiser: widget.fundraiser,
          amount: _total,
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final _PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, mark) = switch (method) {
      _PaymentMethod.bankCard => (
          'Банковская карта',
          'Visa · Mastercard · Элкарт',
          const Icon(Icons.credit_card_outlined, size: 25.0),
        ),
      _PaymentMethod.mbank => (
          'MBank',
          null,
          const _PaymentMark(text: 'M'),
        ),
      _PaymentMethod.oMoney => (
          'О!Деньги',
          null,
          const _PaymentMark(text: 'O!'),
        ),
      _PaymentMethod.optima => (
          'Optima Bank',
          null,
          const _PaymentMark(text: 'Op'),
        ),
    };

    return Material(
      color: selected ? AppColors.kit : AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Container(
          constraints:
              BoxConstraints(minHeight: subtitle == null ? 56.0 : 70.0),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.p14,
            vertical: AppSizes.p8,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.blue : Colors.transparent,
              width: 2.0,
            ),
            borderRadius: BorderRadius.circular(AppSizes.cardRadius),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 32.0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: mark,
                ),
              ),
              const SizedBox(width: AppSizes.p10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.h3.copyWith(fontSize: 15.0),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmallSoft.copyWith(
                          fontSize: 12.0,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              if (selected)
                const CircleAvatar(
                  radius: 13.0,
                  backgroundColor: AppColors.blue,
                  child: Icon(
                    Icons.check_rounded,
                    color: AppColors.white,
                    size: 18.0,
                  ),
                )
              else
                Container(
                  width: 26.0,
                  height: 26.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: const Color(0xFFCAB9A2), width: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentMark extends StatelessWidget {
  final String text;

  const _PaymentMark({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28.0,
      height: 28.0,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(7.0),
      ),
      child: Text(
        text,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CommissionTile extends StatelessWidget {
  final int amount;
  final int commission;
  final int total;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  const _CommissionTile({
    required this.amount,
    required this.commission,
    required this.total,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.p14),
          child: Row(
            children: [
              Container(
                width: 26.0,
                height: 26.0,
                decoration: BoxDecoration(
                  color: selected && enabled
                      ? AppColors.green
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(7.0),
                  border: selected && enabled
                      ? null
                      : Border.all(color: AppColors.line),
                ),
                child: selected && enabled
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.white,
                        size: 19.0,
                      )
                    : null,
              ),
              const SizedBox(width: AppSizes.p12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Покрыть комиссию банка',
                      style: AppTextStyles.h3.copyWith(fontSize: 14.0),
                    ),
                    Text(
                      enabled
                          ? '+${_formatAmount(commission)} сом, чтобы фонд '
                              'получил все ${_formatAmount(amount)}'
                          : 'Без комиссии для этого способа оплаты',
                      style: AppTextStyles.bodySmallSoft.copyWith(
                        fontSize: 12.0,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.p8),
              Text(
                '${_formatAmount(total)} сом',
                style: AppTextStyles.h3.copyWith(fontSize: 14.0),
              ),
            ],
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
