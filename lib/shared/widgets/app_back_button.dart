import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String tooltip;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.tooltip = 'Назад',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52.0,
      height: 52.0,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.ink,
          fixedSize: const Size(52.0, 52.0),
          padding: EdgeInsets.zero,
        ),
        icon: const Icon(
          Icons.chevron_left_rounded,
          size: 28.0,
        ),
      ),
    );
  }
}
