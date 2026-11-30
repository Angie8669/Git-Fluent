import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:git_fluent/models/word.dart';
import 'package:git_fluent/providers/word_provider.dart';
import 'package:git_fluent/repositories/local_word_repo.dart';
import 'package:git_fluent/services/quiz_questions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Vocabulary, reviews and quiz count persist in a new provider', () async {
    final provider = WordProvider(LocalWordRepository());
    await provider.loadWords();
    expect(provider.error, isNull);
    expect(provider.words.length, 4);
    await provider.addWord(Word(term: 'Perro', translation: 'Dog', language: 'es', createdAt: DateTime.now()));
    expect(provider.error, isNull);
    final perro = provider.words.last;
    await provider.updateWord(perro.copyWith(translation: 'dog'));
    await provider.markReviewed(provider.words.last, knewIt: true);
    await provider.recordQuiz();
    expect(provider.error, isNull);
    expect(provider.masteredWords, 1);

    final reloaded = WordProvider(LocalWordRepository());
    await reloaded.loadWords();
    expect(reloaded.error, isNull);
    expect(reloaded.words.length, 5);
    expect(reloaded.words.last.translation, 'dog');
    expect(reloaded.words.last.status, 'mastered');
    expect(reloaded.quizzesCompleted, 1);
    for (final word in [...reloaded.words]) {
      await reloaded.deleteWord(word.id!);
    }
    final empty = WordProvider(LocalWordRepository());
    await empty.loadWords();
    expect(empty.words, isEmpty);
    expect(empty.progress, 0.0);
    expect(empty.quizzesCompleted, 1);
  });

  test('Spanish dictionary reads translations, arrays and daily words', () async {
    final provider = WordProvider(LocalWordRepository());
    await provider.loadWords();
    expect(provider.error, isNull);
    expect(provider.lookupSpanish(' HOLA ')?.translation, 'hello');
    expect(provider.lookupSpanish('estar')?.translation, 'be, is, am');
    expect(provider.lookupSpanish('not-a-word'), isNull);
    expect(provider.dailyWords.length, 5);
    final firstDaily = provider.dailyWords.map((word) => word.term).toList();
    expect(provider.dailyWords.map((word) => word.term).toList(), firstDaily);
    final gato = provider.lookupSpanish('gato')!;
    await provider.addWord(gato);
    expect(provider.containsWord('GATO'), isTrue);
    await provider.addWord(gato);
    expect(provider.error, isNotNull);
    expect(provider.words.where((word) => word.term == 'gato').length, 1);
  });

  test('Quiz questions have unique options and a valid answer', () async {
    final words = await LocalWordRepository().getWords();
    final questions = buildQuizQuestions(words);
    expect(questions.length, 4);
    for (final question in questions) {
      final options = question['options'] as List<String>;
      final answer = question['answer'] as int;
      expect(options.toSet().length, options.length);
      expect(answer, inInclusiveRange(0, options.length - 1));
      final word = words.singleWhere((w) => question['question'] == 'What does "${w.term}" mean?');
      expect(options[answer], word.translation);
    }
    expect(buildQuizQuestions([]), isEmpty);
    expect(buildQuizQuestions(words.take(1).toList()), isEmpty);
    expect(buildQuizQuestions(words.take(2).toList()).first['options'], hasLength(2));
  });
}
