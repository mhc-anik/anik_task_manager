import 'package:flutter/foundation.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';

class AddTaskProvider extends ChangeNotifier {
  bool _inProgress = false;
  String? _error;

  bool get inProgress => _inProgress;
  String? get error => _error;

  Future<bool> addTask(String title, String description) async {
    _inProgress = true;
    notifyListeners();

    final response = await ApiCaller.postRequest(
      url: Urls.createTaskUrl,
      body: {
        "title": title.trim(),
        "description": description.trim(),
        "status": "New",
      },
    );

    _inProgress = false;
    notifyListeners();

    if (response.isSuccess) {
      _error = null;
      return true;
    } else {
      _error = response.errorMessage;
      return false;
    }
  }
}