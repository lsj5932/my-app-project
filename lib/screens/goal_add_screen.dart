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
  String _repeatCycle = '매일';
  String _targetAmount = '1';
  String _startDate = '';
  String _endDate = '미설정';
  String _notificationTime = '미설정';
  Color _selectedColor = Colors.black;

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
                  '목표 추가',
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.add, size: 20, color: Colors.black),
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

  Widget _buildDateSelector(String value, VoidCallback onTap) {
    String displayText = value.isEmpty ? '날짜 선택' : value;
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
            color: value.isEmpty ? Colors.grey.shade500 : Colors.black87,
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
        height: 200,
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
                  crossAxisCount: 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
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
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedColor == colors[index]
                              ? Colors.black
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: _selectedColor == colors[index]
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 24,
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

      await _goalService.saveGoal(goal);

      Navigator.of(context).pop();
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
