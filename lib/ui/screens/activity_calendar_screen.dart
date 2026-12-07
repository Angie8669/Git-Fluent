import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/study_day.dart';
import '../../providers/word_provider.dart';
import '../../services/spaced_repetition.dart';

class ActivityCalendarScreen extends StatefulWidget {
  const ActivityCalendarScreen({super.key});
  @override
  State<ActivityCalendarScreen> createState() => _ActivityCalendarScreenState();
}

class _ActivityCalendarScreenState extends State<ActivityCalendarScreen> {
  DateTime? _month;
  DateTime? _selected;

  Color _color(StudyActivityLevel level) => switch (level) {
    StudyActivityLevel.complete => Colors.green.shade700,
    StudyActivityLevel.partialGoal => Colors.green.shade200,
    StudyActivityLevel.attempted => Colors.yellow.shade200,
    StudyActivityLevel.opened => Colors.grey.shade300,
    StudyActivityLevel.none => Colors.white,
  };

  String _status(StudyActivityLevel level) => switch (level) {
    StudyActivityLevel.complete => 'Goal complete',
    StudyActivityLevel.partialGoal => 'One goal complete',
    StudyActivityLevel.attempted => 'Studied',
    StudyActivityLevel.opened => 'Opened / skipped',
    StudyActivityLevel.none => 'No recorded activity',
  };

  Widget _goalRow(String title, int value, int target, IconData icon) => Row(
    children: [
      Icon(value >= target ? Icons.check_circle_outline : icon, size: 22),
      const SizedBox(width: 12),
      Expanded(child: Text(title)),
      Text('$value / $target', style: const TextStyle(fontWeight: FontWeight.bold)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordProvider>();
    final today = SpacedRepetition.day(provider.now);
    final month = _month ?? DateTime(today.year, today.month);
    final selected = _selected ?? today;
    final day = provider.activity[StudyDay.key(selected)] ?? const StudyDay();
    final loc = MaterialLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final first = DateTime(month.year, month.month);
    final offset = first.weekday % 7;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final entries = provider.activity.entries.where((e) =>
      e.key.startsWith(StudyDay.key(first).substring(0, 7))).map((e) => e.value);
    final selectedFuture = selected.isAfter(today);
    final scheduled = SpacedRepetition.scheduledCountOn(provider.words, selected, today);
    final goals = entries.where((d) => d.level == StudyActivityLevel.complete).length;
    void changeMonth(int delta) => setState(() {
      _month = DateTime(month.year, month.month + delta);
      _selected = _month;
    });
    return Scaffold(
      appBar: AppBar(title: const Text('Study Activity Calendar')),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          if (provider.activityError != null) Text('Activity storage warning: ${provider.activityError}'),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            Row(children: [
              IconButton(onPressed: () => changeMonth(-1), icon: const Icon(Icons.chevron_left), tooltip: 'Previous month'),
              Expanded(child: Text(loc.formatMonthYear(month), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
              IconButton(onPressed: () => changeMonth(1), icon: const Icon(Icons.chevron_right), tooltip: 'Next month'),
            ]),
            Row(children: [for (final name in const ['S','M','T','W','T','F','S']) Expanded(child: Center(child: Text(name)))]),
            const SizedBox(height: 8),
            GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 0.83),
              itemCount: offset + count, itemBuilder: (context, index) {
                final number = index - offset + 1;
                if (number < 1) return const SizedBox.shrink();
                final date = DateTime(month.year, month.month, number);
                final activity = provider.activity[StudyDay.key(date)] ?? const StudyDay();
                final future = date.isAfter(today);
                final upcoming = !date.isBefore(today);
                final reviews = SpacedRepetition.scheduledCountOn(provider.words, date, today);
                final level = future ? StudyActivityLevel.none : activity.level;
                final foreground = level == StudyActivityLevel.complete ? Colors.white : const Color(0xFF263238);
                final isSelected = date == selected;
                final label = '${loc.formatFullDate(date)}, ${future ? 'upcoming' : _status(level)}'
                    '${upcoming && reviews > 0 ? ', $reviews scheduled word reviews' : ''}';
                return Semantics(button: true, selected: isSelected, label: label,
                  child: InkWell(onTap: () => setState(() => _selected = date),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(margin: const EdgeInsets.all(2), padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: _color(level), borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isSelected ? scheme.primary : Colors.grey.shade200, width: isSelected ? 2 : 1)),
                      child: Column(children: [
                        Flexible(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text('$number', key: ValueKey('calendar-date-${StudyDay.key(date)}'),
                                style: TextStyle(fontSize: 11, color: foreground,
                                  fontWeight: date == today ? FontWeight.w600 : FontWeight.normal)),
                            ),
                          ),
                        ),
                        Expanded(flex: 2, child: Center(
                          child: upcoming && reviews > 0
                            ? FittedBox(fit: BoxFit.scaleDown, child: Text('$reviews',
                                key: ValueKey('review-count-${StudyDay.key(date)}'),
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: foreground)))
                            : !upcoming && level == StudyActivityLevel.complete
                              ? Icon(Icons.check, size: 12, color: foreground)
                              : const SizedBox.shrink(),
                        )),
                      ]),
                    ),
                  ));
              }),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: Text('$goals goal ${goals == 1 ? 'day' : 'days'}', style: Theme.of(context).textTheme.bodySmall)),
              TextButton(onPressed: () => setState(() { _month = null; _selected = null; }), child: const Text('Today')),
            ]),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(loc.formatFullDate(selected), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (!selectedFuture) ...[
              const SizedBox(height: 8),
              Row(children: [
                Container(width: 12, height: 12, decoration: BoxDecoration(color: _color(day.level), shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade300))),
                const SizedBox(width: 8), Text(_status(day.level)),
              ]),
              const SizedBox(height: 16),
              _goalRow('Words practiced', day.reviewedWords.length, StudyDay.reviewGoal, Icons.style_outlined),
              if (day.skips > 0) ...[
                const SizedBox(height: 12),
                Text('${day.skips} ${day.skips == 1 ? 'card' : 'cards'} skipped', style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
            if (!selected.isBefore(today) && scheduled > 0) ...[
              if (!selectedFuture) const Divider(height: 28) else const SizedBox(height: 16),
              Row(children: [const Icon(Icons.calendar_today_outlined, size: 20), const SizedBox(width: 12),
                const Expanded(child: Text('Scheduled word reviews')), Text('$scheduled', style: const TextStyle(fontWeight: FontWeight.bold))]),
            ],
          ]))),
        ]),
      )),
    );
  }
}
