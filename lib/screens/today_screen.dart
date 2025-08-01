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
      appBar: AppBar(
        title: const Text('threewins'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_todayData != null && _todayData!.todos.isNotEmpty)
              Card(
                elevation: 2,
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Center(
                        child: Text(
                          '오늘의 달성 상태',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade700,
                              ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _todayData!.statusIcon,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_todayData!.completedCount}/${_todayData!.todos.length} 완료',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (_todayData!.completedCount ==
                              _todayData!.todos.length &&
                          _todayData!.todos.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '🎉 모든 목표를 달성했습니다!',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (_todayData != null && _todayData!.todos.isNotEmpty)
              const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_isInputMode &&
                        (_todayData == null || _todayData!.todos.isEmpty))
                      Column(
                        children: [
                          Center(
                            child: Text(
                              '오늘의 목표를 입력해 주세요',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey.shade600),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: _startInputMode,
                              icon: const Icon(Icons.add),
                              label: const Text('목표 입력하기'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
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
                              Text(
                                '오늘의 목표',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (_isInputMode)
                                TextButton(
                                  onPressed: _saveAndExitInputMode,
                                  child: const Text('저장'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...List.generate(3, (index) {
                            // 각 필드에 대해 컨트롤러가 없으면 생성
                            if (index >= _controllers.length) {
                              _controllers.add(TextEditingController());
                              _checkedItems.add(false);
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controllers[index],
                                        decoration: InputDecoration(
                                          hintText: '목표 ${index + 1}',
                                          border: InputBorder.none,
                                          counterText: '',
                                        ),
                                        onChanged: (value) => _saveData(),
                                        maxLength: 50,
                                        enabled: true,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Checkbox(
                                      value: _checkedItems[index],
                                      onChanged: _isInputMode
                                          ? null
                                          : (value) => _toggleTodo(index),
                                      activeColor: Theme.of(
                                        context,
                                      ).primaryColor,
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
