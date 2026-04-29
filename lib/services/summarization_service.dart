// lib/services/summarization_service.dart
// Uses mock AI response — swap _callRealApi() for production

import 'dart:async';

class SummarizationService {
  // Set to true to use mock, false to call a real AI API
  static const bool _useMock = true;

  /// Returns a summary string for the given article text.
  Future<String> summarize(String articleText, String title) async {
    if (_useMock) {
      return await _mockSummarize(articleText, title);
    } else {
      return await _callRealApi(articleText, title);
    }
  }

  // ── Mock summarization (extractive approach) ──────────────────────────────────
  Future<String> _mockSummarize(String text, String title) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 800));

    final sentences = _splitIntoSentences(text);
    if (sentences.isEmpty) return 'No content available to summarize.';

    // Score each sentence by keyword density & position
    final scores = _scoreSentences(sentences);

    // Pick top 2-3 sentences
    final indexed = List.generate(sentences.length, (i) => i);
    indexed.sort((a, b) => scores[b].compareTo(scores[a]));

    final topCount = sentences.length > 3 ? 3 : sentences.length;
    final selected = indexed.take(topCount).toList()..sort();

    final summary = selected.map((i) => sentences[i].trim()).join(' ');
    return summary.isNotEmpty ? summary : sentences.first;
  }

  List<String> _splitIntoSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .where((s) => s.trim().length > 20)
        .toList();
  }

  List<double> _scoreSentences(List<String> sentences) {
    // High-value keywords that indicate importance
    const keywords = [
      'announced', 'reported', 'found', 'discovered', 'revealed',
      'study', 'research', 'data', 'result', 'percent', 'million',
      'billion', 'government', 'president', 'official', 'according',
      'first', 'new', 'major', 'significant', 'critical', 'important',
      'historic', 'record', 'launch', 'released', 'approved',
    ];

    final scores = List<double>.filled(sentences.length, 0.0);
    for (int i = 0; i < sentences.length; i++) {
      final lower = sentences[i].toLowerCase();
      // Position bonus — first sentence often contains main info
      if (i == 0) scores[i] += 2.0;
      if (i == 1) scores[i] += 1.0;
      // Keyword scoring
      for (final kw in keywords) {
        if (lower.contains(kw)) scores[i] += 1.0;
      }
      // Length normalization (prefer medium-length sentences)
      final wordCount = sentences[i].split(' ').length;
      if (wordCount > 10 && wordCount < 40) scores[i] += 1.0;
    }
    return scores;
  }

  // ── Real API call (Claude / OpenAI etc.) ─────────────────────────────────────
  // Uncomment and configure to use a real LLM API
  Future<String> _callRealApi(String text, String title) async {
    // Example using Anthropic Claude API:
    // import 'package:http/http.dart' as http;
    // import 'dart:convert';
    //
    // final response = await http.post(
    //   Uri.parse('https://api.anthropic.com/v1/messages'),
    //   headers: {
    //     'x-api-key': 'YOUR_API_KEY',
    //     'anthropic-version': '2023-06-01',
    //     'content-type': 'application/json',
    //   },
    //   body: jsonEncode({
    //     'model': 'claude-3-haiku-20240307',
    //     'max_tokens': 200,
    //     'messages': [
    //       {
    //         'role': 'user',
    //         'content': 'Summarize this news article in 2-3 sentences:\n\n$text'
    //       }
    //     ],
    //   }),
    // );
    // final data = jsonDecode(response.body);
    // return data['content'][0]['text'];

    return await _mockSummarize(text, title);
  }
}