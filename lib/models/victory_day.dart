import 'todo_item.dart';

class VictoryDay {
  final String date;
  final List<TodoItem> todos;
  final String? note;

  VictoryDay({required this.date, required this.todos, this.note});

  int get completedCount => todos.where((todo) => todo.done).length;

  String get statusIcon {
    if (completedCount == 3) return '🔥';
    if (completedCount > 0) return '⭐️';
    return '';
  }

  Map<String, dynamic> toJson() => {
    'date': date,
    'todos': todos.map((todo) => todo.toJson()).toList(),
    'note': note,
  };

  factory VictoryDay.fromJson(Map<String, dynamic> json) => VictoryDay(
    date: json['date'],
    todos: (json['todos'] as List)
        .map((todoJson) => TodoItem.fromJson(todoJson))
        .toList(),
    note: json['note'],
  );
}
