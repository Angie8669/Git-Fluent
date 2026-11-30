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
        dictionaryId: entry['_id']?.toString(),

        // Basic vocabulary information
        term: entry['Word'] as String,
        translation: _asText(entry['English']),
        translations: _asList(entry['English']),

        // Grammatical information
        category: _asList(entry['Category']),
        referring: _asList(entry['Referring']),
        genderDescriptor: _asList(entry['Gender_Descriptor']),

        // Gender variations
        masculine: entry['Masculine'] as String?,
        feminine: entry['Feminine'] as String?,

        // Verb conjugations
        self: entry['Self'] as String?,
        otherDirect: entry['Other_Direct'] as String?,
        otherIndirect: entry['Other_Indirect'] as String?,
        selfPlural: entry['Self_Plural'] as String?,
        othersPlural: entry['Others_Plural'] as String?,

        // Supplementary information
        notes: _asText(entry['Category']),
        language: 'es',
        createdAt: DateTime.now(),
      );
    }).toList();

    return words;
  }

  String _asText(dynamic value) => value is List
      ? value.join(', ')
      : value?.toString() ?? '';

  List<String> _asList(dynamic value) {
    if (value is String)
      return [value];

    if (value is List)
      return List<String>.from(value);

    return [];
  }
}
