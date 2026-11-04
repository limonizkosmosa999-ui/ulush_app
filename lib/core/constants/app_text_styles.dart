import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Типографика приложения на основе шрифта Plus Jakarta Sans.
///
/// Централизованные стили текста предотвращают дублирование и
/// поддерживают единый визуальный ритм на всех экранах.
abstract final class AppTextStyles {
  /// Логотип и акцентные надписи бренда.
  static TextStyle get logo => GoogleFonts.plusJakartaSans(
        fontSize: 22.0,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
        letterSpacing: -0.5,
      );

  /// Основные заголовки экранов (H1).
  static TextStyle get h1 => GoogleFonts.plusJakartaSans(
        fontSize: 20.0,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        letterSpacing: -0.3,
      );

  /// Заголовки секций и крупных карточек (H2).
  static TextStyle get h2 => GoogleFonts.plusJakartaSans(
        fontSize: 17.0,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        letterSpacing: -0.2,
      );

  /// Названия элементов списка и подкатегорий (H3).
  static TextStyle get h3 => GoogleFonts.plusJakartaSans(
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      );

  /// Стандартный основной текст описаний.
  static TextStyle get body => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
        height: 1.35,
      );

  /// Мягкий второстепенный текст описаний.
  static TextStyle get bodySoft => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        color: AppColors.inkSoft,
        height: 1.35,
      );

  /// Компактный информационный текст.
  static TextStyle get bodySmall => GoogleFonts.plusJakartaSans(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      );

  /// Мелкий вторичный текст (время, метаданные).
  static TextStyle get bodySmallSoft => GoogleFonts.plusJakartaSans(
        fontSize: 12.0,
        fontWeight: FontWeight.w400,
        color: AppColors.inkSoft,
      );

  /// Верхнерегистровые подзаголовки секций (NEW, EARLIER, URGENT).
  static TextStyle get caption => GoogleFonts.plusJakartaSans(
        fontSize: 11.0,
        fontWeight: FontWeight.w700,
        color: AppColors.inkSoft,
        letterSpacing: 0.8,
      );

  /// Текст на кнопках действий.
  static TextStyle get button => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      );

  /// Текст внутри интерактивных чипов и пилюль.
  static TextStyle get chip => GoogleFonts.plusJakartaSans(
        fontSize: 13.0,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      );

  /// Жирное отображение стоимости в KGS.
  static TextStyle get price => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      );
}
