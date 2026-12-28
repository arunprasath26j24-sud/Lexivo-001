import 'package:flutter/foundation.dart';

enum WordDifficulty {
  beginner('Beginner', 1),
  intermediate('Intermediate', 2),
  advanced('Advanced', 3);

  const WordDifficulty(this.label, this.level);

  final String label;
  final int level;

  static WordDifficulty fromString(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'beginner' || 'easy' => WordDifficulty.beginner,
      'advanced' || 'hard' => WordDifficulty.advanced,
      _ => WordDifficulty.intermediate,
    };
  }
}

enum LexivoCategory {
  dailyLife('Daily life', 'Everyday words for routines & conversations'),
  education('Education', 'Study, learning, and academic expression'),
  business('Business', 'Strategy, teamwork, and professional clarity'),
  technology('Technology', 'Software, digital tools, and innovation'),
  communication('Communication', 'Speaking, writing, and persuasive ideas');

  const LexivoCategory(this.label, this.description);

  final String label;
  final String description;

  static LexivoCategory fromString(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'daily life' || 'dailylife' => LexivoCategory.dailyLife,
      'education' => LexivoCategory.education,
      'business' => LexivoCategory.business,
      'technology' || 'tech' => LexivoCategory.technology,
      'communication' => LexivoCategory.communication,
      _ => LexivoCategory.dailyLife,
    };
  }
}

@immutable
class WordExample {
  const WordExample({
    required this.sentence,
    required this.explanation,
  });

  final String sentence;
  final String explanation;

  factory WordExample.fromJson(Map<String, dynamic> json) {
    return WordExample(
      sentence: json['sentence'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'sentence': sentence,
        'explanation': explanation,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordExample &&
        other.sentence == sentence &&
        other.explanation == explanation;
  }

  @override
  int get hashCode => Object.hash(sentence, explanation);
}

@immutable
class WordEntry {
  const WordEntry({
    required this.id,
    required this.term,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    this.simpleExplanation = '',
    this.examples = const [],
    this.difficulty = WordDifficulty.intermediate,
    this.category = LexivoCategory.dailyLife,
    this.synonyms = const [],
    this.isSaved = false,
    this.isMastered = false,
  });

  final String id;
  final String term;
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final String simpleExplanation;
  final List<WordExample> examples;
  final WordDifficulty difficulty;
  final LexivoCategory category;
  final List<String> synonyms;
  final bool isSaved;
  final bool isMastered;

  /// All examples for display; falls back to the single [example] field.
  List<WordExample> get allExamples {
    if (examples.isNotEmpty) return examples;
    if (example.trim().isNotEmpty) {
      return [
        WordExample(
          sentence: example.trim(),
          explanation: simpleExplanation.trim(),
        ),
      ];
    }
    return const [];
  }

  WordEntry copyWith({
    String? id,
    String? term,
    String? phonetic,
    String? partOfSpeech,
    String? definition,
    String? example,
    String? simpleExplanation,
    List<WordExample>? examples,
    WordDifficulty? difficulty,
    LexivoCategory? category,
    List<String>? synonyms,
    bool? isSaved,
    bool? isMastered,
  }) {
    return WordEntry(
      id: id ?? this.id,
      term: term ?? this.term,
      phonetic: phonetic ?? this.phonetic,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      definition: definition ?? this.definition,
      example: example ?? this.example,
      simpleExplanation: simpleExplanation ?? this.simpleExplanation,
      examples: examples ?? this.examples,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      synonyms: synonyms ?? this.synonyms,
      isSaved: isSaved ?? this.isSaved,
      isMastered: isMastered ?? this.isMastered,
    );
  }

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    final rawSynonyms = json['synonyms'];
    final rawExamples = json['examples'];
    final parsedExamples = rawExamples is List
        ? rawExamples
            .whereType<Map<String, dynamic>>()
            .map(WordExample.fromJson)
            .where((e) => e.sentence.trim().isNotEmpty)
            .toList(growable: false)
        : const <WordExample>[];
    final legacyExample = json['example'] as String? ?? '';
    return WordEntry(
      id: json['id'] as String? ?? '',
      term: json['term'] as String? ?? '',
      phonetic: json['phonetic'] as String? ?? '',
      partOfSpeech: json['partOfSpeech'] as String? ?? 'Noun',
      definition: json['definition'] as String? ?? '',
      example: legacyExample.isNotEmpty
          ? legacyExample
          : (parsedExamples.isNotEmpty ? parsedExamples.first.sentence : ''),
      simpleExplanation: json['simpleExplanation'] as String? ?? '',
      examples: parsedExamples,
      difficulty: WordDifficulty.fromString(json['difficulty'] as String?),
      category: LexivoCategory.fromString(json['category'] as String?),
      synonyms: rawSynonyms is List
          ? rawSynonyms.map((e) => e.toString()).toList(growable: false)
          : const [],
      isSaved: json['isSaved'] as bool? ?? false,
      isMastered: json['isMastered'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'term': term,
        'phonetic': phonetic,
        'partOfSpeech': partOfSpeech,
        'definition': definition,
        'example': example,
        'simpleExplanation': simpleExplanation,
        'examples': examples.map((e) => e.toJson()).toList(growable: false),
        'difficulty': difficulty.label,
        'category': category.label,
        'synonyms': synonyms,
        'isSaved': isSaved,
        'isMastered': isMastered,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordEntry &&
        other.id == id &&
        other.term == term &&
        other.phonetic == phonetic &&
        other.partOfSpeech == partOfSpeech &&
        other.definition == definition &&
        other.example == example &&
        other.simpleExplanation == simpleExplanation &&
        listEquals(other.examples, examples) &&
        other.difficulty == difficulty &&
        other.category == category &&
        listEquals(other.synonyms, synonyms) &&
        other.isSaved == isSaved &&
        other.isMastered == isMastered;
  }

  @override
  int get hashCode => Object.hash(
        id,
        term,
        phonetic,
        partOfSpeech,
        definition,
        example,
        simpleExplanation,
        Object.hashAll(examples),
        difficulty,
        category,
        Object.hashAll(synonyms),
        isSaved,
        isMastered,
      );
}
