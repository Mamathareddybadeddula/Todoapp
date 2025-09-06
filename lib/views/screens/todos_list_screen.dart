
import 'package:apr_todo/viewmodel/todo_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class TodoListScreen extends StatelessWidget {
  const TodoListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo App'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<TodoViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel!.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              _buildAddTodoField(context, viewModel),
              Expanded(
                child: viewModel.todos.isEmpty
                    ? _buildEmptyState()
                    : _buildTodoList(viewModel),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddTodoField(BuildContext context, TodoViewModel viewModel) {
    final textController = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: textController,
              decoration: const InputDecoration(
                hintText: 'Add a new task',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                viewModel.addTodo(value);
                textController.clear();
              },
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () {
              viewModel.addTodo(textController.text);
              textController.clear();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No tasks yet. Add one!',
        style: TextStyle(fontSize: 18),
      ),
    );
  }

  Widget _buildTodoList(TodoViewModel viewModel) {
    return ListView.builder(
      itemCount: viewModel.todos.length,
      itemBuilder: (context, index) {
        final todo = viewModel.todos[index];
        return Dismissible(
          key: Key(todo.createdAt.toString()),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(
              Icons.delete,
              color: Colors.white,
            ),
          ),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => viewModel.deleteTodo(index),
          child: ListTile(
            title: Text(
              todo.title,
              style: TextStyle(
                decoration: todo.completed
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
            leading: Checkbox(
              value: todo.completed,
              onChanged: (_) => viewModel.toggleTodo(index),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => viewModel.deleteTodo(index),
            ),
          ),
        );
      },
    );
  }
}