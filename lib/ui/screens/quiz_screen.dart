
import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // Temporary sample questions for UI testing.
  final List<Map<String, dynamic>> sampleQuestions = [
    {
      'question': 'What does "Hola" mean?',
      'options': ['Goodbye', 'Hello', 'Thank you', 'Please'],
    },
    {
      'question': 'Which Spanish word means "Book"?',
      'options': ['Casa', 'Gracias', 'Libro', 'Hola'],
    },
    {
      'question': 'What does "Casa" mean?',
      'options': ['House', 'School', 'Food', 'Water'],
    },
  ];

  int currentIndex = 0;
  int? selectedAnswer;
  bool quizFinished = false;

  void nextQuestion() {
    if (selectedAnswer == null) return;

    setState(() {
      if (currentIndex < sampleQuestions.length - 1) {
        currentIndex++;
        selectedAnswer = null;
      } else {
        quizFinished = true;
      }
    });
  }

  void restartQuiz() {
    setState(() {
      currentIndex = 0;
      selectedAnswer = null;
      quizFinished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                const Text(
                  'You reached the end of the practice questions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 30),
                FilledButton(
                  onPressed: restartQuiz,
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
                  'Question ${currentIndex + 1} of ${sampleQuestions.length}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: (currentIndex + 1) /
                      sampleQuestions.length,
                ),
                const SizedBox(height: 30),

                // Question card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      sampleQuestions[currentIndex]['question']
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
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: () {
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
                        (sampleQuestions[currentIndex]['options']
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
                    onPressed: selectedAnswer == null
                        ? null
                        : nextQuestion,
                    child: Text(
                      currentIndex == sampleQuestions.length - 1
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
