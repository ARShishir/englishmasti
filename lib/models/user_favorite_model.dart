class UserFavoriteModel {
  final String id;
  final String userId;
  final String vocabularyId;
  final DateTime createdAt;

  UserFavoriteModel({
    required this.id,
    required this.userId,
    required this.vocabularyId,
    required this.createdAt,
  });

  factory UserFavoriteModel.fromJson(Map<String, dynamic> json) {
    return UserFavoriteModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      vocabularyId: json['vocabularyId'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'vocabularyId': vocabularyId,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
