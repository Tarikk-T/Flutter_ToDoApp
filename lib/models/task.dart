class Task {
  String id;
  String title;
  String description;
  DateTime dueDate;
  bool isCompleted;
  String categoryId;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.isCompleted = false,
    required this.categoryId,
  });
}
