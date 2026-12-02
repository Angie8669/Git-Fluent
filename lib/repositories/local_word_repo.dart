import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word.dart';
import '../models/study_day.dart';
import 'word_repo.dart';
import '../services/spanish_dictionary.dart';
import '../services/word_text.dart';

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
      // Load the complete Spanish dictionary.
      final dictionary = await SpanishDictionary().loadWords();

      // Define which words should be included on first launch.
      const starterTerms = [
        'hola',
        'gracias',
        'libro',
        'casa',
      ];

      final words = <Word>[];
      // Retrieve each starter word from the dictionary.
      for (final term in starterTerms) {
        final dictionaryWord = dictionary.firstWhere(
              (word) => word.term.trim().toLowerCase() == term,
          orElse: () => throw StateError(
            'Starter word "$term" not found in dictionary.',
          ),
        );

        // Assign a personal vocabulary ID.
        final savedWord = normalizeVocabularyWord(
          dictionaryWord.copyWith(
            id: '${words.length + 1}',
          ),
        );

        words.add(savedWord);
      }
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

  static const _activityKey = 'git_fluent.activity.v1';

  Future<Map<String, StudyDay>> getActivity() async {
    final raw = (await _preferences).getString(_activityKey);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).map((key, value) =>
        MapEntry(key, StudyDay.fromJson(value as Map<String, dynamic>)));
  }

  Future<void> saveActivity(Map<String, StudyDay> days) async {
    final prefs = await _preferences;
    if (!await prefs.setString(_activityKey,
        jsonEncode(days.map((key, value) => MapEntry(key, value.toJson()))))) {
      throw Exception('Could not save study activity.');
    }
  }

  Future<void> resetVocabulary() async {
    final prefs = await _preferences;
    await prefs.remove(_wordsKey);
  }
}
