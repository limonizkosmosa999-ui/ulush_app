/// Позиция сметы, опубликованной фондом для сбора.
class FundraiserBudgetItem {
  final String title;
  final int amount;

  const FundraiserBudgetItem({
    required this.title,
    required this.amount,
  });
}

/// Данные сбора, созданного благотворительным фондом.
class Fundraiser {
  final String id;
  final String? foundationId;
  final String categoryId;
  final String badge;
  final bool isUrgent;
  final String title;
  final String subtitle;
  final String imagePath;
  final int collectedAmount;
  final int targetAmount;
  final String foundationName;
  final String foundationInitial;
  final String deadline;
  final int donorCount;
  final int reportCount;
  final List<FundraiserBudgetItem> budget;
  final List<String> nextSteps;
  final bool isDemo;

  const Fundraiser({
    required this.id,
    this.foundationId,
    required this.categoryId,
    required this.badge,
    required this.isUrgent,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.collectedAmount,
    required this.targetAmount,
    required this.foundationName,
    required this.foundationInitial,
    required this.deadline,
    required this.donorCount,
    required this.reportCount,
    required this.budget,
    required this.nextSteps,
    this.isDemo = true,
  });

  double get progressRatio {
    if (targetAmount <= 0) return 0;
    return (collectedAmount / targetAmount).clamp(0.0, 1.0);
  }

  Fundraiser withCollectedAmount(int amount) => Fundraiser(
        id: id,
        foundationId: foundationId,
        categoryId: categoryId,
        badge: badge,
        isUrgent: isUrgent,
        title: title,
        subtitle: subtitle,
        imagePath: imagePath,
        collectedAmount: amount,
        targetAmount: targetAmount,
        foundationName: foundationName,
        foundationInitial: foundationInitial,
        deadline: deadline,
        donorCount: donorCount,
        reportCount: reportCount,
        budget: budget,
        nextSteps: nextSteps,
        isDemo: isDemo,
      );
}
