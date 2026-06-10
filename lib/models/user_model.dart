class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatar;
  final int totalWordsLearned;
  final int dailyStreak;
  final double accuracy;
  final int totalXP;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatar = '👤',
    this.totalWordsLearned = 0,
    this.dailyStreak = 0,
    this.accuracy = 0.0,
    this.totalXP = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'] ?? '👤',
      totalWordsLearned: json['totalWordsLearned'] ?? 0,
      dailyStreak: json['dailyStreak'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      totalXP: json['totalXP'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar': avatar,
      'totalWordsLearned': totalWordsLearned,
      'dailyStreak': dailyStreak,
      'accuracy': accuracy,
      'totalXP': totalXP,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? avatar,
    int? totalWordsLearned,
    int? dailyStreak,
    double? accuracy,
    int? totalXP,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      totalWordsLearned: totalWordsLearned ?? this.totalWordsLearned,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      accuracy: accuracy ?? this.accuracy,
      totalXP: totalXP ?? this.totalXP,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
