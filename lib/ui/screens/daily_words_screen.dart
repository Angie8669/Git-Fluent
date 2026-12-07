
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';

class DailyWordsScreen extends StatelessWidget {
  const DailyWordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final dailyWords = provider.dailyWords;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daily Vocabulary',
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
                'Words to Learn Today',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: provider.isLoading || !provider.canRefreshDailyWords
                    ? null : provider.refreshDailyWords,
                icon: const Icon(Icons.refresh),
                label: const Text('Get New Words'),
              ),
              const SizedBox(height: 12),
              if (dailyWords.isEmpty) const Text('No recommendations available.'),
              if (dailyWords.isNotEmpty && !provider.canRefreshDailyWords)
                const Text('No other batches with unsaved words right now.'),
              // Daily vocabulary list
              for (int i = 0; i < dailyWords.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      child: Text('${i + 1}'),
                    ),
                    title: Text(
                      dailyWords[i].term,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: provider.containsWord(dailyWords[i].term) ? 'Already saved' : 'Save word',
                      icon: Icon(provider.containsWord(dailyWords[i].term) ? Icons.check : Icons.bookmark_add_outlined),
                      onPressed: provider.isLoading || provider.containsWord(dailyWords[i].term) ? null : () async {
                        if (provider.isLoading) return;
                        await provider.addWord(dailyWords[i]);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(provider.error ?? 'Saved to vocabulary.'),
                        ));
                      },
                    ),
                    subtitle: Text(
                      dailyWords[i].translation,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),

            ],
          ),
        ),
      ),
    );
  }
}
