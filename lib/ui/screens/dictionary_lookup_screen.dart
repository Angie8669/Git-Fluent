
import 'package:flutter/material.dart';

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

  // Sample dictionary entries for UI testing only.
  final Map<String, Map<String, String>> sampleDictionary = {
    'hola': {
      'spanish': 'Hola',
      'english': 'Hello',
      'definition': 'A common greeting.',
    },
    'gracias': {
      'spanish': 'Gracias',
      'english': 'Thank you',
      'definition': 'An expression of gratitude.',
    },
    'libro': {
      'spanish': 'Libro',
      'english': 'Book',
      'definition': 'A collection of written pages.',
    },
    'casa': {
      'spanish': 'Casa',
      'english': 'House',
      'definition': 'A building where people live.',
    },
  };

  Map<String, String>? result;
  bool hasSearched = false;

  void lookupWord() {
    final word = _controller.text.trim().toLowerCase();

    setState(() {
      result = sampleDictionary[word];
      hasSearched = word.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                          result!['spanish']!,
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
                          result!['english']!,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Meaning',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          result!['definition']!,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Saving will be connected later.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.bookmark_add),
                            label: const Text(
                              'Save to Vocabulary',
                            ),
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
                      'No sample entry found. Try Hola, Gracias, Libro, or Casa.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

              const SizedBox(height: 16),
              const Text(
                'Demo dictionary: Live lookup will be connected later.',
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
