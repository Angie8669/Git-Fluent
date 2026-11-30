import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:git_fluent/main.dart';
import 'package:git_fluent/providers/word_provider.dart';
import 'package:git_fluent/repositories/local_word_repo.dart';

void main() {
  testWidgets('Launch app and open saved vocabulary', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = WordProvider(LocalWordRepository());
    // Load assets before pumping the app to avoid pending asset I/O in the test.
    await tester.runAsync(() => provider.loadWords());
    expect(provider.error, isNull);
    expect(provider.initialized, isTrue);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: provider,
      child: const GitFluentApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Git Fluent!'), findsOneWidget);
    await tester.tap(find.text('Words'));
    await tester.pumpAndSettle();
    expect(find.text('My Vocabulary'), findsOneWidget);
    expect(find.text('4 saved words'), findsOneWidget);
    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.text('Card 1 of 4'), findsOneWidget);
  });
}
