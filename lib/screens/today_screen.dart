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
  final TextEditingController _noteController = TextEditingController();
  VictoryDay? _todayData;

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
        _noteController.text = data.note ?? '';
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

  Future<void> _saveData() async {
    final todos = <TodoItem>[];
    for (int i = 0; i < _controllers.length; i++) {
      final text = _controllers[i].text.trim();
      if (text.isNotEmpty) {
        todos.add(TodoItem(text: text, done: _checkedItems[i]));
      }
    }

    final today = DateTime.now();
    final victoryDay = VictoryDay(
      todos: todos,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      date: today,
    );

    await _storageService.saveVictoryDay(victoryDay);
    setState(() {
      _todayData = victoryDay;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 승리'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.flag, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          '오늘의 승리 조건',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(_controllers.length, (index) {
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
                              Checkbox(
                                value: _checkedItems[index],
                                onChanged: (value) => _toggleTodo(index),
                                activeColor: Theme.of(context).primaryColor,
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _controllers[index],
                                  decoration: InputDecoration(
                                    hintText: '승리 조건 ${index + 1}',
                                    border: InputBorder.none,
                                    counterText: '',
                                  ),
                                  onChanged: (value) => _saveData(),
                                  maxLength: 50,
                                ),
                              ),
                              if (_controllers.length > 1)
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _removeTodo(index),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    if (_controllers.length < 3)
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: _addTodo,
                          icon: const Icon(Icons.add),
                          label: const Text('추가'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.note, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          '오늘의 메모',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _noteController,
                      decoration: InputDecoration(
                        hintText: '오늘 하루에 대한 메모를 남겨보세요...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      maxLines: 3,
                      maxLength: 100,
                      onChanged: (value) => _saveData(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_todayData != null && _todayData!.todos.isNotEmpty)
              Card(
                elevation: 2,
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.emoji_events,
                            color: Colors.green.shade700,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '오늘의 달성 상태',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                          ),
                        ],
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
    _noteController.dispose();
    super.dispose();
  }
}
