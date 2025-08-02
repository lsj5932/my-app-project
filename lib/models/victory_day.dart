import 'todo_item.dart';

class VictoryDay {
  final List<TodoItem> todos;
  final String? note;
  final DateTime date;

  VictoryDay({required this.todos, this.note, required this.date});

  VictoryDay.empty({required this.date}) : todos = [], note = null;

  int get completedCount => todos.where((todo) => todo.done).length;

  String get statusIcon {
    if (todos.isEmpty) return '';
    if (completedCount == todos.length) return '⭕'; // 3단계: 모두 완료
    if (completedCount == 2) return '❌'; // 2단계: 2개 완료
    if (completedCount == 1) return '💀'; // 1단계: 1개 완료
    return '💀'; // 0개 완료
  }

  Map<String, dynamic> toJson() {
    return {'todos': todos.map((todo) => todo.toJson()).toList(), 'note': note};
  }

  factory VictoryDay.fromJson(Map<String, dynamic> json, DateTime date) {
    return VictoryDay(
      todos:
          (json['todos'] as List<dynamic>?)
              ?.map((todo) => TodoItem.fromJson(todo))
              .toList() ??
          [],
      note: json['note'],
      date: date,
    );
  }
}
