
import 'dictionary_lookup_screen.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../models/word.dart';
import '../../services/word_text.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key});

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  String _search = '';

  
Future<void> _showAddWordDialog() async {
  String spanish = '';
  String english = '';

  final formKey = GlobalKey<FormState>();

  final newWord = await showDialog<Map<String, String>>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Add New Word'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Spanish word',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  spanish = value.trim();
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a Spanish word';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'English meaning',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  english = value.trim();
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an English meaning';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, {
                  'spanish': spanish,
                  'english': english,
                });
              }
            },
            child: const Text('Add Word'),
          ),
        ],
      );
    },
  );

  if (!mounted || newWord == null) return;

  final provider = context.read<WordProvider>();
  if (provider.isLoading) return;
  await provider.addWord(Word(
    term: newWord['spanish']!,
    translation: newWord['english']!,
    language: 'es',
    createdAt: DateTime.now(),
  ));
  _showError(provider);
}



Future<void> _deleteWord(Word word) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Delete Word?'),
        content: Text(
          'Remove "${word.term}" from your vocabulary?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Delete'),
          ),
        ],
      );
    },
  );

  if (!mounted || confirmed != true) return;

  final provider = context.read<WordProvider>();
  if (provider.isLoading) return;
  await provider.deleteWord(word.id!);
  _showError(provider);
}



Future<void> _editWord(Word word) async {
  String spanish = word.term;
  String english = word.translation;

  final formKey = GlobalKey<FormState>();

  final updatedWord = await showDialog<Map<String, String>>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Edit Word'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: spanish,
                decoration: const InputDecoration(
                  labelText: 'Spanish word',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  spanish = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a Spanish word';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: english,
                decoration: const InputDecoration(
                  labelText: 'English meaning',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  english = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an English meaning';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, {
                  'spanish': spanish.trim(),
                  'english': english.trim(),
                });
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      );
    },
  );

  if (!mounted || updatedWord == null) return;

  final provider = context.read<WordProvider>();
  if (provider.isLoading) return;
  // A changed word needs to be studied again; clear its review dates.
  final changed = word.term != updatedWord['spanish']!.trim().toLowerCase() ||
      word.translation != updatedWord['english']!.trim().toLowerCase();
  if (!changed) return;
  await provider.updateWord(Word(
    id: word.id,
    term: updatedWord['spanish']!,
    translation: updatedWord['english']!,
    definition: word.definition,
    language: word.language,
    notes: word.notes,
    createdAt: word.createdAt,
  ));
  _showError(provider);
}




  void _showError(WordProvider provider) {
    if (!mounted || provider.error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.error!)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final words = provider.words;
    final filteredWords = words.where((word) {
      final spanish = wordSearchKey(word.term);
      final english = wordSearchKey(word.translation);
      final query = wordSearchKey(_search);

      return spanish.contains(query) || english.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Vocabulary',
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
                'Your Word Collection',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${words.length} saved words',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),

              // Search bar
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search your vocabulary',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _search = value;
                  });
                },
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
              const DictionaryLookupScreen(),
        ),
      );
    },
    icon: const Icon(Icons.search),
    label: const Text('Look Up Word'),
  ),
),
const SizedBox(height: 12),




              // Add word button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: provider.isLoading ? null : _showAddWordDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add New Word'),
                ),
              ),
              const SizedBox(height: 24),

              // Vocabulary cards
              if (filteredWords.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No matching words found.'),
                  ),
                )
              else
                ...filteredWords.map(
                  (word) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: const CircleAvatar(
                        child: Icon(Icons.translate),
                      ),
                      title: Text(
                        word.term,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      
subtitle: Text(
  word.translation,
  style: const TextStyle(fontSize: 16),
),

trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      icon: const Icon(Icons.edit_outlined),
      tooltip: 'Edit word',
      onPressed: provider.isLoading ? null : () {
        _editWord(word);
      },
    ),
    IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: 'Delete word',
      onPressed: provider.isLoading ? null : () {
        _deleteWord(word);
      },
    ),
  ],
),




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
