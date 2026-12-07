import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/word.dart';
import '../models/study_day.dart';
import '../repositories/word_repo.dart';
import '../repositories/local_word_repo.dart';
import '../services/spanish_dictionary.dart';
import '../services/word_text.dart';
import '../services/spaced_repetition.dart';

class WordProvider extends ChangeNotifier {
  final WordRepository _repository;

  WordProvider(this._repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DateTime get now {
    final base = _demoStart;
    return base == null ? _clock() : DateTime(base.year, base.month,
        base.day + _demoDays, base.hour, base.minute, base.second);
  }
  DateTime? _demoStart;
  int _demoDays = 0;
  int _sessionEpoch = 0;
  List<Word>? _realWords;
  int _realQuizzes = 0;
  Map<String, StudyDay>? _realActivity;
  Map<String, StudyDay> _activity = {};
  bool _countedLaunch = false;
  Future<void> _activityWrites = Future.value();
  String? activityError;
  bool _activityReadable = true;
  bool get presentationMode => _demoStart != null;
  int get sessionEpoch => _sessionEpoch;
  int get simulatedDays => _demoDays;
  Map<String, StudyDay> get activity => Map.unmodifiable(_activity);
  StudyDay get todayActivity => _activity[StudyDay.key(now)] ?? const StudyDay();
  List<Word> wordsInBin(String bin) => _words.where((w) => w.status == bin).toList();

  void _resetBatch() {
    _batchDay = null;
    _dailyCurrent = [];
    _dailySeen.clear();
  }

  // Demo changes are never sent to the real repository. The original word
  // objects are immutable and restored on exit; in-progress sessions reset.
  void enterPresentation() {
    if (!kDebugMode || _isLoading || !_initialized || presentationMode) return;
    _realWords = List.of(_words);
    _realQuizzes = _quizzesCompleted;
    _realActivity = Map.of(_activity);
    _demoStart = _clock().toLocal();
    _demoDays = 0;
    _activity = Map.of(_activity);
    _sessionEpoch++;
    _resetBatch();
    notifyListeners();
  }

  void advancePresentation(int days) {
    if (!presentationMode || _isLoading || days < 1) return;
    _demoDays += days;
    _sessionEpoch++;
    _resetBatch();
    notifyListeners();
  }

  void jumpToNextReview() {
    if (!presentationMode || _isLoading) return;
    final dates = _words.map((w) => w.nextReview).whereType<DateTime>()
        .map(SpacedRepetition.day).where((d) => d.isAfter(SpacedRepetition.day(now))).toList()..sort();
    if (dates.isEmpty) return;
    final today = SpacedRepetition.day(now);
    final next = dates.first;
    advancePresentation(DateTime.utc(next.year, next.month, next.day)
        .difference(DateTime.utc(today.year, today.month, today.day)).inDays);
  }

  void resetPresentation() {
    if (!presentationMode || _isLoading) return;
    _words = List.of(_realWords!);
    _quizzesCompleted = _realQuizzes;
    _activity = Map.of(_realActivity!);
    _demoDays = 0;
    _sessionEpoch++;
    _resetBatch();
    notifyListeners();
  }

  void exitPresentation() {
    if (!presentationMode || _isLoading) return;
    _words = _realWords!;
    _quizzesCompleted = _realQuizzes;
    _activity = _realActivity!;
    _realWords = null;
    _realActivity = null;
    _demoStart = null;
    _demoDays = 0;
    _sessionEpoch++;
    _resetBatch();
    notifyListeners();
  }

  Future<void> _logActivity({int opens = 0, int cards = 0, int answers = 0,
      int skips = 0, int quizzes = 0, String? wordKey}) {
    final key = StudyDay.key(now);
    _activity[key] = (_activity[key] ?? const StudyDay()).add(opens: opens, cards: cards,
        answers: answers, skips: skips, quizzes: quizzes, wordKey: wordKey);
    final repository = _repository;
    if (presentationMode || repository is! LocalWordRepository || !_activityReadable) return Future.value();
    final snapshot = Map<String, StudyDay>.of(_activity);
    // Serialize independent calendar writes; activity errors never cause a
    // successfully saved review to be submitted twice.
    _activityWrites = _activityWrites.then((_) async {
      try {
        await repository.saveActivity(snapshot);
        activityError = null;
      } catch (e) {
        activityError = e.toString();
      }
    });
    return _activityWrites;
  }

  Future<void> recordOpen() async {
    await _logActivity(opens: 1);
    notifyListeners();
  }

  Future<void> recordSkip() async {
    await _logActivity(skips: 1);
    notifyListeners();
  }

  DateTime? _batchDay;
  List<Word> _dailyCurrent = [];
  final Set<String> _dailySeen = {};

  List<Word> _words = [];
  List<Word> _dictionary = [];
  int _quizzesCompleted = 0;
  bool _isLoading = false;
  bool _initialized = false;
  String? _error;

  List<Word> get words => List.unmodifiable(_words);
  List<Word> get quizDistractors => [..._words, ..._dictionary];
  List<int> get masteryCounts => SpacedRepetition.levels
      .map((level) => _words.where((w) => w.status == level).length).toList();
  int get correctCount => _words.fold<int>(0, (n, w) => n + w.correctCount);
  int get incorrectCount => _words.fold<int>(0, (n, w) => n + w.incorrectCount);
  int get correctedCount => _words.fold<int>(0, (n, w) => n + w.correctedCount);
  int get quizzesCompleted => _quizzesCompleted;
  int get masteredWords => _words.where((w) => w.status == 'mastered').length;
  double get progress => _words.isEmpty ? 0.0 : masteredWords / _words.length;

  List<String> _spanishForms(Word word) {
    return <String?>[
      // Original word
      word.term,

      // Gender variations
      word.masculine,
      word.feminine,

      // Verb conjugations
      word.self,
      word.otherDirect,
      word.otherIndirect,
      word.selfPlural,
      word.othersPlural,
    ].whereType<String>()
        .where((value) => value.trim().isNotEmpty)
        .toList();
  }


  Word? lookupSpanish(String term) {
    final query = term.trim().toLowerCase();
    if (query.isEmpty) return null;
    // 1. Prefer an exact match with the original word.
    for (final word in _dictionary) {
      if (word.term.trim().toLowerCase() == query) {
        return word;
      }
    }
    // 2. Search gender variations and verb conjugations.
    final exactMatches = _dictionary.where((word) {
      return _spanishForms(word).any(
            (form) => form.trim().toLowerCase() == query,
      );
    }).toList();
    if (exactMatches.isNotEmpty) {
      return exactMatches.length == 1
          ? exactMatches.first
          : null;
    }
    // 3. Attempt an accent-insensitive match.
    final key = wordSearchKey(query);
    final matches = _dictionary.where((word) {
      return _spanishForms(word).any(
            (form) => wordSearchKey(form) == key,
      );
    }).toList();
    // Only return a result if the match is unambiguous.
    return matches.length == 1 ? matches.first : null;
  }


  bool containsWord(String term) => _words.any(
      (word) => word.term.trim().toLowerCase() == term.trim().toLowerCase());

  List<Word> _dailyPool() {
    final date = SpacedRepetition.day(now);
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final unique = <String, Word>{};
    for (final word in _dictionary) {
      if (word.term.isNotEmpty && word.translation.isNotEmpty) {
        unique.putIfAbsent(word.term, () => word);
      }
    }
    return unique.values.toList()..shuffle(Random(seed));
  }

  List<Word> _unsavedDailyPool() =>
      _dailyPool().where((word) => !containsWord(word.term)).toList();

  void _ensureDailyBatch() {
    final date = SpacedRepetition.day(now);
    if (_batchDay != date || _dailyCurrent.isEmpty) {
      _batchDay = date;
      _dailySeen.clear();
      _dailyCurrent = _unsavedDailyPool().take(5).toList();
      _dailySeen.addAll(_dailyCurrent.map((word) => word.term));
    }
  }

  // Keep the current batch stable when a user saves a word; its bookmark
  // becomes a check mark. Refresh only suggests unsaved words.
  List<Word> get dailyWords {
    _ensureDailyBatch();
    return List.unmodifiable(_dailyCurrent);
  }

  bool get canRefreshDailyWords {
    _ensureDailyBatch();
    final currentTerms = _dailyCurrent.map((word) => word.term).toSet();
    return _unsavedDailyPool().any((word) => !currentTerms.contains(word.term));
  }

  void refreshDailyWords() {
    if (_isLoading || !canRefreshDailyWords) return;
    final pool = _unsavedDailyPool();
    final currentTerms = _dailyCurrent.map((word) => word.term).toSet();
    var candidates = pool.where((word) => !_dailySeen.contains(word.term)).toList();
    // After every unsaved word has been offered, cycle without repeating
    // the batch that is currently on screen.
    if (candidates.isEmpty) {
      _dailySeen.clear();
      candidates = pool.where((word) => !currentTerms.contains(word.term)).toList();
    }
    _dailyCurrent = candidates.take(5).toList();
    _dailySeen.addAll(_dailyCurrent.map((word) => word.term));
    notifyListeners();
  }

  // Re-evaluate due dates when the app returns to the foreground.
  void refreshReviewClock() => notifyListeners();

  Future<void> recordQuiz() => _run(() async {
        final repository = _repository;
        final count = _quizzesCompleted + 1;
        if (!presentationMode && repository is LocalWordRepository) {
          await repository.saveQuizCount(count);
        }
        _quizzesCompleted = count;
        await _logActivity(quizzes: 1);
      });
  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  String? get error => _error;

  List<Word> get dueForReview =>
      SpacedRepetition.dueWords(_words, now);

  Future<void> loadWords() => _run(() async {
        if (presentationMode) return;
        _words = (await _repository.getWords()).map(normalizeVocabularyWord).toList();
        final repository = _repository;
        if (repository is LocalWordRepository) {
          _quizzesCompleted = await repository.getQuizCount();
          try {
            _activity = await repository.getActivity();
            _activityReadable = true;
          } catch (e) {
            _activityReadable = false;
            activityError = 'Existing calendar data could not be read: $e';
          }
        }
        _dictionary = (await SpanishDictionary().loadWords())
            .map(normalizeVocabularyWord).toList();
        _batchDay = null;
        _dailyCurrent = [];
        _dailySeen.clear();
        _initialized = true;
        if (!_countedLaunch) {
          _countedLaunch = true;
          await _logActivity(opens: 1);
        }
      });

  Future<void> addWord(Word word) => _run(() async {
        if (containsWord(word.term)) {
          throw Exception('This word is already in your vocabulary.');
        }
        final prepared = normalizeVocabularyWord(word.copyWith(
          createdAt: now, nextReview: SpacedRepetition.day(now)));
        final saved = presentationMode
            ? prepared.copyWith(id: 'demo-${_sessionEpoch}-${now.microsecondsSinceEpoch}-${_words.length}-${prepared.term}')
            : await _repository.addWord(prepared);
        _words = [..._words, saved];
      });

  Future<void> updateWord(Word word) => _run(() async {
        if (_words.any((w) => w.id != word.id &&
            w.term.trim().toLowerCase() == word.term.trim().toLowerCase())) {
          throw Exception('This word is already in your vocabulary.');
        }
        final prepared = normalizeVocabularyWord(word);
        final saved = presentationMode ? prepared : await _repository.updateWord(prepared);
        _words = _words.map((w) => w.id == saved.id ? saved : w).toList();
      });

  Future<void> deleteWord(String id) => _run(() async {
        if (!presentationMode) await _repository.deleteWord(id);
        _words = _words.where((w) => w.id != id).toList();
      });

  // Resolve the latest persisted version, not a stale quiz/flashcard snapshot.
  Word? currentVersion(Word word) {
    for (final saved in _words) {
      if (saved.id == word.id && saved.term == word.term &&
          saved.translation == word.translation && saved.createdAt == word.createdAt) {
        return saved;
      }
    }
    return null;
  }

  Future<void> markReviewed(Word word, {required bool knewIt, bool fromQuiz = false}) async {
    final latest = currentVersion(word);
    if (latest == null) {
      _error = 'This word was changed or removed. Start a new session.';
      notifyListeners();
      return;
    }
    await _run(() async {
      final updated = SpacedRepetition.review(latest, correct: knewIt, now: now);
      final saved = presentationMode ? updated : await _repository.updateWord(updated);
      _words = _words.map((w) => w.id == saved.id ? saved : w).toList();
      await _logActivity(cards: fromQuiz ? 0 : 1, answers: fromQuiz ? 1 : 0,
          wordKey: '${saved.id}:${saved.createdAt.toIso8601String()}:${saved.term}');
    });
  }

  // A retry is practice, not a new independent mastery assessment.
  Future<void> recordCorrection(Word word) async {
    final latest = currentVersion(word);
    if (latest == null) {
      _error = 'This word was changed or removed. Start a new session.';
      notifyListeners();
      return;
    }
    await updateWord(latest.copyWith(correctedCount: latest.correctedCount + 1));
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
