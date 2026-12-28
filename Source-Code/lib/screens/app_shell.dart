import 'package:flutter/material.dart';

import '../services/lexicon_service.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selectedIndex == 0) ...[
              Icon(
                Icons.auto_stories,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              _titles[_selectedIndex],
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          if (_selectedIndex == 0 || _selectedIndex == 1)
            IconButton(
              tooltip: 'Add word',
              onPressed: _openAddWordSheet,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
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
  }
}
