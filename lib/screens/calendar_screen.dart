import 'package:flutter/material.dart';
import '../models/victory_day.dart';
import '../models/goal.dart';
import '../services/storage_service.dart';
import '../services/goal_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final StorageService _storageService = StorageService();
  final GoalService _goalService = GoalService();
  DateTime _selectedDate = DateTime.now();
  Map<String, VictoryDay> _victoryDays = {};
  List<Goal> _goals = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _storageService.loadAllVictoryDays();
    final goals = await _goalService.loadGoals();
    setState(() {
      _victoryDays = data;
      _goals = goals;
    });
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
    });
  }

  void _goToNextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: Column(
            children: [
              // 상단 캘린더 영역 (화면의 절반)
              Expanded(
                flex: 1,
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity! > 0) {
                      // 오른쪽으로 스와이프 (이전 달)
                      _goToPreviousMonth();
                    } else if (details.primaryVelocity! < 0) {
                      // 왼쪽으로 스와이프 (다음 달)
                      _goToNextMonth();
                    }
                  },
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(1.0, 0.0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              );
                            },
                        child: _buildCalendarHeader(),
                      ),
                      _buildWeekdayHeader(),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(1.0, 0.0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                );
                              },
                          child: _buildCalendar(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 구분선
              Container(
                height: 1,
                color: Colors.grey.shade200,
                margin: const EdgeInsets.symmetric(horizontal: 20),
              ),
              // 하단 목표 추가 영역 (화면의 절반)
              Expanded(flex: 1, child: _buildGoalAddSection()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.chevron_left, size: 20),
              onPressed: _goToPreviousMonth,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              '${_selectedDate.year}년 ${_selectedDate.month}월',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.chevron_right, size: 20),
              onPressed: _goToNextMonth,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    const weekdays = ['일', '월', '화', '수', '목', '금', '토'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: weekdays.map((day) {
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: day == '일'
                      ? Colors.red.shade600
                      : day == '토'
                      ? Colors.blue.shade600
                      : Colors.grey.shade600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendar() {
    final daysInMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month + 1,
      0,
    ).day;
    final firstDayOfMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      1,
    );
    final firstWeekday = firstDayOfMonth.weekday;

    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: 42, // 6 weeks * 7 days
      itemBuilder: (context, index) {
        final dayOffset = index - firstWeekday + 1;
        final day = dayOffset;

        if (day < 1 || day > daysInMonth) {
          return Container();
        }

        final date = DateTime(_selectedDate.year, _selectedDate.month, day);
        final dateKey = _formatDate(date);
        final victoryDay = _victoryDays[dateKey];
        final isToday = _isToday(date);

        return GestureDetector(
          onTap: () => _showDayDetails(date, victoryDay),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(
                color: isToday
                    ? Theme.of(context).primaryColor
                    : Colors.grey.shade200,
                width: isToday ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: _getDayColor(date, isToday),
            ),
            child: Column(
              children: [
                // 날짜를 상단 가운데에 작게 배치
                Container(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    day.toString(),
                    style: TextStyle(
                      fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
                      color: _getDayTextColor(date, isToday),
                      fontSize: 12,
                    ),
                  ),
                ),
                // 이모지 공간을 더 크게 확보
                Expanded(
                  child: Container(
                    width: double.infinity,
                    child: victoryDay != null && victoryDay.todos.isNotEmpty
                        ? Center(
                            child: Text(
                              victoryDay.statusIcon,
                              style: const TextStyle(fontSize: 16),
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getDayColor(DateTime date, bool isToday) {
    if (isToday) return Theme.of(context).primaryColor.withValues(alpha: 0.1);
    if (date.weekday == 1) return Colors.red.withValues(alpha: 0.05);
    if (date.weekday == 7) return Colors.blue.withValues(alpha: 0.05);
    return Colors.transparent;
  }

  Color _getDayTextColor(DateTime date, bool isToday) {
    if (isToday) return Theme.of(context).primaryColor;
    if (date.weekday == 1) return Colors.red;
    if (date.weekday == 7) return Colors.blue;
    return Colors.black87;
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildGoalAddSection() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.add_task,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                '목표 목록',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _goals.isEmpty
                ? Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200, width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.flag_outlined,
                              size: 48,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '등록된 목표가 없습니다',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '목표 추가 버튼을 눌러\n새로운 목표를 등록해보세요',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _goals.length,
                    itemBuilder: (context, index) {
                      final goal = _goals[index];
                      return _buildGoalItem(goal);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalItem(Goal goal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: goal.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: goal.color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(_getIconData(goal.icon), color: goal.color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              goal.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            '${goal.currentAmount}/${goal.targetAmount}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: goal.color,
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () => _incrementGoalProgress(goal),
            icon: Icon(Icons.add, color: goal.color, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: goal.color.withOpacity(0.1),
              padding: const EdgeInsets.all(8),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'water':
        return Icons.water_drop;
      case 'running':
        return Icons.directions_run;
      case 'vitamin':
        return Icons.eco;
      case 'salad':
        return Icons.restaurant;
      case 'news':
        return Icons.article;
      case 'cleaning':
        return Icons.cleaning_services;
      case 'study':
        return Icons.school;
      case 'game':
        return Icons.sports_esports;
      default:
        return Icons.flag;
    }
  }

  void _incrementGoalProgress(Goal goal) {
    if (goal.currentAmount < goal.targetAmount) {
      setState(() {
        final updatedGoal = goal.copyWith(
          currentAmount: goal.currentAmount + 1,
        );
        final index = _goals.indexWhere((g) => g.id == goal.id);
        if (index != -1) {
          _goals[index] = updatedGoal;
        }
      });
      _goalService.updateGoalProgress(goal.id, goal.currentAmount + 1);
    }
  }

  void _showDayDetails(DateTime date, VictoryDay? victoryDay) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text('${date.month}월 ${date.day}일'),
          ],
        ),
        content: victoryDay != null && victoryDay.todos.isNotEmpty
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('상태: ${victoryDay.statusIcon}'),
                      const SizedBox(width: 8),
                      Text(
                        '${victoryDay.completedCount}/${victoryDay.todos.length} 완료',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...victoryDay.todos.map(
                    (todo) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            todo.done
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: todo.done ? Colors.green : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              todo.text,
                              style: TextStyle(
                                decoration: todo.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.done ? Colors.grey : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (victoryDay.note != null &&
                      victoryDay.note!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.note,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '메모',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            victoryDay.note!,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_busy, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text(
                    '해당 날짜에 기록이 없습니다.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }
}
