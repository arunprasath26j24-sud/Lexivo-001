import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexivo/main.dart';
import 'package:lexivo/models/word_entry.dart';
import 'package:lexivo/screens/saved_words_screen.dart';
import 'package:lexivo/screens/daily_challenge_screen.dart';
import 'package:lexivo/screens/fill_in_blanks_screen.dart';
import 'package:lexivo/screens/learning_history_screen.dart';
import 'package:lexivo/screens/learning_progress_screen.dart';
import 'package:lexivo/screens/login_screen.dart';
import 'package:lexivo/screens/onboarding_screen.dart';
import 'package:lexivo/screens/profile_screen.dart';
import 'package:lexivo/screens/quiz_screen.dart';
import 'package:lexivo/screens/register_screen.dart';
import 'package:lexivo/screens/search_screen.dart';
import 'package:lexivo/screens/settings_screen.dart';
import 'package:lexivo/screens/splash_screen.dart';
import 'package:lexivo/services/auth_service.dart';
import 'package:lexivo/services/lexicon_service.dart';
import 'package:lexivo/theme/lexivo_colors.dart';
import 'package:lexivo/widgets/lexivo_logo.dart';
import 'package:lexivo/widgets/state_views.dart';
import 'package:lexivo/widgets/vocabulary_flashcard.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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

  testWidgets('Onboarding navigates and transitions to Login screen',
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

    await tester.tap(find.bySemanticsLabel('Go to slide 4'));
    await tester.pumpAndSettle();
    expect(find.text('4 / 4'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(service.settings.hasCompletedOnboarding, isTrue);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Login validates fields, toggles password, and signs in with demo',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    final authService = AuthService();
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(
        service: service,
        authService: authService,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    // Empty submit triggers validation errors.
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    // Invalid email + short password trigger specific validation.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'not-an-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid email address (e.g. name@example.com).'),
      findsOneWidget,
    );
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );

    // Show / hide password toggle switches obscureText.
    final passwordFieldFinder = find.descendant(
      of: find.widgetWithText(TextFormField, 'Password'),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(passwordFieldFinder).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(passwordFieldFinder).obscureText,
      isFalse,
    );
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(passwordFieldFinder).obscureText, isTrue);

    // Wrong credentials show inline error banner.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'wrong@lexivo.app',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'wrongpass',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(
      find.text('Incorrect email or password. Try the demo account below.'),
      findsOneWidget,
    );

    // Quick-fill demo credentials and sign in successfully.
    await tester.tap(find.text('Fill demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(authService.isSignedIn, isTrue);
    expect(authService.currentUser?.email, AuthService.demoEmail);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);
  });

  testWidgets('Guest login opens app and Sign out returns to Login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    final authService = AuthService();
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(
        service: service,
        authService: authService,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(authService.currentUser?.isGuest, isTrue);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Guest Learner'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(authService.isSignedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Registration validates fields and creates a new account',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    final authService = AuthService();
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(
        service: service,
        authService: authService,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Register screen from Login.
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    // Empty submit validates all 4 required fields.
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    // Mismatched passwords caught.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Maya Patel',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      AuthService.demoEmail,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'StrongPass1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'Different1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Strong'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    // Duplicate email rejected.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'StrongPass1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );

    // Unique email succeeds and signs user in.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'maya@lexivo.app',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(authService.isSignedIn, isTrue);
    expect(authService.currentUser?.displayName, 'Maya Patel');
    expect(authService.currentUser?.email, 'maya@lexivo.app');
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
    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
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
    await tester.enterText(
      find.widgetWithText(TextField, 'Search words, definitions, or synonyms'),
      'Lucid',
    );
    await tester.pumpAndSettle();
    expect(find.text('Lucid'), findsWidgets);
    expect(find.text('Ephemeral'), findsNothing);

    // Clear search works.
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(
          TextField,
          'Search words, definitions, or synonyms',
        ),
        matching: find.byTooltip('Clear search'),
      ),
    );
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
    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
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
    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    final initialCount = service.totalCount;

    await tester.tap(find.byTooltip('Add word'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Word *'),
      'Serendipity',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meaning *'),
      'Finding valuable things by chance.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Word'));
    await tester.pumpAndSettle();

    expect(service.totalCount, initialCount + 1);
    expect(find.text('Serendipity'), findsWidgets);
  });

  testWidgets('Home dashboard greeting, daily shuffle, search, and categories',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    final authService = AuthService();
    service.completeOnboarding();
    await authService.signIn(
      email: AuthService.demoEmail,
      password: AuthService.demoPassword,
    );

    await tester.pumpWidget(
      LexivoApp(
        service: service,
        authService: authService,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    // Greeting includes signed-in user's first name.
    expect(find.textContaining('Alex'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Learning statistics'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Overall mastery'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Overall mastery'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget);

    // Scroll back up to top for daily word shuffle & search.
    await tester.scrollUntilVisible(
      find.byTooltip('Next daily word'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );

    // Daily word shuffle cycles to the next word.
    final firstDaily = service.wordOfTheDay?.term;
    await tester.tap(find.byTooltip('Next daily word'));
    await tester.pumpAndSettle();
    expect(service.wordOfTheDay?.term, isNot(firstDaily));

    // Inline search finds matching words and opens Library pre-filtered.
    final homeSearchField = find.widgetWithText(
      TextField,
      'Search vocabulary, meanings, or synonyms',
    );
    await tester.scrollUntilVisible(
      homeSearchField,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(homeSearchField, 'Catalyst');
    await tester.pumpAndSettle();
    expect(find.text('See all in Library'), findsOneWidget);

    await tester.tap(find.text('See all in Library'));
    await tester.pumpAndSettle();
    expect(find.text('Search words, definitions, or synonyms'), findsOneWidget);
    expect(find.text('Catalyst'), findsWidgets);

    // Return to Home and tap a category to filter Library.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final dailyLifeCard = find.text('Daily life').first;
    await tester.scrollUntilVisible(
      dailyLifeCard,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(dailyLifeCard);
    await tester.pumpAndSettle();
    await tester.tap(dailyLifeCard);
    await tester.pumpAndSettle();
    expect(find.text('Search words, definitions, or synonyms'), findsOneWidget);
    expect(find.text('Ephemeral'), findsWidgets);
    expect(find.text('Resilient'), findsWidgets);
  });

  testWidgets('Search screen filters instantly, tracks history, and adds word',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    // Open SearchScreen from AppBar.
    await tester.tap(find.byTooltip('Search vocabulary'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(find.text('QUICK SUGGESTIONS'), findsOneWidget);

    // Tap a quick suggestion to search immediately and record history.
    await tester.tap(find.widgetWithText(ActionChip, 'Ephemeral'));
    await tester.pumpAndSettle();
    expect(find.text('1 result for "Ephemeral"'), findsOneWidget);
    expect(service.recentSearches, contains('Ephemeral'));

    // Search by synonym shows synonym badge.
    await tester.enterText(find.byType(TextField), 'fleeting');
    await tester.pumpAndSettle();
    expect(find.text('syn: fleeting'), findsOneWidget);

    // Missing query offers one-tap Add button.
    await tester.enterText(find.byType(TextField), 'Zenith');
    await tester.pumpAndSettle();
    expect(find.text('No matches found for "Zenith".'), findsOneWidget);
    expect(find.text('Add "Zenith"'), findsOneWidget);

    await tester.tap(find.text('Add "Zenith"'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meaning *'),
      'The time at which something is most powerful.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add Word'));
    await tester.pumpAndSettle();

    expect(find.text('1 result for "Zenith"'), findsOneWidget);
  });

  testWidgets('Word details shows meaning, pronunciation, POS, and difficulty',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    // Open Word Details from Home hero card.
    await tester.tap(find.text('Explore word'));
    await tester.pumpAndSettle();

    expect(find.text('Word Details'), findsOneWidget);
    expect(find.text('MEANING'), findsOneWidget);
    expect(find.text('WORD PROFILE'), findsOneWidget);
    expect(find.text('Ephemeral'), findsOneWidget);
    expect(find.text('/ɪˈfɛm.ər.əl/'), findsWidgets);
    expect(find.text('Adjective'), findsWidgets);
    expect(find.text('Advanced'), findsWidgets);
    expect(find.text('3/3 · Advanced'), findsOneWidget);

    // Switch difficulty interactively to Beginner.
    await tester.tap(find.text('Beginner'));
    await tester.pumpAndSettle();
    expect(find.text('1/3 · Beginner'), findsOneWidget);
    expect(service.findById('w1')?.difficulty, WordDifficulty.beginner);

    // Beginner explanation and multiple usage examples are shown.
    expect(find.text('SIMPLE EXPLANATION'), findsOneWidget);
    expect(find.text('EXAMPLES & USAGE'), findsOneWidget);
    expect(find.textContaining('Why it works:'), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('social media trends are ephemeral'),
      200,
    );
    expect(
      find.textContaining('social media trends are ephemeral'),
      findsOneWidget,
    );
  });

  testWidgets('Every starter word has a simple explanation and example usage',
      (WidgetTester tester) async {
    final service = await createLoadedService(tester);
    expect(service.words, isNotEmpty);
    for (final word in service.words) {
      expect(
        word.simpleExplanation.trim(),
        isNotEmpty,
        reason: '${word.term} is missing a simpleExplanation',
      );
      expect(
        word.allExamples.length,
        greaterThanOrEqualTo(2),
        reason: '${word.term} should have at least 2 examples',
      );
      for (final example in word.allExamples) {
        expect(example.sentence.trim(), isNotEmpty);
        expect(example.explanation.trim(), isNotEmpty);
      }
    }
  });

  testWidgets('All 5 vocabulary categories are populated and filterable',
      (WidgetTester tester) async {
    final service = await createLoadedService(tester);
    for (final category in LexivoCategory.values) {
      expect(
        service.countByCategory(category),
        greaterThanOrEqualTo(1),
        reason: '${category.label} should have at least 1 word',
      );
    }

    final businessWords =
        service.filterWords(category: LexivoCategory.business);
    expect(businessWords.map((w) => w.term), containsAll(['Pragmatic', 'Catalyst']));

    final commWords =
        service.filterWords(category: LexivoCategory.communication);
    expect(commWords.map((w) => w.term), containsAll(['Eloquent', 'Concise']));
  });

  testWidgets('Bookmarks screen saves, removes with Undo, and clears all',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    final initialSaved = service.savedCount;
    expect(initialSaved, 4);

    // Open SavedWordsScreen from top AppBar badge button.
    await tester.tap(find.byTooltip('Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedWordsScreen), findsOneWidget);
    expect(find.text('Saved Words (4)'), findsOneWidget);

    // Search inside saved words works live.
    await tester.enterText(
      find.widgetWithText(TextField, 'Search saved words...'),
      'Synthesize',
    );
    await tester.pumpAndSettle();
    expect(find.text('Synthesize'), findsWidgets);
    expect(find.text('Ephemeral'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Ephemeral'), findsWidgets);

    // Revisit opens Word Details and records revisit history.
    await tester.tap(find.text('Revisit'));
    await tester.pumpAndSettle();
    expect(find.text('Word Details'), findsOneWidget);
    expect(service.recentlyRevisitedSavedWords, isNotEmpty);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('RECENTLY REVISITED'), findsOneWidget);

    // Remove one bookmark and verify Undo restores it.
    await tester.tap(find.byTooltip('Remove bookmark').first);
    await tester.pumpAndSettle();
    expect(service.savedCount, 3);
    expect(find.text('Saved Words (3)'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(service.savedCount, 4);
    expect(find.text('Saved Words (4)'), findsOneWidget);

    // Clear all saved words with confirmation dialog.
    await tester.tap(find.byTooltip('Clear all saved words'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear all'));
    await tester.pumpAndSettle();

    expect(service.savedCount, 0);
    expect(find.text('No saved words yet'), findsOneWidget);

    // Undo restores all cleared bookmarks.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(service.savedCount, 4);
  });

  testWidgets('Vocabulary quiz shows 4 options, feedback, and results summary',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(
          service: service,
          questionCount: 2,
          deterministic: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 4 options (A, B, C, D) visible.
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);

    // Deterministic mode places target as option A.
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Correct! Great job.'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);

    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 2'), findsOneWidget);

    // Tap B (wrong option) to verify wrong-answer feedback.
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not quite'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('View Results'), 150);
    await tester.tap(find.text('View Results'));
    await tester.pumpAndSettle();
    expect(find.text('You scored 1 out of 2 (50%)'), findsOneWidget);
    expect(find.text('WORDS TO REVIEW'), findsOneWidget);
    expect(service.quizzesCompleted, 1);

    // Retake resets the quiz cleanly.
    await tester.tap(find.text('Retake Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
  });

  testWidgets('Fill in the blanks masks term, shows hint, and scores answers',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: FillInBlanksScreen(
          service: service,
          questionCount: 2,
          deterministic: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sentence 1 of 2'), findsOneWidget);
    expect(find.text('COMPLETE THE SENTENCE'), findsOneWidget);

    // Hint reveals part of speech & first letter.
    await tester.tap(find.text('Show hint'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hint: Adjective'), findsOneWidget);

    // Pick correct word (deterministic target #1 is Ephemeral).
    await tester.tap(find.text('Ephemeral'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Spot on!'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Next Sentence'), 150);
    await tester.tap(find.text('Next Sentence'));
    await tester.pumpAndSettle();
    expect(find.text('Sentence 2 of 2'), findsOneWidget);

    // Pick wrong word to verify corrective feedback.
    await tester.tap(find.text('Ephemeral'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The correct word is "Lucid".'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('View Summary'), 150);
    await tester.tap(find.text('View Summary'));
    await tester.pumpAndSettle();
    expect(find.text('You completed 1 of 2 sentences (50%)'), findsOneWidget);
    expect(find.text('Play Again'), findsOneWidget);
  });

  testWidgets('VocabularyFlashcard performs 3D flip between front and back',
      (WidgetTester tester) async {
    final service = await createLoadedService(tester);
    final word = service.words.first;
    var flipped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => VocabularyFlashcard(
              word: word,
              isFlipped: flipped,
              onTap: () => setState(() => flipped = !flipped),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tap card to reveal definition'), findsOneWidget);
    expect(find.text(word.definition), findsNothing);

    await tester.tap(find.byType(VocabularyFlashcard));
    await tester.pumpAndSettle();

    expect(find.text('Tap card to flip back'), findsOneWidget);
    expect(find.text(word.definition), findsOneWidget);

    await tester.tap(find.byType(VocabularyFlashcard));
    await tester.pumpAndSettle();

    expect(find.text('Tap card to reveal definition'), findsOneWidget);
  });

  testWidgets('Daily vocabulary challenge tracks progress and completion',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    // Home displays the Daily Vocabulary Challenge banner.
    expect(find.text('Daily Vocabulary Challenge'), findsOneWidget);
    expect(find.text('0 of 4 new words completed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Start'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.byType(DailyChallengeScreen), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('0 of 4 completed'), findsOneWidget);

    // Complete all 4 challenge words.
    for (var i = 0; i < 4; i++) {
      final markButton = find.text('Mark Complete').first;
      await tester.scrollUntilVisible(markButton, 200);
      await tester.tap(markButton);
      await tester.pumpAndSettle();
    }

    expect(service.isDailyChallengeComplete, isTrue);
    await tester.scrollUntilVisible(find.text('100%'), -200);
    await tester.ensureVisible(find.text('New Challenge Set'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('All 4 words completed!'), findsOneWidget);
    expect(find.text('New Challenge Set'), findsOneWidget);

    // New Challenge Set resets completion and rotates words.
    await tester.tap(find.text('New Challenge Set'));
    await tester.pumpAndSettle();
    expect(service.isDailyChallengeComplete, isFalse);
    await tester.scrollUntilVisible(find.text('0%'), -200);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('Learning progress screen shows quizzes, accuracy, and reset',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.recordQuizResult(correct: 4, total: 5);
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    // Open Learning Progress from AppBar icon button.
    await tester.tap(find.byTooltip('Learning progress'));
    await tester.pumpAndSettle();

    expect(find.byType(LearningProgressScreen), findsOneWidget);
    expect(find.text('QUIZ ACCURACY'), findsOneWidget);
    expect(find.text('80%'), findsWidgets);
    expect(find.text('4 of 5 correct'), findsOneWidget);
    expect(find.text('Completed quizzes'), findsOneWidget);
    expect(find.text('Correct answers'), findsOneWidget);
    expect(find.text('Learned words'), findsOneWidget);

    // Recent quiz history visible after scrolling.
    await tester.scrollUntilVisible(find.text('4 / 5 correct'), 200);
    expect(find.text('4 / 5 correct'), findsOneWidget);

    // Reset stats clears quiz history.
    await tester.tap(find.byTooltip('Reset progress stats'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();

    expect(service.quizzesCompleted, 0);
    expect(service.quizHistory, isEmpty);
  });

  testWidgets('Learning history records activities, filters, and clears',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    service.markRevisited('w1');
    service.recordQuizResult(correct: 4, total: 5);
    service.recordFillBlanksResult(correct: 3, total: 4);

    await tester.pumpWidget(
      MaterialApp(
        home: LearningHistoryScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learning History'), findsOneWidget);
    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Ephemeral'), findsOneWidget);
    expect(find.text('Vocabulary Quiz'), findsOneWidget);
    expect(find.text('Fill in the Blanks'), findsOneWidget);

    // Filter by Quiz only.
    final quizChip = find.widgetWithText(ChoiceChip, 'Quiz');
    await tester.ensureVisible(quizChip);
    await tester.pumpAndSettle();
    await tester.tap(quizChip);
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary Quiz'), findsOneWidget);
    expect(find.text('Ephemeral'), findsNothing);

    // Clear history confirmation dialog.
    await tester.tap(find.byTooltip('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await tester.pumpAndSettle();

    expect(service.learningHistory, isEmpty);
    expect(find.text('No learning history yet'), findsOneWidget);
  });

  testWidgets('User profile displays personal info, stats, and edits profile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    final authService = AuthService();
    await authService.signIn(
      email: AuthService.demoEmail,
      password: AuthService.demoPassword,
    );
    service.recordQuizResult(correct: 4, total: 5);

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          service: service,
          authService: authService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('User Profile'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsWidgets);
    expect(find.text(AuthService.demoEmail), findsWidgets);
    expect(find.text('Standard Account'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Words learned'), 150);
    expect(find.text('Words learned'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);

    // Edit profile updates personal info live.
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Alex Morgan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Learning focus'),
      'Business presentations',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(authService.currentUser?.displayName, 'Alex Morgan');
    expect(authService.currentUser?.learningGoal, 'Business presentations');
    await tester.scrollUntilVisible(find.text('Alex Morgan'), -150);
    expect(find.text('Alex Morgan'), findsWidgets);
  });

  testWidgets('Application settings toggles notifications, sound, and password',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = await createLoadedService(tester);
    final authService = AuthService();
    service.completeOnboarding();
    await authService.signIn(
      email: AuthService.demoEmail,
      password: AuthService.demoPassword,
    );

    await tester.pumpWidget(
      LexivoApp(
        service: service,
        authService: authService,
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Change password dialog updates account password.
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Current password'),
      AuthService.demoPassword,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'New password'),
      'NewLexivo99',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm new password'),
      'NewLexivo99',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Update'));
    await tester.pumpAndSettle();
    expect(find.text('Password updated successfully.'), findsOneWidget);

    // Notification preferences toggle live.
    final settingsScrollable = find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Weekly summary'),
      200,
      scrollable: settingsScrollable,
    );
    await tester.ensureVisible(find.text('Weekly summary'));
    await tester.pumpAndSettle();
    expect(service.settings.weeklySummaryEnabled, isFalse);
    await tester.tap(find.text('Weekly summary'));
    await tester.pumpAndSettle();
    expect(service.settings.weeklySummaryEnabled, isTrue);

    // Sound controls toggle live.
    await tester.scrollUntilVisible(
      find.text('Auto-play pronunciation'),
      200,
      scrollable: settingsScrollable,
    );
    await tester.ensureVisible(find.text('Auto-play pronunciation'));
    await tester.pumpAndSettle();
    expect(service.settings.autoPronounceEnabled, isFalse);
    await tester.tap(find.text('Auto-play pronunciation'));
    await tester.pumpAndSettle();
    expect(service.settings.autoPronounceEnabled, isTrue);
  });

  testWidgets('Local persistence restores bookmarks, history, progress, and settings',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    // Session 1: make changes across bookmarks, words, history, quizzes, settings.
    final firstSession = await createLoadedService(tester);
    firstSession.setSaved('w2', true);
    firstSession.addWord(
      term: 'Clarity',
      phonetic: '/ˈklær.ɪ.ti/',
      partOfSpeech: 'Noun',
      definition: 'The quality of being coherent and intelligible.',
      example: 'Write with clarity so every reader follows along.',
      category: LexivoCategory.communication,
    );
    firstSession.markRevisited('w2');
    firstSession.recordQuizResult(correct: 4, total: 5);
    firstSession.setThemeMode(ThemeMode.dark);
    firstSession.setDailyGoal(12);
    firstSession.setWeeklySummaryEnabled(true);
    await tester.runAsync(firstSession.persist);
    firstSession.dispose();

    // Session 2: simulate app restart with a brand-new LexiconService.
    final restarted = LexiconService();
    await tester.runAsync(restarted.initialize);

    expect(restarted.findById('w2')?.isSaved, isTrue);
    expect(restarted.words.any((w) => w.term == 'Clarity'), isTrue);
    expect(restarted.learningHistory, isNotEmpty);
    expect(restarted.quizzesCompleted, 1);
    expect(restarted.quizCorrectTotal, 4);
    expect(restarted.quizAttemptedTotal, 5);
    expect(restarted.settings.themeMode, ThemeMode.dark);
    expect(restarted.settings.dailyGoal, 12);
    expect(restarted.settings.weeklySummaryEnabled, isTrue);
    restarted.dispose();
  });

  testWidgets('UX state views render loading, empty, and retryable error',
      (WidgetTester tester) async {
    var retried = false;

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LexivoLoadingView(label: 'Syncing words...')),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Syncing words...'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LexivoEmptyState(
            icon: Icons.inbox_outlined,
            title: 'Nothing here',
            message: 'Try adding a word.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nothing here'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LexivoErrorState(
            message: 'Could not load data.',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load data.'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets('Word edit, delete, quiz mode switch, and resetToSeed work',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final service = await createLoadedService(tester);
    service.completeOnboarding();

    await tester.pumpWidget(
      LexivoApp(service: service, showSplash: false, showLogin: false),
    );
    await tester.pumpAndSettle();

    // Open Word Details, edit the term, and verify update.
    await tester.tap(find.text('Explore word'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit word'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Word *'),
      'Ephemeral+',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Ephemeral+'), findsWidgets);

    // Delete word via confirmation dialog.
    await tester.tap(find.byTooltip('Delete word'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(service.totalCount, 9);

    // Switch quiz mode between Word → Meaning and Meaning → Word.
    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(
          service: service,
          questionCount: 2,
          deterministic: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('WHAT IS THE MEANING OF'), findsOneWidget);
    await tester.tap(find.text('Meaning → Word'));
    await tester.pumpAndSettle();
    expect(find.text('WHICH WORD MATCHES'), findsOneWidget);

    // resetToSeed restores original 10 words and clears quiz stats.
    service.recordQuizResult(correct: 2, total: 2);
    await tester.runAsync(service.resetToSeed);
    expect(service.totalCount, 10);
    expect(service.quizzesCompleted, 0);
    expect(service.findById('w1')?.term, 'Ephemeral');
  });
}
