import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Отметка «проверенный фонд»: одна иконка и подпись в зелёном на всех экранах.
class VerifiedLabel extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const VerifiedLabel(this.text,
      {super.key, this.style, this.maxLines, this.overflow});

  @override
  Widget build(BuildContext context) {
    final size = (style?.fontSize ?? 12) + 2;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.verified_outlined, size: size, color: AppColors.green),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, style: style, maxLines: maxLines, overflow: overflow),
        ),
      ],
    );
  }
}
