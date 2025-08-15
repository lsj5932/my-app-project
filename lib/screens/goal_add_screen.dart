import 'package:flutter/material.dart';
import '../models/goal.dart';
import '../services/goal_service.dart';

class GoalAddScreen extends StatefulWidget {
  final VoidCallback? onGoalSaved;

  const GoalAddScreen({super.key, this.onGoalSaved});

  @override
  State<GoalAddScreen> createState() => _GoalAddScreenState();
}

class _GoalAddScreenState extends State<GoalAddScreen> {
  final GoalService _goalService = GoalService();
  final TextEditingController _goalController = TextEditingController();
  String _selectedIcon = '🎯';
  String _repeatCycle = '반복 없음';
  String _targetAmount = '1';
  String _startDate = '';
  String _endDate = '미설정';
  String _notificationTime = '미설정';
  Color _selectedColor = Colors.black;
  bool _showValidationError = false;

  @override
  void initState() {
    super.initState();
    // 시작 날짜를 오늘로 설정
    _startDate = _formatDate(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // 상단 핸들바
          Container(
            margin: const EdgeInsets.only(top: 6, bottom: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 스크롤 가능한 컨텐츠 영역
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  // 목표 입력 카드
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _selectedColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: _showValidationError
                          ? Border.all(color: Colors.red.shade400, width: 2)
                          : null,
                    ),
                    child: Column(
                      children: [
                        // 아이콘 선택 (상단)
                        GestureDetector(
                          onTap: _showIconPicker,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              _selectedIcon,
                              style: const TextStyle(fontSize: 48),
                            ),
                          ),
                        ),

                        const SizedBox(height: 0),

                        // 목표 입력 필드 (하단)
                        TextField(
                          controller: _goalController,
                          textAlign: TextAlign.center,
                          onChanged: (value) {
                            if (_showValidationError &&
                                value.trim().isNotEmpty) {
                              setState(() {
                                _showValidationError = false;
                              });
                            }
                          },
                          decoration: InputDecoration(
                            hintText: '목표를 입력하세요',
                            hintStyle: TextStyle(
                              color: _showValidationError
                                  ? Colors.red.shade300
                                  : const Color(0xFF999999),
                              fontSize: 24,
                            ),
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: _showValidationError
                                ? Colors.red.shade600
                                : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 목표 설정
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // 목표량
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.flag,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '목표량',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // 우측: 컨트롤
                            _buildTargetAmountCounter(),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 반복 주기
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.repeat,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '반복 주기',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // 우측: 컨트롤
                            _buildRepeatCycleToggle(),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 색상 선택
                        // 색상 선택 (중복이므로 비활성화)
                        // Row(
                        //   children: [
                        //     // 좌측: 제목
                        //     Row(
                        //       children: [
                        //         const Text(
                        //           '색상 선택',
                        //           style: TextStyle(
                        //             fontSize: 16,
                        //             fontWeight: FontWeight.w600,
                        //             color: Colors.black87,
                        //           ),
                        //         ),
                        //       ],
                        //     ),
                        //     const Spacer(),
                        //     // 우측: 컨트롤
                        //     _buildColorSelector(),
                        //   ],
                        // ),
                        // const SizedBox(height: 24),

                        // 시작 날짜
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '시작 날짜',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // 우측: 컨트롤
                            _buildDateSelector(
                              _startDate,
                              () => _showStartDateDialog(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 종료 날짜
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.event_busy,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '종료 날짜',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // 우측: 컨트롤
                            _buildDateSelector(
                              _endDate == '미설정' ? '' : _endDate,
                              () => _showEndDateDialog(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 색상 선택
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.palette,
                                  size: 18,
                                  color: Colors.grey.shade700,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '색상 선택',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // 우측: 컨트롤
                            _buildColorSelector(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 저장 버튼
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: _saveGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                '목표 추가하기',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetAmountCounter() {
    return Row(
      children: [
        // 감소 버튼
        GestureDetector(
          onTap: () {
            final current = int.tryParse(_targetAmount) ?? 1;
            if (current > 1) {
              setState(() {
                _targetAmount = (current - 1).toString();
              });
            }
          },
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.remove, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        // 숫자
        Text(
          _targetAmount,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(width: 12),
        // 증가 버튼
        GestureDetector(
          onTap: () {
            final current = int.tryParse(_targetAmount) ?? 1;
            setState(() {
              _targetAmount = (current + 1).toString();
            });
          },
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.add, size: 20, color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildRepeatCycleToggle() {
    return GestureDetector(
      onTap: _showRepeatCycleDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _repeatCycle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildColorSelector() {
    return GestureDetector(
      onTap: _showColorPicker,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: _selectedColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 2),
        ),
      ),
    );
  }

  Widget _buildDateSelector(String value, VoidCallback onTap) {
    String displayText = value.isEmpty ? '날짜 선택' : value;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: value.isEmpty ? Colors.grey.shade500 : Colors.black87,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.grey.shade500, size: 16),
          ],
        ),
      ),
    );
  }

  void _showRepeatCycleDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RepeatCycleBottomSheet(
        currentValue: _repeatCycle,
        onValueChanged: (value) {
          setState(() {
            _repeatCycle = value;
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showStartDateDialog() {
    DateTime selectedDate = DateTime.now();
    if (_startDate.isNotEmpty) {
      try {
        final parts = _startDate.split('-');
        selectedDate = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
      } catch (e) {
        selectedDate = DateTime.now();
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('시작 날짜 선택'),
        content: SizedBox(
          width: double.maxFinite,
          child: CalendarDatePicker(
            initialDate: selectedDate,
            firstDate: DateTime.now().subtract(const Duration(days: 365)),
            lastDate: DateTime.now().add(const Duration(days: 365)),
            onDateChanged: (date) {
              setState(() {
                _startDate = _formatDate(date);
              });
              Navigator.pop(context);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
        ],
      ),
    );
  }

  void _showEndDateDialog() {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 30));
    if (_endDate != '미설정' && _endDate.isNotEmpty) {
      try {
        final parts = _endDate.split('-');
        selectedDate = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
      } catch (e) {
        selectedDate = DateTime.now().add(const Duration(days: 30));
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('종료 날짜 선택'),
        content: SizedBox(
          width: double.maxFinite,
          child: CalendarDatePicker(
            initialDate: selectedDate,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
            onDateChanged: (date) {
              setState(() {
                _endDate = _formatDate(date);
              });
              Navigator.pop(context);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('취소'),
          ),
        ],
      ),
    );
  }

  void _showColorPicker() {
    final List<Color> colors = [
      Colors.red,
      Colors.orange,
      Colors.yellow,
      Colors.green,
      Colors.black,
      Colors.purple,
      Colors.pink,
      Colors.teal,
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: 280,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '색상 선택',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: colors.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = colors[index];
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors[index],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedColor == colors[index]
                              ? Colors.black
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: _selectedColor == colors[index]
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showIconPicker() {
    final List<String> icons = [
      '🎯',
      '💧',
      '🏃‍♂️',
      '📚',
      '💪',
      '🧘‍♀️',
      '🥗',
      '📖',
      '✍️',
      '🎨',
      '🎵',
      '🧹',
      '💊',
      '🔥',
      '⭐',
      '❤️',
      '🌟',
      '🎪',
      '🎭',
      '🏋️‍♂️',
      '🚴‍♂️',
      '🧠',
      '💡',
      '🎪',
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: 300,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '아이콘 선택',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: icons.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIcon = icons[index];
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: _selectedIcon == icons[index]
                            ? Colors.black.withOpacity(0.2)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedIcon == icons[index]
                              ? Colors.black
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          icons[index],
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveGoal() async {
    try {
      final goalTitle = _goalController.text.trim();
      if (goalTitle.isEmpty) {
        setState(() {
          _showValidationError = true;
        });
        return;
      }

      // 시작 날짜를 올바른 형식으로 변환
      String startDate;
      if (_startDate.isEmpty) {
        startDate = _formatDate(DateTime.now());
      } else {
        startDate = _startDate;
      }

      final goal = Goal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: goalTitle,
        icon: _selectedIcon,
        targetAmount: int.parse(_targetAmount),
        repeatCycle: _repeatCycle,
        startDate: startDate,
        endDate: _endDate,
        notificationTime: _notificationTime,
        color: _selectedColor,
      );

      // 반복 주기에 따라 여러 날짜에 목표 생성
      if (_repeatCycle != '반복 없음') {
        await _goalService.saveGoalWithRepeat(goal);
      } else {
        await _goalService.saveGoal(goal);
      }

      // 모달 닫기는 상위에서 처리 (onGoalSaved에서 pop(true))
      widget.onGoalSaved?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('목표가 추가되었습니다!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('목표 저장 중 오류가 발생했습니다: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _getIconFromTitle(String title) {
    if (title.contains('게임')) return 'game';
    if (title.contains('물')) return 'water';
    if (title.contains('러닝') || title.contains('달리기')) return 'running';
    if (title.contains('비타민')) return 'vitamin';
    if (title.contains('샐러드')) return 'salad';
    if (title.contains('뉴스')) return 'news';
    if (title.contains('청소')) return 'cleaning';
    if (title.contains('공부')) return 'study';
    return 'flag';
  }

  Color _getColorFromTitle(String title) {
    if (title.contains('게임')) return Colors.orange;
    if (title.contains('물')) return Colors.black;
    if (title.contains('러닝') || title.contains('달리기')) return Colors.purple;
    if (title.contains('비타민')) return Colors.green;
    if (title.contains('샐러드')) return Colors.teal;
    if (title.contains('뉴스')) return Colors.red;
    if (title.contains('청소')) return Colors.yellow;
    if (title.contains('공부')) return Colors.indigo;
    return Colors.grey;
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }
}

class _RepeatCycleBottomSheet extends StatefulWidget {
  final String currentValue;
  final Function(String) onValueChanged;

  const _RepeatCycleBottomSheet({
    required this.currentValue,
    required this.onValueChanged,
  });

  @override
  State<_RepeatCycleBottomSheet> createState() =>
      _RepeatCycleBottomSheetState();
}

class _RepeatCycleBottomSheetState extends State<_RepeatCycleBottomSheet> {
  String _selectedTab = '매일';
  String _selectedValue = '매일';
  int _dailyInterval = 1; // 매일 간격 (1일마다)
  Set<String> _selectedDays = {}; // 선택된 요일들 (기본값: 아무 요일도 선택하지 않음)
  int _monthlyInterval = 1; // 매월 간격 (1개월마다)
  int _monthlyDay = 1; // 매월 몇 일 (1일)

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.currentValue;
    // 현재 값에 따라 탭 설정
    if (_selectedValue.contains('매일')) {
      _selectedTab = '매일';
    } else if (_selectedValue.contains('매주')) {
      _selectedTab = '매주';
      // 기존 선택된 요일 파싱 (예: "일,월,화,수,목,금" -> Set으로 변환)
      if (_selectedValue.contains(',')) {
        _selectedDays = _selectedValue.replaceAll('매주 ', '').split(',').toSet();
      }
    } else if (_selectedValue.contains('매월')) {
      _selectedTab = '매월';
      // 기존 매월 설정 파싱 (예: "1개월마다 1일" -> interval=1, day=1)
      if (_selectedValue.contains('개월마다')) {
        final parts = _selectedValue.split(' ');
        if (parts.length >= 2) {
          _monthlyInterval = int.tryParse(parts[0]) ?? 1;
          if (parts.length >= 3) {
            _monthlyDay = int.tryParse(parts[2]) ?? 1;
          }
        }
      }
    } else {
      _selectedTab = '매일';
      _selectedValue = '1일마다';
      _dailyInterval = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // 상단 핸들바
          Container(
            margin: const EdgeInsets.only(top: 6, bottom: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 타이틀
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Text(
              '반복',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),

          // 탭 버튼들 (아이폰 스타일)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 32,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _buildTabButton('매일'),
                  _buildTabButton('매주'),
                  _buildTabButton('매월'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 탭별 옵션 영역
          Expanded(child: _buildTabContent()),

          // 확인 버튼
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: () {
                widget.onValueChanged(_selectedValue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                '확인',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String tab) {
    final isSelected = _selectedTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = tab;
            // 탭 변경 시 기본값 설정
            switch (tab) {
              case '매일':
                _selectedValue = '1일마다';
                _dailyInterval = 1;
                break;
              case '매주':
                _selectedValue = '매주';
                _selectedDays = {};
                break;
              case '매월':
                _selectedValue = '1개월마다 1일';
                _monthlyInterval = 1;
                _monthlyDay = 1;
                break;
            }
          });
        },
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              tab,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.black87 : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case '매일':
        return _buildDailyOptions();
      case '매주':
        return _buildWeeklyOptions();
      case '매월':
        return _buildMonthlyOptions();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDailyOptions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // 간격 설정 UI
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 감소 버튼
              GestureDetector(
                onTap: () {
                  if (_dailyInterval > 1) {
                    setState(() {
                      _dailyInterval--;
                      _selectedValue = '${_dailyInterval}일마다';
                    });
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.remove,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 중앙 표시 영역
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_dailyInterval}일마다',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 증가 버튼
              GestureDetector(
                onTap: () {
                  if (_dailyInterval < 6) {
                    setState(() {
                      _dailyInterval++;
                      _selectedValue = '${_dailyInterval}일마다';
                    });
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyOptions() {
    final days = ['일', '월', '화', '수', '목', '금', '토'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // 안내 문구
          if (_selectedDays.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange.shade700,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '요일을 선택해주세요',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          if (_selectedDays.isEmpty) const SizedBox(height: 16),
          // 요일 선택 UI
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: days.map((day) {
              final isSelected = _selectedDays.contains(day);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedDays.remove(day);
                    } else {
                      _selectedDays.add(day);
                    }
                    // 선택된 요일들을 정렬하여 문자열로 변환
                    if (_selectedDays.isEmpty) {
                      _selectedValue = '매주';
                    } else {
                      final sortedDays = _selectedDays.toList()
                        ..sort((a, b) {
                          return days.indexOf(a).compareTo(days.indexOf(b));
                        });
                      _selectedValue = '매주 ${sortedDays.join(',')}';
                    }
                  });
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.grey.shade800
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyOptions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // 간격 설정 UI
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 감소 버튼
              GestureDetector(
                onTap: () {
                  if (_monthlyInterval > 1) {
                    setState(() {
                      _monthlyInterval--;
                      _selectedValue = '${_monthlyInterval}개월마다 $_monthlyDay일';
                    });
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.remove,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 중앙 표시 영역
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_monthlyInterval}개월마다',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 증가 버튼
              GestureDetector(
                onTap: () {
                  if (_monthlyInterval < 12) {
                    setState(() {
                      _monthlyInterval++;
                      _selectedValue = '${_monthlyInterval}개월마다 $_monthlyDay일';
                    });
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 날짜 선택 UI
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 감소 버튼
              GestureDetector(
                onTap: () {
                  if (_monthlyDay > 1) {
                    setState(() {
                      _monthlyDay--;
                      _selectedValue = '${_monthlyInterval}개월마다 $_monthlyDay일';
                    });
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.remove,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 중앙 표시 영역
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_monthlyDay일',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // 증가 버튼
              GestureDetector(
                onTap: () {
                  if (_monthlyDay < 31) {
                    setState(() {
                      _monthlyDay++;
                      _selectedValue = '${_monthlyInterval}개월마다 $_monthlyDay일';
                    });
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
