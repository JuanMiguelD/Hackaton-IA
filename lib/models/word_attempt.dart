class WordAttempt {
  final String word;
  final int accuracy;
  final DateTime timestamp;

  const WordAttempt({
    required this.word,
    required this.accuracy,
    required this.timestamp,
  });
}
