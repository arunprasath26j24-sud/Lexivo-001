# Lexivo

Lexivo is a Flutter vocabulary builder and flashcard trainer with a clean, modular architecture and offline starter lexicon.

## Project Structure

```text
Common-Template/
├── Source-Code/              # Flutter application root
│   ├── assets/
│   │   ├── data/words.json   # Starter vocabulary dataset
│   │   ├── icons/            # App icon assets
│   │   └── images/           # Image assets
│   ├── lib/
│   │   ├── main.dart         # App entry point, Material 3 themes, bootstrap
│   │   ├── models/           # Data models (WordEntry, AppSettings)
│   │   ├── screens/          # AppShell, Home, Library, Practice, WordDetail, Settings
│   │   ├── services/         # LexiconService (state, CRUD, filtering, seed loader)
│   │   └── widgets/          # Reusable UI (WordCard, StatCard, AddWordSheet)
│   ├── test/widget_test.dart # Widget tests for core flows
│   └── pubspec.yaml          # Dependencies and asset declarations
├── assets/                   # Template screenshots folder
├── apk/                      # Release APK/AAB output folder
└── setup/                    # Template tooling and commit helpers
```

## Features Included

- **Home Dashboard** — Daily review goal progress bar, Word of the Day card with bookmarking, live counts (total, saved, mastered), quick actions, and recent words.
- **Library** — Live search across terms/definitions/synonyms, status filters (All, Saved, Learning, Mastered), part-of-speech filter chips, swipe-to-delete with Undo, and Add Word modal sheet.
- **Word Details** — Full word view with pronunciation, definition, example sentence, synonyms, Save & Mastered toggles, Copy to clipboard, Edit form, and Delete confirmation.
- **Flashcard Practice** — Deck filters (All, Learning, Saved), tap-to-flip cards, Previous/Next navigation, Still Learning / Mastered grading, and session summary with restart.
- **Settings** — Working Light / Dark / System theme mode toggle, adjustable daily review goal, reset starter lexicon action, and About dialog.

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
```
