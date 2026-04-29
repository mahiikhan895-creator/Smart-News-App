// lib/screens/article_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/article.dart';
import '../providers/news_provider.dart';
import '../services/sentiment_service.dart';
import '../theme/app_theme.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;
  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _isAnalyzing = false;
  SentimentResult? _sentimentResult;
  late Article _article;

  @override
  void initState() {
    super.initState();
    _article = widget.article;
  }

  Future<void> _analyze() async {
    setState(() => _isAnalyzing = true);

    final provider = context.read<NewsProvider>();
    await provider.analyzeArticle(_article);

    // Get updated article from provider
    final updated = provider.articles.firstWhere(
          (a) => a.id == _article.id,
      orElse: () => _article,
    );

    // Run local sentiment for UI display
    final text = '${_article.title} ${_article.description} ${_article.content}';
    final result = provider.analyzeSentiment(text);

    setState(() {
      _article = updated;
      _sentimentResult = result;
      _isAnalyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: CustomScrollView(
        slivers: [
          // ── Hero Image App Bar ───────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppTheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: _article.urlToImage.isNotEmpty
                  ? CachedNetworkImage(
                imageUrl: _article.urlToImage,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppTheme.accent),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.accent,
                  child: const Icon(Icons.image_not_supported,
                      color: AppTheme.textSecondary, size: 64),
                ),
              )
                  : Container(color: AppTheme.accent),
            ),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Source chip
                  Chip(
                    avatar: const Icon(Icons.source, size: 14, color: AppTheme.highlight),
                    label: Text(_article.sourceName),
                    backgroundColor: AppTheme.accent.withOpacity(0.5),
                    labelStyle: const TextStyle(
                        color: AppTheme.textPrimary, fontSize: 12),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    _article.title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Date
                  Text(
                    _formatDate(_article.publishedAt),
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // Full content
                  Text(
                    _article.content.isNotEmpty
                        ? _article.content
                        : _article.description,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 15,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Analyze Button ─────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isAnalyzing ? null : _analyze,
                      icon: _isAnalyzing
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.psychology),
                      label: Text(
                        _isAnalyzing ? 'Analyzing...' : 'Analyze Article',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.highlight,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Analysis Results ───────────────────────────────────
                  if (_article.isAnalyzed || _sentimentResult != null)
                    _buildAnalysisResults(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisResults() {
    final sentiment = _article.sentiment;
    final color = AppTheme.getSentimentColor(sentiment);
    final result = _sentimentResult;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Sentiment Card ───────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.analytics, color: color, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Sentiment Analysis',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withOpacity(0.6)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppTheme.getSentimentIcon(sentiment), color: color, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          sentiment.toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (result != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Score Breakdown',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 8),
                _scoreBar('Positive', result.positiveScore, AppTheme.positive),
                const SizedBox(height: 6),
                _scoreBar('Negative', result.negativeScore, AppTheme.negative),
                const SizedBox(height: 6),
                _scoreBar('Neutral', result.neutralScore, AppTheme.neutral),

                if (result.foundPositiveWords.isNotEmpty ||
                    result.foundNegativeWords.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (result.foundPositiveWords.isNotEmpty)
                    _wordList(
                        'Positive Signals', result.foundPositiveWords, AppTheme.positive),
                  if (result.foundNegativeWords.isNotEmpty)
                    _wordList(
                        'Negative Signals', result.foundNegativeWords, AppTheme.negative),
                ],
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Summary Card ─────────────────────────────────────────────────
        if (_article.summary.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppTheme.highlight.withOpacity(0.3), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppTheme.highlight, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'AI Summary',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _article.summary,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _scoreBar(String label, double value, Color color) {
    final pct = (value * 100).toStringAsFixed(1);
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              backgroundColor: AppTheme.accent.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$pct%',
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _wordList(String label, List<String> words, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ',
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(
              words.join(', '),
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}