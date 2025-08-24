class UserReport {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final int totalPoints;
  final int usedPoints;
  final int availablePoints;
  final int totalPurchases;
  final double totalSpent;
  final List<String> favoriteStores;
  final DateTime lastActivity;
  final DateTime joinDate;

  UserReport({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.totalPoints,
    required this.usedPoints,
    required this.totalPurchases,
    required this.totalSpent,
    required this.favoriteStores,
    required this.lastActivity,
    required this.joinDate,
  }) : availablePoints = totalPoints - usedPoints;

  factory UserReport.fromMap(Map<String, dynamic> map) => UserReport(
        id: map['id'] ?? '',
        userId: map['userId'] ?? '',
        userName: map['userName'] ?? '',
        userEmail: map['userEmail'] ?? '',
        totalPoints: map['totalPoints'] ?? 0,
        usedPoints: map['usedPoints'] ?? 0,
        totalPurchases: map['totalPurchases'] ?? 0,
        totalSpent: (map['totalSpent'] ?? 0.0).toDouble(),
        favoriteStores: List<String>.from(map['favoriteStores'] ?? []),
        lastActivity: DateTime.parse(map['lastActivity'] ?? DateTime.now().toIso8601String()),
        joinDate: DateTime.parse(map['joinDate'] ?? DateTime.now().toIso8601String()),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'totalPoints': totalPoints,
        'usedPoints': usedPoints,
        'availablePoints': availablePoints,
        'totalPurchases': totalPurchases,
        'totalSpent': totalSpent,
        'favoriteStores': favoriteStores,
        'lastActivity': lastActivity.toIso8601String(),
        'joinDate': joinDate.toIso8601String(),
      };
}
