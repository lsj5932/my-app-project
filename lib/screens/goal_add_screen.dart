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
  String _unit = '회';
  String _startDate = '오늘';
  String _endDate = '미설정';
  String _notificationTime = '미설정';

  final List<String> _units = ['회', '시간', '분', 'km', '페이지', '개', '번'];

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
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(
                  Icons.add_circle_outline,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  '새로운 목표 추가',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // 스크롤 가능한 컨텐츠 영역
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  // 목표 입력 카드
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.shade200, width: 1),
                    ),
                    child: Column(
                      children: [
                        // 아이콘 선택
                        GestureDetector(
                          onTap: _showIconPicker,
                          child: Container(
                            padding: const EdgeInsets.all(16),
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
                            child: Text(
                              _selectedIcon,
                              style: const TextStyle(fontSize: 48),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 목표 입력 필드
                        TextField(
                          controller: _goalController,
                          decoration: InputDecoration(
                            hintText: '목표를 입력하세요 (예: 물 마시기, 공부하기)',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.blue.shade200,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.blue.shade400,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            prefixIcon: Icon(
                              Icons.edit,
                              color: Colors.blue.shade400,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 16,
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
                        _buildSettingCard(
                          '목표량',
                          _buildTargetAmountCounter(),
                          Icons.track_changes,
                        ),
                        const SizedBox(height: 16),
                        _buildSettingCard(
                          '반복 주기',
                          _buildRepeatCycleToggle(),
                          Icons.repeat,
                        ),
                        const SizedBox(height: 16),
                        _buildSettingCard(
                          '시작 날짜',
                          _buildDateSelector(
                            _startDate,
                            () => _showStartDateDialog(),
                          ),
                          Icons.calendar_today,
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
                backgroundColor: Colors.blue.shade600,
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

  Widget _buildSettingCard(String title, Widget content, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue.shade600, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildTargetAmountCounter() {
    return Row(
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  final current = int.tryParse(_targetAmount) ?? 1;
                  if (current > 1) {
                    setState(() {
                      _targetAmount = (current - 1).toString();
                    });
                  }
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.remove, size: 20),
                ),
              ),
              Text(
                _targetAmount,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: () {
                  final current = int.tryParse(_targetAmount) ?? 1;
                  setState(() {
                    _targetAmount = (current + 1).toString();
                  });
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.add, size: 20, color: Colors.blue.shade600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: _unit,
            underline: Container(),
            items: _units.map((unit) {
              return DropdownMenuItem(value: unit, child: Text(unit));
            }).toList(),
            onChanged: (value) {
              setState(() {
                _unit = value!;
              });
            },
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
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _repeatCycle = cycle['value']!;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue.shade600 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? Colors.blue.shade600
                      : Colors.grey.shade300,
                ),
              ),
              child: Text(
                cycle['label']!,
                textAlign: TextAlign.center,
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
    );
  }

  Widget _buildDateSelector(String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                color: value == '미설정' ? Colors.grey.shade500 : Colors.black87,
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  void _showStartDateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('시작 날짜 선택'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('오늘'),
              onTap: () {
                setState(() {
                  _startDate = '오늘';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('내일'),
              onTap: () {
                setState(() {
                  _startDate = '내일';
                });
                Navigator.pop(context);
              },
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
                            ? Colors.blue.withOpacity(0.2)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedIcon == icons[index]
                              ? Colors.blue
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
      if (_startDate == '오늘') {
        startDate = _formatDate(DateTime.now());
      } else if (_startDate == '내일') {
        startDate = _formatDate(DateTime.now().add(const Duration(days: 1)));
      } else {
        startDate = _formatDate(DateTime.now());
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
        color: _getColorFromTitle(goalTitle),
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
    if (title.contains('물')) return Colors.blue;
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
