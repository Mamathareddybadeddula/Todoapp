
class Todo {
  String title;
  bool completed;
  DateTime createdAt;

  Todo({
    required this.title,
    this.completed = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Todo.fromJson(Map<String, dynamic> json)
      : title = json['title'],
        completed = json['completed'],
        createdAt = DateTime.parse(json['createdAt']);

  Map<String, dynamic> toJson() => {
    'title': title,
    'completed': completed,
    'createdAt': createdAt.toIso8601String(),
  };
}