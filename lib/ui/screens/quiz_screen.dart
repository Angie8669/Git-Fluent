
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../services/quiz_questions.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Map<String, dynamic>> questions = [];
  int currentIndex = 0;
  int? selectedAnswer;
  bool quizFinished = false;
  int score = 0;

  Future<void> nextQuestion() async {
    if (selectedAnswer == null) return;
    final correct = selectedAnswer == questions[currentIndex]['answer'];
    if (currentIndex == questions.length - 1) {
      final provider = context.read<WordProvider>();
      if (provider.isLoading) return;
      await provider.recordQuiz();
      if (!mounted) return;
      if (provider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
        return;
      }
    }
    setState(() {
      if (correct) score++;
      if (currentIndex < questions.length - 1) {
        currentIndex++;
        selectedAnswer = null;
      } else {
        quizFinished = true;
      }
    });
  }

  void restartQuiz() {
    final newQuestions = buildQuizQuestions(context.read<WordProvider>().words);
    setState(() {
      questions = newQuestions;
      currentIndex = 0;
      selectedAnswer = null;
      quizFinished = false;
      score = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final colorScheme = Theme.of(context).colorScheme;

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
              if (questions.isEmpty) ...[
                const Text('Test Your Knowledge', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Practice using your saved words. You need at least two different translations.'),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: provider.isLoading || provider.words.map((w) => w.translation.trim().toLowerCase()).where((t) => t.isNotEmpty).toSet().length < 2
                      ? null : restartQuiz,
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
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Score: $score / ${questions.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 30),
                FilledButton(
                  onPressed: provider.isLoading ? null : restartQuiz,
                  child: const Text('Try Again'),
                ),
              ] else ...[
                const Text(
                  'Test Your Knowledge',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose the correct translation.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 30),

                Text(
                  'Question ${currentIndex + 1} of ${questions.length}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: (currentIndex + 1) /
                      questions.length,
                ),
                const SizedBox(height: 30),

                // Question card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      questions[currentIndex]['question']
                          as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Answer choices
                for (int i = 0; i < (questions[currentIndex]['options'] as List<String>).length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: provider.isLoading ? null : () {
                        setState(() {
                          selectedAnswer = i;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          65,
                        ),
                        alignment: Alignment.centerLeft,
                        backgroundColor: selectedAnswer == i
                            ? colorScheme.primaryContainer
                            : null,
                        side: BorderSide(
                          color: selectedAnswer == i
                              ? colorScheme.primary
                              : colorScheme.outline,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        (questions[currentIndex]['options']
                            as List<String>)[i],
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // Next question button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: provider.isLoading || selectedAnswer == null
                        ? null
                        : nextQuestion,
                    child: Text(
                      currentIndex == questions.length - 1
                          ? 'Finish Practice'
                          : 'Next Question',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
