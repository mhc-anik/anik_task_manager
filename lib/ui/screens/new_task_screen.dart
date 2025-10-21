import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/task_status_count_model.dart';
import '../controllers/new_task_list_provider.dart';
import '../controllers/task_status_count_provider.dart';
import '../widgets/centered_progress_indicator.dart';
import '../widgets/task_card.dart';
import '../widgets/task_count_by_status_card.dart';
import 'add_new_task_screen.dart';

class NewTaskScreen extends StatelessWidget {
  const NewTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskStatusCountProvider()..fetchCounts()),
        ChangeNotifierProvider.value(value: context.read<NewTaskListProvider>()),
      ],
      child: _NewTaskScreenBody(),
    );
  }
}

class _NewTaskScreenBody extends StatelessWidget {
  const _NewTaskScreenBody({super.key});

  @override
  Widget build(BuildContext context) {
    final statusProvider = context.watch<TaskStatusCountProvider>();
    final taskProvider = context.watch<NewTaskListProvider>();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            SizedBox(
              height: 90,
              child: Visibility(
                visible: !statusProvider.loading,
                replacement: CenteredProgressIndicator(),
                child: ListView.separated(
                  itemCount: statusProvider.counts.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final item = statusProvider.counts[index];
                    return TaskCountByStatusCard(title: item.status, count: item.count);
                  },
                  separatorBuilder: (_, __) => SizedBox(width: 4),
                ),
              ),
            ),
            Expanded(
              child: Visibility(
                visible: !taskProvider.getNewTasksProgress,
                replacement: CenteredProgressIndicator(),
                child: ListView.separated(
                  itemCount: taskProvider.newTaskList.length,
                  itemBuilder: (context, index) {
                    return TaskCard(
                      taskModel: taskProvider.newTaskList[index],
                      refreshParent: () => taskProvider.getNewTasks(),
                    );
                  },
                  separatorBuilder: (_, __) => SizedBox(height: 8),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddNewTaskScreen()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}