import 'package:apr_todo/viewmodel/task_detail_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';


class ShareTaskScreen extends StatefulWidget {
  final String taskId;

  ShareTaskScreen({required this.taskId});

  @override
  _ShareTaskScreenState createState() => _ShareTaskScreenState();
}

class _ShareTaskScreenState extends State<ShareTaskScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<TaskDetailViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Share Task'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share via Email',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.send),
                    onPressed: viewModel.isSharingTask
                        ? null
                        : () {
                      if (_formKey.currentState!.validate()) {
                        viewModel.shareTask(_emailController.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Task shared successfully')),
                        );
                        _emailController.clear();
                      }
                    },
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email address';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
            ),
            if (viewModel.isSharingTask)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: Center(child: CircularProgressIndicator()),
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
              'Share via Other Media',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            TextField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Task Link',
                border: OutlineInputBorder(),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(
                          text: 'https://yourtodoapp.com/tasks/${widget.taskId}',
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Link copied to clipboard')),
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.share),
                      onPressed: () {
                        Share.share(
                          'Check out this task: https://yourtodoapp.com/tasks/${widget.taskId}',
                          subject: 'Shared Task',
                        );
                      },
                    ),
                  ],
                ),
              ),
              controller: TextEditingController(
                text: 'https://yourtodoapp.com/tasks/${widget.taskId}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
