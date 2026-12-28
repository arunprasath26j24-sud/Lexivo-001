import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/auth_service.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../widgets/add_word_sheet.dart';
import '../widgets/lexivo_logo.dart';
import 'saved_words_screen.dart';
import 'home_screen.dart';
import 'learning_progress_screen.dart';
import 'library_screen.dart';
import 'practice_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.service,
    required this.authService,
  });

  final LexiconService service;
  final AuthService authService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  LibraryFilter _libraryFilter = LibraryFilter.all;
  String? _libraryPartOfSpeech;
  LexivoCategory? _libraryCategory;
  String _librarySearchQuery = '';
  int _librarySearchVersion = 0;

  static const _titles = ['Lexivo', 'Library', 'Practice', 'Settings'];

  void _openAddWordSheet() {
    AddWordSheet.show(
      context,
      onSave: ({
        required term,
        required phonetic,
        required partOfSpeech,
        required definition,
        required example,
        required simpleExplanation,
        required difficulty,
        required category,
        required synonyms,
      }) {
        widget.service.addWord(
          term: term,
          phonetic: phonetic,
          partOfSpeech: partOfSpeech,
          definition: definition,
          example: example,
          simpleExplanation: simpleExplanation,
          difficulty: difficulty,
          category: category,
          synonyms: synonyms,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added "$term" to Lexivo.')),
        );
      },
    );
  }

  void _openProgressScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LearningProgressScreen(
          service: widget.service,
          onOpenPractice: () => setState(() => _selectedIndex = 2),
        ),
      ),
    );
  }

  void _openBookmarksScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SavedWordsScreen(
          service: widget.service,
          onPracticeSaved: () => setState(() => _selectedIndex = 2),
        ),
      ),
    );
  }

  void _openSearchScreen([String initialQuery = '']) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(
          service: widget.service,
          initialQuery: initialQuery,
        ),
      ),
    );
  }

  void _openLibrary({
    LibraryFilter filter = LibraryFilter.all,
    String? partOfSpeech,
    LexivoCategory? category,
    String query = '',
  }) {
    setState(() {
      _libraryFilter = filter;
      _libraryPartOfSpeech = partOfSpeech;
      _libraryCategory = category;
      _librarySearchQuery = query;
      _librarySearchVersion += 1;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        service: widget.service,
        authService: widget.authService,
        onOpenLibrary: _openLibrary,
        onOpenPractice: () => setState(() => _selectedIndex = 2),
        onOpenSettings: () => setState(() => _selectedIndex = 3),
        onAddWord: _openAddWordSheet,
      ),
      LibraryScreen(
        service: widget.service,
        filter: _libraryFilter,
        onFilterChanged: (filter) => setState(() => _libraryFilter = filter),
        selectedPartOfSpeech: _libraryPartOfSpeech,
        onPartOfSpeechChanged: (pos) =>
            setState(() => _libraryPartOfSpeech = pos),
        selectedCategory: _libraryCategory,
        onCategoryChanged: (category) =>
            setState(() => _libraryCategory = category),
        initialSearchQuery: _librarySearchQuery,
        searchQueryVersion: _librarySearchVersion,
        onAddWord: _openAddWordSheet,
      ),
      PracticeScreen(
        service: widget.service,
        onAddWord: _openAddWordSheet,
      ),
      SettingsScreen(
        service: widget.service,
        authService: widget.authService,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final useRail = !LexivoBreakpoints.isCompact(width);
        final extendRail = LexivoBreakpoints.isExpanded(width);

        final appBar = AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_selectedIndex == 0 && !useRail) ...[
                const LexivoLogo(size: 30, showShadow: false),
                const SizedBox(width: LexivoSpacing.xs),
              ],
              Text(_titles[_selectedIndex]),
            ],
          ),
          actions: [
            if (_selectedIndex != 3)
              IconButton(
                tooltip: 'Learning progress',
                onPressed: _openProgressScreen,
                icon: const Icon(Icons.insights_outlined),
              ),
            if (_selectedIndex != 3)
              ListenableBuilder(
                listenable: widget.service,
                builder: (context, _) {
                  final savedCount = widget.service.savedCount;
                  return IconButton(
                    tooltip: 'Bookmarks',
                    onPressed: _openBookmarksScreen,
                    icon: savedCount > 0
                        ? Badge.count(
                            count: savedCount,
                            child: const Icon(Icons.bookmarks_outlined),
                          )
                        : const Icon(Icons.bookmarks_outlined),
                  );
                },
              ),
            if (_selectedIndex != 3)
              IconButton(
                tooltip: 'Search vocabulary',
                onPressed: _openSearchScreen,
                icon: const Icon(Icons.search),
              ),
            if (_selectedIndex == 0 || _selectedIndex == 1)
              Padding(
                padding: const EdgeInsets.only(right: LexivoSpacing.xs),
                child: IconButton.filledTonal(
                  tooltip: 'Add word',
                  onPressed: _openAddWordSheet,
                  icon: const Icon(Icons.add),
                ),
              ),
          ],
        );

        final body = Column(
          children: [
            ListenableBuilder(
              listenable: widget.service,
              builder: (context, _) {
                final err = widget.service.storageError;
                if (err == null) return const SizedBox.shrink();
                return MaterialBanner(
                  backgroundColor:
                      Theme.of(context).colorScheme.errorContainer,
                  content: Text(
                    err,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: widget.service.persist,
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: widget.service.clearStorageError,
                      child: const Text('Dismiss'),
                    ),
                  ],
                );
              },
            ),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedOpacity(
                      opacity: _selectedIndex == i ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: pages[i],
                    ),
                ],
              ),
            ),
          ],
        );

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  extended: extendRail,
                  minWidth: 78,
                  minExtendedWidth: 210,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: LexivoSpacing.md,
                    ),
                    child: extendRail
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const LexivoLogo(size: 34, showShadow: false),
                              const SizedBox(width: LexivoSpacing.sm),
                              Text(
                                'Lexivo',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          )
                        : const LexivoLogo(size: 36, showShadow: false),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.library_books_outlined),
                      selectedIcon: Icon(Icons.library_books),
                      label: Text('Library'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.style_outlined),
                      selectedIcon: Icon(Icons.style),
                      label: Text('Practice'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: Text('Settings'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Scaffold(
                    appBar: appBar,
                    body: body,
                    floatingActionButton: _selectedIndex == 1
                        ? FloatingActionButton.extended(
                            onPressed: _openAddWordSheet,
                            icon: const Icon(Icons.add),
                            label: const Text('Add Word'),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: appBar,
          body: body,
          floatingActionButton: _selectedIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: _openAddWordSheet,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Word'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.library_books_outlined),
                selectedIcon: Icon(Icons.library_books),
                label: 'Library',
              ),
              NavigationDestination(
                icon: Icon(Icons.style_outlined),
                selectedIcon: Icon(Icons.style),
                label: 'Practice',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
