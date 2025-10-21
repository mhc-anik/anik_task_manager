import 'package:flutter/foundation.dart';
import '../../data/models/task_model.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';

class ProgressTaskProvider extends ChangeNotifier {
  bool _loading = false;
  List<TaskModel> _tasks = [];

  bool get loading => _loading;
  List<TaskModel> get tasks => _tasks;

  Future<void> fetchTasks() async {
    _loading = true;
    notifyListeners();

    final response = await ApiCaller.getRequest(url: Urls.progressTaskListUrl);
    if (response.isSuccess) {
      _tasks = (response.responseData['data'] as List)
          .map((e) => TaskModel.fromJson(e))
          .toList();
    }
    _loading = false;
    notifyListeners();
  }
}