# Lexivo

**Lexivo** is a complete, offline-first Flutter vocabulary builder, flashcard trainer, and quiz application crafted with Material 3 design, responsive layouts, smooth animations, and local persistence.

- **Package ID:** `com.lexivo.lexivo`
- **Version:** `1.0.0+1`
- **Platforms:** Android & Web
- **Demo Account:** `demo@lexivo.app` / `Lexivo123` (or **Continue as Guest**)

---

## Project Structure

```text
Common-Template/
├── Source-Code/                         # Flutter application root
│   ├── android/                         # Android host project (label: Lexivo)
│   ├── web/                             # Web host project
│   ├── assets/
│   │   ├── data/words.json              # Offline starter vocabulary dataset (10 curated words)
│   │   ├── icons/                       # App icon assets
│   │   └── images/                      # Image assets
│   ├── lib/
│   │   ├── main.dart                    # Entry point & app startup flow (Splash → Onboarding → Auth → Shell)
│   │   ├── models/
│   │   │   ├── app_settings.dart        # Theme, accent, goal & pronunciation preferences (+ JSON)
│   │   │   ├── user_profile.dart        # Account profile model with initials, goal & bio
│   │   │   └── word_entry.dart          # WordEntry, WordExample, WordDifficulty & LexivoCategory
│   │   ├── services/
│   │   │   ├── auth_service.dart        # Local authentication, validation, registration & password change
│   │   │   ├── lexicon_service.dart     # Core state, CRUD, search, quiz/challenge stats, history & auto-save
│   │   │   ├── local_storage_service.dart # SharedPreferences JSON snapshot persistence
│   │   │   └── speech_service.dart      # Offline TTS pronunciation service (`flutter_tts`)
│   │   ├── theme/
│   │   │   ├── lexivo_colors.dart       # Light/dark surfaces, semantic ThemeExtension & 4 accents
│   │   │   ├── lexivo_spacing.dart      # 4dp spacing scale, radii & responsive breakpoints
│   │   │   ├── lexivo_typography.dart   # Material 3 typography scale (tabular numerals)
│   │   │   └── lexivo_theme.dart        # Unified ThemeData builder
│   │   ├── widgets/
│   │   │   ├── add_word_sheet.dart      # Modal form for adding/editing words
│   │   │   ├── lexivo_logo.dart         # CustomPainter vector brand mark
│   │   │   ├── onboarding_illustration.dart # 4 theme-aware vector onboarding illustrations
│   │   │   ├── responsive_layout.dart   # Max-width responsive content wrapper
│   │   │   ├── state_views.dart         # LexivoFadeIn, EmptyState, ErrorState & LoadingView
│   │   │   ├── stat_card.dart           # Clickable KPI statistic card
│   │   │   ├── vocabulary_flashcard.dart # True 3D Y-axis flipping flashcard widget
│   │   │   └── word_card.dart           # Reusable word row/grid card
│   │   └── screens/
│   │       ├── splash_screen.dart       # Animated splash screen with sliding loader & retry
│   │       ├── onboarding_screen.dart   # 4-slide feature walkthrough
│   │       ├── login_screen.dart        # Validated login with show/hide password, demo & guest mode
│   │       ├── register_screen.dart     # Registration with password strength meter
│   │       ├── app_shell.dart           # Adaptive NavigationBar / NavigationRail shell
│   │       ├── home_screen.dart         # Greeting, search, daily word, challenge, categories & stats
│   │       ├── library_screen.dart      # Full word list with search, filters & swipe-to-delete
│   │       ├── search_screen.dart       # Dedicated instant search with highlights & history
│   │       ├── word_detail_screen.dart  # Meaning, pronunciation, POS, difficulty, examples & synonyms
│   │       ├── saved_words_screen.dart  # Bookmarked words with search, revisit & Undo
│   │       ├── practice_screen.dart     # Flashcard deck trainer with shuffle & grading
│   │       ├── quiz_screen.dart         # 4-option multiple-choice quiz with instant feedback
│   │       ├── fill_in_blanks_screen.dart # Sentence completion with hints & word bank
│   │       ├── daily_challenge_screen.dart # Curated 4-word daily challenge & completion ring
│   │       ├── learning_progress_screen.dart # Quiz accuracy, mastery bars & category breakdown
│   │       ├── learning_history_screen.dart # Searchable activity timeline with revisit & clear
│   │       ├── profile_screen.dart      # Personal info, edit dialog, stats & account options
│   │       └── settings_screen.dart     # Account, theme, accent, notifications, sound & data
│   ├── test/widget_test.dart            # 25 comprehensive widget & persistence tests
│   └── pubspec.yaml                     # Dependencies (`shared_preferences`, `cupertino_icons`)
├── apk/                                 # Generated release APK output (`lexivo-1.0.0.apk`)
├── assets/                              # Template assets / screenshots
└── setup/                               # Template tooling
```

