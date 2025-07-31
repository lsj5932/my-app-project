class Statistics {
  final int totalDays;
  final int completedDays;
  final int totalTodos;
  final int completedTodos;
  final int currentStreak;
  final int longestStreak;
  final double completionRate;
  final Map<String, int> monthlyStats;

  Statistics({
    required this.totalDays,
    required this.completedDays,
    required this.totalTodos,
    required this.completedTodos,
    required this.currentStreak,
    required this.longestStreak,
    required this.completionRate,
    required this.monthlyStats,
  });

  factory Statistics.empty() {
    return Statistics(
      totalDays: 0,
      completedDays: 0,
      totalTodos: 0,
      completedTodos: 0,
      currentStreak: 0,
      longestStreak: 0,
      completionRate: 0.0,
      monthlyStats: {},
    );
  }

  String get completionRateText {
    return '${(completionRate * 100).toStringAsFixed(1)}%';
  }

  String get streakText {
    if (currentStreak == 0) return '연속 달성 없음';
    if (currentStreak == 1) return '1일 연속';
    return '$currentStreak일 연속';
  }

  String get longestStreakText {
    if (longestStreak == 0) return '최고 기록 없음';
    if (longestStreak == 1) return '1일';
    return '$longestStreak일';
  }
}
