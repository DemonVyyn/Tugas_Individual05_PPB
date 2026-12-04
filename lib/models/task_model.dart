/// Model murni: tidak ada ketergantungan Flutter / widget.
/// Seluruh manipulasi data (CRUD, filter, statistik) dilakukan di TaskCubit.
enum TaskPriority { high, medium, low }

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
        TaskPriority.high => 'Tinggi',
        TaskPriority.medium => 'Sedang',
        TaskPriority.low => 'Rendah',
      };
}

class Task {
  final String id;
  final String title;
  final TaskPriority priority;
  final bool isDone;

  const Task({
    required this.id,
    required this.title,
    required this.priority,
    this.isDone = false,
  });

  Task copyWith({
    String? id,
    String? title,
    TaskPriority? priority,
    bool? isDone,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  String toString() =>
      'Task(id: $id, title: $title, priority: $priority, isDone: $isDone)';
}
