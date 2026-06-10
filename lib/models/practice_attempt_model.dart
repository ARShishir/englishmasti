class PracticeAttemptModel {
  final String id;
  final String userId;
  final String questionId;
  final String userAnswer;
  final bool isCorrect;
  final int xpGained;
  final DateTime attemptedAt;
  final DateTime createdAt;

  PracticeAttemptModel({
    required this.id,
    required this.userId,
    required this.questionId,
    required this.userAnswer,
    required this.isCorrect,
    required this.xpGained,
    required this.attemptedAt,
    required this.createdAt,
  });

  factory PracticeAttemptModel.fromJson(Map<String, dynamic> json) {
    return PracticeAttemptModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      questionId: json['questionId'] ?? '',
      userAnswer: json['userAnswer'] ?? '',
      isCorrect: json['isCorrect'] ?? false,
      xpGained: json['xpGained'] ?? 0,
      attemptedAt: DateTime.parse(json['attemptedAt'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'questionId': questionId,
      'userAnswer': userAnswer,
      'isCorrect': isCorrect,
      'xpGained': xpGained,
      'attemptedAt': attemptedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
