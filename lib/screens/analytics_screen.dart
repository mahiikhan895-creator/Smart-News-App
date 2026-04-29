// lib/screens/analytics_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/news_provider.dart';
import '../models/analytics.dart';
import '../theme/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().loadAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.bar_chart, color: AppTheme.highlight, size: 22),
            SizedBox(width: 8),
            Text('Analytics Dashboard'),
          ],
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: Consumer<NewsProvider>(
        builder: (context, provider, _) {
          final analytics = provider.analytics;

          if (analytics == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.highlight),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Summary Stats Row ────────────────────────────────────
                _sectionTitle('Overview'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _statCard('Total\nArticles', analytics.totalArticles,
                        AppTheme.highlight, Icons.article),
                    const SizedBox(width: 12),
                    _statCard('Analyzed', analytics.analyzedCount,
                        AppTheme.accent.withBlue(200), Icons.analytics),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Sentiment Count Cards ────────────────────────────────
                _sectionTitle('Sentiment Breakdown'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _sentimentCard('Positive', analytics.positiveCount,
                        analytics.positivePercent, AppTheme.positive,
                        Icons.sentiment_very_satisfied),
                    const SizedBox(width: 8),
                    _sentimentCard('Negative', analytics.negativeCount,
                        analytics.negativePercent, AppTheme.negative,
                        Icons.sentiment_very_dissatisfied),
                    const SizedBox(width: 8),
                    _sentimentCard('Neutral', analytics.neutralCount,
                        analytics.neutralPercent, AppTheme.neutral,
                        Icons.sentiment_neutral),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Pie Chart ────────────────────────────────────────────
                if (analytics.analyzedCount > 0) ...[
                  _sectionTitle('Sentiment Distribution'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 220,
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback:
                                    (FlTouchEvent event, pieTouchResponse) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        pieTouchResponse == null ||
                                        pieTouchResponse.touchedSection ==
                                            null) {
                                      _touchedIndex = -1;
                                      return;
                                    }
                                    _touchedIndex = pieTouchResponse
                                        .touchedSection!.touchedSectionIndex;
                                  });
                                },
                              ),
                              sections: _buildPieSections(analytics),
                              centerSpaceRadius: 50,
                              sectionsSpace: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _pieLegend(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ── Bar Chart ────────────────────────────────────────────
                if (analytics.analyzedCount > 0) ...[
                  _sectionTitle('Article Count Comparison'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    height: 240,
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.3)),
                    ),
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (analytics.totalArticles + 1).toDouble(),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => AppTheme.accent,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final labels = [
                                'Total', 'Positive', 'Negative', 'Neutral'
                              ];
                              return BarTooltipItem(
                                '${labels[groupIndex]}: ${rod.toY.toInt()}',
                                const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const labels = [
                                  'Total', 'Pos', 'Neg', 'Neutral'
                                ];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    labels[value.toInt()],
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 11),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) => Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10),
                              ),
                            ),
                          ),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: AppTheme.accent.withOpacity(0.3),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: [
                          _bar(0, analytics.totalArticles.toDouble(),
                              AppTheme.highlight),
                          _bar(1, analytics.positiveCount.toDouble(),
                              AppTheme.positive),
                          _bar(2, analytics.negativeCount.toDouble(),
                              AppTheme.negative),
                          _bar(3, analytics.neutralCount.toDouble(),
                              AppTheme.neutral),
                        ],
                      ),
                    ),
                  ),
                ],

                // ── Unanalyzed note ──────────────────────────────────────
                if (analytics.unanalyzedCount > 0) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            color: AppTheme.textSecondary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${analytics.unanalyzedCount} articles not yet analyzed. '
                              'Tap "Analyze Article" on any article.',
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(AnalyticsData analytics) {
    final data = [
      (
      analytics.positiveCount.toDouble(),
      AppTheme.positive,
      'Positive',
      0
      ),
      (
      analytics.negativeCount.toDouble(),
      AppTheme.negative,
      'Negative',
      1
      ),
      (analytics.neutralCount.toDouble(), AppTheme.neutral, 'Neutral', 2),
    ].where((d) => d.$1 > 0).toList();

    return data.map((d) {
      final isTouched = _touchedIndex == d.$4;
      return PieChartSectionData(
        color: d.$2,
        value: d.$1,
        title: '${d.$1.toInt()}',
        radius: isTouched ? 80 : 65,
        titleStyle: const TextStyle(
            color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
        badgeWidget: isTouched
            ? Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: d.$2,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            d.$3,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700),
          ),
        )
            : null,
        badgePositionPercentageOffset: 1.3,
      );
    }).toList();
  }

  Widget _pieLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem('Positive', AppTheme.positive),
        const SizedBox(width: 20),
        _legendItem('Negative', AppTheme.negative),
        const SizedBox(width: 20),
        _legendItem('Neutral', AppTheme.neutral),
      ],
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 4),
        Text(label,
            style:
            const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 32,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 0,
            color: color.withOpacity(0.1),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _statCard(String label, int value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border:
          Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value.toString(),
                  style: TextStyle(
                      color: color,
                      fontSize: 26,
                      fontWeight: FontWeight.w800),
                ),
                Text(label,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sentimentCard(
      String label, int count, double percent, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              count.toString(),
              style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w800),
            ),
            Text(label,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 11)),
            Text(
              '${percent.toStringAsFixed(0)}%',
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}