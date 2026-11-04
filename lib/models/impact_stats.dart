/// Статистика личного вклада пользователя (My Impact).
class ImpactStats {
  /// Количество людей, которым помогли (например, 23).
  final int peopleHelped;

  /// Месяц начала подсчета (например, "March").
  final String sinceMonth;

  /// Общая сумма пожертвований в сомах (например, 12,450).
  final int donatedAmount;

  /// Количество доставленных наборов (например, 6).
  final int kitsDelivered;

  /// Количество просмотренных видео-отчетов (например, 5).
  final int videosWatched;

  /// Аватары подопечных для отображения пересекающихся кружков.
  final List<String> beneficiaryAvatars;

  const ImpactStats({
    required this.peopleHelped,
    required this.sinceMonth,
    required this.donatedAmount,
    required this.kitsDelivered,
    required this.videosWatched,
    required this.beneficiaryAvatars,
  });

  ImpactStats copyWith({
    int? peopleHelped,
    String? sinceMonth,
    int? donatedAmount,
    int? kitsDelivered,
    int? videosWatched,
    List<String>? beneficiaryAvatars,
  }) {
    return ImpactStats(
      peopleHelped: peopleHelped ?? this.peopleHelped,
      sinceMonth: sinceMonth ?? this.sinceMonth,
      donatedAmount: donatedAmount ?? this.donatedAmount,
      kitsDelivered: kitsDelivered ?? this.kitsDelivered,
      videosWatched: videosWatched ?? this.videosWatched,
      beneficiaryAvatars: beneficiaryAvatars ?? this.beneficiaryAvatars,
    );
  }
}
