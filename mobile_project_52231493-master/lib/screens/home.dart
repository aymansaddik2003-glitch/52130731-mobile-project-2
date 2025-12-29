import 'package:flutter/material.dart';
import '../model/todo.dart';
import '../constants/colors.dart';
import '../widgets/todo_item.dart';
import '../api_service.dart'; // Import the ApiService class

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ApiService apiService = ApiService(); // Instance of ApiService
  List<ToDo> _todosList = []; // List fetched from the API
  List<ToDo> _foundToDo = [];
  final _todoController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTodos();
  }

  Future<void> fetchTodos() async {
    setState(() {
      isLoading = true;
    });
    try {
      final data = await apiService.getTodos();
      setState(() {
        _todosList = data.map((item) => ToDo.fromJson(item)).toList();
        _foundToDo = _todosList;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching todos: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _addToDoItem(String toDoText) async {
    if (toDoText.isEmpty) return;

    try {
      await apiService.addTodo(
        toDoText,
        "No description", // Replace with a description if needed
      );
      fetchTodos(); // Refresh the list after adding
      _todoController.clear();
    } catch (e) {
      print('Error adding todo: $e');
    }
  }

  Future<void> _deleteToDoItem(String id) async {
    try {
      await apiService.deleteTodo(int.parse(id));
      fetchTodos(); // Refresh the list after deletion
    } catch (e) {
      print('Error deleting todo: $e');
    }
  }

  void _runFilter(String enteredKeyword) {
    List<ToDo> results = [];
    if (enteredKeyword.isEmpty) {
      results = _todosList;
    } else {
      results = _todosList
          .where((item) => item.todoText!
              .toLowerCase()
              .contains(enteredKeyword.toLowerCase()))
          .toList();
    }

    setState(() {
      _foundToDo = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tdBGColor,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  child: Column(
                    children: [
                      searchBox(),
                      Expanded(
                        child: ListView(
                          children: [
                            Container(
                              margin: const EdgeInsets.only(
                                top: 50,
                                bottom: 20,
                              ),
                              child: const Text(
                                'All ToDos',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            for (ToDo todoo in _foundToDo.reversed)
                              ToDoItem(
                                todo: todoo,
                                onToDoChanged: (todo) =>
                                    _handleToDoChange(todo),
                                onDeleteItem: (id) => _deleteToDoItem(id),
                              ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Row(children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(
                          bottom: 20,
                          right: 20,
                          left: 20,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.grey,
                              offset: Offset(0.0, 0.0),
                              blurRadius: 10.0,
                              spreadRadius: 0.0,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: TextField(
                          controller: _todoController,
                          decoration: const InputDecoration(
                              hintText: 'Add a new todo item',
                              border: InputBorder.none),
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(
                        bottom: 20,
                        right: 20,
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          _addToDoItem(_todoController.text);
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(60, 60),
                          elevation: 10,
                        ),
                        child: const Text(
                          '+',
                          style: TextStyle(
                            fontSize: 40,
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
    );
  }

  Future<void> _handleToDoChange(ToDo todo) async {
    try {
      await apiService.updateTodo(
        int.parse(todo.id!),
        todo.todoText ?? '',
        "Updated description", // Replace with a description if needed
        !todo.isDone, // Toggle the status
      );
      fetchTodos();
    } catch (e) {
      print('Error updating todo: $e');
    }
  }

  Widget searchBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        onChanged: (value) => _runFilter(value),
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.all(0),
          prefixIcon: Icon(
            Icons.search,
            color: tdBlack,
            size: 20,
          ),
          prefixIconConstraints: BoxConstraints(
            maxHeight: 20,
            minWidth: 25,
          ),
          border: InputBorder.none,
          hintText: 'Search',
          hintStyle: TextStyle(color: tdGrey),
        ),
      ),
    );
  }
}
