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
