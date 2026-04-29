// lib/screens/news_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';
import 'analytics_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().loadArticles();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<NewsProvider>().loadMoreArticles();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: Consumer<NewsProvider>(
          builder: (context, provider, _) {
            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                // ── App Bar ────────────────────────────────────────────────
                SliverAppBar(
                  floating: true,
                  snap: true,
                  backgroundColor: AppTheme.primary,
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppTheme.highlight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.newspaper, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'SmartNews',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    // Connectivity indicator
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: provider.isOnline
                            ? AppTheme.positive.withOpacity(0.2)
                            : AppTheme.negative.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: provider.isOnline ? AppTheme.positive : AppTheme.negative,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            provider.isOnline ? Icons.wifi : Icons.wifi_off,
                            size: 14,
                            color: provider.isOnline ? AppTheme.positive : AppTheme.negative,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            provider.isOnline ? 'Online' : 'Offline',
                            style: TextStyle(
                              color: provider.isOnline ? AppTheme.positive : AppTheme.negative,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Analytics button
                    IconButton(
                      icon: const Icon(Icons.bar_chart, color: AppTheme.textPrimary),
                      onPressed: () {
                        provider.loadAnalytics();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                        );
                      },
                    ),
                  ],
                ),

                // ── Offline Banner ─────────────────────────────────────────
                if (provider.state == LoadingState.offline)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.neutral.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.neutral.withOpacity(0.5)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.cloud_off, color: AppTheme.neutral, size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'You\'re offline. Showing cached articles.',
                              style: TextStyle(color: AppTheme.neutral, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ── Section Header ─────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Top Headlines',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: provider.isLoading ? null : provider.refreshArticles,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Refresh'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.highlight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Article List ───────────────────────────────────────────
                if (provider.state == LoadingState.loading)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (_, __) => const ArticleCardSkeleton(),
                      childCount: 5,
                    ),
                  )
                else if (provider.state == LoadingState.error)
                  SliverToBoxAdapter(child: _buildError(provider))
                else if (provider.articles.isEmpty)
                    SliverToBoxAdapter(child: _buildEmpty())
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          if (index < provider.articles.length) {
                            final article = provider.articles[index];
                            return ArticleCard(
                              article: article,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ArticleDetailScreen(article: article),
                                ),
                              ),
                            );
                          }
                          return null;
                        },
                        childCount: provider.articles.length,
                      ),
                    ),

                // ── Load More Indicator ────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: provider.isLoadingMore
                        ? const Center(
                      child: CircularProgressIndicator(color: AppTheme.highlight),
                    )
                        : !provider.hasMore
                        ? const Center(
                      child: Text(
                        'You\'re all caught up!',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildError(NewsProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.negative, size: 64),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: provider.loadArticles,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, color: AppTheme.textSecondary, size: 64),
            SizedBox(height: 16),
            Text(
              'No articles available',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}