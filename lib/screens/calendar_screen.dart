import 'package:flutter/material.dart';
import '../models/victory_day.dart';
import '../models/goal.dart';
import '../services/storage_service.dart';
import '../services/goal_service.dart';
import 'goal_add_screen.dart';
import 'goal_edit_screen.dart';

class CalendarScreen extends StatefulWidget {
  final VoidCallback? onRefresh;

  const CalendarScreen({super.key, this.onRefresh});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final StorageService _storageService = StorageService();
  final GoalService _goalService = GoalService();
  DateTime _selectedDate = DateTime.now();
  DateTime? _selectedDay;
  bool _isWeeklyView = true;
  Map<String, VictoryDay> _victoryDays = {};
  List<Goal> _goals = [];
  DateTime _currentWeekStart = DateTime.now().subtract(
    Duration(days: DateTime.now().weekday % 7),
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 위젯이 다시 빌드될 때마다 데이터 새로고침
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      print('=== Loading Data ===');
      final data = await _storageService.loadAllVictoryDays();
      final goals = await _goalService.loadGoals();

      print('Raw data from storage: $data');
      print('Loaded ${data.length} victory days');
      print('Loaded ${goals.length} goals');

      if (data.isNotEmpty) {
        print('VictoryDay dates: ${data.keys.toList()}');
        // 각 VictoryDay의 상세 정보 출력
        data.forEach((date, victoryDay) {
          print('Date: $date, Todos: ${victoryDay.todos.length}');
          for (final todo in victoryDay.todos) {
            print('  - ${todo.text} (done: ${todo.done})');
          }
        });
      } else {
        print('No victory days found in storage');
      }

      if (goals.isNotEmpty) {
        print('Goal dates: ${goals.map((g) => g.startDate).toList()}');
        goals.forEach((goal) {
          print('Goal: ${goal.title} (${goal.startDate})');
        });
      } else {
        print('No goals found in storage');
      }

      setState(() {
        _victoryDays = data;
        _goals = goals;
      });

      // 선택된 날짜가 있으면 해당 날짜의 목표 목록을 다시 빌드
      if (_selectedDay != null) {
        print('Selected day exists, rebuilding goal section...');
        // setState를 한 번 더 호출하여 목표 목록을 새로고침
        setState(() {});
      }

      print('=== Data Loading Complete ===');
    } catch (e) {
      print('Error loading data: $e');
      print('Stack trace: ${StackTrace.current}');
    }
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
    });
  }

  void _goToPreviousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _goToNextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
  }

  void _goToNextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
    });
  }

  void _selectDay(DateTime date) {
    print('=== Selecting Day ===');
    print('Selected day: ${_formatDate(date)}');
    print('Selected day object: $date');
    print('Available victory days: ${_victoryDays.keys.toList()}');

    // 선택된 날짜의 VictoryDay 데이터 확인
    final dateKey = _formatDate(date);
    print('Looking for date key: $dateKey');

    final victoryDay = _victoryDays[dateKey];
    if (victoryDay != null) {
      print(
        'Found VictoryDay for $dateKey with ${victoryDay.todos.length} todos',
      );
      for (final todo in victoryDay.todos) {
        print('  Todo: ${todo.text} (done: ${todo.done})');
      }
    } else {
      print('No VictoryDay found for $dateKey');
      print('Available keys: ${_victoryDays.keys.toList()}');

      // 날짜 형식 확인
      print('Checking date format...');
      final testDate = DateTime.now();
      print('Today formatted: ${_formatDate(testDate)}');
      print('Selected date formatted: $dateKey');
    }

    setState(() {
      _selectedDay = date;
    });

    print('=== Day Selection Complete ===');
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
              // 상단 캘린더 영역 (월간 뷰일 때 더 많은 공간 할당)
              Expanded(
                flex: _isWeeklyView ? 1 : 2,
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity! > 0) {
                      // 오른쪽으로 스와이프
                      if (_isWeeklyView) {
                        _goToPreviousWeek();
                      } else {
                        _goToPreviousMonth();
                      }
                    } else if (details.primaryVelocity! < 0) {
                      // 왼쪽으로 스와이프
                      if (_isWeeklyView) {
                        _goToNextWeek();
                      } else {
                        _goToNextMonth();
                      }
                    }
                  },
                  onVerticalDragEnd: (details) {
                    if (details.primaryVelocity! < 0) {
                      // 아래로 스와이프 (월간 뷰로 전환)
                      setState(() {
                        _isWeeklyView = false;
                      });
                    } else if (details.primaryVelocity! > 0) {
                      // 위로 스와이프 (주간 뷰로 전환)
                      setState(() {
                        _isWeeklyView = true;
                      });
                    }
                  },
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return SlideTransition(
                                position:
                                    Tween<Offset>(
                                      begin: const Offset(1.0, 0.0),
                                      end: Offset.zero,
                                    ).animate(
                                      CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeInOut,
                                      ),
                                    ),
                                child: child,
                              );
                            },
                        child: _buildCalendarHeader(),
                      ),
                      _buildWeekdayHeader(),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 500),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                                return SlideTransition(
                                  position:
                                      Tween<Offset>(
                                        begin: const Offset(0.0, -1.0),
                                        end: Offset.zero,
                                      ).animate(
                                        CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeInOut,
                                        ),
                                      ),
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
                height: 8,
                color: Colors.grey.shade100,
                margin: const EdgeInsets.symmetric(horizontal: 0),
              ),
              // 하단 목표 추가 영역 (월간 뷰일 때 적은 공간 할당)
              Expanded(
                flex: _isWeeklyView ? 2 : 1,
                child: _buildGoalAddSection(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarHeader() {
    String headerText;
    if (_isWeeklyView) {
      // 주간 뷰에서는 년월만 표시
      headerText = '${_currentWeekStart.year}년 ${_currentWeekStart.month}월';
    } else {
      headerText = '${_selectedDate.year}년 ${_selectedDate.month}월';
    }

    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 좌측: 월 표시 (클릭 가능)
          GestureDetector(
            onTap: () {
              setState(() {
                _isWeeklyView = !_isWeeklyView;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),

              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    headerText,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isWeeklyView ? Icons.expand_more : Icons.expand_less,
                    color: Colors.grey.shade600,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
          // 우측: 목표 추가 버튼
          GestureDetector(
            onTap: _showGoalAddDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [Icon(Icons.add, color: Colors.white, size: 20)],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    const weekdays = ['일', '월', '화', '수', '목', '금', '토'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: weekdays.map((day) {
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                  color: day == '토'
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
    if (_isWeeklyView) {
      return _buildWeeklyCalendar();
    } else {
      return _buildMonthlyCalendar();
    }
  }

  Widget _buildWeeklyCalendar() {
    // 현재 선택된 주를 표시
    final startOfWeek = _currentWeekStart;

    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: 7, // 1주일만
      itemBuilder: (context, index) {
        final date = startOfWeek.add(Duration(days: index));
        final dateKey = _formatDate(date);
        final victoryDay = _victoryDays[dateKey];
        final isToday = _isToday(date);
        final isSelected =
            _selectedDay != null &&
            _selectedDay!.year == date.year &&
            _selectedDay!.month == date.month &&
            _selectedDay!.day == date.day;

        return GestureDetector(
          onTap: () => _selectDay(date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: (isToday || isSelected)
                ? BoxDecoration(
                    color: _getDayColor(date, isToday, isSelected),
                    borderRadius: BorderRadius.circular(
                      20,
                    ), // 동그랗게 만들기 위해 큰 radius 적용
                  )
                : null, // 오늘 날짜나 선택된 날짜가 아닌 경우 배경과 테두리 제거
            child: Column(
              children: [
                // 날짜를 상단 가운데에 작게 배치
                Container(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : isToday
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: _getDayTextColor(date, isToday, isSelected),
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
                              style: const TextStyle(fontSize: 6),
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

  Widget _buildMonthlyCalendar() {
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
        final isSelected =
            _selectedDay != null &&
            _selectedDay!.year == date.year &&
            _selectedDay!.month == date.month &&
            _selectedDay!.day == date.day;

        return GestureDetector(
          onTap: () => _selectDay(date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: (isToday || isSelected)
                ? BoxDecoration(
                    color: _getDayColor(date, isToday, isSelected),
                    borderRadius: BorderRadius.circular(
                      20,
                    ), // 동그랗게 만들기 위해 큰 radius 적용
                  )
                : null, // 오늘 날짜나 선택된 날짜가 아닌 경우 배경과 테두리 제거
            child: Column(
              children: [
                // 날짜를 상단 가운데에 작게 배치
                Container(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    day.toString(),
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : isToday
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: _getDayTextColor(date, isToday, isSelected),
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
                              style: const TextStyle(fontSize: 6),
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

  Color _getDayColor(DateTime date, bool isToday, bool isSelected) {
    if (isSelected) return Colors.black; // 선택한 날짜는 메인 컬러(검정)
    if (isToday) return Colors.grey.shade200; // 오늘 날짜는 밝은 회색
    if (date.weekday == 7) return Colors.black.withValues(alpha: 0.05);
    return Colors.transparent;
  }

  Color _getDayTextColor(DateTime date, bool isToday, bool isSelected) {
    if (isSelected) return Colors.white; // 선택한 날짜는 흰색 텍스트
    if (isToday) return Colors.black;
    if (date.weekday == 7) return Colors.black;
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
    String sectionTitle = '목표 목록';
    List<Goal> goalsToShow = _goals;

    if (_selectedDay != null) {
      final selectedDateKey = _formatDate(_selectedDay!);
      final victoryDay = _victoryDays[selectedDateKey];
      sectionTitle = '${_selectedDay!.month}월 ${_selectedDay!.day}일 목표';

      print('=== Building Goal Section ===');
      print('Selected day: $_selectedDay');
      print('Selected date key: $selectedDateKey');
      print('Available victory days: ${_victoryDays.keys.toList()}');
      print('VictoryDay for selected date: $victoryDay');
      print('VictoryDay todos count: ${victoryDay?.todos.length ?? 0}');
      print(
        'Available goals: ${_goals.map((g) => '${g.title} (${g.startDate})').toList()}',
      );

      // 해당 날짜의 Goal 데이터와 VictoryDay 데이터를 모두 표시
      List<Goal> selectedDateGoals = [];

      // 1. 해당 날짜에 등록된 Goal 데이터 찾기
      for (final goal in _goals) {
        if (goal.startDate == selectedDateKey) {
          selectedDateGoals.add(goal);
          print('Found Goal: ${goal.title}');
        }
      }

      // 2. VictoryDay 데이터를 Goal 형태로 변환
      if (victoryDay != null && victoryDay.todos.isNotEmpty) {
        for (final todo in victoryDay.todos) {
          // 이미 Goal에 있는지 확인
          bool exists = selectedDateGoals.any((g) => g.title == todo.text);
          if (!exists) {
            selectedDateGoals.add(
              Goal(
                id: todo.text,
                title: todo.text,
                icon: todo.done ? '✅' : '⭕',
                targetAmount: 1,
                currentAmount: todo.done ? 1 : 0,
                repeatCycle: '일회성',
                startDate: selectedDateKey,
                endDate: selectedDateKey,
                notificationTime: '',
                color: todo.done ? Colors.green : Colors.grey,
              ),
            );
            print('Added VictoryDay todo as Goal: ${todo.text}');
          }
        }
      }

      goalsToShow = selectedDateGoals;

      print(
        'Final goals to show: ${goalsToShow.map((g) => '${g.title} (${g.icon})').toList()}',
      );
      print('=== End Building Goal Section ===');
    }

    return Container(
      color: Colors.grey.shade50, // 옅은 회색 배경
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 목표 목록
          Expanded(
            child: goalsToShow.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: goalsToShow.length,
                    itemBuilder: (context, index) {
                      final goal = goalsToShow[index];
                      return _buildGoalCard(goal);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _selectedDay != null ? Icons.event_busy : Icons.flag_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _selectedDay != null ? '해당 날짜에 기록이 없습니다' : '등록된 목표가 없습니다',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedDay != null
                  ? '다른 날짜를 선택하거나\n목표를 추가해보세요'
                  : '목표 추가 버튼을 눌러\n새로운 목표를 등록해보세요',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    final progress = goal.currentAmount / goal.targetAmount;
    final isCompleted = progress >= 1.0;

    return GestureDetector(
      onTap: () => _showGoalEditDialog(goal),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 왼쪽 색상 바 (4px)
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: goal.color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            // 진행률 영역 (왼쪽)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: goal.color.withOpacity(0.2), // 더 밝게 (20% 투명도)
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(0),
                    bottomLeft: Radius.circular(0),
                  ),
                ),
                child: Stack(
                  children: [
                    // 진행률 배경색
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(0),
                            bottomLeft: Radius.circular(0),
                          ),
                          color: goal.color.withOpacity(0.2),
                        ),
                      ),
                    ),
                    // 진행률 채우기
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width:
                          MediaQuery.of(context).size.width *
                          progress.clamp(0.0, 1.0) *
                          0.7, // 화면 너비의 70%를 기준으로 계산
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(0),
                            bottomLeft: Radius.circular(0),
                          ),
                          color: goal.color.withOpacity(0.6),
                        ),
                      ),
                    ),
                    // 내용
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // 아이콘
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              goal.icon,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // 목표 정보
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  goal.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? Colors.grey.shade600
                                        : Colors.black87,
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${goal.currentAmount}/${goal.targetAmount}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? Colors.green.shade600
                                        : goal.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // + 버튼 영역 (오른쪽)
            GestureDetector(
              onTap: () => _incrementGoalProgress(goal),
              child: Container(
                width: 60,
                decoration: BoxDecoration(
                  color: goal.color, // 목표 등록시 선택한 색
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: Center(
                  child: Icon(
                    isCompleted ? Icons.check : Icons.add,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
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

  void _showGoalAddDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GoalAddScreen(
        onGoalSaved: () {
          // 목표 저장 후 캘린더 화면 새로고침
          _loadData();
        },
      ),
    );
  }

  void _showGoalEditDialog(Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GoalEditScreen(
        goal: goal,
        onGoalUpdated: () {
          // 목표 수정 후 캘린더 화면 새로고침
          _loadData();
        },
        onGoalDeleted: () {
          // 목표 삭제 후 캘린더 화면 새로고침
          _loadData();
        },
      ),
    );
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
}
