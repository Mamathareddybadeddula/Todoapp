import 'package:flutter/material.dart';
import '../../models/task.dart';
import 'task_list_item.dart';

class InfiniteTaskList extends StatefulWidget {
  final List<Task> tasks;
  final Function(Task) onTaskTap;

  InfiniteTaskList({
    required this.tasks,
    required this.onTaskTap,
  });

  @override
  _InfiniteTaskListState createState() => _InfiniteTaskListState();
}

class _InfiniteTaskListState extends State<InfiniteTaskList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No tasks yet. Create one!'),
          ],
        ),
      );
    }

    return ListView.builder(
        controller: _scrollController,
        itemCount: widget.tasks.length,

      itemBuilder: (context, index) {
        return TaskListItem(
          task: widget.tasks[index],
          onTap: () => widget.onTaskTap(widget.tasks[index]),
        );
      },
      physics: AlwaysScrollableScrollPhysics(),
    );
  }
}