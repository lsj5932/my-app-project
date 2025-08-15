import '../models/statistics.dart';
import '../models/victory_day.dart';

class StatisticsService {
  static Statistics calculateStatistics(Map<String, VictoryDay> victoryDays) {
    if (victoryDays.isEmpty) {
      return Statistics.empty();
    }

    int totalDays = 0; // 실제 할일이 있는 날짜만 계산
    int completedDays = 0;
    int totalTodos = 0;
    int completedTodos = 0;
    int currentStreak = 0;
    int longestStreak = 0;
    int tempStreak = 0;
    Map<String, int> monthlyStats = {};

    // 날짜순으로 정렬
    final sortedEntries = victoryDays.entries.toList();
    sortedEntries.sort((a, b) => a.key.compareTo(b.key));

    for (final entry in sortedEntries) {
      final victoryDay = entry.value;
      final date = DateTime.parse(entry.key);
      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';

      // 할일이 있는 날짜만 총 기록일에 포함
      if (victoryDay.todos.isNotEmpty) {
        totalDays++;
        // 월별 통계도 할일이 있는 날짜만 포함
        monthlyStats[monthKey] = (monthlyStats[monthKey] ?? 0) + 1;
      }

      // 전체 통계
      totalTodos += victoryDay.todos.length;
      completedTodos += victoryDay.completedCount;

      if (victoryDay.todos.isNotEmpty) {
        if (victoryDay.completedCount == victoryDay.todos.length) {
          completedDays++;
          tempStreak++;
          if (tempStreak > longestStreak) {
            longestStreak = tempStreak;
          }
        } else {
          tempStreak = 0;
        }
      }
    }

    // 현재 연속 달성 계산 (최신 날짜부터 역순으로)
    tempStreak = 0;
    for (int i = sortedEntries.length - 1; i >= 0; i--) {
      final victoryDay = sortedEntries[i].value;
      if (victoryDay.todos.isNotEmpty &&
          victoryDay.completedCount == victoryDay.todos.length) {
        tempStreak++;
      } else {
        break;
      }
    }
    currentStreak = tempStreak;

    final completionRate = totalTodos > 0 ? completedTodos / totalTodos : 0.0;

    return Statistics(
      totalDays: totalDays,
      completedDays: completedDays,
      totalTodos: totalTodos,
      completedTodos: completedTodos,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      completionRate: completionRate,
      monthlyStats: monthlyStats,
    );
  }
}
