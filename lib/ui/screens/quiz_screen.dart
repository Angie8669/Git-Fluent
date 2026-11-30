import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/word.dart';
import '../../providers/word_provider.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // snapshot of the saved words, taken when a round starts
  List<Word> words = [];
  Word? currentWord;
  bool revealed = false;

  // how often each word was answered correctly or incorrectly
  Map<String, int> rightCount = {};
  Map<String, int> wrongCount = {};

  int currentIndex = 0;
  int score = 0;
  final int roundLength = 10;
  bool quizFinished = false;

  void startQuiz() {
    final saved = context.read<WordProvider>().words;
    setState(() {
      words = List.of(saved);
      currentWord = null;
      currentIndex = 0;
      score = 0;
      quizFinished = false;
      pickWord();
    });
  }

  // weighted random pick: words missed appear more often
  void pickWord() {
    final candidates =
        words.where((w) => w.term != currentWord?.term).toList();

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

  double weightOf(Word word) {
    final right = rightCount[word.term] ?? 0;
    final wrong = wrongCount[word.term] ?? 0;
    return (wrong + 1) / (right + 1);
  }

  String asText(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Future<void> markAnswer(bool correct) async {
    final word = currentWord!;
    final provider = context.read<WordProvider>();
    final finishing = currentIndex + 1 >= roundLength;

    setState(() {
      if (correct) {
        rightCount[word.term] = (rightCount[word.term] ?? 0) + 1;
        score++;
      } else {
        wrongCount[word.term] = (wrongCount[word.term] ?? 0) + 1;
      }

      currentIndex++;
      if (finishing) {
        quizFinished = true;
      } else {
        pickWord();
      }
    });

    // updates the word's review status in home and progress
    final latest = provider.words.firstWhere(
      (w) => w.id == word.id,
      orElse: () => word,
    );
    await provider.markReviewed(latest, knewIt: correct);

    // count the finished round for "quizzes done"
    if (finishing) {
      await provider.recordQuiz();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final canStart = !provider.isLoading && provider.words.length >= 2;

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
              if (currentWord == null) ...[
                const Text(
                  'Test Your Knowledge',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  provider.words.length >= 2
                      ? 'Practice your saved words. Say each translation aloud, then tap the card to check your accuracy.'
                      : 'Save at least two words to start a quiz.',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: canStart ? startQuiz : null,
                  child: const Text('Start Quiz'),
                ),
              ] else if (quizFinished) ...[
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
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'You got $score of $roundLength',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 30),
                FilledButton(
                  onPressed: canStart ? startQuiz : null,
                  child: const Text('Try Again'),
                ),
              ] else ...[
                const Text(
                  'Test Your Knowledge',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                    onTap: revealed
                        ? null
                        : () => setState(() => revealed = true),
                    child: SizedBox(
                      height: 280,
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              asText(currentWord!.translation),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (revealed)
                              Text(
                                asText(currentWord!.term),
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
                          onPressed: provider.isLoading
                              ? null
                              : () => markAnswer(true),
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
                          onPressed: provider.isLoading
                              ? null
                              : () => markAnswer(false),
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
