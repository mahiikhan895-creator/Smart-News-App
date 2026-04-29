// lib/services/database_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/article.dart';
import '../models/analytics.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'smart_news.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE articles (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT,
            content TEXT,
            urlToImage TEXT,
            sourceName TEXT,
            publishedAt TEXT,
            url TEXT,
            sentiment TEXT DEFAULT 'unanalyzed',
            summary TEXT DEFAULT '',
            isAnalyzed INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  // Insert or update articles (cache from API)
  Future<void> cacheArticles(List<Article> articles) async {
    final db = await database;
    final batch = db.batch();

    for (final article in articles) {
      batch.insert(
        'articles',
        article.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // Get all cached articles
  Future<List<Article>> getCachedArticles({int page = 1, int pageSize = 10}) async {
    final db = await database;
    final offset = (page - 1) * pageSize;

    final maps = await db.query(
      'articles',
      orderBy: 'publishedAt DESC',
      limit: pageSize,
      offset: offset,
    );

    return maps.map((m) => Article.fromMap(m)).toList();
  }

  // Update article after analysis
  Future<void> updateArticleAnalysis({
    required String id,
    required String sentiment,
    required String summary,
  }) async {
    final db = await database;
    await db.update(
      'articles',
      {
        'sentiment': sentiment,
        'summary': summary,
        'isAnalyzed': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get article by id
  Future<Article?> getArticleById(String id) async {
    final db = await database;
    final maps = await db.query(
      'articles',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return Article.fromMap(maps.first);
  }

  // Get analytics data
  Future<AnalyticsData> getAnalytics() async {
    final db = await database;

    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM articles');
    final total = Sqflite.firstIntValue(totalResult) ?? 0;

    final positiveResult = await db.rawQuery(
        "SELECT COUNT(*) as count FROM articles WHERE sentiment = 'positive'");
    final positive = Sqflite.firstIntValue(positiveResult) ?? 0;

    final negativeResult = await db.rawQuery(
        "SELECT COUNT(*) as count FROM articles WHERE sentiment = 'negative'");
    final negative = Sqflite.firstIntValue(negativeResult) ?? 0;

    final neutralResult = await db.rawQuery(
        "SELECT COUNT(*) as count FROM articles WHERE sentiment = 'neutral'");
    final neutral = Sqflite.firstIntValue(neutralResult) ?? 0;

    return AnalyticsData(
      totalArticles: total,
      positiveCount: positive,
      negativeCount: negative,
      neutralCount: neutral,
      unanalyzedCount: total - positive - negative - neutral,
    );
  }

  // Clear all cached articles
  Future<void> clearCache() async {
    final db = await database;
    await db.delete('articles');
  }

  // Get total cached count
  Future<int> getCachedCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM articles');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}