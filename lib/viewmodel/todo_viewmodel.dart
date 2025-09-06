// lib/viewmodels/todo_view_model.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class TodoViewModel extends ChangeNotifier {
  List<Todo> _todos = [];
  bool _isLoading = true;

  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;

  TodoViewModel() {
    loadTodos();
  }

  Future<void> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = prefs.getStringList('todos') ?? [];

    _todos = todosJson
        .map((todoJson) => Todo.fromJson(json.decode(todoJson)))
        .toList();
    _todos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = _todos
        .map((todo) => json.encode(todo.toJson()))
        .toList();
    await prefs.setStringList('todos', todosJson);
  }

  void addTodo(String title) {
    if (title.trim().isEmpty) return;

    _todos.insert(0, Todo(title: title));
    notifyListeners();
    saveTodos();
  }

  void toggleTodo(int index) {
    _todos[index].completed = !_todos[index].completed;
    notifyListeners();
    saveTodos();
  }

  void deleteTodo(int index) {
    _todos.removeAt(index);
    notifyListeners();
    saveTodos();
  }
}