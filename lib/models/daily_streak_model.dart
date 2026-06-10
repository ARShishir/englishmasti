class DailyStreakModel {
  final String id;
  final String userId;
  final int streakCount;
  final DateTime lastPracticeDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DailyStreakModel({
    required this.id,
    required this.userId,
    required this.streakCount,
    required this.lastPracticeDate,
    required this.createdAt,
    this.updatedAt,
  });

  factory DailyStreakModel.fromJson(Map<String, dynamic> json) {
    return DailyStreakModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      streakCount: json['streakCount'] ?? 0,
      lastPracticeDate: DateTime.parse(json['lastPracticeDate'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'streakCount': streakCount,
      'lastPracticeDate': lastPracticeDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
