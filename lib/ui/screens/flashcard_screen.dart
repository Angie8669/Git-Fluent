
import 'package:flutter/material.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  // Sample vocabulary for UI testing only.
  final List<Map<String, String>> sampleWords = [
    {'spanish': 'Hola', 'english': 'Hello'},
    {'spanish': 'Gracias', 'english': 'Thank you'},
    {'spanish': 'Libro', 'english': 'Book'},
    {'spanish': 'Casa', 'english': 'House'},
  ];

  int currentIndex = 0;
  bool showTranslation = false;

  void flipCard() {
    setState(() {
      showTranslation = !showTranslation;
    });
  }

  void nextCard() {
    if (currentIndex < sampleWords.length - 1) {
      setState(() {
        currentIndex++;
        showTranslation = false;
      });
    }
  }

  void previousCard() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        showTranslation = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentWord = sampleWords[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Flashcards',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Practice Your Vocabulary',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap the card to reveal its translation.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),

              Center(
                child: Text(
                  'Card ${currentIndex + 1} of ${sampleWords.length}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 12),

              LinearProgressIndicator(
                value: (currentIndex + 1) / sampleWords.length,
              ),

              const SizedBox(height: 24),

              // Interactive flashcard
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: flipCard,
                  child: SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            showTranslation
                                ? 'English'
                                : 'Spanish',
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            showTranslation
                                ? currentWord['english']!
                                : currentWord['spanish']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 30),
                          const Icon(
                            Icons.touch_app_outlined,
                            size: 24,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap to flip',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Navigation buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: currentIndex > 0
                          ? previousCard
                          : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                          currentIndex < sampleWords.length - 1
                              ? nextCard
                              : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
