import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/fundraiser.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final Fundraiser fundraiser;
  final int amount;

  const PaymentSuccessScreen({
    super.key,
    required this.fundraiser,
    required this.amount,
  });

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  bool _pushEnabled = false;

  @override
  Widget build(BuildContext context) {
    final fundraiser = widget.fundraiser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p24,
            AppSizes.p24,
            AppSizes.p24,
            AppSizes.p20,
          ),
          child: Column(
            children: [
              SizedBox(height: MediaQuery.sizeOf(context).height * 0.08),
              const CircleAvatar(
                radius: 52.0,
                backgroundColor: AppColors.green,
                child: Icon(
                  Icons.check_rounded,
                  size: 52.0,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: AppSizes.p20),
              Text(
                'Оплата прошла',
                textAlign: TextAlign.center,
                style: AppTextStyles.h1.copyWith(
                  fontSize: 28.0,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSizes.p12),
              Text(
                'Спасибо! Когда сбор закроется, фонд '
                '«${fundraiser.foundationName}» закупит необходимое и снимет '
                'видео. Мы пришлём вам пуш.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySoft.copyWith(fontSize: 16.0),
              ),
              const SizedBox(height: AppSizes.p24),
              _ReceiptCard(
                fundraiser: fundraiser,
                amount: widget.amount,
                onDownload: _copyReceipt,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.p24,
            AppSizes.p8,
            AppSizes.p24,
            AppSizes.p16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 54.0,
                child: FilledButton(
                  onPressed: _enableVideoReportNotifications,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.smallRadius + 4),
                    ),
                  ),
                  child: Text(
                    _pushEnabled
                        ? 'Пуш о видеоотчёте включён'
                        : 'Включить пуш о видеоотчёте',
                    style: AppTextStyles.button.copyWith(
                      fontSize: 15.0,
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
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.card,
                    foregroundColor: AppColors.ink,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.smallRadius + 4),
                    ),
                  ),
                  child: Text(
                    'К сборам',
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

  Future<void> _copyReceipt() async {
    await Clipboard.setData(
      ClipboardData(
        text: 'Чек Ulush\n'
            'Сбор: ${widget.fundraiser.title}\n'
            'Фонд: ${widget.fundraiser.foundationName}\n'
            'Сумма: ${_formatAmount(widget.amount)} сом',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Данные чека скопированы')));
  }

  void _enableVideoReportNotifications() {
    setState(() => _pushEnabled = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Напомним, когда появится видеоотчёт фонда'),
        ),
      );
  }
}

class _ReceiptCard extends StatelessWidget {
  final Fundraiser fundraiser;
  final int amount;
  final VoidCallback onDownload;

  const _ReceiptCard({
    required this.fundraiser,
    required this.amount,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius + 2),
      ),
      child: Column(
        children: [
          _ReceiptRow(
            title: 'Сбор',
            value: fundraiser.title,
          ),
          const Divider(height: 1.0, color: AppColors.line),
          _ReceiptRow(
            title: 'Сумма',
            value: '${_formatAmount(amount)} сом',
          ),
          const Divider(height: 1.0, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Чек',
                    style: AppTextStyles.h3.copyWith(fontSize: 14.0),
                  ),
                ),
                TextButton(
                  onPressed: onDownload,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.blue,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Скачать',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.blue,
                      fontSize: 14.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String title;
  final String value;

  const _ReceiptRow({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
      child: Row(
        children: [
          Text(
            title,
            style: AppTextStyles.h3.copyWith(fontSize: 14.0),
          ),
          const SizedBox(width: AppSizes.p12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.h3.copyWith(fontSize: 14.0),
            ),
          ),
        ],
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
