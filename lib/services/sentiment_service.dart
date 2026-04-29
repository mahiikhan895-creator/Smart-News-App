// lib/services/sentiment_service.dart
// LOCAL sentiment analysis — no external API used

class SentimentResult {
  final String label; // 'positive', 'negative', 'neutral'
  final double positiveScore;
  final double negativeScore;
  final double neutralScore;
  final int positiveWords;
  final int negativeWords;
  final List<String> foundPositiveWords;
  final List<String> foundNegativeWords;

  SentimentResult({
    required this.label,
    required this.positiveScore,
    required this.negativeScore,
    required this.neutralScore,
    required this.positiveWords,
    required this.negativeWords,
    required this.foundPositiveWords,
    required this.foundNegativeWords,
  });
}

class SentimentService {
  // ── Positive lexicon ─────────────────────────────────────────────────────────
  static const List<String> _positiveWords = [
    'good', 'great', 'excellent', 'amazing', 'wonderful', 'fantastic',
    'outstanding', 'positive', 'success', 'successful', 'win', 'won',
    'victory', 'triumph', 'achievement', 'progress', 'improvement',
    'innovative', 'breakthrough', 'advance', 'growth', 'opportunity',
    'benefit', 'hope', 'promising', 'optimistic', 'celebration',
    'celebrate', 'joy', 'happy', 'happiness', 'excited', 'excitement',
    'remarkable', 'impressive', 'historic', 'landmark', 'milestone',
    'love', 'support', 'help', 'helpful', 'relief', 'recover',
    'recovery', 'safe', 'safety', 'protect', 'protection', 'strong',
    'strength', 'powerful', 'efficient', 'effective', 'significant',
    'leading', 'innovative', 'revolutionary', 'transformative', 'thriving',
    'best', 'top', 'award', 'prize', 'honor', 'respect', 'peace',
    'cooperation', 'collaboration', 'partnership', 'trust', 'confident',
    'confidence', 'enthusiasm', 'proud', 'pride', 'accomplish',
    'accomplished', 'accomplish', 'clean', 'sustainable', 'healthy',
    'cure', 'heal', 'healing', 'advance', 'rising', 'soaring',
    'approved', 'awarded', 'praised', 'celebrated', 'welcomed',
  ];

  // ── Negative lexicon ─────────────────────────────────────────────────────────
  static const List<String> _negativeWords = [
    'bad', 'terrible', 'awful', 'horrible', 'poor', 'fail', 'failed',
    'failure', 'loss', 'lost', 'defeat', 'crisis', 'disaster', 'catastrophe',
    'tragedy', 'tragic', 'devastating', 'destroy', 'destruction', 'damage',
    'danger', 'dangerous', 'threat', 'threaten', 'attack', 'attacked',
    'violence', 'violent', 'war', 'conflict', 'crime', 'criminal',
    'illegal', 'corrupt', 'corruption', 'scandal', 'fraud', 'fake',
    'fraud', 'breach', 'hack', 'hacked', 'stolen', 'theft', 'robbery',
    'murder', 'kill', 'killed', 'death', 'die', 'died', 'dead',
    'accident', 'injury', 'hurt', 'pain', 'suffer', 'suffering',
    'panic', 'fear', 'afraid', 'terror', 'terrifying', 'horrific',
    'shocking', 'outrage', 'angry', 'anger', 'frustration', 'frustrated',
    'disappointed', 'disappointment', 'worse', 'worst', 'decline',
    'decrease', 'fall', 'falling', 'plunge', 'crash', 'collapse',
    'recession', 'unemployment', 'poverty', 'homeless', 'drought',
    'flood', 'fire', 'explosion', 'pollution', 'toxic', 'contaminated',
    'epidemic', 'pandemic', 'disease', 'infection', 'outbreak',
    'emergency', 'severe', 'critical', 'extreme', 'brutal', 'harsh',
    'failure', 'broken', 'problem', 'issue', 'trouble', 'concern',
    'warning', 'alarm', 'serious', 'deadly', 'fatal', 'mass', 'blame',
    'protest', 'riot', 'clash', 'dispute', 'tension', 'pressure',
    'ban', 'restrict', 'block', 'cancel', 'suspend', 'shutdown',
    'displaced', 'evacuated', 'homeless', 'refugee', 'victim',
  ];

  // ── Negation words (flip the sentiment of the next word) ─────────────────────
  static const List<String> _negationWords = [
    'not', 'no', 'never', 'neither', 'nor', 'without', 'cannot', "can't",
    "don't", "doesn't", "didn't", "won't", "wouldn't", "shouldn't",
    "couldn't", "isn't", "aren't", "wasn't", "weren't", "hasn't",
    "haven't", "hadn't", 'hardly', 'barely', 'scarcely',
  ];

  // ── Intensifiers ──────────────────────────────────────────────────────────────
  static const List<String> _intensifiers = [
    'very', 'extremely', 'highly', 'incredibly', 'absolutely', 'completely',
    'totally', 'utterly', 'deeply', 'profoundly', 'seriously', 'critically',
    'massively', 'tremendously', 'exceptionally', 'remarkably',
  ];

  /// Main analysis entry point
  SentimentResult analyze(String text) {
    final tokens = _tokenize(text);
    double positiveScore = 0;
    double negativeScore = 0;
    final List<String> foundPos = [];
    final List<String> foundNeg = [];

    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      bool isNegated = _isNegated(tokens, i);
      double multiplier = _getIntensifier(tokens, i);

      if (_positiveWords.contains(token)) {
        if (isNegated) {
          negativeScore += 1.0 * multiplier;
          foundNeg.add(token);
        } else {
          positiveScore += 1.0 * multiplier;
          foundPos.add(token);
        }
      } else if (_negativeWords.contains(token)) {
        if (isNegated) {
          positiveScore += 1.0 * multiplier;
          foundPos.add(token);
        } else {
          negativeScore += 1.0 * multiplier;
          foundNeg.add(token);
        }
      }
    }

    final total = positiveScore + negativeScore;
    final posPercent = total > 0 ? positiveScore / total : 0.5;
    final negPercent = total > 0 ? negativeScore / total : 0.5;

    // Normalize scores to 0-1 range
    final maxScore = total > 0 ? total : 1;
    final posNorm = positiveScore / maxScore;
    final negNorm = negativeScore / maxScore;
    final neuNorm = (1 - posNorm - negNorm).clamp(0.0, 1.0);

    String label;
    if (total == 0) {
      label = 'neutral';
    } else if (posPercent > 0.6) {
      label = 'positive';
    } else if (negPercent > 0.6) {
      label = 'negative';
    } else {
      label = 'neutral';
    }

    return SentimentResult(
      label: label,
      positiveScore: posNorm,
      negativeScore: negNorm,
      neutralScore: neuNorm,
      positiveWords: foundPos.length,
      negativeWords: foundNeg.length,
      foundPositiveWords: foundPos.toSet().take(5).toList(),
      foundNegativeWords: foundNeg.toSet().take(5).toList(),
    );
  }

  List<String> _tokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r"[^\w\s']"), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
  }

  bool _isNegated(List<String> tokens, int index) {
    for (int j = (index - 3).clamp(0, index); j < index; j++) {
      if (_negationWords.contains(tokens[j])) return true;
    }
    return false;
  }

  double _getIntensifier(List<String> tokens, int index) {
    if (index > 0 && _intensifiers.contains(tokens[index - 1])) {
      return 1.5;
    }
    return 1.0;
  }
}