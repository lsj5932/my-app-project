import 'package:flutter/material.dart';
import '../models/todo_item.dart';
import '../models/victory_day.dart';
import '../services/storage_service.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final StorageService _storageService = StorageService();
  final List<TextEditingController> _controllers = [TextEditingController()];
  final List<bool> _checkedItems = [false];
  VictoryDay? _todayData;
  bool _isInputMode = false;
  bool _showGoalRegistrationPage = false;

  @override
  void initState() {
    super.initState();
    _loadTodayData();
  }

  Future<void> _loadTodayData() async {
    final today = DateTime.now();
    final data = await _storageService.loadVictoryDay(today);

    setState(() {
      _todayData = data;
      if (data != null && data.todos.isNotEmpty) {
        _controllers.clear();
        _checkedItems.clear();
        for (final todo in data.todos) {
          _controllers.add(TextEditingController(text: todo.text));
          _checkedItems.add(todo.done);
        }
        _isInputMode = false;
        _showGoalRegistrationPage = false;
      } else {
        _showGoalRegistrationPage = true;
        _isInputMode = false;
      }
    });
  }

  void _addTodo() {
    setState(() {
      _controllers.add(TextEditingController());
      _checkedItems.add(false);
    });
  }

  void _removeTodo(int index) {
    if (_controllers.length > 1) {
      setState(() {
        _controllers[index].dispose();
        _controllers.removeAt(index);
        _checkedItems.removeAt(index);
      });
      _saveData();
    }
  }

  void _toggleTodo(int index) {
    setState(() {
      _checkedItems[index] = !_checkedItems[index];
    });
    _saveData();
  }

  void _startInputMode() {
    setState(() {
      _isInputMode = true;
      _showGoalRegistrationPage = false;
      _controllers.clear();
      _checkedItems.clear();
      // 목표 등록 모드에서는 항상 1개의 컨트롤러만 생성
      _controllers.add(TextEditingController());
      _checkedItems.add(false);
    });
  }

  void _saveAndExitInputMode() {
    _saveData();
    setState(() {
      _isInputMode = false;
    });
  }

  void _deleteGoals() async {
    final today = DateTime.now();
    await _storageService.deleteVictoryDay(today);
    setState(() {
      _todayData = null;
      _showGoalRegistrationPage = true;
      _isInputMode = false;
      _controllers.clear();
      _checkedItems.clear();
    });
  }

  Future<void> _saveData() async {
    final todos = <TodoItem>[];
    for (int i = 0; i < _controllers.length; i++) {
      final text = _controllers[i].text.trim();
      if (text.isNotEmpty) {
        todos.add(TodoItem(text: text, done: _checkedItems[i]));
      }
    }

    final today = DateTime.now();
    final victoryDay = VictoryDay(todos: todos, note: null, date: today);

    await _storageService.saveVictoryDay(victoryDay);
    setState(() {
      _todayData = victoryDay;
      _showGoalRegistrationPage = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20.0, 30.0, 20.0, 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 헤더
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.today,
                            color: Colors.orange.shade600,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          '오늘의 목표',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        if (_todayData != null &&
                            _todayData!.todos.isNotEmpty &&
                            !_isInputMode)
                          GestureDetector(
                            onTap: _deleteGoals,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: Colors.red.shade600,
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // 목표 등록 페이지
                    if (_showGoalRegistrationPage) _buildGoalRegistrationPage(),

                    // 목표 입력 모드
                    if (_isInputMode) _buildInputMode(),

                    // 목표 목록
                    if (_todayData != null &&
                        _todayData!.todos.isNotEmpty &&
                        !_isInputMode)
                      _buildGoalList(),

                    // 진행률 섹션
                    if (_todayData != null &&
                        _todayData!.todos.isNotEmpty &&
                        !_isInputMode)
                      _buildProgressSection(),
                  ],
                ),
              ),
            ),
            // 저장 버튼 (입력 모드일 때만)
            if (_isInputMode) _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalRegistrationPage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.flag_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '오늘의 목표를 설정해보세요',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '작은 목표들이 쌓여\n큰 성과를 만들어갑니다',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _startInputMode,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                '목표 등록하기',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 헤더
        Row(
          children: [
            Icon(Icons.edit, color: Colors.black, size: 20),
            const SizedBox(width: 8),
            const Text(
              '목표 입력',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: _addTodo,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.add, color: Colors.black, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 입력 필드들
        Flexible(
          child: Column(
            children: List.generate(_controllers.length, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controllers[index],
                        decoration: InputDecoration(
                          hintText: '목표를 입력하세요 (예: 물 8잔 마시기)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                    if (_controllers.length > 1) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _removeTodo(index),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Icon(
                            Icons.remove,
                            color: Colors.red.shade600,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildGoalList() {
    return Container(
      color: Colors.grey.shade50, // 연한 회색 배경
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Colors.green.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  '목표 목록',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _startInputMode,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.edit, color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: _todayData!.todos.asMap().entries.map((entry) {
                final index = entry.key;
                final todo = entry.value;
                return _buildGoalCard(todo, index);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(TodoItem todo, int index) {
    final goalColor = todo.done ? Colors.green : Colors.black;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              color: goalColor,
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
                color: Colors.white, // 흰색 배경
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
                        color: Colors.white,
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
                        (todo.done ? 1.0 : 0.0) *
                        0.7, // 완료시 전체, 미완료시 0
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(0),
                          bottomLeft: Radius.circular(0),
                        ),
                        color: goalColor.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  // 내용
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // 체크박스
                        GestureDetector(
                          onTap: () => _toggleTodo(index),
                          child: Icon(
                            todo.done
                                ? Icons.check
                                : Icons.radio_button_unchecked,
                            color: todo.done
                                ? Colors.green.shade600
                                : Colors.grey.shade400,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 16),

                        // 목표 텍스트
                        Expanded(
                          child: Text(
                            todo.text,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: todo.done
                                  ? Colors.grey.shade600
                                  : Colors.black87,
                              decoration: todo.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),

                        // 카운터 (우측)
                        Text(
                          todo.done ? '1/1' : '0/1',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: todo.done
                                ? Colors.green.shade600
                                : goalColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 완료 상태 버튼 영역 (오른쪽)
          GestureDetector(
            onTap: () => _toggleTodo(index),
            child: Container(
              width: 60,
              decoration: BoxDecoration(
                color: goalColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Center(
                child: Icon(
                  todo.done ? Icons.check : Icons.add,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    final completedCount = _todayData!.todos.where((todo) => todo.done).length;
    final totalCount = _todayData!.todos.length;
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: Colors.black, size: 20),
              const SizedBox(width: 8),
              const Text(
                '오늘의 진행률',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 진행률 바
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '진행률',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '${completedCount}/${totalCount}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      progress >= 1.0
                          ? Colors.green.withValues(alpha: 0.6)
                          : Colors.black.withValues(alpha: 0.3),
                      Colors.grey.shade200,
                    ],
                    stops: [progress, 1.0],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 완료 메시지
              if (progress >= 1.0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.celebration,
                        color: Colors.green.shade600,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '오늘의 목표를 모두 달성했습니다! 🎉',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SafeArea(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: _saveAndExitInputMode,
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
            '목표 저장하기',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
