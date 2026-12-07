import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:math';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> words = [];
  dynamic currentWord;
  bool revealed = false;
  Map<String, int> rightCount = {};
  Map<String, int> wrongCount = {};

  @override
  void initState() {
    super.initState();
    loadWords();
  }

  Future<void> loadWords() async {
    final text = await rootBundle.loadString('assets/spanishwords.json');
    final list = jsonDecode(text) as List<dynamic>;
    setState(() {
      words = list;
      pickWord();
    });
  }

  void pickWord() {
    // every word but the current as a candidate
    final candidates = words.where((w) => w != currentWord).toList();

    double total = 0;
    for (final w in candidates) {
      total += weightOf(w);
    }

    double roll = Random().nextDouble() * total;
    currentWord = candidates.last;
    for (final w in candidates) {
      roll -= weightOf(w);
      if (roll < 0) {
        currentWord = w;
        break;
      }
    }

    revealed = false;
  }

  double weightOf(dynamic word) {
    final key = word['Word'];
    final right = rightCount[key] ?? 0;
    final wrong = wrongCount[key] ?? 0;
    return (wrong + 1) / (right + 1);
  }

  String asText(dynamic value) {
    final text = value is List ? value.join(' / ') : value.toString();
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  int currentIndex = 0;
  int score = 0;
  final int roundLength = 10;
  bool quizFinished = false;

  void markAnswer(bool correct) {
    setState(() {
      final key = currentWord['Word'];
      if (correct) {
        rightCount[key] = (rightCount[key] ?? 0) + 1;
      } else {
        wrongCount[key] = (wrongCount[key] ?? 0) + 1;
      }

      if (correct) score++;
      currentIndex++;
      if (currentIndex >= roundLength) {
        quizFinished = true;
      } else {
        pickWord();
      }
    });
  }

  void restartQuiz() {
    setState(() {
      currentIndex = 0;
      score = 0;
      quizFinished = false;
      pickWord();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Vocabulary Quiz',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (quizFinished) ...[
                const SizedBox(height: 80),
                Icon(
                  Icons.check_circle_outline,
                  size: 80,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Practice Complete!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'You got $score of $roundLength',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 30),
                FilledButton(
                  onPressed: restartQuiz,
                  child: const Text('Try Again'),
                ),
              ] else
                ...[
                  const Text(
                    'Test Your Knowledge',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Say the translation aloud.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Question ${currentIndex + 1} of $roundLength',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),

                  LinearProgressIndicator(
                    value: (currentIndex + 1) / roundLength,
                  ),
                  const SizedBox(height: 30),

                  // Question card
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: revealed ? null : () =>
                          setState(() => revealed = true),
                      child: SizedBox(
                        height: 280,
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                currentWord == null
                                    ? 'Loading…'
                                    : asText(currentWord['English']),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              if (revealed)
                                Text(
                                  asText(currentWord['Word']),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                )
                              else
                                Text(
                                  'Tap to reveal',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: colorScheme.outline,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (revealed)
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => markAnswer(true),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Correct'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => markAnswer(false),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Incorrect'),
                          ),
                        ),
                      ],
                    ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
