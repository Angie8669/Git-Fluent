
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';

import 'home_screen.dart';
import 'vocabulary_screen.dart';
import 'flashcard_screen.dart';
import 'quiz_screen.dart';
import 'progress_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    if (!provider.initialized) {
      return Scaffold(
        body: Center(
          child: provider.error == null || provider.isLoading
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load vocabulary: ${provider.error}', textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: provider.loadWords, child: const Text('Retry')),
                    ],
                  ),
                ),
        ),
      );
    }
    // Main application screens
    final screens = [
      HomeScreen(
        onStartStudying: () {
          setState(() {
            selectedIndex = 2;
          });
        },
      ),
      const VocabularyScreen(),
      const FlashcardScreen(),
      const QuizScreen(),
      const ProgressScreen(),
    ];

    return Scaffold(
      // Display the selected screen
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      // Main navigation bar
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: provider.isLoading ? null : (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Words',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            label: 'Cards',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
