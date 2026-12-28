import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/app_settings.dart';
import '../models/word_entry.dart';
import '../theme/lexivo_colors.dart';
import 'local_storage_service.dart';

enum LibraryFilter { all, saved, mastered, learning }

@immutable
class QuizAttempt {
  const QuizAttempt({
    required this.correct,
    required this.total,
    required this.completedAt,
  });

  final int correct;
  final int total;
  final DateTime completedAt;

  int get percent => total == 0 ? 0 : ((correct / total) * 100).round();

  Map<String, dynamic> toJson() => {
        'correct': correct,
        'total': total,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

enum LearningActivityType {
  wordStudied('Word'),
  flashcardReviewed('Flashcard'),
  quizCompleted('Quiz'),
  fillBlanksCompleted('Fill Blanks'),
  challengeCompleted('Challenge');

  const LearningActivityType(this.label);

  final String label;
}

@immutable
class LearningHistoryEntry {
  const LearningHistoryEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.wordId,
  });

  final String id;
  final LearningActivityType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String? wordId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toIso8601String(),
        'wordId': wordId,
      };

  factory LearningHistoryEntry.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String?;
    final type = LearningActivityType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => LearningActivityType.wordStudied,
    );
    return LearningHistoryEntry(
      id: json['id'] as String? ?? '',
      type: type,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      wordId: json['wordId'] as String?,
    );
  }
}

