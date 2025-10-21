import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/task_model.dart';
import '../controllers/task_action_provider.dart';
import '../widgets/snack_bar_message.dart';
import 'centered_progress_indicator.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.taskModel,
    required this.refreshParent,
  });

  final TaskModel taskModel;
  final VoidCallback refreshParent;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskActionProvider(),
      child: Consumer<TaskActionProvider>(
        builder: (context, provider, _) {
          return ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            tileColor: Colors.white,
            title: Text(taskModel.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(taskModel.description),
                Text(
                  'Date: ${taskModel.createdDate}',
                  style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
                ),
                Row(
                  children: [
                    Chip(
                      label: Text(taskModel.status),
                      backgroundColor: Colors.blue,
                      labelStyle: TextStyle(color: Colors.white),
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    Spacer(),
                    Visibility(
                      visible: !provider.deleting,
                      replacement: CenteredProgressIndicator(),
                      child: IconButton(
                        onPressed: () => _deleteTask(context),
                        icon: Icon(Icons.delete, color: Colors.grey),
                      ),
                    ),
                    Visibility(
                      visible: !provider.updating,
                      replacement: CircularProgressIndicator(),
                      child: IconButton(
                        onPressed: () => _showChangeStatusDialog(context),
                        icon: Icon(Icons.edit),
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showChangeStatusDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Change Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['New', 'Progress', 'Cancelled', 'Completed'].map((status) {
              return ListTile(
                onTap: () => _changeStatus(context, status),
                title: Text(status),
                trailing: taskModel.status == status ? Icon(Icons.done) : null,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    if (status == taskModel.status) return;

    Navigator.pop(context);

    final provider = context.read<TaskActionProvider>();
    final success = await provider.updateStatus(taskModel.id, status);

    if (success) {
      refreshParent();
    } else {
      showSnackBarMessage(context, 'স্ট্যাটাস পরিবর্তন ব্যর্থ হয়েছে');
    }
  }

  Future<void> _deleteTask(BuildContext context) async {
    final provider = context.read<TaskActionProvider>();
    final success = await provider.deleteTask(taskModel.id);

    if (success) {
      refreshParent();
    } else {
      showSnackBarMessage(context, 'টাস্ক ডিলিট ব্যর্থ হয়েছে');
    }
  }
}