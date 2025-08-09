import 'package:flutter/material.dart';
import '../models/statistics.dart';
import '../services/storage_service.dart';
import '../services/statistics_service.dart';
import '../services/goal_service.dart';
import '../models/victory_day.dart';
import '../models/todo_item.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final StorageService _storageService = StorageService();
  final GoalService _goalService = GoalService();
  Statistics _statistics = Statistics.empty();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // VictoryDay 로드
    final data = await _storageService.loadAllVictoryDays();
    // Goals 로드 후 VictoryDay와 병합 (goal을 TodoItem으로 매핑)
    final goals = await _goalService.loadGoals();

    // Goals를 날짜별로 그룹화
    final Map<String, List<TodoItem>> goalsByDate = {};
    for (final g in goals) {
      goalsByDate.putIfAbsent(g.startDate, () => []);
      goalsByDate[g.startDate]!.add(
        TodoItem(text: g.title, done: g.currentAmount >= g.targetAmount),
      );
    }

    // VictoryDay에 goal todos 병합 (중복 텍스트는 VictoryDay 우선)
    final Map<String, VictoryDay> merged = {};
    for (final entry in data.entries) {
      final key = entry.key;
      final vd = entry.value;
      final existingTexts = vd.todos.map((t) => t.text).toSet();
      final extraGoalTodos = (goalsByDate[key] ?? [])
          .where((t) => !existingTexts.contains(t.text))
          .toList();
      merged[key] = VictoryDay(
        todos: [...vd.todos, ...extraGoalTodos],
        note: vd.note,
        date: vd.date,
      );
    }
    // VictoryDay가 없고 goal만 있는 날짜도 추가
    for (final entry in goalsByDate.entries) {
      if (!merged.containsKey(entry.key)) {
        final date = DateTime.parse(entry.key);
        merged[entry.key] = VictoryDay(
          todos: entry.value,
          note: null,
          date: date,
        );
      }
    }

    final statistics = StatisticsService.calculateStatistics(merged);

    setState(() {
      _statistics = statistics;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewCard(),
                  const SizedBox(height: 16),
                  _buildStreakCard(),
                  const SizedBox(height: 16),
                  _buildProgressCard(),
                  const SizedBox(height: 16),
                  _buildMonthlyStatsCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.black),
                const SizedBox(width: 8),
                Text(
                  '전체 개요',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    '총 기록일',
                    '${_statistics.totalDays}일',
                    Icons.calendar_today,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    '완료한 날',
                    '${_statistics.completedDays}일',
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    '총 목표',
                    '${_statistics.totalTodos}개',
                    Icons.flag,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    '완료한 목표',
                    '${_statistics.completedTodos}개',
                    Icons.done_all,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_fire_department, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  '연속 달성',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    '현재 연속',
                    _statistics.streakText,
                    Icons.whatshot,
                    Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    '최고 기록',
                    _statistics.longestStreakText,
                    Icons.emoji_events,
                    Colors.amber,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: Colors.black),
                const SizedBox(width: 8),
                Text(
                  '달성률',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Column(
                children: [
                  Text(
                    _statistics.completionRateText,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _statistics.completionRate,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_statistics.completedTodos}/${_statistics.totalTodos} 목표 달성',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyStatsCard() {
    if (_statistics.monthlyStats.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart, color: Colors.black),
                  const SizedBox(width: 8),
                  Text(
                    '월별 통계',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  '아직 충분한 데이터가 없습니다',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sortedMonths = _statistics.monthlyStats.entries.toList();
    sortedMonths.sort((a, b) => b.key.compareTo(a.key));

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart, color: Colors.black),
                const SizedBox(width: 8),
                Text(
                  '월별 통계',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...sortedMonths.take(6).map((entry) {
              final month = entry.key;
              final count = entry.value;
              final year = int.parse(month.split('-')[0]);
              final monthNum = int.parse(month.split('-')[1]);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        '$year년 $monthNum월',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: LinearProgressIndicator(
                        value: count / sortedMonths.first.value,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$count일',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.8)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
