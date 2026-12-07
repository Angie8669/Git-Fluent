
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../models/word.dart';
import '../../services/spaced_repetition.dart';

class FlashcardScreen extends StatefulWidget {
  final String? bin;
  const FlashcardScreen({super.key, this.bin});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late bool dueOnly = widget.bin == null;
  bool _saving = false;
  int currentIndex = 0;

  List<Word> studyWords(WordProvider provider) =>
      widget.bin != null ? provider.wordsInBin(widget.bin!) :
      dueOnly ? provider.dueForReview : provider.words;
  bool showTranslation = false;
  bool _englishFirst = false;
  String? _currentWordId;

  void flipCard() {
    setState(() {
      showTranslation = !showTranslation;
    });
  }

  Future<void> nextCard() async {
    final provider = context.read<WordProvider>();
    if (_saving || provider.isLoading) return;
    setState(() => _saving = true);
    await provider.recordSkip();
    if (!mounted) return;
    setState(() {
      final remaining = studyWords(provider);
      currentIndex = remaining.isEmpty ? 0 : (currentIndex + 1) % remaining.length;
      showTranslation = false;
      _saving = false;
    });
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
    if (provider.isLoading || _saving) return;
    setState(() => _saving = true);
    await provider.markReviewed(word, knewIt: knewIt);
    if (!mounted) return;
    setState(() => _saving = false);
    if (provider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
      return;
    }
    setState(() {
      final remaining = studyWords(provider);
      final stillInBin = remaining.any((w) => w.id == word.id);
      currentIndex = remaining.isEmpty ? 0 : (dueOnly || widget.bin != null) && !stillInBin
          ? currentIndex.clamp(0, remaining.length - 1).toInt()
          : (currentIndex + 1) % remaining.length;
      showTranslation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final words = studyWords(provider);
    if (words.isEmpty) {
      currentIndex = 0;
      showTranslation = false;
      _currentWordId = null;
      return Scaffold(
        appBar: AppBar(title: const Text('Flashcards')),
        body: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check_circle_outline, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(provider.words.isEmpty ? 'Add vocabulary words to start studying.' : widget.bin != null ? 'No words remain in this mastery bin.' : 'You are all caught up for today!', textAlign: TextAlign.center),
            if (provider.words.isNotEmpty && widget.bin == null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: () => setState(() { dueOnly = false; currentIndex = 0; }), child: const Text('Practice all words')),
            ],
          ]),
        )),
      );
    }
    if (currentIndex >= words.length) currentIndex = words.length - 1;
    final currentWord = words[currentIndex];
    if (_currentWordId != currentWord.id) {
      _currentWordId = currentWord.id;
      showTranslation = false;
    }

    final showEnglish = _englishFirst != showTranslation;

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
              const SizedBox(height: 16),
              if (widget.bin == null) SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Due today')),
                  ButtonSegment(value: false, label: Text('All words')),
                ],
                selected: {dueOnly},
                onSelectionChanged: provider.isLoading || _saving ? null : (value) => setState(() {
                  dueOnly = value.first;
                  currentIndex = 0;
                  showTranslation = false;
                }),
              ),
              const SizedBox(height: 8),
              if (widget.bin != null) Text(SpacedRepetition.label(widget.bin!), textAlign: TextAlign.center),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  onPressed: _saving || provider.isLoading ? null : () => setState(() {
                    _englishFirst = !_englishFirst;
                    showTranslation = false;
                  }),
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(_englishFirst ? 'English → Spanish' : 'Spanish → English'),
                )),
                IconButton(tooltip: 'Why this word?', icon: const Icon(Icons.info_outline),
                  onPressed: () => showDialog<void>(context: context, builder: (context) => AlertDialog(
                    title: const Text('Why this word?'),
                    content: Text(SpacedRepetition.explanation(currentWord, provider.now)),
                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                  ))),
              ]),
              const SizedBox(height: 16),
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
                  onTap: _saving || provider.isLoading ? null : flipCard,
                  child: SizedBox(
                    height: 280,
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            showEnglish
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
                            showEnglish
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

              if (showTranslation) ...[
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: provider.isLoading || _saving ? null : () => reviewWord(currentWord, false),
                    child: const Text('Still Learning'),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: FilledButton(
                    onPressed: provider.isLoading || _saving ? null : () => reviewWord(currentWord, true),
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
                      onPressed: !provider.isLoading && !_saving && currentIndex > 0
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
                          !provider.isLoading && !_saving
                              ? nextCard
                              : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Skip'),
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
