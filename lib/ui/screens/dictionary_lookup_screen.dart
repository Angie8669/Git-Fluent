
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../models/word.dart';

class DictionaryLookupScreen extends StatefulWidget {
  const DictionaryLookupScreen({super.key});

  @override
  State<DictionaryLookupScreen> createState() =>
      _DictionaryLookupScreenState();
}

class _DictionaryLookupScreenState
    extends State<DictionaryLookupScreen> {
  final TextEditingController _controller =
      TextEditingController();

  Word? result;
  bool hasSearched = false;

  void lookupWord() {
    final word = _controller.text.trim();
    setState(() {
      result = context.read<WordProvider>().lookupSpanish(word);
      hasSearched = word.isNotEmpty;
    });
  }

  Future<void> saveWord(Word word) async {
    final provider = context.read<WordProvider>();
    if (provider.isLoading || provider.containsWord(word.term)) return;
    await provider.addWord(word);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(provider.error ?? 'Saved to vocabulary.'),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dictionary Lookup',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Find a Word',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Look up a Spanish word to see its meaning.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),

              // Word input
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Spanish word',
                  hintText: 'Example: Hola',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (_) => lookupWord(),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: lookupWord,
                  icon: const Icon(Icons.search),
                  label: const Text('Look Up Word'),
                ),
              ),

              const SizedBox(height: 30),

              // Result card
              if (hasSearched && result != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          result!.term,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'English Translation',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          result!.translation,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Word Type',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          result!.notes.isEmpty ? 'Not provided' : result!.notes,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: provider.isLoading || provider.containsWord(result!.term)
                                ? null : () => saveWord(result!),
                            icon: const Icon(Icons.bookmark_add),
                            label: Text(provider.containsWord(result!.term) ? 'Already Saved' : 'Save to Vocabulary'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (hasSearched)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No entry found in the offline dictionary. You can add this word manually.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

              const SizedBox(height: 16),
              const Text(
                'Offline dictionary using the bundled Spanish vocabulary.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
