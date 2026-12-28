import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lexivo/main.dart';
import 'package:lexivo/screens/onboarding_screen.dart';
import 'package:lexivo/screens/splash_screen.dart';
import 'package:lexivo/services/lexicon_service.dart';
import 'package:lexivo/theme/lexivo_colors.dart';
import 'package:lexivo/widgets/lexivo_logo.dart';

void main() {
  Future<LexiconService> createLoadedService(WidgetTester tester) async {
    final service = LexiconService();
    await tester.runAsync(service.initialize);
    return service;
  }

  testWidgets('Splash screen shows logo, name, and transitions to onboarding',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    await tester.pumpWidget(
      LexivoApp(
        service: service,
        showSplash: true,
        splashDuration: const Duration(milliseconds: 250),
      ),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(LexivoLogo), findsOneWidget);
    expect(find.text('Lexivo'), findsOneWidget);
    expect(find.text('Master words. Effortlessly.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Learn a richer word every day'), findsOneWidget);
  });

  testWidgets('Onboarding supports Next, Back, Skip, and Get Started',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 4'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 4'), findsOneWidget);
    expect(find.text('Build your personal lexicon'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 4'), findsOneWidget);

    // Jump straight to slide 4 via dot indicator.
    await tester.tap(find.bySemanticsLabel('Go to slide 4'));
    await tester.pumpAndSettle();
    expect(find.text('4 / 4'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(service.settings.hasCompletedOnboarding, isTrue);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);
  });

  testWidgets('Onboarding Skip completes onboarding immediately',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(service.settings.hasCompletedOnboarding, isTrue);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);
  });

  testWidgets('Lexivo loads starter words and navigates across tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();
    await tester.pumpWidget(LexivoApp(service: service, showSplash: false));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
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

    // Open Settings tab and switch theme mode and accent palette.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(service.settings.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();
    expect(service.settings.accent, LexivoAccent.teal);
  });

  testWidgets('Wide layout switches to NavigationRail',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();
    await tester.pumpWidget(LexivoApp(service: service, showSplash: false));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);
  });

  testWidgets('Adding a new word updates library and counts',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();
    await tester.pumpWidget(LexivoApp(service: service, showSplash: false));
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
