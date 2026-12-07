
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../services/spaced_repetition.dart';
import 'vocabulary_screen.dart';
import 'activity_calendar_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final totalWords = provider.words.length;
    final masteredWords = provider.masteredWords;
    final quizzesCompleted = provider.quizzesCompleted;
    final progress = provider.progress;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Progress',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Your Learning Progress',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Overall progress card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Overall Progress',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '$masteredWords of $totalWords words mastered',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Mastery Distribution', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    for (var i = 0; i < SpacedRepetition.levels.length; i++) ...[
                      InkWell(
                        onTap: provider.isLoading ? null : () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => VocabularyScreen(initialBin: SpacedRepetition.levels[i]))),
                        child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Column(children: [
                          Row(children: [
                            Expanded(child: Text(SpacedRepetition.label(SpacedRepetition.levels[i]))),
                            Text('${provider.masteryCounts[i]} / $totalWords'),
                            const Icon(Icons.chevron_right),
                          ]),
                          const SizedBox(height: 6),
                          LinearProgressIndicator(minHeight: 10,
                            value: totalWords == 0 ? 0.0 : provider.masteryCounts[i] / totalWords,
                            color: [Colors.blueGrey, Colors.orange.shade700, Colors.teal.shade400, Colors.green.shade700][i]),
                        ])),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text('${provider.dueForReview.length} due today'),
                    const Divider(),
                    const Text('Review history (saved words)', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('${provider.correctCount} correct · ${provider.incorrectCount} missed'),
                    Text('${provider.correctedCount} successful quiz corrections'),
                    if (provider.correctCount + provider.incorrectCount > 0)
                      Text('Recall accuracy: ${(100 * provider.correctCount / (provider.correctCount + provider.incorrectCount)).round()}%'),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              Card(child: ListTile(leading: const Icon(Icons.calendar_month),
                title: const Text('Study Activity Calendar'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ActivityCalendarScreen())))),
              const SizedBox(height: 24),
              // Vocabulary statistics
              const Text(
                'Vocabulary Statistics',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      context,
                      Icons.menu_book,
                      '$totalWords',
                      'Saved Words',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      context,
                      Icons.check_circle_outline,
                      '$masteredWords',
                      'Mastered',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      context,
                      Icons.school_outlined,
                      '${totalWords - masteredWords}',
                      'Still Learning',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      context,
                      Icons.quiz_outlined,
                      '$quizzesCompleted',
                      'Quizzes Done',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Encouragement card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.emoji_events_outlined,
                        size: 48,
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Keep Up the Good Work!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Every word you learn brings you one step closer to fluency.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 24,
          horizontal: 12,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
