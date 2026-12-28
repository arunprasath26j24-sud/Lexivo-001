import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexivo/main.dart';
import 'package:lexivo/services/lexicon_service.dart';

void main() {
  Future<LexiconService> createLoadedService(WidgetTester tester) async {
    final service = LexiconService();
    await tester.runAsync(service.initialize);
    return service;
  }

  testWidgets('Lexivo loads starter words and navigates across tabs',
      (WidgetTester tester) async {
    final service = await createLoadedService(tester);
    await tester.pumpWidget(LexivoApp(service: service));
    await tester.pumpAndSettle();

    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);
    expect(find.text('Ephemeral'), findsWidgets);

    // Open Library tab.
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Search words, definitions, or synonyms'), findsOneWidget);
    expect(find.text('All (10)'), findsOneWidget);

    // Filter search works live.
    await tester.enterText(find.byType(TextField), 'Lucid');
    await tester.pumpAndSettle();
    expect(find.text('Lucid'), findsWidgets);
    expect(find.text('Ephemeral'), findsNothing);

    // Clear search works.
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Ephemeral'), findsWidgets);

    // Open Practice tab and flip a flashcard.
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Tap card to reveal definition'), findsOneWidget);
    await tester.tap(find.text('Show Answer'));
    await tester.pumpAndSettle();
    expect(find.text('Tap card to flip back'), findsOneWidget);

    // Mark mastered advances and increments reviewed count.
    await tester.tap(find.text('Mastered'));
    await tester.pumpAndSettle();
    expect(service.reviewedToday, 1);

    // Open Settings tab and switch theme mode.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(service.settings.themeMode, ThemeMode.dark);
  });

  testWidgets('Adding a new word updates library and counts',
      (WidgetTester tester) async {
    final service = await createLoadedService(tester);
    await tester.pumpWidget(LexivoApp(service: service));
    await tester.pumpAndSettle();

    final initialCount = service.totalCount;

    await tester.tap(find.byTooltip('Add word'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Word *'),
      'Serendipity',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Definition *'),
      'Finding valuable things by chance.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Word'));
    await tester.pumpAndSettle();

    expect(service.totalCount, initialCount + 1);
    expect(find.text('Serendipity'), findsWidgets);
  });
}
