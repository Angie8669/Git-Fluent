import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/word_provider.dart';
import '../../models/word.dart';
import '../../services/quiz_questions.dart';
import '../../services/spaced_repetition.dart';

class QuizScreen extends StatefulWidget {
  final bool dueOnly;
  final String? bin;
  const QuizScreen({super.key, this.dueOnly = false, this.bin});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late bool _dueOnly = widget.dueOnly;
  final List<ReviewQuestion> _retryRound = [];
  final Map<ReviewQuestion, String> _before = {};
  final Map<ReviewQuestion, String> _after = {};
  final _input = TextEditingController();
  final _scroll = ScrollController();
  List<ReviewQuestion> _round = [];
  final List<ReviewQuestion> _missed = [];
  final Map<ReviewQuestion, String> _responses = {};
  final Set<ReviewQuestion> _corrected = {};
  int _index = 0;
  int _score = 0;
  bool _busy = false;
  bool _revealed = false;
  bool _finished = false;
  bool _countSaved = false;
  bool _retrying = false;
  bool _retried = false;
  bool _retryFeedback = false;
  String? _selected;

  List<ReviewQuestion> get _active => _retrying ? _retryRound : _round;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _clearAnswer() {
    _input.clear();
    _selected = null;
    _revealed = false;
    _retryFeedback = false;
  }

