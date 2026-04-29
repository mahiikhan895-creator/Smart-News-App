// lib/providers/news_provider.dart

import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../models/analytics.dart';
import '../services/news_api_service.dart';
import '../services/database_service.dart';
import '../services/connectivity_service.dart';
import '../services/sentiment_service.dart';
import '../services/summarization_service.dart';

enum LoadingState { idle, loading, loadingMore, error, offline }

class NewsProvider extends ChangeNotifier {
  final NewsApiService _apiService = NewsApiService();
  final DatabaseService _dbService = DatabaseService();
  final ConnectivityService _connectivityService = ConnectivityService();
  final SentimentService _sentimentService = SentimentService();
  final SummarizationService _summarizationService = SummarizationService();

  List<Article> _articles = [];
  LoadingState _state = LoadingState.idle;
  String _errorMessage = '';
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isOnline = true;
  AnalyticsData? _analytics;

  // ── Getters ────────────────────────────────────────────────────────────────
  List<Article> get articles => _articles;
  LoadingState get state => _state;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isOnline => _isOnline;
  AnalyticsData? get analytics => _analytics;
  bool get isLoading => _state == LoadingState.loading;
  bool get isLoadingMore => _state == LoadingState.loadingMore;

  NewsProvider() {
    _listenConnectivity();
  }

  void _listenConnectivity() {
    _connectivityService.onConnectivityChanged.listen((connected) {
      final wasOffline = !_isOnline;
      _isOnline = connected;
      notifyListeners();
      // Auto-refresh when coming back online
      if (wasOffline && connected) {
        refreshArticles();
      }
    });
  }

  // ── Load initial articles ──────────────────────────────────────────────────
  Future<void> loadArticles() async {
    if (_state == LoadingState.loading) return;

    _state = LoadingState.loading;
    _currentPage = 1;
    _hasMore = true;
    _errorMessage = '';
    notifyListeners();

    _isOnline = await _connectivityService.isConnected();

    try {
      if (_isOnline) {
        final fetched = await _apiService.fetchTopHeadlines(page: 1);
        await _dbService.cacheArticles(fetched);
        _articles = fetched;
        _hasMore = fetched.length >= 10;
      } else {
        _articles = await _dbService.getCachedArticles(page: 1);
        _state = LoadingState.offline;
        notifyListeners();
        return;
      }
    } catch (e) {
      // Fall back to cache on error
      _articles = await _dbService.getCachedArticles(page: 1);
      if (_articles.isEmpty) {
        _state = LoadingState.error;
        _errorMessage = 'Failed to load news. Please check your connection.';
        notifyListeners();
        return;
      }
      _state = LoadingState.offline;
      notifyListeners();
      return;
    }

    _state = LoadingState.idle;
    notifyListeners();
  }

  // ── Load more articles (pagination) ───────────────────────────────────────
  Future<void> loadMoreArticles() async {
    if (_state == LoadingState.loadingMore || !_hasMore) return;

    _state = LoadingState.loadingMore;
    notifyListeners();

    _currentPage++;

    try {
      List<Article> more;
      if (_isOnline) {
        more = await _apiService.fetchTopHeadlines(page: _currentPage);
        await _dbService.cacheArticles(more);
      } else {
        more = await _dbService.getCachedArticles(page: _currentPage);
      }

      if (more.isEmpty) {
        _hasMore = false;
      } else {
        _articles.addAll(more);
      }
    } catch (e) {
      final cached = await _dbService.getCachedArticles(page: _currentPage);
      if (cached.isEmpty) {
        _hasMore = false;
      } else {
        _articles.addAll(cached);
      }
    }

    _state = LoadingState.idle;
    notifyListeners();
  }

  // ── Refresh ────────────────────────────────────────────────────────────────
  Future<void> refreshArticles() async {
    _articles = [];
    await loadArticles();
  }

  // ── Analyze article (sentiment + summarization) ───────────────────────────
  Future<void> analyzeArticle(Article article) async {
    // Run local sentiment analysis
    final text = '${article.title} ${article.description} ${article.content}';
    final result = _sentimentService.analyze(text);

    // Get summary (mock or real API)
    String summary = '';
    try {
      summary = await _summarizationService.summarize(text, article.title);
    } catch (e) {
      summary = 'Unable to generate summary at this time.';
    }

    // Update in DB
    await _dbService.updateArticleAnalysis(
      id: article.id,
      sentiment: result.label,
      summary: summary,
    );

    // Update in local list
    final idx = _articles.indexWhere((a) => a.id == article.id);
    if (idx != -1) {
      _articles[idx] = article.copyWith(
        sentiment: result.label,
        summary: summary,
        isAnalyzed: true,
      );
    }

    // Refresh analytics
    await loadAnalytics();
    notifyListeners();
  }

  // ── Sentiment-only analysis (returns result without storing) ──────────────
  SentimentResult analyzeSentiment(String text) {
    return _sentimentService.analyze(text);
  }

  // ── Analytics ──────────────────────────────────────────────────────────────
  Future<void> loadAnalytics() async {
    _analytics = await _dbService.getAnalytics();
    notifyListeners();
  }

  @override
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }
}