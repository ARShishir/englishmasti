class QuizResultModel {
  final String id;
  final String userId;
  final int score;
  final int totalQuestions;
  final double accuracy;
  final DateTime completedAt;
  final DateTime createdAt;

  QuizResultModel({
    required this.id,
    required this.userId,
    required this.score,
    required this.totalQuestions,
    required this.accuracy,
    required this.completedAt,
    required this.createdAt,
  });

  factory QuizResultModel.fromJson(Map<String, dynamic> json) {
    return QuizResultModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      score: json['score'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      completedAt: DateTime.parse(json['completedAt'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'score': score,
      'totalQuestions': totalQuestions,
      'accuracy': accuracy,
      'completedAt': completedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
