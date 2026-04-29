// lib/models/article.dart

class Article {
  final String id;
  final String title;
  final String description;
  final String content;
  final String urlToImage;
  final String sourceName;
  final String publishedAt;
  final String url;
  String sentiment; // 'positive', 'negative', 'neutral', 'unanalyzed'
  String summary;
  bool isAnalyzed;

  Article({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.urlToImage,
    required this.sourceName,
    required this.publishedAt,
    required this.url,
    this.sentiment = 'unanalyzed',
    this.summary = '',
    this.isAnalyzed = false,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['url'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? 'No description available.',
      content: json['content'] ?? json['description'] ?? 'No content available.',
      urlToImage: json['urlToImage'] ?? '',
      sourceName: json['source']?['name'] ?? 'Unknown Source',
      publishedAt: json['publishedAt'] ?? '',
      url: json['url'] ?? '',
      sentiment: json['sentiment'] ?? 'unanalyzed',
      summary: json['summary'] ?? '',
      isAnalyzed: json['isAnalyzed'] == 1 || json['isAnalyzed'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'urlToImage': urlToImage,
      'sourceName': sourceName,
      'publishedAt': publishedAt,
      'url': url,
      'sentiment': sentiment,
      'summary': summary,
      'isAnalyzed': isAnalyzed ? 1 : 0,
    };
  }

  // For SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'urlToImage': urlToImage,
      'sourceName': sourceName,
      'publishedAt': publishedAt,
      'url': url,
      'sentiment': sentiment,
      'summary': summary,
      'isAnalyzed': isAnalyzed ? 1 : 0,
    };
  }

  factory Article.fromMap(Map<String, dynamic> map) {
    return Article(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      content: map['content'] ?? '',
      urlToImage: map['urlToImage'] ?? '',
      sourceName: map['sourceName'] ?? '',
      publishedAt: map['publishedAt'] ?? '',
      url: map['url'] ?? '',
      sentiment: map['sentiment'] ?? 'unanalyzed',
      summary: map['summary'] ?? '',
      isAnalyzed: map['isAnalyzed'] == 1,
    );
  }

  Article copyWith({
    String? sentiment,
    String? summary,
    bool? isAnalyzed,
  }) {
    return Article(
      id: id,
      title: title,
      description: description,
      content: content,
      urlToImage: urlToImage,
      sourceName: sourceName,
      publishedAt: publishedAt,
      url: url,
      sentiment: sentiment ?? this.sentiment,
      summary: summary ?? this.summary,
      isAnalyzed: isAnalyzed ?? this.isAnalyzed,
    );
  }
}