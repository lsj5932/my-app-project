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
      } else {
        _isInputMode = true;
      }
    });
  }

  void _addTodo() {
    if (_controllers.length < 3) {
      setState(() {
        _controllers.add(TextEditingController());
        _checkedItems.add(false);
      });
    }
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
      _controllers.clear();
      _checkedItems.clear();
      // 3개의 컨트롤러를 모두 생성
      for (int i = 0; i < 3; i++) {
        _controllers.add(TextEditingController());
        _checkedItems.add(false);
      }
    });
  }

  void _saveAndExitInputMode() {
    _saveData();
    setState(() {
      _isInputMode = false;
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
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_todayData != null && _todayData!.todos.isNotEmpty)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.analytics,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '오늘의 진행률',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '진행률',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              Text(
                                '${_todayData!.todos.isNotEmpty ? ((_todayData!.completedCount / _todayData!.todos.length) * 100).round() : 0}%',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: _todayData!.todos.isNotEmpty
                                ? _todayData!.completedCount /
                                      _todayData!.todos.length
                                : 0.0,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor,
                            ),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_todayData!.completedCount}/${_todayData!.todos.length} 완료',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (_todayData != null && _todayData!.todos.isNotEmpty)
              const SizedBox(height: 20),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_isInputMode &&
                        (_todayData == null || _todayData!.todos.isEmpty))
                      Column(
                        children: [
                          Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.flag_outlined,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '오늘의 목표를 입력해 주세요',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '작은 목표들을 설정하고 달성해보세요',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: _startInputMode,
                              icon: const Icon(Icons.add, size: 20),
                              label: const Text(
                                '목표 입력하기',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_isInputMode ||
                        (_todayData != null && _todayData!.todos.isNotEmpty))
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.flag,
                                    color: Theme.of(context).primaryColor,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '오늘의 목표',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                              if (_isInputMode)
                                TextButton(
                                  onPressed: _saveAndExitInputMode,
                                  style: TextButton.styleFrom(
                                    foregroundColor: Theme.of(
                                      context,
                                    ).primaryColor,
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  child: const Text('저장'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          ...List.generate(3, (index) {
                            // 각 필드에 대해 컨트롤러가 없으면 생성
                            if (index >= _controllers.length) {
                              _controllers.add(TextEditingController());
                              _checkedItems.add(false);
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade200,
                                  width: 1,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controllers[index],
                                        decoration: InputDecoration(
                                          hintText: '목표 ${index + 1}',
                                          hintStyle: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 16,
                                          ),
                                          border: InputBorder.none,
                                          counterText: '',
                                        ),
                                        onChanged: (value) => _saveData(),
                                        maxLength: 50,
                                        enabled: true,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Container(
                                      decoration: BoxDecoration(
                                        color: _checkedItems[index]
                                            ? Theme.of(context).primaryColor
                                            : Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Checkbox(
                                        value: _checkedItems[index],
                                        onChanged: _isInputMode
                                            ? null
                                            : (value) => _toggleTodo(index),
                                        activeColor: Colors.transparent,
                                        checkColor: Colors.white,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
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
