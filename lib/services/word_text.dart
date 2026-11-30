import '../models/word.dart';

// Keep the spelling (including accents), but use consistent vocabulary casing.
Word normalizeVocabularyWord(Word word) => word.copyWith(
      term: word.term.trim().toLowerCase(),
      translation: word.translation.trim().toLowerCase(),
    );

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
