// lib/models/analytics.dart

class AnalyticsData {
  final int totalArticles;
  final int positiveCount;
  final int negativeCount;
  final int neutralCount;
  final int unanalyzedCount;

  AnalyticsData({
    required this.totalArticles,
    required this.positiveCount,
    required this.negativeCount,
    required this.neutralCount,
    required this.unanalyzedCount,
  });

  double get positivePercent =>
      totalArticles > 0 ? (positiveCount / totalArticles) * 100 : 0;

  double get negativePercent =>
      totalArticles > 0 ? (negativeCount / totalArticles) * 100 : 0;

  double get neutralPercent =>
      totalArticles > 0 ? (neutralCount / totalArticles) * 100 : 0;

  int get analyzedCount => positiveCount + negativeCount + neutralCount;
}