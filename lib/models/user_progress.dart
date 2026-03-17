class UserProgress {
  final String subjectId;
  final int totalAnswered;
  final int totalCorrect;
  final List<String> answeredQuestionIds;
  final int dailyQuestionsUsed;
  final String lastActiveDate;

  const UserProgress({
    required this.subjectId,
    required this.totalAnswered,
    required this.totalCorrect,
    required this.answeredQuestionIds,
    required this.dailyQuestionsUsed,
    required this.lastActiveDate,
  });

  double get successRate =>
      totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      subjectId: json['subjectId'] as String,
      totalAnswered: json['totalAnswered'] as int,
      totalCorrect: json['totalCorrect'] as int,
      answeredQuestionIds:
          List<String>.from(json['answeredQuestionIds'] as List),
      dailyQuestionsUsed: json['dailyQuestionsUsed'] as int,
      lastActiveDate: json['lastActiveDate'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subjectId': subjectId,
      'totalAnswered': totalAnswered,
      'totalCorrect': totalCorrect,
      'answeredQuestionIds': answeredQuestionIds,
      'dailyQuestionsUsed': dailyQuestionsUsed,
      'lastActiveDate': lastActiveDate,
    };
  }

  UserProgress copyWith({
    int? totalAnswered,
    int? totalCorrect,
    List<String>? answeredQuestionIds,
    int? dailyQuestionsUsed,
    String? lastActiveDate,
  }) {
    return UserProgress(
      subjectId: subjectId,
      totalAnswered: totalAnswered ?? this.totalAnswered,
      totalCorrect: totalCorrect ?? this.totalCorrect,
      answeredQuestionIds:
          answeredQuestionIds ?? this.answeredQuestionIds,
      dailyQuestionsUsed:
          dailyQuestionsUsed ?? this.dailyQuestionsUsed,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }
}