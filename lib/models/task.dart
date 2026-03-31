class Task {
  String title;
  String description;
  String status;
  int? blockedBy;

  Task({
    required this.title,
    required this.description,
    required this.status,
    this.blockedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "description": description,
      "status": status,
      "blockedBy": blockedBy,
    };
  }

  factory Task.fromMap(Map map) {
    return Task(
      title: map["title"],
      description: map["description"],
      status: map["status"],
      blockedBy: map["blockedBy"],
    );
  }
}