class Task {
  String title;
  bool done;
  final DateTime createdAt;
  String notes; // ← nuevo

  Task(
    this.title, {
    this.done = false,
    this.notes = '', // ← por defecto sin notas
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

