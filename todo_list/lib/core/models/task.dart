class Task {
  final int id;
  final String title;
  final String? description;
  final bool isComplete;
  final int priority;
  final String? fechaCreacion;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.isComplete,
    required this.priority,
    this.fechaCreacion,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      isComplete: json['is_complete'] as bool? ?? false,
      priority: json['priority'] as int? ?? 2,
      fechaCreacion: json['fechaCreacion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description ?? '',
      'is_complete': isComplete,
      'priority': priority,
    };
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? isComplete,
    int? priority,
    String? fechaCreacion,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isComplete: isComplete ?? this.isComplete,
      priority: priority ?? this.priority,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  String toString() =>
      'Task(id: $id, title: $title, isComplete: $isComplete, priority: $priority)';
}
