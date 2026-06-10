class VocabularyModel {
  final String id;
  final String word;
  final String partOfSpeech;
  final String meaning;
  final String bangla;
  final List<String> synonyms;
  final List<String> examples;
  final String level;
  final DateTime createdAt;

  VocabularyModel({
    required this.id,
    required this.word,
    required this.partOfSpeech,
    required this.meaning,
    required this.bangla,
    this.synonyms = const [],
    this.examples = const [],
    required this.level,
    required this.createdAt,
  });

  factory VocabularyModel.fromJson(Map<String, dynamic> json) {
    return VocabularyModel(
      id: json['id'] ?? '',
      word: json['word'] ?? '',
      partOfSpeech: json['partOfSpeech'] ?? '',
      meaning: json['meaning'] ?? '',
      bangla: json['bangla'] ?? '',
      synonyms: List<String>.from(json['synonyms'] ?? []),
      examples: List<String>.from(json['examples'] ?? []),
      level: json['level'] ?? 'Beginner',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'partOfSpeech': partOfSpeech,
      'meaning': meaning,
      'bangla': bangla,
      'synonyms': synonyms,
      'examples': examples,
      'level': level,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
