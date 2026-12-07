import 'package:flutter/foundation.dart';

import '../models/word.dart';
import '../repositories/word_repo.dart';

class WordProvider extends ChangeNotifier {
  final WordRepository _repository;

  WordProvider(this._repository);

  List<Word> _words = [];
  bool _isLoading = false;
  String? _error;

  List<Word> get words => _words;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Word> get dueForReview =>
      _words.where((w) => w.status != 'mastered').toList();

  Future<void> loadWords() => _run(() async {
        _words = await _repository.getWords();
      });

  Future<void> addWord(Word word) => _run(() async {
        final saved = await _repository.addWord(word);
        _words = [..._words, saved];
      });

  Future<void> updateWord(Word word) => _run(() async {
        final saved = await _repository.updateWord(word);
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
