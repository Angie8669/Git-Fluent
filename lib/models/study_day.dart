import '../services/spaced_repetition.dart';

enum StudyActivityLevel { none, opened, attempted, partialGoal, complete }

/// Local-day activity, separate from vocabulary (deletion does not erase it).
class StudyDay {
  static const reviewGoal = 3;
  static const quizGoal = 1;
  final int opens, cardAttempts, quizAttempts, skips, quizzes;
  final Set<String> reviewedWords;
  final bool completed;
  const StudyDay({this.opens = 0, this.cardAttempts = 0,
    this.quizAttempts = 0, this.skips = 0, this.quizzes = 0,
    this.reviewedWords = const {}, this.completed = false});

  StudyActivityLevel get level {
    if (completed || (reviewedWords.length >= reviewGoal && quizzes >= quizGoal)) {
      return StudyActivityLevel.complete;
    }
    if (reviewedWords.length >= reviewGoal || quizzes >= quizGoal) {
      return StudyActivityLevel.partialGoal;
    }
    if (cardAttempts > 0 || quizAttempts > 0 || reviewedWords.isNotEmpty) {
      return StudyActivityLevel.attempted;
    }
    if (opens > 0 || skips > 0) return StudyActivityLevel.opened;
    return StudyActivityLevel.none;
  }

  int get remainingQuizzes => (quizGoal - quizzes).clamp(0, quizGoal).toInt();

  static String key(DateTime date) {
    final d = SpacedRepetition.day(date);
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  StudyDay add({int opens = 0, int cards = 0, int answers = 0,
    int skips = 0, int quizzes = 0, String? wordKey}) {
    final words = {...reviewedWords, if (wordKey != null) wordKey};
    final rounds = this.quizzes + quizzes;
    return StudyDay(opens: this.opens + opens, cardAttempts: cardAttempts + cards,
      quizAttempts: quizAttempts + answers, skips: this.skips + skips,
      quizzes: rounds, reviewedWords: Set.unmodifiable(words),
      completed: completed || (words.length >= reviewGoal && rounds >= quizGoal));
  }

  factory StudyDay.fromJson(Map<String, dynamic> json) => StudyDay(
    opens: json['opens'] as int? ?? 0, cardAttempts: json['cards'] as int? ?? 0,
    quizAttempts: json['answers'] as int? ?? 0, skips: json['skips'] as int? ?? 0,
    quizzes: json['quizzes'] as int? ?? 0,
    reviewedWords: Set.unmodifiable((json['words'] as List? ?? []).whereType<String>()),
    completed: json['completed'] == true,
  );
  Map<String, dynamic> toJson() => {'opens': opens, 'cards': cardAttempts,
    'answers': quizAttempts, 'skips': skips, 'quizzes': quizzes,
    'words': reviewedWords.toList(), 'completed': completed};
}