class LexiconService extends ChangeNotifier {
  LexiconService({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  static const String seedAssetPath = 'assets/data/words.json';

  final LocalStorageService _storage;
  bool _suppressPersist = false;

  static const List<String> partsOfSpeech = [
    'Noun',
    'Verb',
    'Adjective',
    'Adverb',
    'Phrase',
  ];

  final List<WordEntry> _words = [];
  final List<String> _recentSearches = [];
  final List<String> _recentlyRevisitedIds = [];
  final List<QuizAttempt> _quizHistory = [];
  final List<LearningHistoryEntry> _learningHistory = [];
  final Set<String> _dailyChallengeCompletedIds = {};
  int _historyCounter = 0;
  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;
  String? _loadError;
  String? _storageError;
  int _reviewedToday = 0;
  int _dailyWordIndex = 0;
  int _dailyChallengeOffset = 0;
  int _quizzesCompleted = 0;
  int _quizBestScorePercent = 0;
  int _quizCorrectTotal = 0;
  int _quizAttemptedTotal = 0;
  int _idCounter = 100;

  bool get isLoaded => _isLoaded;
  String? get loadError => _loadError;
  String? get storageError => _storageError;

  void clearStorageError() {
    if (_storageError == null) return;
    _storageError = null;
    notifyListeners();
  }
  AppSettings get settings => _settings;
  int get reviewedToday => _reviewedToday;
  int get quizzesCompleted => _quizzesCompleted;
  int get quizBestScorePercent => _quizBestScorePercent;
  int get quizCorrectTotal => _quizCorrectTotal;
  int get quizAttemptedTotal => _quizAttemptedTotal;
  double get quizAccuracy => _quizAttemptedTotal == 0
      ? 0
      : (_quizCorrectTotal / _quizAttemptedTotal).clamp(0.0, 1.0);
  List<QuizAttempt> get quizHistory => List.unmodifiable(_quizHistory);
  List<LearningHistoryEntry> get learningHistory =>
      List.unmodifiable(_learningHistory);

  void _logHistory({
    required LearningActivityType type,
    required String title,
    required String subtitle,
    String? wordId,
  }) {
    _historyCounter += 1;
    _learningHistory.insert(
      0,
      LearningHistoryEntry(
        id: 'hist_$_historyCounter',
        type: type,
        title: title,
        subtitle: subtitle,
        timestamp: DateTime.now(),
        wordId: wordId,
      ),
    );
    if (_learningHistory.length > 50) {
      _learningHistory.removeLast();
    }
  }

  void removeHistoryEntry(String id) {
    final before = _learningHistory.length;
    _learningHistory.removeWhere((entry) => entry.id == id);
    if (_learningHistory.length != before) notifyListeners();
  }

  void clearLearningHistory() {
    if (_learningHistory.isEmpty) return;
    _learningHistory.clear();
    notifyListeners();
  }

  int masteredCountByCategory(LexivoCategory category) =>
      _words.where((w) => w.category == category && w.isMastered).length;

  List<WordEntry> get words => List.unmodifiable(_words);
  List<WordEntry> get savedWords =>
      _words.where((w) => w.isSaved).toList(growable: false);
  List<WordEntry> get recentlyRevisitedSavedWords {
    final result = <WordEntry>[];
    for (final id in _recentlyRevisitedIds) {
      final word = findById(id);
      if (word != null && word.isSaved) {
        result.add(word);
      }
    }
    return result;
  }
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  int get totalCount => _words.length;
  int get savedCount => _words.where((w) => w.isSaved).length;
  int get masteredCount => _words.where((w) => w.isMastered).length;
  int get learningCount => _words.where((w) => !w.isMastered).length;

  static const int dailyChallengeSize = 4;

  List<WordEntry> get dailyChallengeWords {
    if (_words.isEmpty) return const [];
    final unmastered = _words.where((w) => !w.isMastered).toList();
    final pool = unmastered.length >= dailyChallengeSize ? unmastered : _words;
    final count = pool.length < dailyChallengeSize ? pool.length : dailyChallengeSize;
    final start = (_dailyChallengeOffset * count) % pool.length;
    final result = <WordEntry>[];
    for (var i = 0; i < count; i++) {
      result.add(pool[(start + i) % pool.length]);
    }
    return List.unmodifiable(result);
  }

  bool isDailyChallengeWordCompleted(String id) =>
      _dailyChallengeCompletedIds.contains(id);

  int get dailyChallengeTotalCount => dailyChallengeWords.length;

  int get dailyChallengeCompletedCount => dailyChallengeWords
      .where((w) => _dailyChallengeCompletedIds.contains(w.id))
      .length;

  double get dailyChallengeProgress {
    final total = dailyChallengeTotalCount;
    if (total == 0) return 0;
    return (dailyChallengeCompletedCount / total).clamp(0.0, 1.0);
  }

  bool get isDailyChallengeComplete =>
      dailyChallengeTotalCount > 0 &&
      dailyChallengeCompletedCount >= dailyChallengeTotalCount;

  void completeDailyChallengeWord(String id) {
    final word = findById(id);
    if (word == null) return;
    final added = _dailyChallengeCompletedIds.add(id);
    if (added) {
      _reviewedToday += 1;
      _logHistory(
        type: LearningActivityType.challengeCompleted,
        title: word.term,
        subtitle: 'Completed in Daily Challenge',
        wordId: word.id,
      );
      notifyListeners();
    }
  }

  void resetDailyChallenge({bool nextSet = false}) {
    _dailyChallengeCompletedIds.clear();
    if (nextSet) {
      _dailyChallengeOffset += 1;
    }
    notifyListeners();
  }

  WordEntry? get wordOfTheDay {
    if (_words.isEmpty) return null;
    return _words[_dailyWordIndex % _words.length];
  }

  void cycleDailyWord() {
    if (_words.length <= 1) return;
    _dailyWordIndex = (_dailyWordIndex + 1) % _words.length;
    notifyListeners();
  }

  int countByPartOfSpeech(String pos) =>
      _words.where((w) => w.partOfSpeech == pos).length;

  int countByCategory(LexivoCategory category) =>
      _words.where((w) => w.category == category).length;

  double get masteryRate {
    if (_words.isEmpty) return 0;
    return (masteredCount / _words.length).clamp(0.0, 1.0);
  }

  double get dailyProgress {
    if (_settings.dailyGoal <= 0) return 0;
    return (_reviewedToday / _settings.dailyGoal).clamp(0.0, 1.0);
  }

  Future<void> initialize() async {
    _suppressPersist = true;
    try {
      final saved = await _storage.loadState();
      if (saved != null && _hydrateFromJson(saved)) {
        _loadError = null;
      } else {
        await _loadSeedWords();
      }
    } catch (e) {
      _loadError = 'Failed to load starter lexicon: $e';
    } finally {
      _suppressPersist = false;
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _loadSeedWords() async {
    final raw = await rootBundle.loadString(seedAssetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    _words
      ..clear()
      ..addAll(
        decoded.map(
          (item) => WordEntry.fromJson(item as Map<String, dynamic>),
        ),
      );
    _loadError = null;
  }

  bool _hydrateFromJson(Map<String, dynamic> json) {
    final rawWords = json['words'];
    if (rawWords is! List || rawWords.isEmpty) return false;

    _words
      ..clear()
      ..addAll(
        rawWords
            .whereType<Map<String, dynamic>>()
            .map(WordEntry.fromJson),
      );

    final rawSettings = json['settings'];
    if (rawSettings is Map<String, dynamic>) {
      _settings = AppSettings.fromJson(rawSettings);
    }

    final rawSearches = json['recentSearches'];
    if (rawSearches is List) {
      _recentSearches
        ..clear()
        ..addAll(rawSearches.map((e) => e.toString()));
    }

    final rawRevisited = json['recentlyRevisitedIds'];
    if (rawRevisited is List) {
      _recentlyRevisitedIds
        ..clear()
        ..addAll(rawRevisited.map((e) => e.toString()));
    }

    final rawChallengeDone = json['dailyChallengeCompletedIds'];
    if (rawChallengeDone is List) {
      _dailyChallengeCompletedIds
        ..clear()
        ..addAll(rawChallengeDone.map((e) => e.toString()));
    }

    final rawQuizHistory = json['quizHistory'];
    if (rawQuizHistory is List) {
      _quizHistory
        ..clear()
        ..addAll(
          rawQuizHistory
              .whereType<Map<String, dynamic>>()
              .map(QuizAttempt.fromJson),
        );
    }

    final rawHistory = json['learningHistory'];
    if (rawHistory is List) {
      _learningHistory
        ..clear()
        ..addAll(
          rawHistory
              .whereType<Map<String, dynamic>>()
              .map(LearningHistoryEntry.fromJson),
        );
    }

    _reviewedToday = (json['reviewedToday'] as num?)?.toInt() ?? 0;
    _dailyWordIndex = (json['dailyWordIndex'] as num?)?.toInt() ?? 0;
    _dailyChallengeOffset =
        (json['dailyChallengeOffset'] as num?)?.toInt() ?? 0;
    _quizzesCompleted = (json['quizzesCompleted'] as num?)?.toInt() ?? 0;
    _quizBestScorePercent =
        (json['quizBestScorePercent'] as num?)?.toInt() ?? 0;
    _quizCorrectTotal = (json['quizCorrectTotal'] as num?)?.toInt() ?? 0;
    _quizAttemptedTotal = (json['quizAttemptedTotal'] as num?)?.toInt() ?? 0;
    _idCounter = (json['idCounter'] as num?)?.toInt() ?? 100;
    _historyCounter = (json['historyCounter'] as num?)?.toInt() ?? 0;
    return true;
  }

  Map<String, dynamic> toSnapshotJson() => {
        'words': _words.map((w) => w.toJson()).toList(growable: false),
        'settings': _settings.toJson(),
        'recentSearches': _recentSearches,
        'recentlyRevisitedIds': _recentlyRevisitedIds,
        'dailyChallengeCompletedIds': _dailyChallengeCompletedIds.toList(),
        'quizHistory':
            _quizHistory.map((q) => q.toJson()).toList(growable: false),
        'learningHistory':
            _learningHistory.map((h) => h.toJson()).toList(growable: false),
        'reviewedToday': _reviewedToday,
        'dailyWordIndex': _dailyWordIndex,
        'dailyChallengeOffset': _dailyChallengeOffset,
        'quizzesCompleted': _quizzesCompleted,
        'quizBestScorePercent': _quizBestScorePercent,
        'quizCorrectTotal': _quizCorrectTotal,
        'quizAttemptedTotal': _quizAttemptedTotal,
        'idCounter': _idCounter,
        'historyCounter': _historyCounter,
      };

  /// Persists the current state snapshot to local storage.
  Future<bool> persist() async {
    try {
      final ok = await _storage.saveState(toSnapshotJson());
      if (ok && _storageError != null) {
        _storageError = null;
        super.notifyListeners();
      }
      return ok;
    } catch (e) {
      _storageError = 'Could not save changes locally: $e';
      super.notifyListeners();
      return false;
    }
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (_isLoaded && !_suppressPersist) {
      persist();
    }
  }

  Future<void> resetToSeed() async {
    _suppressPersist = true;
    try {
      await _storage.clearState();
      _reviewedToday = 0;
      _dailyWordIndex = 0;
      _dailyChallengeOffset = 0;
      _dailyChallengeCompletedIds.clear();
      _recentlyRevisitedIds.clear();
      _recentSearches.clear();
      _quizHistory.clear();
      _learningHistory.clear();
      _quizzesCompleted = 0;
      _quizBestScorePercent = 0;
      _quizCorrectTotal = 0;
      _quizAttemptedTotal = 0;
      await _loadSeedWords();
    } finally {
      _suppressPersist = false;
      _isLoaded = true;
      notifyListeners();
    }
  }

  WordEntry? findById(String id) {
    for (final word in _words) {
      if (word.id == id) return word;
    }
    return null;
  }

  List<WordEntry> filterWords({
    String query = '',
    LibraryFilter filter = LibraryFilter.all,
    String? partOfSpeech,
    LexivoCategory? category,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return _words.where((word) {
      final matchesFilter = switch (filter) {
        LibraryFilter.all => true,
        LibraryFilter.saved => word.isSaved,
        LibraryFilter.mastered => word.isMastered,
        LibraryFilter.learning => !word.isMastered,
      };
      if (!matchesFilter) return false;

      if (partOfSpeech != null &&
          partOfSpeech.isNotEmpty &&
          word.partOfSpeech != partOfSpeech) {
        return false;
      }

      if (category != null && word.category != category) {
        return false;
      }

      if (normalizedQuery.isEmpty) return true;
      return word.term.toLowerCase().contains(normalizedQuery) ||
          word.definition.toLowerCase().contains(normalizedQuery) ||
          word.example.toLowerCase().contains(normalizedQuery) ||
          word.partOfSpeech.toLowerCase().contains(normalizedQuery) ||
          word.category.label.toLowerCase().contains(normalizedQuery) ||
          word.synonyms.any((s) => s.toLowerCase().contains(normalizedQuery));
    }).toList(growable: false);
  }

  /// Searches words and optionally sorts by relevance (exact/prefix matches first).
  List<WordEntry> searchWords({
    String query = '',
    LibraryFilter filter = LibraryFilter.all,
    String? partOfSpeech,
    LexivoCategory? category,
    bool sortAlphabetically = false,
  }) {
    final results = List<WordEntry>.from(
      filterWords(
        query: query,
        filter: filter,
        partOfSpeech: partOfSpeech,
        category: category,
      ),
    );
    final q = query.trim().toLowerCase();
    if (sortAlphabetically || q.isEmpty) {
      if (sortAlphabetically) {
        results.sort(
          (a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()),
        );
      }
      return results;
    }

    int score(WordEntry w) {
      final term = w.term.toLowerCase();
      if (term == q) return 0;
      if (term.startsWith(q)) return 1;
      if (term.contains(q)) return 2;
      if (w.synonyms.any((s) => s.toLowerCase().contains(q))) return 3;
      if (w.definition.toLowerCase().contains(q)) return 4;
      return 5;
    }

    results.sort((a, b) {
      final diff = score(a).compareTo(score(b));
      if (diff != 0) return diff;
      return a.term.toLowerCase().compareTo(b.term.toLowerCase());
    });
    return results;
  }

  void addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 8) {
      _recentSearches.removeLast();
    }
    notifyListeners();
  }

  void removeRecentSearch(String query) {
    final removed = _recentSearches.remove(query);
    if (removed) notifyListeners();
  }

  void clearRecentSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches.clear();
    notifyListeners();
  }

  WordEntry addWord({
    required String term,
    required String phonetic,
    required String partOfSpeech,
    required String definition,
    required String example,
    String simpleExplanation = '',
    WordDifficulty difficulty = WordDifficulty.intermediate,
    LexivoCategory category = LexivoCategory.dailyLife,
    List<String> synonyms = const [],
  }) {
    _idCounter += 1;
    final trimmedExample = example.trim();
    final trimmedExplanation = simpleExplanation.trim();
    final entry = WordEntry(
      id: 'custom_$_idCounter',
      term: term.trim(),
      phonetic: phonetic.trim(),
      partOfSpeech: partOfSpeech,
      definition: definition.trim(),
      example: trimmedExample,
      simpleExplanation: trimmedExplanation,
      examples: trimmedExample.isEmpty
          ? const []
          : [
              WordExample(
                sentence: trimmedExample,
                explanation: trimmedExplanation,
              ),
            ],
      difficulty: difficulty,
      category: category,
      synonyms: synonyms
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(growable: false),
    );
    _words.insert(0, entry);
    notifyListeners();
    return entry;
  }

  void setWordDifficulty(String id, WordDifficulty difficulty) {
    final index = _words.indexWhere((w) => w.id == id);
    if (index == -1) return;
    if (_words[index].difficulty == difficulty) return;
    _words[index] = _words[index].copyWith(difficulty: difficulty);
    notifyListeners();
  }

  void updateWord(WordEntry updated) {
    final index = _words.indexWhere((w) => w.id == updated.id);
    if (index == -1) return;
    _words[index] = updated;
    notifyListeners();
  }

  WordEntry? removeWord(String id) {
    final index = _words.indexWhere((w) => w.id == id);
    if (index == -1) return null;
    final removed = _words.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreWord(WordEntry entry, {int index = 0}) {
    final clampedIndex = index.clamp(0, _words.length);
    _words.insert(clampedIndex, entry);
    notifyListeners();
  }

  void toggleSaved(String id) {
    final index = _words.indexWhere((w) => w.id == id);
    if (index == -1) return;
    final current = _words[index];
    _words[index] = current.copyWith(isSaved: !current.isSaved);
    notifyListeners();
  }

  void setSaved(String id, bool saved) {
    final index = _words.indexWhere((w) => w.id == id);
    if (index == -1) return;
    if (_words[index].isSaved == saved) return;
    _words[index] = _words[index].copyWith(isSaved: saved);
    notifyListeners();
  }

  List<String> clearAllSaved() {
    final removedIds = <String>[];
    for (var i = 0; i < _words.length; i++) {
      if (_words[i].isSaved) {
        removedIds.add(_words[i].id);
        _words[i] = _words[i].copyWith(isSaved: false);
      }
    }
    if (removedIds.isNotEmpty) notifyListeners();
    return removedIds;
  }

  void restoreSaved(List<String> ids) {
    final idSet = ids.toSet();
    var changed = false;
    for (var i = 0; i < _words.length; i++) {
      if (idSet.contains(_words[i].id) && !_words[i].isSaved) {
        _words[i] = _words[i].copyWith(isSaved: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void markRevisited(String id) {
    final word = findById(id);
    if (word == null) return;
    _recentlyRevisitedIds.remove(id);
    _recentlyRevisitedIds.insert(0, id);
    if (_recentlyRevisitedIds.length > 6) {
      _recentlyRevisitedIds.removeLast();
    }
    _logHistory(
      type: LearningActivityType.wordStudied,
      title: word.term,
      subtitle: word.definition,
      wordId: word.id,
    );
    notifyListeners();
  }

  void toggleMastered(String id) {
    final index = _words.indexWhere((w) => w.id == id);
    if (index == -1) return;
    final current = _words[index];
    final nextMastered = !current.isMastered;
    _words[index] = current.copyWith(isMastered: nextMastered);
    if (nextMastered) {
      _reviewedToday += 1;
    }
    notifyListeners();
  }

  void recordReview({required String id, required bool mastered}) {
    final index = _words.indexWhere((w) => w.id == id);
    if (index == -1) return;
    final current = _words[index];
    _words[index] = current.copyWith(isMastered: mastered);
    _reviewedToday += 1;
    _logHistory(
      type: LearningActivityType.flashcardReviewed,
      title: current.term,
      subtitle: mastered ? 'Marked as mastered' : 'Needs more practice',
      wordId: current.id,
    );
    notifyListeners();
  }

  void recordFillBlanksResult({required int correct, required int total}) {
    if (total <= 0) return;
    final percent = ((correct / total) * 100).round();
    _logHistory(
      type: LearningActivityType.fillBlanksCompleted,
      title: 'Fill in the Blanks',
      subtitle: 'Completed $correct/$total sentences ($percent%)',
    );
    notifyListeners();
  }

  void recordQuizResult({required int correct, required int total}) {
    if (total <= 0) return;
    _quizzesCompleted += 1;
    _quizCorrectTotal += correct;
    _quizAttemptedTotal += total;
    final percent = ((correct / total) * 100).round();
    if (percent > _quizBestScorePercent) {
      _quizBestScorePercent = percent;
    }
    _quizHistory.insert(
      0,
      QuizAttempt(
        correct: correct,
        total: total,
        completedAt: DateTime.now(),
      ),
    );
    if (_quizHistory.length > 10) {
      _quizHistory.removeLast();
    }
    _logHistory(
      type: LearningActivityType.quizCompleted,
      title: 'Vocabulary Quiz',
      subtitle: 'Scored $correct/$total ($percent%)',
    );
    notifyListeners();
  }

  void resetProgressStats() {
    _reviewedToday = 0;
    _quizzesCompleted = 0;
    _quizBestScorePercent = 0;
    _quizCorrectTotal = 0;
    _quizAttemptedTotal = 0;
    _quizHistory.clear();
    _learningHistory.clear();
    _dailyChallengeCompletedIds.clear();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    final clamped = goal.clamp(1, 50);
    if (_settings.dailyGoal == clamped) return;
    _settings = _settings.copyWith(dailyGoal: clamped);
    notifyListeners();
  }

  void setAccent(LexivoAccent accent) {
    if (_settings.accent == accent) return;
    _settings = _settings.copyWith(accent: accent);
    notifyListeners();
  }

  void setDailyRemindersEnabled(bool value) {
    if (_settings.dailyRemindersEnabled == value) return;
    _settings = _settings.copyWith(dailyRemindersEnabled: value);
    notifyListeners();
  }

  void setReminderTime(TimeOfDay time) {
    if (_settings.reminderHour == time.hour &&
        _settings.reminderMinute == time.minute) {
      return;
    }
    _settings = _settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    notifyListeners();
  }

  void setStreakAlertsEnabled(bool value) {
    if (_settings.streakAlertsEnabled == value) return;
    _settings = _settings.copyWith(streakAlertsEnabled: value);
    notifyListeners();
  }

  void setWeeklySummaryEnabled(bool value) {
    if (_settings.weeklySummaryEnabled == value) return;
    _settings = _settings.copyWith(weeklySummaryEnabled: value);
    notifyListeners();
  }

  void setSoundEffectsEnabled(bool value) {
    if (_settings.soundEffectsEnabled == value) return;
    _settings = _settings.copyWith(soundEffectsEnabled: value);
    notifyListeners();
  }

  void setAutoPronounceEnabled(bool value) {
    if (_settings.autoPronounceEnabled == value) return;
    _settings = _settings.copyWith(autoPronounceEnabled: value);
    notifyListeners();
  }

  void setSoundVolume(double value) {
    final clamped = value.clamp(0.0, 1.0);
    if (_settings.soundVolume == clamped) return;
    _settings = _settings.copyWith(soundVolume: clamped);
    notifyListeners();
  }

  void completeOnboarding() {
    if (_settings.hasCompletedOnboarding) return;
    _settings = _settings.copyWith(hasCompletedOnboarding: true);
    notifyListeners();
  }

  void resetOnboarding() {
    if (!_settings.hasCompletedOnboarding) return;
    _settings = _settings.copyWith(hasCompletedOnboarding: false);
    notifyListeners();
  }
}
