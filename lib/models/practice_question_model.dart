class PracticeQuestionModel {
  final String id;
  final String type;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String level;
  final String? vocabularyId;
  final DateTime createdAt;

  PracticeQuestionModel({
    required this.id,
    required this.type,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.level,
    this.vocabularyId,
    required this.createdAt,
  });

  factory PracticeQuestionModel.fromJson(Map<String, dynamic> json) {
    return PracticeQuestionModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correctAnswer'] ?? '',
      explanation: json['explanation'] ?? '',
      level: json['level'] ?? 'Beginner',
      vocabularyId: json['vocabularyId'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'level': level,
      'vocabularyId': vocabularyId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}