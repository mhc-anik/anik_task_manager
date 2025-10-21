import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';
import '../widgets/centered_progress_indicator.dart';
import '../widgets/task_card.dart';

class ProgressTaskScreen extends StatefulWidget {
  final String status;
  const ProgressTaskScreen({super.key, required this.status});

  @override
  State<ProgressTaskScreen> createState() => _ProgressTaskScreenState();
}

class _ProgressTaskScreenState extends State<ProgressTaskScreen> {
  bool _loading = false;
  List<TaskModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _fetchTasksByStatus();
  }

  Future<void> _fetchTasksByStatus() async {
    _loading = true;
    setState(() {});
    final response = await ApiCaller.getRequest(
      url: Urls.listTaskByStatus(widget.status),
    );
    if (response.isSuccess) {
      _tasks = (response.responseData['data'] as List)
          .map((e) => TaskModel.fromJson(e))
          .toList();
    }
    _loading = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Visibility(
          visible: !_loading,
          replacement: CenteredProgressIndicator(),
          child: ListView.separated(
            itemCount: _tasks.length,
            itemBuilder: (context, index) {
              return TaskCard(
                taskModel: _tasks[index],
                refreshParent: _fetchTasksByStatus,
              );
            },
            separatorBuilder: (_, __) => SizedBox(height: 8),
          ),
        ),
      ),
    );
  }
}