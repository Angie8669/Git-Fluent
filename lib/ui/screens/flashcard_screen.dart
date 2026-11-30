
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../models/word.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int currentIndex = 0;
  bool showTranslation = false;
  String? _currentWordId;

  void flipCard() {
    setState(() {
      showTranslation = !showTranslation;
    });
  }

  void nextCard() {
    if (currentIndex < context.read<WordProvider>().words.length - 1) {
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

  Future<void> reviewWord(Word word, bool knewIt) async {
    final provider = context.read<WordProvider>();
    if (provider.isLoading) return;
    await provider.markReviewed(word, knewIt: knewIt);
    if (!mounted) return;
    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
      return;
    }
    setState(() {
      currentIndex = provider.words.isEmpty ? 0 : (currentIndex + 1) % provider.words.length;
      showTranslation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final words = provider.words;
    if (words.isEmpty) {
      currentIndex = 0;
      showTranslation = false;
      _currentWordId = null;
      return Scaffold(
        appBar: AppBar(title: const Text('Flashcards')),
        body: const Center(child: Text('Add vocabulary words to start studying.')),
      );
    }
    if (currentIndex >= words.length) currentIndex = words.length - 1;
    final currentWord = words[currentIndex];
    if (_currentWordId != currentWord.id) {
      _currentWordId = currentWord.id;
      showTranslation = false;
    }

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
                  'Card ${currentIndex + 1} of ${words.length}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 12),

              LinearProgressIndicator(
                value: (currentIndex + 1) / words.length,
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
                          Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(
                            showTranslation
                                ? currentWord.translation
                                : currentWord.term,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ))),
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

              Text('Status: ${currentWord.status}', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (showTranslation) ...[
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: provider.isLoading ? null : () => reviewWord(currentWord, false),
                    child: const Text('Still Learning'),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: FilledButton(
                    onPressed: provider.isLoading ? null : () => reviewWord(currentWord, true),
                    child: const Text('Know It'),
                  )),
                ]),
                const SizedBox(height: 16),
              ],
              // Navigation buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: !provider.isLoading && currentIndex > 0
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
                          !provider.isLoading && currentIndex < words.length - 1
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
