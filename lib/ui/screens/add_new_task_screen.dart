import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';
import '../controllers/new_task_list_provider.dart';
import '../controllers/add_task_provider.dart';
import '../widgets/centered_progress_indicator.dart';
import '../widgets/screen_background.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/tm_app_bar.dart';

class AddNewTaskScreen extends StatelessWidget {
  const AddNewTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AddTaskProvider(),
      child: _AddNewTaskForm(),
    );
  }
}

class _AddNewTaskForm extends StatefulWidget {
  @override
  State<_AddNewTaskForm> createState() => _AddNewTaskFormState();
}

class _AddNewTaskFormState extends State<_AddNewTaskForm> {
  final TextEditingController _titleTEController = TextEditingController();
  final TextEditingController _descriptionTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddTaskProvider>();

    return Scaffold(
      appBar: TMAppBar(),
      body: ScreenBackground(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  Text('Add new task', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleTEController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(hintText: 'Title'),
                    validator: (value) => value?.trim().isEmpty ?? true ? 'Enter your title' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionTEController,
                    maxLines: 6,
                    decoration: InputDecoration(hintText: 'Description'),
                    validator: (value) => value?.trim().isEmpty ?? true ? 'Enter your description' : null,
                  ),
                  const SizedBox(height: 16),
                  Visibility(
                    visible: !provider.inProgress,
                    replacement: CenteredProgressIndicator(),
                    child: FilledButton(
                      onPressed: () => _onTapAddButton(context),
                      child: Text('Add'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onTapAddButton(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<AddTaskProvider>();
      final success = await provider.addTask(
        _titleTEController.text,
        _descriptionTEController.text,
      );

      if (success) {
        context.read<NewTaskListProvider>().getNewTasks();
        _titleTEController.clear();
        _descriptionTEController.clear();
        showSnackBarMessage(context, 'নতুন টাস্ক যোগ হয়েছে');
      } else {
        showSnackBarMessage(context, provider.error ?? 'ত্রুটি হয়েছে');
      }
    }
  }

  @override
  void dispose() {
    _titleTEController.dispose();
    _descriptionTEController.dispose();
    super.dispose();
  }
}