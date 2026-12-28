import 'package:flutter/material.dart';

import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../widgets/add_word_sheet.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.service,
  });

  final LexiconService service;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  LibraryFilter _libraryFilter = LibraryFilter.all;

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
        required synonyms,
      }) {
        widget.service.addWord(
          term: term,
          phonetic: phonetic,
          partOfSpeech: partOfSpeech,
          definition: definition,
          example: example,
          synonyms: synonyms,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added "$term" to Lexivo.')),
        );
      },
    );
  }

  void _openLibraryWithFilter(LibraryFilter filter) {
    setState(() {
      _libraryFilter = filter;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        service: widget.service,
        onOpenLibrary: _openLibraryWithFilter,
        onOpenPractice: () => setState(() => _selectedIndex = 2),
        onAddWord: _openAddWordSheet,
      ),
      LibraryScreen(
        service: widget.service,
        filter: _libraryFilter,
        onFilterChanged: (filter) => setState(() => _libraryFilter = filter),
        onAddWord: _openAddWordSheet,
      ),
      PracticeScreen(
        service: widget.service,
        onAddWord: _openAddWordSheet,
      ),
      SettingsScreen(service: widget.service),
    ];

    final scheme = Theme.of(context).colorScheme;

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
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: LexivoRadii.smAll,
                  ),
                  child: Icon(
                    Icons.auto_stories,
                    size: 18,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: LexivoSpacing.xs),
              ],
              Text(_titles[_selectedIndex]),
            ],
          ),
          actions: [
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

        final body = IndexedStack(
          index: _selectedIndex,
          children: pages,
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
                              Container(
                                padding: const EdgeInsets.all(LexivoSpacing.xs),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer,
                                  borderRadius: LexivoRadii.smAll,
                                ),
                                child: Icon(
                                  Icons.auto_stories,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: LexivoSpacing.sm),
                              Text(
                                'Lexivo',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          )
                        : Container(
                            padding: const EdgeInsets.all(LexivoSpacing.xs),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: LexivoRadii.smAll,
                            ),
                            child: Icon(
                              Icons.auto_stories,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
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
