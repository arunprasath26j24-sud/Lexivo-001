# Lexivo

Lexivo is a Flutter vocabulary builder and flashcard trainer with a clean, modular architecture, a cohesive responsive Material 3 design system, and an offline starter lexicon.

## Project Structure

```text
Common-Template/
├── Source-Code/              # Flutter application root
│   ├── assets/
│   │   ├── data/words.json   # Starter vocabulary dataset
│   │   ├── icons/            # App icon assets
│   │   └── images/           # Image assets
│   ├── lib/
│   │   ├── main.dart         # App entry point, theme wiring, bootstrap
│   │   ├── models/           # Data models (WordEntry, WordExample, LexivoCategory, AppSettings, UserProfile)
│   │   ├── screens/          # Splash, Onboarding, Login, Register, Search, SavedWords, Quiz, FillInBlanks, DailyChallenge, LearningProgress, LearningHistory, Profile, AppShell, Home, Library, Practice, WordDetail, Settings
│   │   ├── services/         # LexiconService (search, history, CRUD, persistence), AuthService, LocalStorageService
│   │   ├── theme/            # Design system tokens (colors, spacing, typography, theme)
│   │   └── widgets/          # Reusable UI (LexivoLogo, OnboardingIllustration, VocabularyFlashcard, WordCard, StatCard, AddWordSheet, ResponsiveContent, StateViews)
│   ├── test/widget_test.dart # Widget tests for core flows and responsive layout
│   └── pubspec.yaml          # Dependencies and asset declarations
├── assets/                   # Template screenshots folder
├── apk/                      # Release APK/AAB output folder
└── setup/                    # Template tooling and commit helpers
```

## Design System

- **Colors & Accents (`lib/theme/lexivo_colors.dart`)** — Refined light (`#F5F6FA` canvas) and dark (`#0D1017` canvas) surfaces, semantic status colors (`success`, `warning`, `info`) via `ThemeExtension`, and 4 live-switchable brand accents (**Indigo**, **Teal**, **Rose**, **Amber**).
- **Spacing, Radii & Breakpoints (`lib/theme/lexivo_spacing.dart`)** — 4dp spacing scale (`xxs` 4dp to `xxxl` 48dp), consistent corner radii (`sm` 10dp to `xl` 24dp and `pill`), and responsive breakpoints (`medium: 600`, `expanded: 1024`).
- **Typography (`lib/theme/lexivo_typography.dart`)** — High-legibility Material 3 scale with tight display tracking, comfortable body line heights, and tabular numerals on stats/counters (offline-safe system font stack).
- **Components & Buttons (`lib/theme/lexivo_theme.dart`)** — Unified styling for `FilledButton`, `OutlinedButton`, `ElevatedButton`, `TextButton`, `FloatingActionButton`, `Card`, `Chip`, `SegmentedButton`, `InputDecoration`, `NavigationBar`, `NavigationRail`, `Dialog`, `BottomSheet`, and `SnackBar`.
- **Responsive Layout** — Bottom `NavigationBar` on compact screens (`< 600px`), `NavigationRail` on tablet/desktop (`>= 600px`, extended at `>= 1024px`), centered max-width content containers, and two-column word grids on wide Home and Library views.

## Features Included

