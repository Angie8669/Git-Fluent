import 'dart:convert';

import 'package:http/http.dart' as http;

class DictionaryResult {
  final String term;
  final String definition;
  final String? partOfSpeech;

  const DictionaryResult({
    required this.term,
    required this.definition,
    this.partOfSpeech,
  });
}

class WordNotFoundException implements Exception {
  final String term;
  WordNotFoundException(this.term);

  @override
  String toString() => 'No definition found for term: "$term".';
}


class Dict {
  final http.Client _client;

  Dict({http.Client? client}) : _client = client ?? http.Client();

  Future<DictionaryResult> lookup(String term) async {
    final formated = term.trim().toLowerCase();
    if(formated.isEmpty) {
      throw ArgumentError('enter a word to look up.');
    }

    final uri = Uri.https('api.dictionaryapi.dev', '/api/v2/entries/en/$formated');
    final response = await _client.get(uri);

    if(response.statusCode == 404) {
      throw WordNotFoundException(formated);
    }
    if(response.statusCode != 200) {
      throw Exception('lookup failed (${response.statusCode}).');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    final entry = data.first as Map<String, dynamic>;
    final meanings = entry['meanings'] as List<dynamic>? ?? [];
    if (meanings.isEmpty) {
      throw WordNotFoundException(formated);
    }

    final meaning = meanings.first as Map<String, dynamic>;
    final definitions = meaning['definitions'] as List<dynamic>? ?? [];
    if(definitions.isEmpty) {
      throw WordNotFoundException(formated);
    }

    return DictionaryResult(term: entry['word'] as String? ?? formated,
      definition: (definitions.first as Map<String, dynamic>)['definition'] as String? ?? '',
      partOfSpeech: meaning['partOfSpeech'] as String?,
    );
  }
}