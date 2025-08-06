import 'package:flutter/material.dart';
import '../models/goal.dart';
import '../services/goal_service.dart';

class GoalEditScreen extends StatefulWidget {
  final Goal goal;
  final VoidCallback? onGoalUpdated;
  final VoidCallback? onGoalDeleted;

  const GoalEditScreen({
    super.key,
    required this.goal,
    this.onGoalUpdated,
    this.onGoalDeleted,
  });

  @override
  State<GoalEditScreen> createState() => _GoalEditScreenState();
}

class _GoalEditScreenState extends State<GoalEditScreen> {
  final GoalService _goalService = GoalService();
  late final TextEditingController _goalController;
  late String _selectedIcon;
  late Color _selectedColor;
  late String _repeatCycle;
  late String _targetAmount;
  late String _unit;
  late String _startDate;
  late String _endDate;
  late String _notificationTime;

  final List<String> _units = ['회', '시간', '분', 'km', '페이지', '개', '번'];

  @override
  void initState() {
    super.initState();
    // 기존 목표 데이터로 초기화
    _goalController = TextEditingController(text: widget.goal.title);
    _selectedIcon = widget.goal.icon;
    _selectedColor = widget.goal.color;
    _repeatCycle = widget.goal.repeatCycle;
    _targetAmount = widget.goal.targetAmount.toString();
    _unit = '회'; // 기본값
    _startDate = widget.goal.startDate;
    _endDate = widget.goal.endDate;
    _notificationTime = widget.goal.notificationTime;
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
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 헤더
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                // 좌측: 타이틀
                const Text(
                  '목표 수정',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                // 우측: 취소 버튼
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                  ),
                ),
              ],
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
                      border: Border.all(
                        color: _selectedColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        // 아이콘 선택 (상단)
                        GestureDetector(
                          onTap: _showIconPicker,
                          child: Container(
                            padding: const EdgeInsets.all(8),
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
                          decoration: InputDecoration(
                            hintText: '목표를 입력하세요',
                            hintStyle: const TextStyle(
                              color: Color(0xFF999999),
                              fontSize: 24,
                            ),
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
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
                                  Icons.track_changes,
                                  color: Colors.black,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '목표량',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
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
                                  color: Colors.black,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '반복 주기',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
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
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.palette,
                                  color: Colors.black,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '색상 선택',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // 우측: 컨트롤
                            _buildColorSelector(),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // 시작 날짜
                        Row(
                          children: [
                            // 좌측: 제목
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  color: Colors.black,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  '시작 날짜',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 버튼 영역
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // 삭제 버튼
                Expanded(
                  child: ElevatedButton(
                    onPressed: _deleteGoal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade400,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      '삭제하기',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // 수정 버튼
                Expanded(
                  child: ElevatedButton(
                    onPressed: _updateGoal,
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
                      '수정하기',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetAmountCounter() {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            final current = int.parse(_targetAmount);
            if (current > 1) {
              setState(() {
                _targetAmount = (current - 1).toString();
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.remove, color: Colors.grey.shade600, size: 20),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          _targetAmount,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 8),
        DropdownButton<String>(
          value: _unit,
          items: _units.map((unit) {
            return DropdownMenuItem(value: unit, child: Text(unit));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _unit = value!;
            });
          },
          underline: Container(),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: () {
            final current = int.parse(_targetAmount);
            setState(() {
              _targetAmount = (current + 1).toString();
            });
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.add, color: Colors.black, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildRepeatCycleToggle() {
    final cycles = [
      {'label': '매일', 'value': '매일'},
      {'label': '매주', 'value': '매주'},
      {'label': '매월', 'value': '매월'},
    ];

    return Row(
      children: cycles.map((cycle) {
        final isSelected = _repeatCycle == cycle['value'];
        return GestureDetector(
          onTap: () {
            setState(() {
              _repeatCycle = cycle['value']!;
            });
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? Colors.black : Colors.grey.shade300,
              ),
            ),
            child: Text(
              cycle['label']!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildColorSelector() {
    return GestureDetector(
      onTap: _showColorPicker,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: _selectedColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300, width: 2),
        ),
      ),
    );
  }

  Widget _buildDateSelector(String currentDate, VoidCallback onTap) {
    String displayText = currentDate.isEmpty ? '날짜 선택' : currentDate;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          displayText,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: currentDate.isEmpty ? Colors.grey.shade500 : Colors.black87,
          ),
        ),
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

  void _showColorPicker() {
    final List<Color> colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.black,
      Colors.lightBlue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.lightGreen,
      Colors.lime,
      Colors.yellow,
      Colors.amber,
      Colors.orange,
      Colors.deepOrange,
      Colors.brown,
      Colors.grey,
      Colors.blueGrey,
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
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: colors.length,
                itemBuilder: (context, index) {
                  final color = colors[index];
                  final isSelected = _selectedColor == color;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = color;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 20,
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

  void _updateGoal() async {
    try {
      final goalTitle = _goalController.text.trim();
      if (goalTitle.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('목표를 입력해주세요.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // 시작 날짜를 올바른 형식으로 변환
      String startDate;
      if (_startDate.isEmpty) {
        startDate = _formatDate(DateTime.now());
      } else {
        startDate = _startDate;
      }

      final updatedGoal = Goal(
        id: widget.goal.id,
        title: goalTitle,
        icon: _selectedIcon,
        targetAmount: int.parse(_targetAmount),
        repeatCycle: _repeatCycle,
        startDate: startDate,
        endDate: _endDate,
        notificationTime: _notificationTime,
        color: _selectedColor,
      );

      await _goalService.updateGoal(updatedGoal);

      Navigator.of(context).pop();
      widget.onGoalUpdated?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('목표가 수정되었습니다!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('목표 수정 중 오류가 발생했습니다: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteGoal() async {
    // 삭제 확인 다이얼로그
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('목표 삭제'),
        content: const Text('정말로 이 목표를 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      try {
        await _goalService.deleteGoal(widget.goal.id);

        Navigator.of(context).pop();
        widget.onGoalDeleted?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('목표가 삭제되었습니다!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('목표 삭제 중 오류가 발생했습니다: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }
}
