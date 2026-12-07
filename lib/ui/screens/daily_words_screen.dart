
import 'package:flutter/material.dart';

class DailyWordsScreen extends StatelessWidget {
  const DailyWordsScreen({super.key});

  // Sample recommendations for UI testing only.
  static const List<Map<String, String>> dailyWords = [
    {'spanish': 'Hola', 'english': 'Hello'},
    {'spanish': 'Gracias', 'english': 'Thank you'},
    {'spanish': 'Agua', 'english': 'Water'},
    {'spanish': 'Amigo', 'english': 'Friend'},
    {'spanish': 'Comida', 'english': 'Food'},
  ];

  @override
  Widget build(BuildContext context) {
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
              const SizedBox(height: 8),
              const Text(
                'Discover new vocabulary to expand your knowledge.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),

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
                      dailyWords[i]['spanish']!,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      dailyWords[i]['english']!,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),

              const SizedBox(height: 20),
              const Text(
                'Sample recommendations for UI preview.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