  void _reset() {
    setState(() {
      _round = [];
      _missed.clear();
      _retryRound.clear();
      _before.clear();
      _after.clear();
      _responses.clear();
      _corrected.clear();
      _index = 0;
      _score = 0;
      _finished = false;
      _countSaved = false;
      _retrying = false;
      _retried = false;
      _clearAnswer();
    });
    _scrollToTop();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _start() {
    final provider = context.read<WordProvider>();
    if (provider.isLoading || _busy) return;
    final source = _source(provider).where(quizUsable).toList();
    final words = _dueOnly && widget.bin == null ? (source.take(10).toList()..shuffle())
        : SpacedRepetition.quizWords(source, provider.now);
    final questions = mixedQuestions(words, provider.quizDistractors);
    if (questions.isEmpty) {
      _message('No suitable questions. Save a translated word first.');
      return;
    }
    _reset();
    setState(() => _round = questions);
  }

  List<Word> _source(WordProvider provider) => widget.bin != null
      ? provider.wordsInBin(widget.bin!)
      : _dueOnly ? provider.dueForReview : provider.words;

  Future<void> _saveCompletion(WordProvider provider) async {
    await provider.recordQuiz();
    if (!mounted) return;
    setState(() { _countSaved = provider.error == null; _busy = false; });
    if (!_countSaved) _message(provider.error ?? 'Could not save quiz completion.');
  }

  Future<void> _submit(ReviewQuestion question, bool correct, String response) async {
    final provider = context.read<WordProvider>();
    if (_busy || provider.isLoading || _finished || _retryFeedback) return;
    if (provider.currentVersion(question.word) == null) {
      _reset();
      _message('Vocabulary changed. Start a new quiz.');
      return;
    }
    final before = provider.currentVersion(question.word)!.status;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    if (_retrying) {
      if (correct) await provider.recordCorrection(question.word);
    } else {
      await provider.markReviewed(question.word, knewIt: correct, fromQuiz: true);
    }
    if (!mounted) return;
    if ((!_retrying || correct) && provider.error != null) {
      setState(() => _busy = false);
      _message(provider.error!);
      return;
    }
    if (_retrying) {
      setState(() {
        if (correct) _corrected.add(_missed[_index]);
        _retryFeedback = true;
        _busy = false;
      });
      return;
    }
    final last = _index + 1 == _round.length;
    setState(() {
      _before[question] = before;
      _after[question] = provider.currentVersion(question.word)!.status;
      if (correct) {
        _score++;
      } else {
        _missed.add(question);
        _responses[question] = response;
      }
      if (last) {
        _finished = true;
      } else {
        _index++;
        _clearAnswer();
        _busy = false;
      }
    });
    _scrollToTop();
    if (last) await _saveCompletion(provider);
  }

  void _startRetries() {
    final pool = context.read<WordProvider>().quizDistractors;
    setState(() {
      _retryRound.clear();
      _retryRound.addAll(_missed.map((q) => correctionQuestion(q, pool)));
      _retrying = true;
      _retried = true;
      _finished = false;
      _index = 0;
      _clearAnswer();
    });
    _scrollToTop();
  }

  void _nextRetry() {
    setState(() {
      if (_index + 1 >= _missed.length) {
        _retrying = false;
        _finished = true;
      } else {
        _index++;
      }
      _clearAnswer();
    });
    _scrollToTop();
  }

  List<Widget> _setup(WordProvider provider) {
    final source = _source(provider);
    final usable = source.where(quizUsable).length;
    return [
      const Text('Test Your Knowledge', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      if (!widget.dueOnly && widget.bin == null) SegmentedButton<bool>(
        segments: const [ButtonSegment(value: false, label: Text('All words')),
          ButtonSegment(value: true, label: Text('Due today'))],
        selected: {_dueOnly}, onSelectionChanged: (v) => setState(() => _dueOnly = v.first),
      ),
      const SizedBox(height: 12),
      Text('$usable ${widget.bin ?? (_dueOnly ? 'due' : 'saved')} words available · up to 10 questions'),
      if (usable == 0) Text(widget.bin != null ? 'No words in this mastery bin.' : _dueOnly ? 'You are all caught up!' : 'Save a translated word to get started.'),
      const SizedBox(height: 20),
      FilledButton(onPressed: usable == 0 || provider.isLoading ? null : _start,
        child: const Text('Start Quiz')),
    ];
  }

  List<Widget> _results(WordProvider provider) => [
    const SizedBox(height: 24),
    Icon(Icons.check_circle_outline, size: 72, color: Theme.of(context).colorScheme.primary),
    const SizedBox(height: 16),
    const Text('Practice Complete!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
    Text('First attempt: $_score of ${_round.length}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20)),
    const SizedBox(height: 12),
    if (_busy) const Center(child: CircularProgressIndicator()),
    if (!_countSaved && !_busy) ...[
      const Text('Your answers were saved, but the completed quiz count was not.'),
      OutlinedButton(onPressed: () { setState(() => _busy = true); _saveCompletion(provider); }, child: const Text('Retry saving quiz')),
    ],
    if (_retried) Text('Corrections: ${_corrected.length} of ${_missed.length}', textAlign: TextAlign.center),
    if (_before.isNotEmpty) ...[
      const SizedBox(height: 16),
      Text('Mastery changes · ${_before.keys.where((q) => _before[q] != _after[q]).length} changed',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      for (final q in _round) if (_before.containsKey(q)) ListTile(
        dense: true,
        leading: Icon(_before[q] == _after[q] ? Icons.remove :
          SpacedRepetition.levels.indexOf(_after[q]!) > SpacedRepetition.levels.indexOf(_before[q]!)
            ? Icons.arrow_upward : Icons.arrow_downward),
        title: Text(q.word.term),
        subtitle: Text('${SpacedRepetition.label(_before[q]!)} → ${SpacedRepetition.label(_after[q]!)}'),
      ),
    ],
    if (_missed.isNotEmpty) ...[
      const SizedBox(height: 24),
      const Text('Words to revisit', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      for (final question in _missed) Card(child: ExpansionTile(
        leading: Icon(_corrected.contains(question) ? Icons.check_circle_outline : Icons.refresh),
        title: Text(question.prompt),
        subtitle: Text(_retried
            ? (_corrected.contains(question) ? 'Corrected' : 'Keep practicing')
            : 'Missed: ${_responses[question]}'),
        children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text('Correct answer: ${question.answer}'))],
      )),
      if (!_retried) FilledButton(onPressed: _busy || !_countSaved ? null : _startRetries,
        child: Text('Correct ${_missed.length} ${_missed.length == 1 ? 'Mistake' : 'Mistakes'}')),
    ],
    const SizedBox(height: 20),
    OutlinedButton(onPressed: _busy ? null : _reset, child: const Text('New Quiz')),
  ];

  List<Widget> _question(WordProvider provider) {
    final question = _active[_index];
    final mode = question.mode;
    final disabled = provider.isLoading || _busy || _retryFeedback;
    final colorScheme = Theme.of(context).colorScheme;
    return [
      Text(_retrying ? 'Correct Your Mistakes' : 'Test Your Knowledge',
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(switch (mode) { QuizMode.multipleChoice => 'Multiple Choice', QuizMode.typed => 'Type the Answer', QuizMode.aloud => 'Say It Aloud' }, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(question.instruction),
      const SizedBox(height: 20),
      Text('${_retrying ? 'Retry' : 'Question'} ${_index + 1} of ${_active.length}'),
      const SizedBox(height: 12),
      LinearProgressIndicator(value: _index / _active.length),
      const SizedBox(height: 20),
      Card(clipBehavior: Clip.antiAlias, child: InkWell(
        onTap: mode == QuizMode.aloud && !_revealed && !disabled
            ? () => setState(() => _revealed = true) : null,
        child: SizedBox(height: mode == QuizMode.aloud ? 220 : 150, width: double.infinity,
          child: Padding(padding: const EdgeInsets.all(20), child: Column(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(question.prompt,
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)))),
              if (mode == QuizMode.aloud) ...[
                const SizedBox(height: 16),
                Text(_revealed ? question.answer : 'Tap to reveal', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: colorScheme.primary)),
              ],
            ],
          )),
        ),
      )),
      const SizedBox(height: 16),
      if (mode == QuizMode.multipleChoice) ...[
        for (final option in question.options) Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: OutlinedButton(onPressed: disabled ? null : () => setState(() => _selected = option),
            style: OutlinedButton.styleFrom(backgroundColor: _selected == option ? colorScheme.primaryContainer : null),
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(option))),
        ),
        FilledButton(onPressed: disabled || _selected == null ? null : () => _submit(question, question.accepts(_selected!), _selected!), child: const Text('Submit Answer')),
      ] else if (mode == QuizMode.typed) ...[
        TextField(controller: _input, enabled: !disabled, autocorrect: false,
          enableSuggestions: false, textCapitalization: TextCapitalization.none,
          textInputAction: TextInputAction.done, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Your translation'),
          onChanged: (_) => setState(() {}),
          onSubmitted: (text) { if (!disabled && text.trim().isNotEmpty) _submit(question, question.accepts(text), text.trim()); }),
        const SizedBox(height: 12),
        FilledButton(onPressed: disabled || _input.text.trim().isEmpty ? null : () => _submit(question, question.accepts(_input.text), _input.text.trim()), child: const Text('Submit Answer')),
      ] else if (_revealed) Row(children: [
        Expanded(child: FilledButton(onPressed: disabled ? null : () => _submit(question, true, 'Self-assessed correct'), style: FilledButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white), child: const Text('Correct'))),
        const SizedBox(width: 12),
        Expanded(child: FilledButton(onPressed: disabled ? null : () => _submit(question, false, 'Self-assessed incorrect'), style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white), child: const Text('Incorrect'))),
      ]),
      if (mode != QuizMode.aloud && !_retryFeedback)
        TextButton(onPressed: disabled ? null : () => _submit(question, false, 'Not sure'),
          child: const Text('I don’t know')),
      if (_retryFeedback) ...[
        const SizedBox(height: 12),
        Text(_corrected.contains(_missed[_index]) ? 'Correct!' : 'Answer: ${question.answer}',
          style: TextStyle(color: _corrected.contains(_missed[_index]) ? Colors.green.shade800 : colorScheme.error, fontWeight: FontWeight.bold)),
        FilledButton(onPressed: _nextRetry, child: Text(_index + 1 == _active.length ? 'Finish Corrections' : 'Next Correction')),
      ],
      if (_busy) const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator())),
      const SizedBox(height: 12),
      TextButton(onPressed: disabled && !_retryFeedback ? null : () async {
        final leave = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
          title: const Text('End this quiz?'), content: const Text('Completed answers stay saved. An unfinished round will not count as a completed quiz.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep studying')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('End Quiz'))],
        ));
        if (mounted && leave == true) _reset();
      }, child: const Text('End Quiz')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    return PopScope(canPop: !_busy, child: Scaffold(
      appBar: AppBar(title: const Text('Vocabulary Quiz', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(controller: _scroll, padding: const EdgeInsets.all(24), children: _round.isEmpty
            ? _setup(provider) : _finished ? _results(provider) : _question(provider)),
      )),
    ));
  }
}
