class TodoItem {
  final String text;
  bool done;

  TodoItem({required this.text, this.done = false});

  Map<String, dynamic> toJson() => {'text': text, 'done': done};

  factory TodoItem.fromJson(Map<String, dynamic> json) =>
      TodoItem(text: json['text'], done: json['done'] ?? false);
}
