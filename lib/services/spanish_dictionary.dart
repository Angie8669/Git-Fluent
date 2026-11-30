import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/word.dart';

// Convert the supplied Spanish JSON into the existing Word model.
class SpanishDictionary {
  Future<List<Word>> loadWords() async {
    final data = jsonDecode(await rootBundle.loadString('assets/spanishwords.json')) as List;
    final words = data.map((item) {
      final entry = item as Map<String, dynamic>;
      return Word(
        term: entry['Word'] as String,
        translation: _asText(entry['English']),
        notes: _asText(entry['Category']),
        language: 'es',
        createdAt: DateTime.now(),
      );
    }).toList();

    // These two entries were in the original frontend, but not in the JSON.
    words.addAll([
      Word(term: 'Libro', translation: 'Book', notes: 'noun', language: 'es', createdAt: DateTime.now()),
      Word(term: 'Casa', translation: 'House', notes: 'noun', language: 'es', createdAt: DateTime.now()),
    ]);
    return words;
  }

  String _asText(dynamic value) => value is List
      ? value.join(', ')
      : value?.toString() ?? '';
}