- **Splash Screen (`lib/screens/splash_screen.dart` & `lib/widgets/lexivo_logo.dart`)** — Custom vector Lexivo brand logo (`CustomPainter`), ambient gradient backdrop, staggered entrance animations for logo/title/tagline, smooth sliding gradient loading bar, real error + Retry state, cross-fade into onboarding or the app shell, and replay preview from Settings.
- **Onboarding Screens (`lib/screens/onboarding_screen.dart` & `lib/widgets/onboarding_illustration.dart`)** — 4 swipeable feature walkthrough slides (Discover, Organize, Practice, Grow) with theme-aware vector illustrations, highlight chips, clickable dot indicators, Back / Next / Skip / Get Started navigation, and replay access from Settings.
- **Login Screen (`lib/screens/login_screen.dart` & `lib/services/auth_service.dart`)** — Email and password authentication with live regex/length validation, show/hide password toggle, Remember me checkbox, Forgot password dialog, inline error feedback, Demo quick-fill (`demo@lexivo.app` / `Lexivo123`), Continue as Guest mode, link to registration, and Sign out from Settings.
- **Registration Screen (`lib/screens/register_screen.dart`)** — Full name, email, password, and confirm password form with live validation, independent show/hide password toggles, real-time password strength bar (`Weak` / `Fair` / `Good` / `Strong`), duplicate-email check, and instant signed-in entry into the app.
- **Home Dashboard (`lib/screens/home_screen.dart`)** — Time-aware greeting with user avatar (links to Settings), live search bar with instant inline matches and Library jump, gradient Daily Word hero card with shuffle & bookmark controls, horizontal vocabulary **Categories** with live counts (tap to filter Library), **Learning Statistics** (daily goal progress, overall mastery %, and clickable stat cards), quick actions, and responsive recent vocabulary list/grid.
- **Vocabulary Search (`lib/screens/search_screen.dart`)** — Dedicated instant search across words, definitions, examples, parts of speech, and synonyms with match highlighting, status & category filters, relevance vs A–Z sorting, recent search history with delete/clear, quick suggestion chips, and one-tap **Add "`<query>`"** for missing terms.
- **Library** — Live search across terms/definitions/synonyms, status filters (All, Saved, Learning, Mastered), part-of-speech filter chips, swipe-to-delete with Undo, and Add Word modal sheet.
- **Word Details (`lib/screens/word_detail_screen.dart`)** — Rich word profile showing **meaning**, **simple explanation** for beginners, **pronunciation** (with quick copy button), **part of speech**, **word difficulty** meter (`Beginner` / `Intermediate` / `Advanced`) with live level switcher, numbered **examples & usage** sentences (each with a "Why it works" beginner explanation and Copy button), clickable synonym chips that launch instant search, Save & Mastered toggles, full-entry Copy, Edit sheet (with difficulty & simple explanation), and Delete confirmation.
- **Vocabulary Examples (`assets/data/words.json`)** — Every starter vocabulary word includes a plain-English beginner explanation plus 2 relatable example sentences with simple usage notes (also shown on the back of Practice flashcards).
- **Vocabulary Categories (`LexivoCategory`)** — 5 curated topic categories (**Daily life**, **Education**, **Business**, **Technology**, **Communication**) with distinct icons, colors, and live word counts on Home, filter chips in Library, category chips in Word Details, and a Category selector in Add/Edit Word.
- **Saved Words / Bookmarks (`lib/screens/saved_words_screen.dart`)** — Dedicated screen to view, search, filter (status: All / Learning / Mastered + category chips), sort (A–Z), manage (swipe or tap removal with **Undo**, **Clear all** with Undo), and **revisit** bookmarked vocabulary with a live stats summary header, **Revisit** next-word action, **Recently Revisited** history chips, and a **Practice Saved** shortcut.
- **Vocabulary Quiz (`lib/screens/quiz_screen.dart`)** — Interactive multiple-choice quiz with **4 options (A–D)** per question, two modes (**Word → Meaning** & **Meaning → Word**), instant right/wrong feedback banners with beginner explanations, live score & streak counters, quiz results summary with missed-word review links, and Retake support.
- **Fill in the Blanks (`lib/screens/fill_in_blanks_screen.dart`)** — Complete real example sentences with inline blank highlighting, a 4-word bank, toggleable **Show hint** (part of speech, first letter & meaning), instant right/wrong feedback with usage explanation & full sentence, summary screen with missed-word links, and Play Again.
- **Flashcard Practice (`lib/screens/practice_screen.dart` & `lib/widgets/vocabulary_flashcard.dart`)** — True **3D Y-axis flip animations** showing the word, category, part of speech, difficulty, and pronunciation on the front, and the meaning, beginner explanation, example sentence, and synonyms on the back. Includes deck filters (All, Learning, Saved), **Shuffle**, Previous/Next navigation, Still Learning / Mastered grading, and session summary with restart.
- **Daily Vocabulary Challenge (`lib/screens/daily_challenge_screen.dart`)** — Daily curated set of 4 new words with pronunciations, meanings, beginner-friendly usage examples, bookmarking, **Mark Complete** buttons, a live **completion indicator** (circular percentage, step dots, and progress bar), **New Challenge Set** generator, and direct Home banner & Practice shortcuts.
- **Learning Progress (`lib/screens/learning_progress_screen.dart`)** — Live analytics dashboard showing **quiz accuracy ring**, **completed quizzes**, **correct answers**, **learned words**, daily goal & challenge bars, **category mastery breakdown**, **recent quiz history**, quick practice actions, and **Reset progress stats** confirmation.
- **Learning History (`lib/screens/learning_history_screen.dart`)** — Chronological timeline of previously studied words, reviewed flashcards, completed quizzes, Fill in the Blanks runs, and Daily Challenge completions, with live search, activity-type filter chips, tap-to-revisit navigation, swipe-to-delete, and **Clear history** confirmation.
- **User Profile (`lib/screens/profile_screen.dart`)** — Displays personal information (avatar, display name, email, account type, learning focus, bio) with a live **Edit Profile** dialog, **learning statistics** (words learned, saved words, quizzes done, accuracy, daily goal & mastery summary), and working **account options** (Progress, History, Saved Words, Replay Onboarding, Sign out).
- **Settings (`lib/screens/settings_screen.dart`)** — Complete application settings covering **account settings** (User Profile link, validated Change password dialog for registered accounts, Sign out confirmation), **theme selection** (System / Light / Dark + Indigo / Teal / Rose / Amber accents), **notification preferences** (Daily reminders toggle, reminder `TimePicker`, Streak & quiz alerts, Weekly summary), **sound controls** (Sound effects, Auto-play pronunciation, Playback volume slider), adjustable daily review goal, learning history link, reset starter lexicon, splash/onboarding replays, and About dialog.
- **Local Data Persistence (`lib/services/local_storage_service.dart`)** — Automatic offline-first JSON snapshot persistence via `shared_preferences` so **bookmarked words**, custom words, edits, difficulty ratings, **learning history**, **quiz progress & accuracy stats**, daily challenge state, recent searches, and app settings remain saved across app restarts on Android and Web.
- **UX Polish (`lib/widgets/state_views.dart`)** — Reusable `LexivoFadeIn` entrance animations, smooth tab fade transitions, consistent `LexivoEmptyState`, `LexivoErrorState` with **Retry**, `LexivoLoadingView`, inline storage-error recovery banner, and full responsive layouts across compact and wide viewports.

## Running Locally

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Web preview
flutter run                              # Connected Android device or emulator
```

## Verification

```powershell
cd Source-Code
flutter analyze
flutter test
flutter build web --release
```

Latest verified results:
- `flutter analyze`: **No issues found**
- `flutter test`: **25 / 25 tests passing** (zero warnings, covering splash, onboarding, login/registration, home dashboard, search, word details, examples, categories, saved words/bookmarks, quiz modes, fill in the blanks, 3D flashcards, daily challenge, learning progress, learning history, user profile, settings, local persistence, UX state views, and word edit/delete/reset)
- `flutter build web --release`: **Built `build/web` successfully** (Wasm dry run passed)
