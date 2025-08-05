import 'package:flutter/material.dart';
import '../models/goal.dart';
import '../services/goal_service.dart';

class GoalAddScreen extends StatefulWidget {
  const GoalAddScreen({super.key});

  @override
  State<GoalAddScreen> createState() => _GoalAddScreenState();
}

class _GoalAddScreenState extends State<GoalAddScreen> {
  final GoalService _goalService = GoalService();
  String _selectedGoal = '게임 1시간';
  String _repeatCycle = '매일';
  String _targetAmount = '1';
  String _startDate = '오늘';
  String _endDate = '미설정';
  String _notificationTime = '미설정';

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
          // 목표 요약 카드
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.sports_esports,
                  size: 48,
                  color: Colors.grey.shade800,
                ),
                const SizedBox(height: 12),
                Text(
                  _selectedGoal,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // 목표 세부 설정
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildRepeatCycleToggle(),
                  _buildTargetAmountCounter(),
                  _buildSettingRow(
                    '시작 날짜',
                    _startDate,
                    () => _showStartDateDialog(),
                  ),
                  _buildSettingRow(
                    '종료 날짜',
                    _endDate,
                    () => _showEndDateDialog(),
                  ),
                  _buildSettingRow(
                    '알림 시간',
                    _notificationTime,
                    () => _showNotificationTimeDialog(),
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
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                '저장하기',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingRow(String label, String value, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
          GestureDetector(
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: value == '미설정'
                        ? Colors.grey.shade500
                        : Colors.black87,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepeatCycleToggle() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '반복 주기',
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _repeatCycle = '매일'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _repeatCycle == '매일'
                            ? Theme.of(context).primaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '매일',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _repeatCycle == '매일'
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _repeatCycle = '매주'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _repeatCycle == '매주'
                            ? Theme.of(context).primaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '매주',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _repeatCycle == '매주'
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _repeatCycle = '매월'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _repeatCycle == '매월'
                            ? Theme.of(context).primaryColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '매월',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _repeatCycle == '매월'
                              ? Colors.white
                              : Colors.grey.shade600,
                        ),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '목표량',
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: IconButton(
                    onPressed: () {
                      final currentAmount = int.parse(_targetAmount);
                      if (currentAmount > 1) {
                        setState(() {
                          _targetAmount = (currentAmount - 1).toString();
                        });
                      }
                    },
                    icon: const Icon(Icons.remove),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.grey.shade600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _targetAmount,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: IconButton(
                    onPressed: () {
                      final currentAmount = int.parse(_targetAmount);
                      setState(() {
                        _targetAmount = (currentAmount + 1).toString();
                      });
                    },
                    icon: const Icon(Icons.add),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.grey.shade600,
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

  void _showStartDateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('시작 날짜'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogOption('오늘', _startDate),
            _buildDialogOption('내일', _startDate),
            _buildDialogOption('다음 주', _startDate),
          ],
        ),
      ),
    );
  }

  void _showEndDateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('종료 날짜'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogOption('미설정', _endDate),
            _buildDialogOption('1주일 후', _endDate),
            _buildDialogOption('1개월 후', _endDate),
          ],
        ),
      ),
    );
  }

  void _showNotificationTimeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('알림 시간'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogOption('미설정', _notificationTime),
            _buildDialogOption('오전 9시', _notificationTime),
            _buildDialogOption('오후 6시', _notificationTime),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogOption(String option, String currentValue) {
    return ListTile(
      title: Text(option),
      trailing: option == currentValue
          ? const Icon(Icons.check, color: Colors.blue)
          : null,
      onTap: () {
        setState(() {
          if (option == '매일' || option == '매주' || option == '매월') {
            _repeatCycle = option;
          } else if (option == '1' || option == '2' || option == '3') {
            _targetAmount = option;
          } else if (option == '오늘' || option == '내일' || option == '다음 주') {
            _startDate = option;
          } else if (option == '미설정' ||
              option == '1주일 후' ||
              option == '1개월 후') {
            _endDate = option;
          } else if (option == '미설정' ||
              option == '오전 9시' ||
              option == '오후 6시') {
            _notificationTime = option;
          }
        });
        Navigator.of(context).pop();
      },
    );
  }

  void _saveGoal() async {
    try {
      final goal = Goal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _selectedGoal,
        icon: _getIconFromTitle(_selectedGoal),
        targetAmount: int.parse(_targetAmount),
        repeatCycle: _repeatCycle,
        startDate: _startDate,
        endDate: _endDate,
        notificationTime: _notificationTime,
        color: _getColorFromTitle(_selectedGoal),
      );

      await _goalService.saveGoal(goal);

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('목표가 저장되었습니다.'),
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
}
