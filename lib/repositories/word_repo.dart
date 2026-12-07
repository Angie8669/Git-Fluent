import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/word.dart';


abstract class WordRepository {
  Future<List<Word>> getWords();
  Future<Word> addWord(Word word);
  Future<Word> updateWord(Word word);
  Future<void> deleteWord(String id);
}

class MockWordRepository implements WordRepository {
  final List<Word> _words = [];
  int _nextId = 1;

  @override
  Future<List<Word>> getWords() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_words);
  }

  @override
  Future<Word> addWord(Word word) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final saved = word.copyWith(id: '${_nextId++}');
    _words.add(saved);
    return saved;
  }

  @override
  Future<Word> updateWord(Word word) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _words.indexWhere((w) => w.id == word.id);
    if (index == -1) throw Exception('word was not found');
    _words[index] = word;
    return word;
  }

  @override
  Future<void> deleteWord(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _words.removeWhere((w) => w.id == id);
  }
}


class HttpWordRepository implements WordRepository {
  final String baseUrl; 
  final Map<String, String> extraHeaders;
  final http.Client _client;

  HttpWordRepository({
    required this.baseUrl,
    this.extraHeaders = const {},
    http.Client? client,
  }) : _client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        ...extraHeaders,
      };

  Uri _uri([String path = '']) => Uri.parse('$baseUrl/words$path');

  @override
  Future<List<Word>> getWords() async {
    final response = await _client.get(_uri(), headers: _headers);
    _checkStatus(response, expected: [200]);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => Word.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Word> addWord(Word word) async {
    final response = await _client.post(
      _uri(),
      headers: _headers,
      body: jsonEncode(word.toJson()),
    );
    _checkStatus(response, expected: [200, 201]);
    return Word.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<Word> updateWord(Word word) async {
    final response = await _client.put(
      _uri('/${word.id}'),
      headers: _headers,
      body: jsonEncode(word.toJson()),
    );
    _checkStatus(response, expected: [200]);
    return Word.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<void> deleteWord(String id) async {
    final response = await _client.delete(_uri('/$id'), headers: _headers);
    _checkStatus(response, expected: [200, 204]);
  }

  void _checkStatus(http.Response response, {required List<int> expected}) {
    if (!expected.contains(response.statusCode)) {
      throw Exception('Server error (${response.statusCode}).');
    }
  }
}
