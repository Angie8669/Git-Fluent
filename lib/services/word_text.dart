import '../models/word.dart';

// Keep the spelling (including accents), but use consistent vocabulary casing.
Word normalizeVocabularyWord(Word word) {
  final translation = word.translation.trim().toLowerCase();
  final translations = _normalizeList(word.translations);

  return word.copyWith(
    // Basic vocabulary information
    term: word.term.trim().toLowerCase(),
    translation: translation,
    translations: translations.isEmpty && translation.isNotEmpty
        ? [translation]
        : translations,

    // Grammatical information
    category: _normalizeList(word.category),
    referring: _normalizeList(word.referring),
    genderDescriptor: _normalizeList(word.genderDescriptor),

    // Gender variations
    masculine: _normalizeNullable(word.masculine),
    feminine: _normalizeNullable(word.feminine),

    // Verb conjugations
    self: _normalizeNullable(word.self),
    otherDirect: _normalizeNullable(word.otherDirect),
    otherIndirect: _normalizeNullable(word.otherIndirect),
    selfPlural: _normalizeNullable(word.selfPlural),
    othersPlural: _normalizeNullable(word.othersPlural),
  );
}

// Ignore vowel accents for searching only. Keep ñ distinct from n.
String wordSearchKey(String text) => text.trim().toLowerCase()
    .replaceAll(RegExp(r'[áàäâ]'), 'a')
    .replaceAll(RegExp(r'[éèëê]'), 'e')
    .replaceAll(RegExp(r'[íìïî]'), 'i')
    .replaceAll(RegExp(r'[óòöô]'), 'o')
    .replaceAll(RegExp(r'[úùüû]'), 'u')
    .replaceAll('n\u0303', 'ñ')
    .replaceAllMapped(RegExp(r'([aeiou])[\u0300\u0301\u0302\u0308]+'),
        (match) => match.group(1)!);

List<String> _normalizeList(List<String> values) {
  return values
      .map((value) => value.trim().toLowerCase())
      .where((value) => value.isNotEmpty)
      .toList();
}

String? _normalizeNullable(String? value) {
  return value?.trim().toLowerCase();
}

