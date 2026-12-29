# Source-Code/ — Lexivo Flutter Application

The Lexivo Flutter application lives here. All `flutter` commands run from this directory.

- **Package ID:** `com.lexivo.lexivo`
- **Version:** `1.0.0+1`
- **Android Launcher Name:** `Lexivo`
- **Platforms:** `android`, `web`

## Structure

- `lib/main.dart` — App entry point and startup flow
- `lib/models/` — `WordEntry`, `WordExample`, `WordDifficulty`, `LexivoCategory`, `AppSettings`, `UserProfile`
- `lib/services/` — `LexiconService`, `AuthService`, `LocalStorageService`, `SpeechService`
- `lib/theme/` — `lexivo_colors.dart`, `lexivo_spacing.dart`, `lexivo_typography.dart`, `lexivo_theme.dart`
- `lib/widgets/` — `LexivoLogo`, `OnboardingIllustration`, `VocabularyFlashcard`, `WordCard`, `StatCard`, `AddWordSheet`, `ResponsiveContent`, `state_views.dart`
- `lib/screens/` — `SplashScreen`, `OnboardingScreen`, `LoginScreen`, `RegisterScreen`, `AppShell`, `HomeScreen`, `LibraryScreen`, `SearchScreen`, `WordDetailScreen`, `SavedWordsScreen`, `PracticeScreen`, `QuizScreen`, `FillInBlanksScreen`, `DailyChallengeScreen`, `LearningProgressScreen`, `LearningHistoryScreen`, `ProfileScreen`, `SettingsScreen`
- `assets/data/words.json` — Offline starter lexicon
- `test/widget_test.dart` — 25 widget and persistence tests

## Commands

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
flutter build web --release
flutter build apk --release
```
