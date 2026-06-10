class UserProgressModel {
  final String id;
  final String userId;
  final String vocabularyId;
  final int attempts;
  final int correct;
  final bool mastered;
  final DateTime lastAttempt;
  final DateTime createdAt;

  UserProgressModel({
    required this.id,
    required this.userId,
    required this.vocabularyId,
    required this.attempts,
    required this.correct,
    required this.mastered,
    required this.lastAttempt,
    required this.createdAt,
  });

  factory UserProgressModel.fromJson(Map<String, dynamic> json) {
    return UserProgressModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      vocabularyId: json['vocabularyId'] ?? '',
      attempts: json['attempts'] ?? 0,
      correct: json['correct'] ?? 0,
      mastered: json['mastered'] ?? false,
      lastAttempt: DateTime.parse(json['lastAttempt'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'vocabularyId': vocabularyId,
      'attempts': attempts,
      'correct': correct,
      'mastered': mastered,
      'lastAttempt': lastAttempt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
