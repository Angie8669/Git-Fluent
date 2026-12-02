
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../models/study_day.dart';
import '../../services/spaced_repetition.dart';
import 'activity_calendar_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';

import 'daily_words_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onStartStudying;

  const HomeScreen({
    super.key,
    required this.onStartStudying,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final daily = provider.dailyWords;
    final progress = provider.progress;
    final due = provider.dueForReview;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Git Fluent',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      
body: ListView(
  padding: EdgeInsets.symmetric(
    horizontal: MediaQuery.sizeOf(context).width > 690
        ? (MediaQuery.sizeOf(context).width - 650) / 2
        : 20,
    vertical: 20,
  ),
  children: [

          // Daily vocabulary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Word of the Day',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    daily.isEmpty ? 'No word available' : daily.first.term,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    daily.isEmpty ? '' : daily.first.translation,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),



SizedBox(
  width: double.infinity,
  child: OutlinedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const DailyWordsScreen(),
        ),
      );
    },
    icon: const Icon(Icons.auto_stories_outlined),
    label: const Text('View Daily Words'),
  ),
),
const SizedBox(height: 20),



          // Study card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Study Your Vocabulary',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('${due.length} ${due.length == 1 ? 'word' : 'words'} due today',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  if (due.isEmpty) const Text('All caught up!'),
                  if (due.isNotEmpty) ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    title: const Text('View due words'),
                    children: [for (final word in due) ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(word.term), subtitle: Text(word.translation),
                      trailing: Text(word.status),
                    )],
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 12, runSpacing: 8, children: [
                    ElevatedButton(onPressed: onStartStudying,
                      child: const Text('Start Studying')),
                    FilledButton.icon(
                      onPressed: due.isEmpty || provider.isLoading ? null : () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const QuizScreen(dueOnly: true))),
                      icon: const Icon(Icons.quiz_outlined), label: const Text('Quiz Due Words')),
                  ]),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Today’s Study Goals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Practice ${StudyDay.reviewGoal} different words: ${provider.todayActivity.reviewedWords.length}/${StudyDay.reviewGoal}'),
              LinearProgressIndicator(value: (provider.todayActivity.reviewedWords.length / StudyDay.reviewGoal).clamp(0.0, 1.0).toDouble()),
              const SizedBox(height: 12),
              Text('Finish a quiz: ${provider.todayActivity.quizzes}/${StudyDay.quizGoal}'),
              LinearProgressIndicator(value: (provider.todayActivity.quizzes / StudyDay.quizGoal).clamp(0.0, 1.0).toDouble()),
              if (provider.todayActivity.completed) ...[
                const SizedBox(height: 12),
                const Text('Goal complete', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
              if (provider.activityError != null) Text('Activity storage warning: ${provider.activityError}'),
              OutlinedButton.icon(onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ActivityCalendarScreen())), icon: const Icon(Icons.calendar_month), label: const Text('Study Calendar')),
            ]))),
          const SizedBox(height: 20),
          // Progress card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Progress',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 10),
                  Text('${(progress * 100).round()}% of vocabulary mastered'),
                ],
              ),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 20),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                SwitchListTile(contentPadding: EdgeInsets.zero,
                  title: const Text('Presentation Mode'),
                  subtitle: provider.presentationMode ? const Text('Demo data') : null,
                  value: provider.presentationMode,
                  onChanged: provider.isLoading ? null : (enabled) {
                    if (enabled) { provider.enterPresentation(); } else { provider.exitPresentation(); }
                  }),
                if (provider.presentationMode) ...[
                  Text('Simulated date: ${MaterialLocalizations.of(context).formatFullDate(provider.now)} (+${provider.simulatedDays} days)',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(spacing: 8, children: [
                    for (final days in [1, 2, 4, 7]) OutlinedButton(
                      onPressed: provider.isLoading ? null : () => provider.advancePresentation(days), child: Text('+$days ${days == 1 ? 'day' : 'days'}')),
                    FilledButton(onPressed: provider.isLoading || !provider.words.any((w) => w.nextReview != null && SpacedRepetition.day(w.nextReview!).isAfter(SpacedRepetition.day(provider.now))) ? null : provider.jumpToNextReview, child: const Text('Jump to Next Review')),
                    TextButton(onPressed: provider.isLoading ? null : provider.resetPresentation, child: const Text('Reset Demo')),
                  ]),
                ],
              ]))),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
