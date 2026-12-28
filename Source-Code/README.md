# Source-Code/ — Lexivo Flutter App

The Lexivo Flutter application lives here. All `flutter` commands run from this directory.

## Folders

- `lib/theme/` — `lexivo_colors.dart`, `lexivo_spacing.dart`, `lexivo_typography.dart`, `lexivo_theme.dart`
- `lib/screens/` — `SplashScreen`, `OnboardingScreen`, `LoginScreen`, `RegisterScreen`, `SearchScreen`, `SavedWordsScreen`, `QuizScreen`, `FillInBlanksScreen`, `DailyChallengeScreen`, `LearningProgressScreen`, `LearningHistoryScreen`, `ProfileScreen`, `AppShell`, `HomeScreen`, `LibraryScreen`, `PracticeScreen`, `WordDetailScreen`, `SettingsScreen`
- `lib/widgets/` — `LexivoLogo`, `OnboardingIllustration`, `VocabularyFlashcard`, `WordCard`, `StatCard`, `AddWordSheet`, `ResponsiveContent`, `state_views.dart`
- `lib/models/` — `WordEntry`, `WordExample`, `LexivoCategory`, `AppSettings`, `UserProfile`
- `lib/services/` — `LexiconService`, `AuthService`, `LocalStorageService`
- `assets/data/` — `words.json` starter dataset
- `assets/images/` — image assets
- `assets/icons/` — icon assets

## Commands

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run
flutter build apk --release
```
