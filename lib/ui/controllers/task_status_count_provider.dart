import 'package:flutter/foundation.dart';
import '../../data/models/task_status_count_model.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';

class TaskStatusCountProvider extends ChangeNotifier {
  bool _loading = false;
  List<TaskStatusCountModel> _counts = [];

  bool get loading => _loading;
  List<TaskStatusCountModel> get counts => _counts;

  Future<void> fetchCounts() async {
    _loading = true;
    notifyListeners();

    final response = await ApiCaller.getRequest(url: Urls.taskStatusCountUrl);
    if (response.isSuccess) {
      final rawData = response.responseData['data'] as List;
      _counts = rawData.map((e) => TaskStatusCountModel.fromJson(e)).toList();
    }
    _loading = false;
    notifyListeners();
  }
}