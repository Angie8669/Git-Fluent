import 'package:flutter/foundation.dart';

import '../models/word.dart';
import '../repositories/word_repo.dart';
import '../repositories/local_word_repo.dart';
import '../services/spanish_dictionary.dart';
import '../services/word_text.dart';

class WordProvider extends ChangeNotifier {
  final WordRepository _repository;

  WordProvider(this._repository);

  List<Word> _words = [];
  List<Word> _dictionary = [];
  int _quizzesCompleted = 0;
  bool _isLoading = false;
  bool _initialized = false;
  String? _error;

  List<Word> get words => _words;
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

  List<Word> get dailyWords {
    if (_dictionary.isEmpty) return [];
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(2020)).inDays;
    final start = (day * 5) % _dictionary.length;
    return List.generate(5, (i) => _dictionary[(start + i) % _dictionary.length]);
  }

  Future<void> recordQuiz() => _run(() async {
        final repository = _repository;
        final count = _quizzesCompleted + 1;
        if (repository is LocalWordRepository) {
          await repository.saveQuizCount(count);
        }
        _quizzesCompleted = count;
      });
  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  String? get error => _error;

  List<Word> get dueForReview =>
      _words.where((w) => w.status != 'mastered').toList();

  Future<void> loadWords() => _run(() async {
        _words = (await _repository.getWords()).map(normalizeVocabularyWord).toList();
        final repository = _repository;
        if (repository is LocalWordRepository) {
          _quizzesCompleted = await repository.getQuizCount();
        }
        _dictionary = (await SpanishDictionary().loadWords())
            .map(normalizeVocabularyWord).toList();
        _initialized = true;
      });

  Future<void> addWord(Word word) => _run(() async {
        if (containsWord(word.term)) {
          throw Exception('This word is already in your vocabulary.');
        }
        final saved = await _repository.addWord(normalizeVocabularyWord(word));
        _words = [..._words, saved];
      });

  Future<void> updateWord(Word word) => _run(() async {
        if (_words.any((w) => w.id != word.id &&
            w.term.trim().toLowerCase() == word.term.trim().toLowerCase())) {
          throw Exception('This word is already in your vocabulary.');
        }
        final saved = await _repository.updateWord(normalizeVocabularyWord(word));
        _words = _words.map((w) => w.id == saved.id ? saved : w).toList();
      });

  Future<void> deleteWord(String id) => _run(() async {
        await _repository.deleteWord(id);
        _words = _words.where((w) => w.id != id).toList();
      });

  Future<void> markReviewed(Word word, {required bool knewIt}) {
    final now = DateTime.now();
    return updateWord(word.copyWith(
      status: knewIt ? 'mastered' : 'learning',
      lastReviewed: now,
      nextReview: now.add(Duration(days: knewIt ? 3 : 1)),
    ));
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
