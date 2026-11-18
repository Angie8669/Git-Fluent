
import 'package:flutter/material.dart';

import 'daily_words_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onStartStudying;

  const HomeScreen({
    super.key,
    required this.onStartStudying,
  });

  @override
  Widget build(BuildContext context) {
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

          const Text(
            'Welcome to Git Fluent!',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ready to learn something new today?',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 30),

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
                  const Text(
                    'Hola',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Hello',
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
                  const SizedBox(height: 10),
                  const Text(
                    'Review your saved words using flashcards.',
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
onPressed: onStartStudying,
                    child: const Text('Start Studying'),
                  ),
                ],
              ),
            ),
          ),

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
                  const LinearProgressIndicator(value: 0.4),
                  const SizedBox(height: 10),
                  const Text('40% of vocabulary mastered'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
