import 'dart:math';
import 'spaced_repetition.dart';
import '../models/word.dart';

// Generate questions from saved vocabulary, not a separate sample list.
List<Map<String, dynamic>> buildQuizQuestions(List<Word> words) {
  final usable = words.where((w) => w.term.trim().isNotEmpty && w.translation.trim().isNotEmpty).toList();
  final translations = <String, String>{};
  for (final word in usable) {
    translations.putIfAbsent(word.translation.trim().toLowerCase(), () => word.translation.trim());
  }
  if (translations.length < 2) return [];

  usable.shuffle();
  return usable.take(10).map((word) {
    final answer = word.translation.trim();
    final wrong = translations.entries
        .where((entry) => entry.key != answer.toLowerCase())
        .map((entry) => entry.value).toList()..shuffle();
    final options = [answer, ...wrong.take(3)]..shuffle();
    return <String, dynamic>{
      'question': 'What does "${word.term}" mean?',
      'options': options,
      'answer': options.indexOf(answer),
    };
  }).toList();
}

// A quiz question holds its word snapshot and immutable answer choices.
enum QuizMode { multipleChoice, typed, aloud }
enum QuizDirection { spanishToEnglish, englishToSpanish }

class ReviewQuestion {
  final QuizMode mode;
  final QuizDirection direction;
  final Word word;
  final String prompt;
  final String instruction;
  final List<String> acceptedAnswers;
  final List<String> options;

  const ReviewQuestion({this.mode = QuizMode.typed, required this.direction, required this.word, required this.prompt,
    required this.instruction, required this.acceptedAnswers,
    this.options = const []});

  String get answer => acceptedAnswers.first;

  bool accepts(String input) => acceptedAnswers.any(
      (answer) => answerKey(answer) == answerKey(input));
}

// Unlike dictionary lookup, grading preserves accent distinctions.
String answerKey(String text) {
  var key = text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  const accents = {'a\u0301': 'á', 'e\u0301': 'é', 'i\u0301': 'í',
    'o\u0301': 'ó', 'u\u0301': 'ú', 'u\u0308': 'ü', 'n\u0303': 'ñ'};
  for (final entry in accents.entries) {
    key = key.replaceAll(entry.key, entry.value);
  }
  return key;
}

List<String> englishAnswers(Word word) {
  final parts = word.translations.isEmpty
      ? word.translation.split(RegExp(r'[,;/]')) : word.translations;
  return [word.translation, ...parts].map(answerKey)
      .where((s) => s.isNotEmpty).toSet().toList();
}

bool quizUsable(Word w) => w.term.trim().isNotEmpty && w.translation.trim().isNotEmpty;

ReviewQuestion? makeReviewQuestion(Word word, QuizMode mode, List<Word> pool,
    {Random? random, QuizDirection? direction}) {
  final rng = random ?? Random();
  if (!quizUsable(word)) return null;
  final english = englishAnswers(word);
  final candidates = pool.where(quizUsable).where((other) =>
      answerKey(other.term) != answerKey(word.term)).toList();
  // A shared English gloss may refer to multiple Spanish terms. Avoid a
  // reverse question that could mark a valid translation as incorrect.
  final ambiguous = candidates.any((other) => englishAnswers(other).any(english.contains));
  final preferred = direction ?? QuizDirection.values[rng.nextInt(QuizDirection.values.length)];
  final directions = [preferred, if (preferred == QuizDirection.spanishToEnglish)
    QuizDirection.englishToSpanish else QuizDirection.spanishToEnglish];
  for (final actual in directions) {
    final reverse = actual == QuizDirection.englishToSpanish;
    if (reverse && ambiguous) continue;
    final accepted = reverse ? [word.term] : english;
    final prompt = reverse ? word.translation : word.term;
    final language = reverse ? 'Spanish' : 'English';
    if (mode != QuizMode.multipleChoice) {
      return ReviewQuestion(mode: mode, direction: actual, word: word, prompt: prompt,
        instruction: 'Translate into $language.', acceptedAnswers: List.unmodifiable(accepted));
    }
    final choices = <String>[];
    final seen = accepted.map(answerKey).toSet();
    for (final other in List.of(candidates)..shuffle(rng)) {
      final otherEnglish = englishAnswers(other);
      final alternatives = reverse ? [answerKey(other.term)] : otherEnglish;
      // Exclude overlapping meanings in both directions, and duplicate choices.
      if (otherEnglish.any(english.contains) || alternatives.any(seen.contains)) continue;
      choices.add(reverse ? other.term : other.translation);
      seen.addAll(alternatives);
      if (choices.length == 3) break;
    }
    if (choices.isEmpty) continue;
    return ReviewQuestion(mode: mode, direction: actual, word: word, prompt: prompt,
      instruction: 'Choose the $language translation.', acceptedAnswers: List.unmodifiable(accepted),
      options: List.unmodifiable([reverse ? word.term : word.translation, ...choices]..shuffle(rng)));
  }
  return null;
}

/// Each question is sampled once. A shuffled coverage pass guarantees all
/// feasible formats in rounds of three or more; other draws are mastery-weighted.
List<ReviewQuestion> mixedQuestions(List<Word> words, List<Word> pool, {Random? random}) {
  final rng = random ?? Random();
  final available = <Map<QuizMode, ReviewQuestion>>[];
  for (final word in words.where(quizUsable)) {
    final modes = <QuizMode, ReviewQuestion>{};
    for (final mode in QuizMode.values) {
      final question = makeReviewQuestion(word, mode, pool, random: rng);
      if (question != null) modes[mode] = question;
    }
    if (modes.isNotEmpty) available.add(modes);
  }
  final coverage = <int, QuizMode>{};
  if (available.length >= 3) {
    final modes = [QuizMode.multipleChoice, ...([QuizMode.typed, QuizMode.aloud]..shuffle(rng))];
    for (final mode in modes) {
      final indices = List.generate(available.length, (i) => i)
          .where((i) => !coverage.containsKey(i) && available[i].containsKey(mode)).toList();
      // Reserve a feasible multiple-choice slot first when there is only one.
      if (indices.isEmpty) continue;
      final weighted = indices.map((i) => difficultyWeights(available[i][mode]!.word)[mode.index]).toList();
      var roll = rng.nextInt(weighted.fold<int>(0, (a, b) => a + b));
      for (var j = 0; j < indices.length; j++) {
        roll -= weighted[j];
        if (roll < 0) { coverage[indices[j]] = mode; break; }
      }
    }
  }
  return List.generate(available.length, (i) {
    final options = available[i];
    final forced = coverage[i];
    if (forced != null) return options[forced]!;
    final weights = difficultyWeights(options.values.first.word);
    var roll = rng.nextInt(options.keys.fold<int>(0, (n, m) => n + weights[m.index]));
    for (final mode in options.keys) {
      roll -= weights[mode.index];
      if (roll < 0) return options[mode]!;
    }
    return options.values.last;
  });
}

List<int> difficultyWeights(Word word) => const [
  [60, 20, 20], [40, 30, 30], [20, 40, 40], [10, 50, 40],
][SpacedRepetition.levelOf(word)];

ReviewQuestion correctionQuestion(ReviewQuestion original, List<Word> pool) {
  final mode = original.mode == QuizMode.typed ? QuizMode.aloud : QuizMode.typed;
  return makeReviewQuestion(original.word, mode, pool, direction: original.direction)!;
}
