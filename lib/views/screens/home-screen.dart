import 'package:apr_todo/models/task.dart';
import 'package:apr_todo/viewmodel/task_list_viewmodel.dart';
import 'package:apr_todo/views/screens/tsk_screen.dart';
import 'package:apr_todo/views/widgets/task_inputfield.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../widgets/infinite_task_list.dart';

import '../widgets/responsive_layout.dart';


class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = Provider.of<AuthService>(context, listen: false).getCurrentUser()?.id;
      if (userId != null) {
        Provider.of<TaskListViewModel>(context, listen: false).loadTasks(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Shared TODO'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthService>(context, listen: false).signOut();
            },
          ),
        ],
      ),
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(),
        tablet: _buildTabletLayout(),
        desktop: _buildDesktopLayout(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: TaskInputField(
                onTaskCreated: (title, description) {
                  final userId = Provider.of<AuthService>(context, listen: false).getCurrentUser()?.id;
                  if (userId == null) return;

                  final task = Task(
                    id: '',
                    title: title,
                    description: description,
                    ownerId: userId,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  Provider.of<TaskListViewModel>(context, listen: false).createTask(task);
                  Navigator.pop(context);
                },
              ),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Consumer<TaskListViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        if (viewModel.error != null) {
          return Center(child: Text('Error: ${viewModel.error}'));
        }

        return InfiniteTaskList(
          tasks: viewModel.tasks,
          onTaskTap: (task) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TaskDetailScreen(task: task),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _buildMobileLayout(),
        ),
        VerticalDivider(width: 1),
        Expanded(
          flex: 3,
          child: Consumer<TaskListViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.tasks.isEmpty) {
                return Center(child: Text('Select a task to view details'));
              }

              return TaskDetailScreen(task: viewModel.tasks.first);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: _buildMobileLayout(),
        ),
        VerticalDivider(width: 1),
        Expanded(
          flex: 2,
          child: Consumer<TaskListViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.tasks.isEmpty) {
                return Center(child: Text('Select a task to view details'));
              }

              return TaskDetailScreen(task: viewModel.tasks.first);
            },
          ),
        ),
      ],
    );
  }
}
