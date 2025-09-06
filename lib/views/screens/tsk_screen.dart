import 'package:apr_todo/viewmodel/task_detail_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task.dart';

import 'share_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;

  TaskDetailScreen({required this.task});

  @override
  _TaskDetailScreenState createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskDetailViewModel>(context, listen: false).setTask(widget.task);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TaskDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.id != oldWidget.task.id) {
      _titleController.text = widget.task.title;
      _descriptionController.text = widget.task.description;
      Provider.of<TaskDetailViewModel>(context, listen: false).setTask(widget.task);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Task Details'),
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ShareTaskScreen(taskId: widget.task.id),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<TaskDetailViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          final task = viewModel.task ?? widget.task;

          return Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    viewModel.updateTask(title: value);
                  },
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                  onChanged: (value) {
                    viewModel.updateTask(description: value);
                  },
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: task.isCompleted,
                      onChanged: (value) {
                        viewModel.updateTask(isCompleted: value);
                      },
                    ),
                    Text('Completed'),
                  ],
                ),
                if (viewModel.error != null)
                  Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      'Error: ${viewModel.error}',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                Divider(height: 32),
                Text(
                  'Shared with:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                if (task.sharedWith.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('Not shared with anyone yet'),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: task.sharedWith.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: Icon(Icons.person),
                          title: Text(task.sharedWith[index]),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}