---

## Complete Feature List

1. **Splash Screen** — Custom vector logo, staggered entrance animations, smooth gradient loading bar, error + Retry state, and replay preview in Settings.
2. **Onboarding** — 4 swipeable feature slides (Discover, Organize, Practice, Grow) with theme-aware vector illustrations, highlight chips, clickable dot indicators, Back / Next / Skip / Get Started.
3. **Authentication** — Login (email/password validation, show/hide toggle, Remember me, Forgot password dialog, Demo quick-fill, Guest mode) and Registration (name, email, password, confirm password, live strength bar).
4. **Home Dashboard** — Time-aware greeting with profile avatar, live inline search, gradient Daily Word hero card (shuffle + bookmark), Daily Challenge banner, 5 color-coded category tiles, learning statistics, and recent vocabulary.
5. **Vocabulary Search** — Instant search across terms, meanings, examples, parts of speech, categories, and synonyms with match highlighting, relevance / A–Z sorting, recent search history, and one-tap **Add "`<query>`"**.
6. **Word Details & Examples** — Meaning, beginner-friendly simple explanation, **real spoken pronunciation** via `flutter_tts` (plus auto-play option), part of speech, interactive 3-level difficulty switcher (`Beginner` / `Intermediate` / `Advanced`), numbered usage examples with "Why it works" notes, clickable synonym chips, Save/Master toggles, Copy, Edit, and Delete.
7. **Categories** — 5 curated topic categories (**Daily life**, **Education**, **Business**, **Technology**, **Communication**) with icons, colors, live counts, and Library filter chips.
8. **Saved Words / Bookmarks** — Dedicated favourites screen with live badge count, search, status/category filters, A–Z sort, **Revisit** next-word flow, **Recently Revisited** history chips, swipe/tap removal with Undo, and Clear all with Undo.
9. **Interactive Quiz** — Multiple-choice quiz with 4 options (A–D), two modes (**Word → Meaning** & **Meaning → Word**), instant right/wrong feedback, streak counter, results summary, missed-word review links, and Retake.
10. **Fill in the Blanks** — Real example sentences with inline blank highlighting, 4-word bank, toggleable hint (POS, starting letter, meaning), feedback & full sentence reveal, summary, and Play Again.
11. **3D Flashcards** — Smooth Y-axis 3D flip animation, word/pronunciation/badges on front, meaning/explanation/example/synonyms on back, deck filters, Shuffle, grading, and session summary.
12. **Daily Vocabulary Challenge** — 4 new/unmastered words with usage examples, circular & linear completion indicators, step dots, **Mark Complete** actions, and **New Challenge Set** rotation.
13. **Learning Progress** — Quiz accuracy ring, completed quizzes, correct answers, learned words, daily goal & challenge bars, category mastery breakdown, recent quiz history, and reset option.
14. **Learning History** — Searchable chronological log of studied words, flashcards, quizzes, fill-in-the-blanks, and challenges with type filters, tap-to-revisit, swipe-to-delete, and Clear history.
15. **User Profile** — Personal info card, live **Edit Profile** dialog (name, learning focus, bio), learning statistics, and quick account actions.
16. **Application Settings** — Account options (Profile, validated Change password, Sign out), Theme mode (System / Light / Dark), 4 accent palettes (Indigo, Teal, Rose, Amber), **Pronunciation** controls (Auto-play pronunciation, Speech volume slider, Test pronunciation button), daily goal stepper, and data reset. Unimplemented notification & sound-effect toggles were removed so every control performs real work.
17. **Local Data Persistence** — Automatic offline-first JSON persistence via `shared_preferences` preserving bookmarks, custom/edited words, mastery/difficulty, learning history, quiz stats, daily challenge progress, and all settings across restarts.
18. **UI/UX & Responsive Design** — `LexivoFadeIn` entrance animations, smooth tab transitions, consistent empty/error/loading views, storage-error recovery banner, and adaptive `NavigationBar` (`< 600px`) / `NavigationRail` (`>= 600px`, extended `>= 1024px`) layouts.

---

## Running & Building

```powershell
cd Source-Code
flutter pub get

# Run locally
flutter run -d chrome --web-port=8080   # Web preview
flutter run                              # Connected Android device / emulator

# Verify
flutter analyze
flutter test

# Build release artifacts
flutter build web --release
flutter build apk --release
```

Generated release APK path (local): `apk/lexivo-1.0.0.apk` (built from `Source-Code/build/app/outputs/flutter-apk/app-release.apk`).

---

## Final Verification Status

- `flutter analyze`: **No issues found**
- `flutter test`: **25 / 25 tests passing** (zero warnings)
- `flutter build web --release`: **Built `build/web` successfully** (Wasm dry run passed)
- `flutter build apk --release`: **Built & copied to `apk/lexivo-1.0.0.apk`**
