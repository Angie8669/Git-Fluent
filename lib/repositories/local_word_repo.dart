import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/word.dart';
import 'word_repo.dart';

// Store vocabulary on the device using the existing repository interface.
class LocalWordRepository implements WordRepository {
  static const _wordsKey = 'git_fluent.words';
  static const _quizKey = 'git_fluent.quizzes';

  Future<SharedPreferences> get _preferences => SharedPreferences.getInstance();

  @override
  Future<List<Word>> getWords() async {
    final prefs = await _preferences;
    final saved = prefs.getString(_wordsKey);
    if (saved == null) {
      // Keep the original frontend's four starter words on first launch.
      final now = DateTime.now();
      final words = [
        Word(id: '1', term: 'Hola', translation: 'Hello', language: 'es', createdAt: now),
        Word(id: '2', term: 'Gracias', translation: 'Thank you', language: 'es', createdAt: now),
        Word(id: '3', term: 'Libro', translation: 'Book', language: 'es', createdAt: now),
        Word(id: '4', term: 'Casa', translation: 'House', language: 'es', createdAt: now),
      ];
      await _saveWords(words);
      return words;
    }
    return (jsonDecode(saved) as List)
        .map((item) => Word.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveWords(List<Word> words) async {
    final prefs = await _preferences;
    final success = await prefs.setString(
      _wordsKey, jsonEncode(words.map((word) => word.toJson()).toList()),
    );
    if (!success) throw Exception('Could not save vocabulary.');
  }

  @override
  Future<Word> addWord(Word word) async {
    final words = await getWords();
    // Choose an unused ID even after the app restarts.
    int nextId = 1;
    for (final existing in words) {
      final id = int.tryParse(existing.id ?? '') ?? 0;
      if (id >= nextId) nextId = id + 1;
    }
    final saved = word.copyWith(id: '$nextId');
    await _saveWords([...words, saved]);
    return saved;
  }

  @override
  Future<Word> updateWord(Word word) async {
    final words = await getWords();
    final index = words.indexWhere((w) => w.id == word.id);
    if (index == -1) throw Exception('word was not found');
    words[index] = word;
    await _saveWords(words);
    return word;
  }

  @override
  Future<void> deleteWord(String id) async {
    final words = await getWords();
    words.removeWhere((w) => w.id == id);
    await _saveWords(words);
  }

  Future<int> getQuizCount() async {
    final prefs = await _preferences;
    return prefs.getInt(_quizKey) ?? 0;
  }

  Future<void> saveQuizCount(int count) async {
    final prefs = await _preferences;
    if (!await prefs.setInt(_quizKey, count)) {
      throw Exception('Could not save quiz progress.');
    }
  }
}
