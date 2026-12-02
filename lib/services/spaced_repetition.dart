import 'dart:math';
import '../models/word.dart';

/// A small Leitner-style scheduler. Dates are local calendar days.
class SpacedRepetition {
  static const levels = ['unfamiliar', 'learning', 'familiar', 'mastered'];
  static const intervals = [1, 2, 4, 7];

  static int levelOf(Word word) => max(0, levels.indexOf(word.status));

  static DateTime day(DateTime time) {
    final local = time.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static bool isDue(Word word, DateTime now) => word.nextReview == null ||
      !day(word.nextReview!).isAfter(day(now));

  /// Current schedule only. Overdue and unscheduled words are counted today,
  /// not repeated on every future date. Past workloads cannot be reconstructed.
  static int scheduledCountOn(Iterable<Word> words, DateTime date, DateTime now) {
    final target = day(date);
    final today = day(now);
    if (target.isBefore(today)) return 0;
    if (target == today) return words.where((w) => isDue(w, now)).length;
    return words.where((w) => w.nextReview != null && day(w.nextReview!) == target).length;
  }

  static List<Word> dueWords(Iterable<Word> words, DateTime now) {
    final due = words.where((w) => isDue(w, now)).toList();
    due.sort((a, b) {
      // Weak words first; oldest scheduled date breaks ties.
      final level = levelOf(a).compareTo(levelOf(b));
      if (level != 0) return level;
      final date = (a.nextReview ?? a.createdAt)
          .compareTo(b.nextReview ?? b.createdAt);
      return date != 0 ? date : a.term.compareTo(b.term);
    });
    return due;
  }

  static String label(String level) => level[0].toUpperCase() + level.substring(1);

  static String explanation(Word word, DateTime now) {
    final parts = <String>[];
    if (word.lastReviewed == null) parts.add('New or not yet reviewed');
    if (word.incorrectCount > 0) parts.add('Missed ${word.incorrectCount} ${word.incorrectCount == 1 ? 'time' : 'times'}');
    if (word.nextReview != null && day(word.nextReview!).isBefore(day(now))) {
      parts.add('Scheduled review is overdue');
    } else if (isDue(word, now)) {
      parts.add('Due for review today');
    } else {
      parts.add('Extra practice before the next scheduled review');
    }
    if (word.status == 'mastered') parts.add('Reinforce long-term retention');
    return '${parts.join(' · ')}.';
  }

  static Word review(Word word, {required bool correct, required DateTime now}) {
    var level = levelOf(word);
    var next = word.nextReview;
    final reviewedToday = word.lastReviewed != null &&
        day(word.lastReviewed!) == day(now);
    if (!correct || (isDue(word, now) && !reviewedToday)) {
      level = correct ? min(level + 1, 3) : max(level - 1, 0);
      final today = day(now);
      next = DateTime(today.year, today.month, today.day + (correct ? intervals[level] : 1));
    }
    return word.copyWith(
      status: levels[level],
      correctCount: word.correctCount + (correct ? 1 : 0),
      incorrectCount: word.incorrectCount + (correct ? 0 : 1),
      lastReviewed: now,
      nextReview: next,
    );
  }

  /// Weighted sampling WITHOUT replacement. Combines the teammate's
  /// right/wrong ratio with persistent mastery and overdue priority.
  static List<Word> quizWords(Iterable<Word> words, DateTime now,
      {int limit = 10, Random? random}) {
    final rng = random ?? Random();
    final pool = words.toList();
    final chosen = <Word>[];
    double weight(Word w) {
      final ratio = (w.incorrectCount + 1) / (w.correctCount + 1);
      return ((4 - levelOf(w)) * (isDue(w, now) ? 2 : 1) *
          ratio.clamp(0.25, 4.0)).toDouble();
    }
    while (pool.isNotEmpty && chosen.length < limit) {
      var roll = rng.nextDouble() * pool.fold<double>(0, (n, w) => n + weight(w));
      var index = pool.length - 1;
      for (var i = 0; i < pool.length; i++) {
        roll -= weight(pool[i]);
        if (roll < 0) { index = i; break; }
      }
      chosen.add(pool.removeAt(index));
    }
    return chosen;
  }
}
