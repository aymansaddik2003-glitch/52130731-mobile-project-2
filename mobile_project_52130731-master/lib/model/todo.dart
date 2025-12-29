class ToDo {
  final String? id;
  final String? todoText;
  final bool isDone;

  ToDo({
    required this.id,
    required this.todoText,
    this.isDone = false,
  });

  static List<ToDo> todoList() {
    return [
      ToDo(id: '01', todoText: 'Meeting with manager', isDone: true),
      ToDo(id: '02', todoText: 'Buy Groceries', isDone: true),
      ToDo(
        id: '03',
        todoText: 'Do the dishes',
      ),
      ToDo(
        id: '04',
        todoText: 'Family time',
      ),
    ];
  }

  // Factory constructor for creating a ToDo object from JSON
  factory ToDo.fromJson(Map<String, dynamic> json) {
    return ToDo(
      id: json['id'].toString(),
      todoText: json['title'], // Assuming the backend uses 'title'
      isDone: json['status'] == 1, // Assuming 'status' is 1 for true
    );
  }

  // Method for converting a ToDo object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': todoText,
      'status': isDone ? 1 : 0,
    };
  }
}
