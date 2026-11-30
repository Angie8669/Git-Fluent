import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:git_fluent/models/word.dart';
import 'package:git_fluent/providers/word_provider.dart';
import 'package:git_fluent/repositories/local_word_repo.dart';
import 'package:git_fluent/services/word_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Vocabulary is lowercase and retains accents across reloads', () async {
    final provider = WordProvider(LocalWordRepository());
    await provider.loadWords();
    expect(provider.error, isNull);
    expect(provider.words.first.term, 'hola');
    expect(provider.words.first.translation, 'hello');
    await provider.addWord(Word(
      term: '  MAÑANA  ', translation: ' TOMORROW ',
      language: 'es', createdAt: DateTime.now(),
    ));
    expect(provider.error, isNull);
    expect(provider.words.last.term, 'mañana');
    expect(provider.words.last.translation, 'tomorrow');
    await provider.updateWord(provider.words.last.copyWith(translation: ' MORNING '));
    expect(provider.error, isNull);
    final reloaded = WordProvider(LocalWordRepository());
    await reloaded.loadWords();
    expect(reloaded.error, isNull);
    expect(reloaded.words.last.term, 'mañana');
    expect(reloaded.words.last.translation, 'morning');
  });

  test('Dictionary lookup prefers exact accents and preserves spelling', () async {
    final provider = WordProvider(LocalWordRepository());
    await provider.loadWords();
    expect(provider.error, isNull);
    expect(provider.lookupSpanish(' ADIOS ')?.term, 'adiós');
    expect(provider.lookupSpanish('miercoles')?.term, 'miércoles');
    expect(provider.lookupSpanish('como')?.translation, 'as, like');
    expect(provider.lookupSpanish('cómo')?.translation, 'how, what');
    expect(provider.lookupSpanish('ano'), isNull);
    expect(provider.lookupSpanish('año')?.term, 'año');
    expect(provider.lookupSpanish('CASA')?.term, 'casa');
  });

  test('Search keys ignore vowel accents but distinguish ñ', () {
    expect(wordSearchKey('  ADIÓS '), 'adios');
    expect(wordSearchKey('adios'), 'adios');
    expect(wordSearchKey('ad io\u0301s'), 'ad ios');
    expect(wordSearchKey('pingüino'), 'pinguino');
    expect(wordSearchKey('año'), isNot(wordSearchKey('ano')));
    expect(wordSearchKey('an\u0303o'), wordSearchKey('año'));
  });
}
