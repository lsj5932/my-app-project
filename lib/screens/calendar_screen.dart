import 'package:flutter/material.dart';
import '../models/victory_day.dart';
import '../models/todo_item.dart';
import '../models/goal.dart';
import '../services/storage_service.dart';
import '../services/goal_service.dart';
import 'goal_add_screen.dart';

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
  DateTime? _selectedDay = DateTime.now();
  bool _isWeeklyView = true;
  Map<String, VictoryDay> _victoryDays = {};
  List<Goal> _goals = [];
  // goal 카드의 슬라이드 오프셋을 관리 (id 기반)
  final Map<String, double> _goalSlideOffsetX = {};
  // 날짜 진행률 애니메이션을 적용할 날짜 키 집합 (주간/월간 이동 시 애니메이션 방지)
  final Set<String> _animateCalendarDateKeys = {};
  // 진행률 애니메이션을 적용할 goal id 집합 (날짜 이동 시 애니메이션 방지)
  final Set<String> _animateProgressGoalIds = {};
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

      // 목표 데이터 정리 확인
      await _goalService.cleanupGoals();

      print('Raw data from storage: $data');
      print('Loaded ${data.length} victory days');
      print('Loaded ${goals.length} goals');

      // 8월 28일 데이터 특별 확인
      final august28Key = '2024-08-28';
      print('=== August 28th Data Check ===');
      print('VictoryDay for August 28: ${data[august28Key]}');
      final august28Goals = goals
          .where((g) => g.startDate == august28Key)
          .toList();
      print('Goals for August 28: ${august28Goals.length}');
      for (final goal in august28Goals) {
        print(
          '  - ${goal.title} (current: ${goal.currentAmount}, target: ${goal.targetAmount})',
        );
      }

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
      // 에러 발생 시 빈 데이터로 초기화
      setState(() {
        _victoryDays = {};
        _goals = [];
      });
    }
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
      _selectedDay = null; // 다른 월로 이동 시 오늘 버튼 노출을 위해 선택 해제
    });
  }

  void _goToPreviousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
      _selectedDay = null; // 다른 주로 이동 시 오늘 버튼 노출을 위해 선택 해제
    });
  }

  void _goToNextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
      _selectedDay = null; // 다른 주로 이동 시 오늘 버튼 노출을 위해 선택 해제
    });
  }

  void _goToNextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
      _selectedDay = null; // 다른 월로 이동 시 오늘 버튼 노출을 위해 선택 해제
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
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 0.0),
          child: Stack(
            children: [
              Column(
                children: [
                  // 상단 캘린더 영역 (주간/월간에 따라 다른 높이)
                  SizedBox(
                    height: _isWeeklyView
                        ? (() {
                            final double screenWidth = MediaQuery.of(
                              context,
                            ).size.width;
                            const double horizontalPadding = 32.0; // 좌우 16씩
                            final double dateCellSize =
                                (screenWidth - horizontalPadding) / 7.0;
                            const double calendarHeaderHeight = 44.0;
                            const double weekdayHeaderHeight = 28.0;
                            return calendarHeaderHeight +
                                weekdayHeaderHeight +
                                dateCellSize +
                                26.0;
                          })()
                        : 400, // 월간: 고정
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
                            child: Container(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 500),
                                transitionBuilder:
                                    (
                                      Widget child,
                                      Animation<double> animation,
                                    ) {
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
                          ),
                        ],
                      ),
                    ),
                  ),
                  // 구분선
                  Container(height: 8, color: Colors.grey.shade200),
                  // 하단 목표 추가 영역 (남은 공간 모두 차지)
                  Expanded(child: _buildGoalAddSection()),
                ],
              ),
              // 오늘 플로팅 버튼
              if (_selectedDay == null ||
                  !(_selectedDay!.year == DateTime.now().year &&
                      _selectedDay!.month == DateTime.now().month &&
                      _selectedDay!.day == DateTime.now().day))
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24,
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        final now = DateTime.now();
                        setState(() {
                          _selectedDay = now;
                          _selectedDate = DateTime(now.year, now.month, 1);
                          _currentWeekStart = now.subtract(
                            Duration(days: now.weekday % 7),
                          );
                          _isWeeklyView = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          '오늘',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w700,
                            shadows: const [
                              Shadow(
                                color: Colors.black12,
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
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
      padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 0.0),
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
              child: Icon(
                Icons.add,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    const weekdays = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 6),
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
                  color: day == 'sat'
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
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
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

        // 해당 날짜의 Goal 데이터 확인
        List<Goal> dateGoals = _goals
            .where((goal) => goal.startDate == dateKey)
            .toList();

        // VictoryDay와 Goal 데이터 모두 확인하여 완료 상태 판단
        bool hasVictoryDayTodos =
            victoryDay != null && victoryDay.todos.isNotEmpty;
        bool hasGoals = dateGoals.isNotEmpty;

        // VictoryDay의 모든 todo가 완료되었는지 확인
        bool victoryDayCompleted =
            hasVictoryDayTodos &&
            victoryDay != null &&
            victoryDay.todos.every((todo) => todo.done);

        // Goal의 모든 목표가 완료되었는지 확인
        bool goalsCompleted =
            hasGoals &&
            dateGoals.every((goal) => goal.currentAmount >= goal.targetAmount);

        // 모든 목표가 완료되었는지 확인
        bool allCompleted =
            (hasVictoryDayTodos ? victoryDayCompleted : true) &&
            (hasGoals ? goalsCompleted : true);

        return GestureDetector(
          onTap: () => _selectDay(date),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _getDayBackgroundColor(date, victoryDay),
              borderRadius: BorderRadius.circular(20),
              border: isSelected
                  ? Border.all(color: Theme.of(context).primaryColor, width: 2)
                  : null,
            ),
            clipBehavior: Clip.hardEdge,
            child: Stack(
              children: [
                // 목표가 있지만 완료되지 않은 경우 비율 기반 수직 진행률 배경
                if (hasGoals && !allCompleted)
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // 목표 개수 대비 완료 개수 계산
                        final int totalGoals = dateGoals.length;
                        final int completedGoals = dateGoals
                            .where(
                              (goal) => goal.currentAmount >= goal.targetAmount,
                            )
                            .length;

                        final double ratio = totalGoals > 0
                            ? completedGoals / totalGoals
                            : 0.0;
                        final double fillHeight = constraints.maxHeight * ratio;
                        return Stack(
                          children: [
                            // 전체 회색 배경
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            // 완료 비율만큼 하단에서 채우기
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration:
                                    _animateCalendarDateKeys.contains(dateKey)
                                    ? const Duration(milliseconds: 400)
                                    : Duration.zero,
                                curve: Curves.easeInOut,
                                height: fillHeight,
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.7),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(20),
                                    bottomRight: Radius.circular(20),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                // 날짜 내용
                Center(child: _getDayContent(date, victoryDay, isSelected)),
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
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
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

        // 해당 날짜의 Goal 데이터 확인
        List<Goal> dateGoals = _goals
            .where((goal) => goal.startDate == dateKey)
            .toList();

        // VictoryDay와 Goal 데이터 모두 확인하여 완료 상태 판단
        bool hasVictoryDayTodos =
            victoryDay != null && victoryDay.todos.isNotEmpty;
        bool hasGoals = dateGoals.isNotEmpty;

        // VictoryDay의 모든 todo가 완료되었는지 확인
        bool victoryDayCompleted =
            hasVictoryDayTodos &&
            victoryDay != null &&
            victoryDay.todos.every((todo) => todo.done);

        // Goal의 모든 목표가 완료되었는지 확인
        bool goalsCompleted =
            hasGoals &&
            dateGoals.every((goal) => goal.currentAmount >= goal.targetAmount);

        // 모든 목표가 완료되었는지 확인
        bool allCompleted =
            (hasVictoryDayTodos ? victoryDayCompleted : true) &&
            (hasGoals ? goalsCompleted : true);

        // 디버깅용 출력
        if (allCompleted) {
          print(
            'Completed date: $dateKey, todos: ${victoryDay?.todos.map((t) => '${t.text}: ${t.done}').toList()}, goals: ${dateGoals.map((g) => '${g.title}: ${g.currentAmount}/${g.targetAmount}').toList()}',
          );
        }

        return GestureDetector(
          onTap: () => _selectDay(date),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _getDayBackgroundColor(date, victoryDay),
              borderRadius: BorderRadius.circular(20),
              border: isSelected
                  ? Border.all(color: Theme.of(context).primaryColor, width: 2)
                  : null,
            ),
            clipBehavior: Clip.hardEdge,
            child: Stack(
              children: [
                // 목표가 있지만 완료되지 않은 경우 상하 2분할 배경
                if (hasGoals && !allCompleted)
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // 목표 개수 대비 완료 개수 계산
                        final int totalGoals = dateGoals.length;
                        final int completedGoals = dateGoals
                            .where(
                              (goal) => goal.currentAmount >= goal.targetAmount,
                            )
                            .length;

                        final double ratio = totalGoals > 0
                            ? completedGoals / totalGoals
                            : 0.0;
                        final double fillHeight = constraints.maxHeight * ratio;
                        return Stack(
                          children: [
                            // 전체 회색 배경
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            // 완료 비율만큼 하단에서 채우기
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration:
                                    _animateCalendarDateKeys.contains(dateKey)
                                    ? const Duration(milliseconds: 400)
                                    : Duration.zero,
                                curve: Curves.easeInOut,
                                height: fillHeight,
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.7),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(20),
                                    bottomRight: Radius.circular(20),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                // 날짜 내용
                Center(child: _getDayContent(date, victoryDay, isSelected)),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getDayBackgroundColor(DateTime date, VictoryDay? victoryDay) {
    final dateKey = _formatDate(date);
    final isToday = _isToday(date);

    // 해당 날짜의 Goal 데이터 확인
    List<Goal> dateGoals = _goals
        .where((goal) => goal.startDate == dateKey)
        .toList();

    // VictoryDay와 Goal 데이터 모두 확인하여 완료 상태 판단
    bool hasVictoryDayTodos = victoryDay != null && victoryDay.todos.isNotEmpty;
    bool hasGoals = dateGoals.isNotEmpty;

    if (!hasVictoryDayTodos && !hasGoals) {
      // 오늘이고 목표가 없으면 기본 회색, 아니면 흰색
      return isToday ? Colors.grey.shade200 : Colors.white;
    }

    // VictoryDay의 모든 todo가 완료되었는지 확인
    bool victoryDayCompleted =
        hasVictoryDayTodos &&
        victoryDay != null &&
        victoryDay.todos.every((todo) => todo.done);

    // Goal의 모든 목표가 완료되었는지 확인
    bool goalsCompleted =
        hasGoals &&
        dateGoals.every((goal) => goal.currentAmount >= goal.targetAmount);

    // 모든 목표가 완료되었는지 확인
    bool allCompleted =
        (hasVictoryDayTodos ? victoryDayCompleted : true) &&
        (hasGoals ? goalsCompleted : true);

    if (allCompleted) {
      // 오늘 날짜도 완료되면 동일하게 완료 디자인 적용 (투명도 0.7)
      return Theme.of(context).primaryColor.withValues(alpha: 0.7);
    } else {
      // 오늘 날짜는 미완료면 기본 회색, 그 외는 흰색 (진행률은 별도 레이어)
      return isToday ? Colors.grey.shade200 : Colors.white;
    }
  }

  Widget _getDayContent(
    DateTime date,
    VictoryDay? victoryDay,
    bool isSelected,
  ) {
    final dateKey = _formatDate(date);

    // 해당 날짜의 Goal 데이터 확인
    List<Goal> dateGoals = _goals
        .where((goal) => goal.startDate == dateKey)
        .toList();

    // VictoryDay와 Goal 데이터 모두 확인하여 완료 상태 판단
    bool hasVictoryDayTodos = victoryDay != null && victoryDay.todos.isNotEmpty;
    bool hasGoals = dateGoals.isNotEmpty;

    // VictoryDay의 모든 todo가 완료되었는지 확인
    bool victoryDayCompleted =
        hasVictoryDayTodos &&
        victoryDay != null &&
        victoryDay.todos.every((todo) => todo.done);

    // Goal의 모든 목표가 완료되었는지 확인
    bool goalsCompleted =
        hasGoals &&
        dateGoals.every((goal) => goal.currentAmount >= goal.targetAmount);

    // 모든 목표가 완료되었는지 확인
    bool allCompleted =
        (hasVictoryDayTodos ? victoryDayCompleted : true) &&
        (hasGoals ? goalsCompleted : true);

    // 오늘 날짜인지 확인
    bool isToday = _isToday(date);

    // Goal이 있고 완료된 경우에만 체크 아이콘 표시
    if (allCompleted && hasGoals) {
      return Icon(Icons.check, color: Colors.white, size: 16);
    } else {
      return Text(
        date.day.toString(),
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          color: isToday
              ? Theme.of(context).primaryColor
              : Colors.grey.shade600,
          fontSize: 12,
        ),
      );
    }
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
    // 주/월 이동 시 전체 goal이 노출되는 것을 방지하기 위해 기본값은 빈 목록
    List<Goal> goalsToShow = [];

    if (_selectedDay != null) {
      final selectedDateKey = _formatDate(_selectedDay!);
      final victoryDay = _victoryDays[selectedDateKey];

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
      color: Colors.white, // 흰색 배경
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 목표 목록
          Expanded(
            child: goalsToShow.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    // 각 항목은 'goal'로 부릅니다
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
        // color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        // border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isWeeklyView || _selectedDay == null) ...[
              Container(
                padding: const EdgeInsets.all(16),

                child: Icon(
                  _selectedDay != null ? Icons.event_busy : Icons.flag_outlined,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
              ),

              Text(
                _selectedDay != null ? '해당 날짜에 기록이 없습니다' : '등록된 목표가 없습니다',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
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

  // 목표 목록의 각 항목은 'goal'이라고 부릅니다
  Widget _buildGoalCard(Goal goal) {
    final progress = goal.currentAmount / goal.targetAmount;
    final isCompleted = progress >= 1.0;

    final slideX = _goalSlideOffsetX[goal.id] ?? 0.0;
    return GestureDetector(
      onLongPress: () => _showDeleteConfirmDialog(goal),
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! > 0) {
          // 오른쪽 스와이프: +1
          _incrementGoalProgress(goal);
          _animateGoalSlideRightAndBack(goal);
        } else if (details.primaryVelocity! < 0) {
          // 왼쪽 스와이프: -1
          _decrementGoalProgress(goal);
          _animateGoalSlideLeftAndBack(goal);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        transform: Matrix4.identity()..translate(slideX, 0.0),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: goal.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // 진행률 배경색 (전체 영역)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: goal.color.withValues(alpha: 0.1),
                ),
              ),
            ),
            // 진행률 채우기 (애니메이션)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration:
                    (!_animateProgressGoalIds.contains(goal.id) || isCompleted)
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                width:
                    MediaQuery.of(context).size.width *
                    progress.clamp(0.0, 1.0),
                decoration: BoxDecoration(
                  color: goal.color.withValues(alpha: 0.6),
                ),
              ),
            ),

            // 내용
            Padding(
              padding: const EdgeInsets.only(
                left: 24,
                top: 8,
                bottom: 8,
                right: 16,
              ),
              child: Row(
                children: [
                  // 아이콘
                  Text(goal.icon, style: const TextStyle(fontSize: 36)),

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
                      ],
                    ),
                  ),

                  // 카운터 또는 체크 (우측)
                  isCompleted
                      ? Icon(Icons.check, color: Colors.white, size: 20)
                      : Text(
                          '${goal.currentAmount}/${goal.targetAmount}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalAddDialog() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GoalAddScreen(
        onGoalSaved: () {
          Navigator.of(context).pop(true);
        },
      ),
    );

    // 닫힘 결과 처리: 저장이면 새로고침, 아니면 취소 동작
    if (result == true) {
      _loadData();
    } else {
      // 취소 시 별도 동작이 필요하면 여기에 구현
    }
  }

  void _showDeleteConfirmDialog(Goal goal) {
    // 매일/매주 반복 goal인지 확인
    final isDailyRepeat = goal.repeatCycle.contains('일마다');
    final isWeeklyRepeat = goal.repeatCycle.contains('매주');
    final isRepeatGoal = isDailyRepeat || isWeeklyRepeat;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.delete, color: Colors.red),
            SizedBox(width: 8),
            Text('목표 삭제'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('"${goal.title}" 목표를 삭제하시겠습니까?'),
            const SizedBox(height: 8),
            if (isRepeatGoal) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning,
                      color: Colors.orange.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isDailyRepeat
                            ? '매일 반복 목표입니다.\n모든 날의 해당 목표가 함께 삭제됩니다.'
                            : '매주 반복 목표입니다.\n모든 주의 해당 목표가 함께 삭제됩니다.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const Text(
              '이 작업은 되돌릴 수 없습니다.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteGoal(goal);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(isRepeatGoal ? '모두 삭제' : '삭제'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteGoal(Goal goal) async {
    try {
      // VictoryDay에서 생성된 Goal인지 확인 (id가 todo.text와 같은 경우)
      final isVictoryDayGoal = goal.id == goal.title;

      if (isVictoryDayGoal) {
        // VictoryDay 데이터에서 삭제
        await _deleteVictoryDayGoal(goal);
      } else {
        // 실제 Goal 데이터베이스에서 삭제
        await _goalService.deleteGoal(goal.id);
      }

      await _loadData(); // 데이터 새로고침

      if (mounted) {
        final isDailyRepeat = goal.repeatCycle.contains('일마다');
        final isWeeklyRepeat = goal.repeatCycle.contains('매주');
        final isRepeatGoal = isDailyRepeat || isWeeklyRepeat;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isRepeatGoal
                  ? isDailyRepeat
                        ? '"${goal.title}" 매일 반복 목표가 모두 삭제되었습니다.'
                        : '"${goal.title}" 매주 반복 목표가 모두 삭제되었습니다.'
                  : '"${goal.title}" 목표가 삭제되었습니다.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('목표 삭제 중 오류가 발생했습니다: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  Future<void> _deleteVictoryDayGoal(Goal goal) async {
    try {
      final selectedDateKey = _formatDate(_selectedDay!);
      final victoryDay = _victoryDays[selectedDateKey];

      if (victoryDay != null) {
        // 해당 todo를 제거
        victoryDay.todos.removeWhere((todo) => todo.text == goal.title);

        // VictoryDay 저장
        await _storageService.saveVictoryDay(victoryDay);

        // 로컬 상태 업데이트
        setState(() {
          _victoryDays[selectedDateKey] = victoryDay;
        });
      }
    } catch (e) {
      print('Error deleting VictoryDay goal: $e');
      rethrow;
    }
  }

  void _animateGoalSlideRightAndBack(Goal goal) {
    final id = goal.id;
    setState(() => _goalSlideOffsetX[id] = 24); // 오른쪽으로 24px 슬라이드
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() => _goalSlideOffsetX[id] = 0); // 제자리로 복귀
    });
  }

  void _animateGoalSlideLeftAndBack(Goal goal) {
    final id = goal.id;
    setState(() => _goalSlideOffsetX[id] = -24); // 왼쪽으로 24px 슬라이드
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() => _goalSlideOffsetX[id] = 0); // 제자리로 복귀
    });
  }

  void _markCalendarDateForAnimation(String dateKey) {
    setState(() {
      _animateCalendarDateKeys.add(dateKey);
    });
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        _animateCalendarDateKeys.remove(dateKey);
      });
    });
  }

  void _incrementGoalProgress(Goal goal) {
    print('=== _incrementGoalProgress called ===');
    print('Goal: ${goal.title}');
    print('Current amount: ${goal.currentAmount}');
    print('Target amount: ${goal.targetAmount}');

    if (goal.currentAmount < goal.targetAmount) {
      setState(() {
        _animateProgressGoalIds.add(goal.id);
        final updatedGoal = goal.copyWith(
          currentAmount: goal.currentAmount + 1,
        );
        final index = _goals.indexWhere((g) => g.id == goal.id);
        if (index != -1) {
          _goals[index] = updatedGoal;
          print('Goal updated: ${updatedGoal.currentAmount}');
        }
      });
      _goalService.updateGoalProgress(goal.id, goal.currentAmount + 1);
      _markCalendarDateForAnimation(goal.startDate);
      _syncVictoryDayFromGoals(goal.startDate);

      // 완료 토스트 (goal이 막 완료된 경우)
      final currentIndex = _goals.indexWhere((g) => g.id == goal.id);
      final nowCompleted =
          currentIndex != -1 &&
          _goals[currentIndex].currentAmount >=
              _goals[currentIndex].targetAmount;
      if (nowCompleted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('축하합니다! "${goal.title}" 목표를 달성했어요 🎉'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }

      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() => _animateProgressGoalIds.remove(goal.id));
      });
    } else {
      print('Goal already completed');
    }
  }

  Future<void> _syncVictoryDayFromGoals(String dateKey) async {
    // 해당 날짜의 goals를 VictoryDay todos로 반영
    final date = DateTime.parse(dateKey);
    final storage = StorageService();
    final victory =
        await storage.loadVictoryDay(date) ?? VictoryDay.empty(date: date);

    final goalsOfDate = _goals.where((g) => g.startDate == dateKey).toList();

    // 기존 VictoryDay의 todos와 goal todos를 병합
    final existingTodos = victory.todos;
    final goalTodos = goalsOfDate
        .map(
          (g) =>
              TodoItem(text: g.title, done: g.currentAmount >= g.targetAmount),
        )
        .toList();

    // 중복 제거: goal에 있는 항목은 goal 데이터로, 나머지는 기존 데이터 유지
    final existingTexts = goalTodos.map((t) => t.text).toSet();
    final uniqueExistingTodos = existingTodos
        .where((todo) => !existingTexts.contains(todo.text))
        .toList();

    final mergedTodos = [...uniqueExistingTodos, ...goalTodos];

    final updated = VictoryDay(
      todos: mergedTodos,
      note: victory.note,
      date: date,
    );
    await storage.saveVictoryDay(updated);

    // 로컬 VictoryDay 데이터도 업데이트
    setState(() {
      _victoryDays[dateKey] = updated;
    });
  }

  void _decrementGoalProgress(Goal goal) {
    print('=== _decrementGoalProgress called ===');
    print('Goal: ${goal.title}');
    print('Current amount: ${goal.currentAmount}');
    print('Target amount: ${goal.targetAmount}');

    if (goal.currentAmount > 0) {
      setState(() {
        _animateProgressGoalIds.add(goal.id);
        final updatedGoal = goal.copyWith(
          currentAmount: goal.currentAmount - 1,
        );
        final index = _goals.indexWhere((g) => g.id == goal.id);
        if (index != -1) {
          _goals[index] = updatedGoal;
          print('Goal updated: ${updatedGoal.currentAmount}');
        }
      });
      _goalService.updateGoalProgress(goal.id, goal.currentAmount - 1);
      _markCalendarDateForAnimation(goal.startDate);
      _syncVictoryDayFromGoals(goal.startDate);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() => _animateProgressGoalIds.remove(goal.id));
      });
    } else {
      print('Goal already at zero');
    }
  }
}
